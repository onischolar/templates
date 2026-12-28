#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-figures
  let has(x)=x not in (none,"",[],[ ],())
  let get(k,d:"")={
    let x=meta.at(k,default:d)
    if x==none {d} else {x}
  }
  let s(k)=slots.at(k,default:none)
  let named=not get("is_blind",d:false)
  let authors=if named {get("authors",d:()).map(a=>a.at("name",default:"")).filter(has)} else {()}
  let award=get("award",d:"PhD")
  let degree=(
    PhD:"Doctor of Philosophy",
    MPhil:"Master of Philosophy",
    MD:"Doctor of Medicine",
    DClinPsy:"Doctor of Clinical Psychology",
    EdD:"Doctor of Education",
    EngD:"Doctor of Engineering",
    DProf:"Professional Doctor in Management",
    DSocSci:"Doctor of Social Science",
    PsyD:"Doctor of Psychology",
    "PhD by published work":"Doctor of Philosophy by Published Work",
    "MD by published work":"Doctor of Medicine by Published Work",
  ).at(award,default:"Doctor of Philosophy")
  let published=award in ("PhD by published work","MD by published work")
  let size=12pt
  let lead=6pt
  let pg=lead+8pt
  set document(title:get("title"),author:authors)
  set text(font:latin-serif,size:size,fill:black,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(left:35mm,right:25mm,top:25mm,bottom:25mm),numbering:none)
  set par(leading:lead,spacing:pg,justify:true,first-line-indent:0pt)
  let next()=pagebreak(weak:true)
  align(center,{
    set text(size:14pt)
    set par(leading:5pt,spacing:5pt,justify:false)
    v(1.3fr)
    if has(get("title")) { text(size:20pt,weight:"bold",upper(get("title"))); parbreak() }
    v(.6fr)
    [A thesis submitted for the degree of]
    linebreak()
    degree
    linebreak()
    [at the University of Leicester]
    parbreak()
    v(1.25fr)
    if authors.len()>0 { [by]; linebreak(); authors.join(", "); parbreak() }
    if named and has(get("department")) {get("department");linebreak()}
    [University of Leicester]
    v(.8fr)
    if has(get("submission_date")) {get("submission_date")}
    v(.35fr)
  })
  next()
  set page(numbering:"i",number-align:bottom+center)
  counter(page).update(1)
  let front-title(t,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:h=>block(width:100%,below:pg,sticky:true,align(left,text(size:24pt,weight:"bold",h)))
    heading(t)
  }
  let front(t,c,listed:true)=if has(c) {
    next()
    front-title(t,listed:listed)
    c
  }
  if has(s("abstract")) {
    next()
    front-title([Abstract])
    align(center,{
      if has(get("title")) {text(size:17pt,get("title"));parbreak()}
      if authors.len()>0 { text(style:"italic", [by]); parbreak(); authors.join(", ");parbreak() }
    })
    v(6pt)
    s("abstract")
  }
  if named {front([Acknowledgements],s("acknowledgements"))}
  if not published and named and has(s("published-works")){block(width:100%,above:6pt,below:6pt,[The table of submitted published works is printed in the PhD or MD by published work format. Select that award if applicable.])}
  if published {front([Table of Published Works Submitted],s("published-works"))}
  context if query(heading.where(outlined:true)).len()>0 {
    next()
    front-title([Table of Contents],listed:false)
    set par(leading:4pt,spacing:4pt)
    show outline.entry.where(level:1):set text(weight:"bold")
    show outline.entry.where(level:1):it=>block(above:9pt,below:1pt,it)
    outline(title:none,target:heading.where(outlined:true))
  }
  context if query(figure.where(kind:image)).len()>0 {
    next()
    front-title([List of Figures])
    set par(leading:4pt,spacing:4pt)
    outline(title:none,target:figure.where(kind:image))
  }
  context if query(figure.where(kind:table)).len()>0 {
    next()
    front-title([List of Tables])
    set par(leading:4pt,spacing:4pt)
    outline(title:none,target:figure.where(kind:table))
  }
  front([Abbreviations],s("abbreviations"))
  if named {
    front([Impact Statement],s("impact"))
    front([AI Use Declaration],s("ai-disclosure"))
  }
  if has(s("body")) or has(s("appendix")) or has(s("bibliography")) {
    show: oni-academic-defaults
    next()
    set page(numbering:"1",number-align:bottom+center)
    counter(page).update(1)
    set heading(numbering:"1.1")
    show heading:set text(weight:"bold")
    show heading:set block(above:pg+6pt,below:pg,sticky:true)
    show heading.where(level:1):h=>{
      if h.numbering!=none and not published {next()}
      block(width:100%,below:26pt,sticky:true,text(size:24pt,h))
    }
    show heading.where(level:2):set text(size:14pt)
    show quote.where(block:true):set par(leading:1.8pt,spacing:4pt,first-line-indent:0pt)
    show figure:set par(first-line-indent:0pt)
    set figure(gap:6pt)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:set text(size:11pt)
    show figure.caption:set par(leading:2pt,spacing:2pt)
    show table.cell:set text(size:11pt)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(leading:2pt,spacing:2pt)
    if published and has(s("body")) {front-title([Critical Appraisal])}
    if has(s("body")) {s("body")}
    if has(s("appendix")){
      next()
      counter(heading).update(0)
      set heading(numbering:"A.1", supplement: [Appendix])
      s("appendix")
    }
    if has(s("bibliography")) {
      next()
      front-title([Bibliography])
      render-bib(s("bibliography"),size:12pt,leading:3pt,entry-spacing:6pt)
    }
  }
}
