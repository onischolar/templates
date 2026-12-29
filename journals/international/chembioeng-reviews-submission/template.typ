#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[],[ ])
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=get("document_part")
  let full=mode=="complete"
  let support=mode=="supporting"
  let cover=mode=="cover-letter"
  let affinity(a)=a.affiliation_list.map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(v=>v!="").dedup()
  let units=people.map(affinity).flatten().dedup()
  let cor(a)=a.at("corresponding",default:false)
  let addresses=people.filter(cor).map(a=>a.at("email",default:"")).filter(v=>v!="").dedup()
  set document(title:meta.title,author:people.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:25mm,numbering:"1")
  set text(font:latin-serif,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:1.65pt,spacing:6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set block(above:10pt,below:6pt,sticky:true)
  show heading:set text(size:13pt,weight:"bold")
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:11pt,style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:10.5pt,style:"italic")
  set math.equation(numbering:n=>strong[(#str(n))],number-align:right)
  set figure.caption(separator:[. ])
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(leading:2.5pt,spacing:3pt,first-line-indent:0pt,justify:false)
  set table(stroke:(_,y)=>if y==0{(top:.5pt,bottom:.5pt)}else{none},inset:(x:5pt,y:3pt))
  show table:set text(size:10pt)
  show table.cell:set par(leading:2.5pt,spacing:3pt,first-line-indent:0pt)
  show table:set footnote(numbering:"a)")
  show footnote.entry:f=>context {
    if not query(<tcr-table-note>).any(m=>m.value.loc==f.note.location()){f}
  }
  let table-body(body)=context {
    let start=here()
    counter("tcr-table-note").update(0)
    {
      show footnote:f=>{
        counter("tcr-table-note").step()
        context {
          let mark=numbering("a)",counter("tcr-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<tcr-table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<tcr-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,text(size:9pt)[#m.value.mark #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table {
      p.words
      if p.above{p.captions;v(4pt,weak:true)}
      table-body(p.body)
      if not p.above{p.captions}
      if p.note!=none{block(above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:2.5pt,spacing:3pt,first-line-indent:0pt)
  let sec(label,key)={if has(key){heading(numbering:none,outlined:false,level:1,label);s(key)}}
  let name-line()={
    if named and people.len()>0{
      block(width:100%,below:6pt,people.map(a=>[#a.name#if units.len()>0{super(affinity(a).map(u=>str(units.position(x=>x==u)+1)).join(","))}#if cor(a){super("*")}#if a.at("note",default:"")!="" or a.at("present_address",default:"")!=""{footnote([#a.at("note",default:"") #a.at("present_address",default:"")])}]).join(", "))
    }
    if meta.title!=""{block(width:100%,below:8pt,text(size:16pt,weight:"bold",meta.title))}
  }
  let address-line()=if named {
    for (i,u) in units.enumerate(){block(width:100%,below:4pt,[#super(str(i+1)) #u])}
    for a in people{
      if a.at("orcid",default:"")!=""{block(width:100%,text(size:10pt,[#a.name: ORCID #a.orcid]))}
    }
    if get("academic_titles")!=""{block(width:100%,[Academic titles: #get("academic_titles")])}
    if addresses.len()>0{block(width:100%,[E-mail: #addresses.join("; ")])}
    if get("corresponding_postal_address")!=""{block(width:100%,[Correspondence: #get("corresponding_postal_address")])}
    if has("author-addresses"){s("author-addresses")}
    if has("author-note"){s("author-note")}
  }
  let refs()={
    if has("bibliography") or has("bib_manual"){
      heading(numbering:none,outlined:false)[References]
      if has("bibliography"){render-bib(slots.bibliography,size:10pt,leading:3pt,entry-spacing:3pt)}
      else{s("bib_manual")}
    }
  }
  let supporting(include-bib:true)={
    heading(numbering:none,outlined:false)[Supporting Information]
    name-line()
    address-line()
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if has("supporting-contents"){
      heading(numbering:none,outlined:false)[Contents]
      s("supporting-contents")
    }else if include-bib{
      outline(title:[Contents],depth:3)
    }
    if has("supporting-information"){s("supporting-information")}
    if include-bib{refs()}
  }
  let letter()={
    heading(numbering:none)[Cover Letter]
    name-line()
    address-line()
    if named and has("cover-letter"){s("cover-letter")}
  }
  if support{supporting()}
  else if cover{letter()}
  else{
    name-line()
    if has("abstract"){block(width:100%,above:8pt,below:7pt,[*Abstract:* #s("abstract")])}
    if meta.keywords_list.len()>0{block(width:100%,below:9pt,[*Keywords:* #meta.keywords_list.sorted(key:x=>lower(x)).join(" · ")])}
    address-line()
    let capture(body) = {
      show figure:f=>context{
        if f.kind in (image,table){
          let p=oni-parts(f)
          let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
          let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
          pdf.artifact([#metadata((kind:f.kind,n:n,title:title,body:if p==none{f.body}else{p.body},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{()}else{p.footnotes},supplement:f.supplement))<cben-art>])
          if f.kind==table{block(width:100%,align(center,[Insert Table #n here.]))}
          else {
            show table:t=>t
            f
          }
        }else{f}
      }
      show table:t=>[ #pdf.artifact([#metadata((kind:table,n:none,title:none,body:t,note:none,translated:none,footnotes:(),supplement:[Table]))<cben-art>]) #block(width:100%,align(center,[Table appears after the references.])) ]
      body
    }
    let groups(c, art:false) = if c in (none,[],[ ]) {()} else {
      c.at("children",default:(c,)).fold(([],),(acc,e)=>{
        if e.func()==parbreak{acc+( [], )}
        else if art and (e.func() in (figure,table) or (e.has("child") and e.child.func()==(context none).func())){acc+(e,[])}
        else{acc.slice(0,-1)+(acc.last()+e,)}
      }).filter(v=>v not in (none,[],[ ]))
    }
    let references(c) = if c.func()==ref{(c.target,)}
      else if c.has("children"){c.children.map(references).flatten()}
      else if c.has("body"){references(c.body)}
      else if c.has("child"){references(c.child)}
      else{()}
    context{
      let artwork=groups(s("figures"),art:true)
      let paragraphs=groups(s("body"))
      let found=query(<cben-source-figure>).map(m=>m.value)
      let main-found=query(<cben-original-figure>).map(m=>m.value)
      let locations=artwork.enumerate().map(((i,c))=>paragraphs.position(p=>found.any(m=>m.i==i and m.target!=none and m.target in references(p) and found.filter(x=>x.target==m.target).len()==1 and m.target not in main-found)))
      let put(i)={
        show figure:f=>context{pdf.artifact([#metadata((i:i,target:f.at("label",default:none)))<cben-source-figure>]);f}
        capture(artwork.at(i))
      }
      for (i,p) in paragraphs.enumerate(){
        {
          show figure:f=>context{if f.has("label"){pdf.artifact([#metadata(f.label)<cben-original-figure>])};f}
          capture(p)
        }
        parbreak()
        for j in range(artwork.len()).filter(j=>locations.at(j)==i){put(j);parbreak()}
      }
      for j in range(artwork.len()).filter(j=>locations.at(j)==none){put(j);parbreak()}
    }
    capture(s("tables"))
    if has("supporting-note") or has("supporting-information") or has("supporting-contents"){
      heading(numbering:none,outlined:false)[Supporting Information]
      if has("supporting-note"){s("supporting-note")}
      if not full and (has("supporting-information") or has("supporting-contents")){[Supporting Information is supplied as a separate file.]}
    }
    if named{sec([Acknowledgment],"acknowledgements")}
    sec([Conflict of Interest],if named{"conflict-of-interest"}else{"conflict-of-interest-blind"})
    if named{sec([Funding],"funding-statement");sec([Curriculum Vitae],"author-biographies")}
    if has("appendix"){
      let pieces=s("appendix").at("children",default:(s("appendix"),))
      let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
      for i in range(calc.max(1,starts.len())){
        let letter=numbering("A",i+1)
        let start=if i==0{0}else{starts.at(i)}
        let stop=starts.at(i+1,default:pieces.len())
        counter(heading).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        {
          set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
          show heading.where(level:1):h=>block(width:100%,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
          set figure(numbering:n=>numbering("A.1",i+1,n))
          set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
          if starts.len()==0{heading[Appendix]}
          capture(pieces.slice(start,stop).join())
        }
      }
    }
    if ("symbols","greek-letters","sub-superscripts","abbreviations").any(has){
      heading(numbering:none,outlined:false)[Symbols Used]
      for (k,label) in (("symbols",[Symbols]),("greek-letters",[Greek letters]),("sub-superscripts",[Sub- and Superscripts]),("abbreviations",[Abbreviations])){
        if has(k){block(width:100%,strong(label));s(k)}
      }
    }
    sec([Data Availability Statement],if named{"data-availability"}else{"data-availability-blind"})
    sec([AI Declaration],if named{"ai-declaration"}else{"ai-declaration-blind"})
    if not full and named and has("cover-letter"){block(width:100%,[The cover letter is submitted separately.])}
    refs()
    context {
      let entries=query(<cben-art>).map(m=>m.value)
      let tables=entries.filter(x=>x.kind==table)
      let figs=entries.filter(x=>x.kind==image)
      if tables.len()>0 {
        heading(numbering:none,outlined:false)[Tables]
        for x in tables {
          if x.title!=none{block(width:100%,sticky:true,[#strong([Table #x.n.]) #x.title])}
          if x.translated!=none{block(width:100%,x.translated)}
          table-body(x.body)
          if x.note!=none{block(width:100%,x.note)}
          x.footnotes
        }
      }
      if figs.len()>0 or has("figure-legends"){
        heading(numbering:none,outlined:false)[Figure Legends]
        for x in figs{
          if x.title!=none{block(width:100%,[#strong([Figure #x.n.]) #x.title])}
          if x.translated!=none{block(width:100%,x.translated)}
          if x.note!=none{block(width:100%,x.note)}
        }
        if has("figure-legends"){s("figure-legends")}
      }
    }
    if full and (has("supporting-information") or has("supporting-contents")){pagebreak(weak:true);supporting(include-bib:false)}
    if full and named and has("cover-letter"){pagebreak(weak:true);letter()}
    if get("toc_text")!="" or has("toc-text") or has("toc-graphic"){
      pagebreak(weak:true)
      heading(numbering:none,outlined:false)[Table of Contents]
      if get("toc_text")!=""{block(width:100%,below:6pt,get("toc_text"))}
      if has("toc-text"){s("toc-text")}
      if has("toc-graphic"){
        show figure:f=>f.body
        set image(width:80mm,height:60mm,fit:"contain")
        align(left,block(width:80mm,height:60mm,align(center+horizon,s("toc-graphic"))))
      }
    }
  }
}
