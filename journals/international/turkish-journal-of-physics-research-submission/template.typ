#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
    let lead=5pt
  let font=("Latin Modern Roman",)+latin-serif
  let fams=g("author_surnames").split(";").map(str.trim)
  let family(i,a)=if i < fams.len() and has(fams.at(i)){fams.at(i)}else{upper(a.name.split(" ").last())}
  let fullname(i,a)={
    let f=family(i,a)
    let norm(v)=lower(v.replace("İ","i")).replace("ı","i")
    let chars=a.name.clusters()
    let count=f.clusters().len()
    if has(f) and count <= chars.len() and norm(chars.slice(chars.len() - count).join(""))==norm(f){
      chars.slice(0,chars.len() - count).join("")+f
    }else{a.name}
  }
  let runname=if not named or authors.len()==0{""}else if authors.len() > 2{family(0,authors.first())+" et al."}else{authors.enumerate().map(((i,a))=>family(i,a)).join(" and ")}
  let private(k)=s(if named{k}else{k+"-blind"})
  let short-journal=[Turk J Phys]
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:(top:89pt,bottom:54pt,left:65pt,right:65pt),numbering:"1",
    header:context {
      if counter(page).get().first() > 1{align(center,text(font:font,size:9pt,[#if has(runname){[#runname/]}#short-journal]))}
    },
    footer:context align(if calc.odd(counter(page).get().first()){right}else{left},text(font:font,size:10pt,counter(page).display("1"))),
    footer-descent:20%)
  set text(font:font,size:10pt,top-edge:10pt,bottom-edge:0pt)
  set par(first-line-indent:28.35pt,leading:lead,spacing:lead,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(size:10pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:12pt,below:lead)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:5):set text(style:"italic")
  show heading.where(level:6):set text(style:"italic")
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.caption:set text(size:9pt,top-edge:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4.5pt)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,below:if c.kind==table{6pt}else{0pt},align(center,[#strong[#c.supplement#if c.numbering!=none{[ #c.counter.display(c.numbering)]}.] #c.body]))
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set text(size:9pt,top-edge:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show footnote.entry:set text(size:8pt,top-edge:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let field(c,v)=if has(v){heading(numbering:none,c);v;parbreak()}
  let title()={
    align(right,text(size:9pt,short-journal))
    v(62pt)
    block(width:100%,above:0pt,below:14pt,sticky:true,{
      set par(first-line-indent:0pt,justify:false)
      align(center,text(size:12pt,top-edge:12pt,weight:"bold",hyphenate:false,meta.title))
    })
  }
  let names()=if named{
    set text(size:9pt,top-edge:9pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:3pt,justify:false)
    align(center,{
      let ns=authors.enumerate().map(((i,a))=>[#fullname(i,a)#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}])
      if ns.len()>0{strong(ns.join(", "));parbreak()}
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      for (i,a) in authors.enumerate(){
        if has(a.at("orcid",default:"")){[#fullname(i,a): #if a.orcid.starts-with("http"){a.orcid}else{"https://orcid.org/"+a.orcid}];parbreak()}
      }
    })
    for a in authors{
      if has(a.at("email",default:"")){[#if a.at("corresponding",default:false){[\*Correspondence:]}else{[E-mail:]} #a.email];parbreak()}
    }
    v(12pt)
  }
  let abstract()={
    set text(size:9pt,top-edge:9pt)
    set par(first-line-indent:0pt,leading:4.8pt,spacing:6pt,justify:true)
    if has(s("abstract")){[#strong[Abstract:] #s("abstract")];parbreak()}
    let words=meta.at("keywords_list",default:())
    if words.len()>0{
      let w=words.map(lower)
      let first=w.first().clusters()
      if first.len()>0{w.at(0)=upper(first.first())+first.slice(1).join("")}
      [#strong[Key words:] #w.join(", ")]
      parbreak()
    }
    v(8pt)
  }
  title()
  names()
  let dates=(("Received:",g("received_date")),("Accepted/Published Online:",g("accepted_date")),("Final Version:",g("final_date"))).filter(q=>has(q.last()))
  if dates.len()>0{align(center,text(size:8pt,dates.map(q=>[#strong(q.first()) #q.last()]).join("   •   ")));parbreak();v(8pt)}
  abstract()
  let art-data(f,group)=context {
    let p=oni-parts(f)
    let data=if p==none {(body:f.body,title:if f.caption==none {none}else{f.caption.body},translated:none,note:none,footnotes:none)} else {p}
    pdf.artifact([#metadata((kind:f.kind,n:f.counter.at(f.location()).first(),numbering:f.numbering,supplement:f.supplement,label:f.at("label",default:none),body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes,group:group))<art-item>])
  }
  let raw-data(tbl,group)=pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],label:none,body:tbl,title:none,translated:none,note:none,footnotes:none,group:group))<art-item>])
  show ref:r=>context {
    let data=query(<art-item>).map(m=>m.value).find(v=>v.label==r.target)
    if data!=none and query(<art-item>).map(m=>m.value).filter(v=>v.kind==data.kind and v.n!=none).len()==1{link(r.target,data.supplement)}else{r}
  }
  let capture(c,group:0)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context {
      art-data(f,group)
      let num=if f.numbering!=none and query(<art-item>).map(m=>m.value).filter(v=>v.kind==f.kind and v.n!=none).len()!=1 {numbering(f.numbering,f.counter.at(f.location()).first())} else {[]}
      block(above:6pt,below:6pt,[Insert #f.supplement #num here])
    }
    show table:tbl=>{raw-data(tbl,group);pdf.artifact(block(above:6pt,below:6pt,[Insert table here]))}
    c
  }
  let replay(kind:none,legend:false,fresh:true,group:none)=context {
    for (i,item) in query(<art-item>).map(m=>m.value).filter(v=>(kind==none or v.kind==kind) and (group==none or v.group==group)).enumerate() {
      if fresh {pagebreak(weak:true)}
      let caption-label=item.supplement
      let title=if item.numbering!=none and item.n!=none {
        block(width:100%,above:if item.kind==image{5pt}else{0pt},below:6pt,sticky:item.kind==table,align(center,text(size:9pt,top-edge:9pt,[
          #strong[#caption-label#if query(<art-item>).map(m=>m.value).filter(v=>v.kind==item.kind and v.n!=none).len()!=1{[ #numbering(item.numbering,item.n)]}.] #if item.title!=none{item.title}
        ])))
      }else{item.title}
      if item.kind==table {title}
      if not legend {if item.kind==table {item.body} else {align(center,item.body)}}
      if item.kind==image {title}
      if item.translated!=none {block(item.translated)}
      if item.note!=none {block(item.note)}
      item.footnotes
    }
  }
  if has(s("body")){capture(s("body"))}
  if named{
    field([Acknowledgment and/or disclaimers],s("acknowledgements"))
    field([Author contributions],s("author-contributions"))
    field([Pre-print server/online repository],s("preprint"))
  }
  field([Declaration of Generative AI and AI-assisted technologies],s("ai-disclosure"))
  field([Data availability statement],private("data-availability"))
  field([Funding],private("funding"))
  field([Conflict of interest],private("competing-interests"))
  field([Informed consent],private("consent"))
  field([Ethics],private("ethics"))
  if has(s("bibliography")) or has(s("bib_manual")){
    align(center,heading(numbering:none,[References]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:4.5pt,entry-spacing:4.5pt,hanging-indent:7mm)}else{s("bib_manual")}
  }
  if has(s("figures")){capture(s("figures"),group:1)}
  if has(s("tables")){capture(s("tables"),group:1)}
  // The current submission guide requires every table after the references, with separate sheets.
  {
    set par(first-line-indent:0pt,leading:13pt,spacing:13pt)
    show table.cell:set par(first-line-indent:0pt,leading:13pt,spacing:13pt,justify:false)
    replay()
  }
  if has(s("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>block(width:100%,sticky:true,context [Appendix #counter(heading).display(h.numbering) #h.body])
    set figure(numbering:n=>numbering("A.1",calc.max(counter(heading).get().first(),1),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(counter(heading).get().first(),1),n))])
    let reset()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
    for el in s("appendix").at("children",default:(s("appendix"),)){
      if el.func()==heading and el.at("depth",default:el.at("level",default:1))==1{reset()}
      el
    }
  }
}
