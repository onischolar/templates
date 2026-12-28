#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("title","complete", "manuscript")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:if mode=="figures"{none}else{"1"},number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2)):set par(first-line-indent:0pt,leading:10pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):h=>strong([#h.body. ])
  show heading.where(level:4):h=>strong(emph([#h.body. ]))
  show heading.where(level:5):h=>emph([#h.body. ])
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set footnote.entry(separator:none)
  // Wiley reserves *, **, *** for statistical significance. Table notes use symbols,
  let note-symbol(i)=("†","‡","§","¶").at(calc.rem(i - 1,4)) * (1 + int(calc.floor((i - 1)/4)))
  let endnote-counter=counter("jcop-endnote")
  show footnote.entry:_=>[]
  show footnote:n=>context{
    endnote-counter.step()
    context{
      let i=endnote-counter.get().first()
      [#metadata((index:i,body:n.body))<jcop-endnote>#super(str(i))]
    }
  }
  let endnotes()=context{
    let entries=query(<jcop-endnote>).map(x=>x.value)
    if entries.len()>0 or available("notes"){
      heading(numbering:none)[Endnotes]
      for e in entries{
        block(width:100%,[#super(str(e.index)) #e.body])
      }
      if available("notes"){s("notes")}
    }
  }
  show figure.where(kind:table):f=>context{
    let owner=f.location()
    let nc=counter("jcop-table-note")
    nc.update(0)
    {
      show footnote:n=>context{
        nc.step()
        context{
          let i=nc.get().first()
          [#metadata((owner:owner,index:i,body:n.body))<jcop-table-note>#super(note-symbol(i))]
        }
      }
      f
      context{
        let entries=query(<jcop-table-note>).map(x=>x.value).filter(x=>x.owner==owner)
        for n in entries{block(width:100%,above:4pt,[#super(note-symbol(n.index)) #n.body])}
      }
    }
  }
  show raw.where(block:true):oni-raw-block
  let title(t:meta.title)=if has(t){block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let notice(c)=block(width:100%,above:9pt,below:9pt,text(size:10pt,style:"italic",c))
  let flow(x)=if has(x){oni-run-in-headings(x,levels:(3,4,5))}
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
      if has(g("short_title")){block([Running title: #g("short_title")])}
      for a in people{
        block(width:100%,sticky:true,strong(a.name))
        let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
        if units.len()>0{block(units.join("; "))}
        for (lab,v) in (("Address",a.at("address",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:""))){
          if has(v){block([#lab: #v])}
        }
        if a.at("corresponding",default:false){block([Corresponding author])}
      }
      for (lab,k) in (("Author note","author-note"),("Conflict of interest","conflicts"),("Data availability","data-availability"),("Acknowledgments","acknowledgements"),("Funding","funding"),("Ethics approval","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Permissions","permissions"),("Author contributions","author-contributions"),("AI use disclosure","ai-disclosure")){
        sect(lab,k)
      }
      sect("Suggested reviewers","suggested-reviewers")
    }
  }
  let abs()={
    if available("abstract") or ("abstract-aims","abstract-methods","abstract-results","abstract-conclusions").any(available){
      heading(numbering:none)[Abstract]
      if available("abstract"){s("abstract")}
      for (lab,k) in (("Aims","abstract-aims"),("Methods","abstract-methods"),("Results","abstract-results"),("Conclusion","abstract-conclusions")){
        if available(k){block(width:100%,[#strong[#lab:] #s(k)])}
      }
    }
    if has(g("trial_registration")){block([Trial registration: #g("trial_registration")])}
    if meta.keywords_list.len()>0{block(width:100%,above:10pt,below:10pt,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let fnum(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let record(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    [#metadata((kind:f.kind,n:numbering(f.numbering,fnum(f)),body:p.body,title:p.title,note:p.note,translated:p.translated,supplement:f.supplement))<jcop-display>]
  }
  let record-table(t)=[#metadata((kind:table,n:none,body:t,title:none,note:none,translated:none,supplement:[Table]))<jcop-display>]
  let render-displays(k,legends:false,index:0)=context{
    let all=query(<jcop-display>).map(x=>x.value).filter(x=>x.kind==k)
    let items=if index>0{all.slice(calc.min(index - 1,all.len()),calc.min(index,all.len()))}else{all}
    if mode=="figures" and items.len()==0{notice([No matching figure in this manuscript.])}
    if legends and items.len()>0{
      pagebreak(weak:true)
      heading(numbering:none)[Figure legends]
    }
    for (i,item) in items.enumerate(){
      if not legends and (mode!="figures" or i>0){pagebreak(weak:true)}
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
      }else{align(center,item.body)}
      if item.note!=none and (legends or k==table){block(above:6pt,text(size:10pt,item.note))}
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
    show figure.where(kind:image):set figure(alt:"Separate figure")
    show figure.where(kind:table):set figure(alt:"Separate table")
    show figure.where(kind:image):record
    show figure.where(kind:table):record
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
      if i>0 or mode=="complete" or (mode=="supplement" and available("body")){pagebreak(weak:true)}
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:pieces.len())
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        show heading.where(level:1):h=>block(width:100%,above:18pt,below:12pt,sticky:true,align(center,strong([Appendix#if cuts.len()>1{[ #letter]}#if has(h.body) and h.body!=[Appendix]{[. #h.body]}])))
        if cuts.len()==0{heading(level:1,[Appendix])}
        flow(pieces.slice(start,stop).join())
      }
    }
  }
  if mode=="title"{titlepage()}
  else if mode=="highlights"{
    title(t:[Research highlights])
    title()
    if available("highlights"){s("highlights")}else{flow(s("body"));refs()}
  }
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
  else if mode=="figures"{
    deferred-record()
    render-displays(image,index:calc.max(0,int(g("figure_index",d:0))))
  }
  else{
    if mode in ("complete","manuscript") and named and (people.len()>0 or has(g("short_title")) or ("author-note","conflicts","data-availability","acknowledgements","funding","ethics","consent-participate","consent-publication","permissions","author-contributions","ai-disclosure","suggested-reviewers").any(available)){
      titlepage()
      pagebreak(weak:true)
    }
    title()
    abs()
    {
      show figure.where(kind:image):set figure(alt:"Separate figure")
      show figure.where(kind:table):set figure(alt:"Separate table")
      show figure.where(kind:image):record
      show figure.where(kind:table):record
      show table:t=>record-table(t)
      flow(s("body"))
      s("tables")
      s("figures")
    }
    endnotes()
    refs()
    render-displays(table)
    render-displays(image,legends:true)
    if mode=="complete"{render-displays(image)}else{
      context{
        if query(<jcop-display>).any(x=>x.value.kind==image){
          notice([Figure artwork is not included in this manuscript. Select Separate figures to export it.])
        }
      }
    }
    if mode=="complete"{
      appendix()
      if available("highlights"){pagebreak(weak:true);sect("Research highlights","highlights")}
      if available("supplement"){pagebreak(weak:true);sect("Supporting information","supplement")}
    }else{
      if available("highlights"){notice([Research highlights are not included in this manuscript. Select Separate research highlights to export them.])}
      if available("appendix"){notice([Appendices are not included in this manuscript. Select Separate appendix to export them.])}
      if available("supplement"){notice([Supporting information is not included in this manuscript. Select Separate supporting information to export it.])}
    }
  }
}
