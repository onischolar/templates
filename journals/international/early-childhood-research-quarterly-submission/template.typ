#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(table-align:left)
  let ai-content=("ai-disclosure","ai-declaration-blind").map(k=>slots.at(k,default:none)).filter(x=>x not in (none,"",[],[ ])).dedup().join(parbreak())
  let s(k)=if k=="ai-disclosure"{ai-content}else{slots.at(k,default:none)}
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("title","complete","named", "manuscript", "initial-full")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:if mode in ("figures","tables","graphical-abstract"){none}else{"1"},number-align:top+right,header:if mode in ("figures","tables","graphical-abstract"){none}else{context{
    set par(first-line-indent:0pt)
    grid(columns:(1fr,auto),if has(g("short_title")){upper(g("short_title"))}else{[]},str(counter(page).get().first()))
  }},footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt,leading:10pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:c=>context if c.kind in (image,table){block(width:100%,sticky:true,align(left,[#strong[#c.supplement #c.counter.display(c.numbering)]#linebreak()#emph(c.body)]))}else{c}
  show figure.where(kind:table):set align(left)
  show figure.where(kind:image):set figure.caption(position:top)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show footnote.entry:set text(size:10pt)
  set footnote.entry(separator:none)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let endnote-counter=counter("ecrq-endnote")
  show footnote.entry:_=>[]
  show footnote:n=>context{
    endnote-counter.step()
    context{
      let i=endnote-counter.get().first()
      [#metadata((index:i,body:n.body))<ecrq-endnote>#super(str(i))]
    }
  }
  let endnotes()=context{
    let entries=query(<ecrq-endnote>).map(x=>x.value)
    if entries.len()>0 or available("notes"){
      heading(numbering:none)[Footnotes]
      for e in entries{
        block(width:100%,[#super(str(e.index)) #e.body])
      }
      if available("notes"){s("notes")}
    }
  }
  show figure.where(kind:table):f=>context{
    let owner=f.location()
    let nc=counter("ecrq-table-note")
    nc.update(0)
    {
      show footnote:n=>context{
        nc.step()
        context{
          let i=nc.get().first()
          [#metadata((owner:owner,index:i,body:n.body))<ecrq-table-note>#super(numbering("a",i))]
        }
      }
      f
      context{
        let entries=query(<ecrq-table-note>).map(x=>x.value).filter(x=>x.owner==owner)
        for n in entries{block(width:100%,above:4pt,align(left,[#super(numbering("a",n.index)) #n.body]))}
      }
    }
  }
  let title(t:meta.title)=if has(t){block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let notice(c)=block(width:100%,above:9pt,below:9pt,text(size:10pt,style:"italic",c))
  let flow(x)=if has(x){oni-run-in-headings(x,levels:(4,5))}
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if available("bibliography"){
      render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)
    }else{s("bib_manual")}
  }
  let titlepage()={
    title()
    if named{
      set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
      let affiliation(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      let units=people.map(affiliation).flatten().dedup()
      let markers(a)=affiliation(a).map(u=>numbering("a",units.position(v=>v==u)+1)).join(",")
      if people.len()>0{block(width:100%,align(center,people.map(a=>[#a.name#super(markers(a)+if a.at("corresponding",default:false){"*"}else{""})]).join(", ")))}
      for (i,u) in units.enumerate(){block([#super(numbering("a",i+1)) #u])}
      for a in people{
        let fields=("address","email","orcid").map(k=>a.at(k,default:"")).filter(has)
        if fields.len()>0{block([#a.name: #fields.join("; ")])}
        if a.at("corresponding",default:false){block([#super("*") Corresponding author: #a.name])}
      }
      for (lab,k) in (("Author note","author-note"),("Conflict of interest","conflicts"),("Data availability","data-availability"),("Acknowledgments","acknowledgements"),("Funding","funding"),("Ethics approval","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Permissions","permissions"),("Author contributions","author-contributions"),("Group authorship","group-authorship")){
        sect(lab,k)
      }
    }
  }
  let abs()={
    sect("Abstract","abstract")
    if meta.keywords_list.len()>0{block(width:100%,above:10pt,below:10pt,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let fnum(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let record(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    [#metadata((kind:f.kind,n:numbering(f.numbering,fnum(f)),body:p.body,title:p.title,note:p.note,translated:p.translated,supplement:f.supplement))<ecrq-display>]
  }
  let record-table(t)=[#metadata((kind:table,n:none,body:t,title:none,note:none,translated:none,supplement:[Table]))<ecrq-display>]
  let render-displays(k,legends:false,index:0)=context{
    let all=query(<ecrq-display>).map(x=>x.value).filter(x=>x.kind==k)
    let items=if index>0{all.slice(calc.min(index - 1,all.len()),calc.min(index,all.len()))}else{all}
    if mode in ("figures","tables") and items.len()==0{notice([No matching display in this manuscript.])}
    if legends and items.len()>0{
      pagebreak(weak:true)
      heading(numbering:none)[Figure legends]
    }
    for (i,item) in items.enumerate(){
      if not legends and (mode not in ("figures","tables") or i>0){pagebreak(weak:true)}
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
      if k==table and item.title!=none {
        {
          set figure(supplement:[Table],numbering:n=>item.n)
          oni-figure(item.body,kind:table,caption:item.title)
        }
        if item.translated!=none{block(item.translated)}
      }else if k==table{
        {
          set figure(numbering:none,alt:"Uncaptioned table")
          oni-figure(item.body,kind:table)
        }
      }else if legends{
        if item.title!=none{block(width:100%,below:6pt,sticky:true,[#strong[#item.supplement #item.n] #item.title])}
        if item.translated!=none{block(item.translated)}
      }else{
        if item.title!=none{block(width:100%,below:6pt,sticky:true,[#strong[#item.supplement #item.n]#linebreak()#emph(item.title)])}
        align(center,item.body)
      }
      if item.note!=none and (legends or k==table or mode=="figures"){block(above:6pt,text(size:10pt,item.note))}
    }
  }
  let strip-body-notes(x)=if has(x){
    if x.has("children"){x.children.filter(y=>y.func()!=footnote).join()}else if x.func()!=footnote{x}
  }
  let deferred-record()={
    set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
    show text:_=>[]
    show heading:_=>[]
    show math.equation:_=>[]
    show raw:_=>[]
    show line:_=>[]
    show quote:_=>[]
    show footnote:_=>[]
    show footnote.entry:_=>[]
    show ref:_=>[]
    show figure.where(kind:image).or(figure.where(kind:table)):set figure(alt:"Separate display")
    show figure.where(kind:image).or(figure.where(kind:table)):record
    show table:t=>record-table(t)
    strip-body-notes(s("body"))
    strip-body-notes(s("figures"))
    strip-body-notes(s("tables"))
  }
  let appendix()=if available("appendix"){
    let material=s("appendix")
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      if i>0 or mode not in ("appendix","supplement"){pagebreak(weak:true)}
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:pieces.len())
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        counter(heading).update(0)
        set heading(supplement:[Appendix],numbering:(..nums)=>if nums.pos().len()==1{letter}else{letter+"."+nums.pos().slice(1).map(str).join(".")})
        show heading.where(level:2):h=>block(width:100%,above:24pt,below:15.6pt,sticky:true,strong(h.body))
        show heading.where(level:3):h=>block(width:100%,above:24pt,below:15.6pt,sticky:true,strong(emph(h.body)))
        set figure(numbering:n=>[#letter.#n])
        set math.equation(numbering:n=>[(#letter.#n)])
        show heading.where(level:1):h=>block(width:100%,above:18pt,below:12pt,sticky:true,align(center,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}])))
        if cuts.len()==0{heading(level:1,[Appendix])}
        flow(pieces.slice(start,stop).join())
      }
    }
  }
  if mode=="title"{titlepage()}
  else if mode=="highlights"{title(t:[Highlights]);if available("highlights"){s("highlights")}else{s("body")}}
  else if mode=="graphical-abstract"{if available("graphical-abstract"){s("graphical-abstract")}else{s("body")}}
  else if mode=="supplement"{
    title(t:[Supporting information])
    title()
    if available("supplement"){flow(s("supplement"))}else{flow(s("body"));appendix()}
    endnotes()
    refs()
  }
  else if mode=="appendix"{
    title()
    if available("appendix"){appendix()}else{title(t:[Appendix]);flow(s("body"))}
    endnotes()
    refs()
  }
  else if mode in ("figures","tables"){
    deferred-record()
    render-displays(if mode=="tables"{table}else{image},index:calc.max(0,int(g(if mode=="tables"{"table_index"}else{"figure_index"},d:0))))
  }
  else{
    if mode in ("complete","named","manuscript","initial-full") and named and (people.len()>0 or ("author-note","conflicts","data-availability","acknowledgements","funding","ethics","consent-participate","consent-publication","permissions","author-contributions","group-authorship").any(available)){
      titlepage()
      pagebreak(weak:true)
    }
    title()
    abs()
    {
      {
        show figure.where(kind:image).or(figure.where(kind:table)):set figure(alt:"Separate display")
        show figure.where(kind:image).or(figure.where(kind:table)):record
        show table:t=>record-table(t)
        flow(s("body"))
        s("tables")
        s("figures")
      }
      sect("Ethics approval","ethics-blind")
      if not named or not available("data-availability"){sect("Data availability","data-availability-blind")}
      sect("Declaration of generative AI and AI-assisted technologies in the manuscript preparation process","ai-disclosure")
      refs()
      endnotes()
      render-displays(table)
      render-displays(image,legends:true)
      if mode in ("complete","initial-full"){render-displays(image)}else{
        context{
          let records=query(<ecrq-display>)
          if records.any(x=>x.value.kind==image){notice([Figure artwork is not included in this manuscript. Select Separate figures to export it.])}
        }
      }
    }
    appendix()
    if mode=="complete"{
      if available("supplement"){pagebreak(weak:true);sect("Supporting information","supplement")}
      if available("highlights"){pagebreak(weak:true);sect("Highlights","highlights")}
      if available("graphical-abstract"){pagebreak(weak:true);sect("Graphical abstract","graphical-abstract")}
    }else{
      if available("supplement"){notice([Supporting information is not included in this manuscript. Select Separate supporting information to export it.])}
      if available("highlights"){notice([Highlights are a separate file. Select Highlights to export them.])}
      if available("graphical-abstract"){notice([Graphical abstract is a separate file. Select Graphical abstract to export it.])}
    }
  }
}
