#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={
    let x=meta.at(k,default:d)
    if x==none {d} else {x}
  }
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not m("is_blind",d:false)
  let names=if named {m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)} else {()}
  let degree=m("degree",d:"Doctor of Philosophy")
  let lead=if m("line_spacing",d:"1.5")=="2" {15.6pt} else {8.7pt}
  let gap=lead+8pt
  let flip()=pagebreak(weak:true)
  set document(title:if has(m("title")) {m("title")} else {"University of Lancashire Research Degree Thesis"},author:names)
  set page(paper:"a4",margin:(left:40mm,right:20mm,top:20mm,bottom:20mm),numbering:none,number-align:center+bottom)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:gap,justify:false,first-line-indent:0pt)
  set page(numbering:if m("folio_style",d:"roman")=="roman" {"i"} else {"1"})
  align(center,{
    set par(leading:6pt,spacing:14pt)
    set text(font:latin-sans)
    v(24mm)
    if has(m("title")) {block(width:100%,text(size:18pt,weight:"bold",m("title")))}
    if has(m("volume")) {m("volume");parbreak()}
    v(18mm)
    if names.len()>0 {
      [by]
      v(17mm)
      text(size:16pt,weight:"bold",names.join(", "))
      if has(m("qualifications")) {parbreak();m("qualifications")}
    }
    v(1fr)
    [A thesis submitted in partial fulfilment of the requirements for the degree of #degree at the University of Lancashire]
    if has(m("collaborating_establishment")) {parbreak();m("collaborating_establishment")}
    if has(m("submission_date")) {v(16mm);m("submission_date")}
    v(22mm)
  })
  if has(s("abstract")) or has(s("body")) or has(s("appendix")) or has(s("bibliography")) or has(s("acknowledgements")) {flip()}
  let front-title(t,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:h=>block(width:100%,sticky:true,above:0pt,below:gap,text(size:14pt,weight:"bold",h.body))
    heading(t)
  }
  let part(t,c)=if has(c){
    flip()
    front-title(t)
    c
  }
  if named and has(s("declaration")) {
    flip()
    set text(font:latin-sans,size:11pt)
    set par(leading:5pt,spacing:9pt)
    front-title([RESEARCH STUDENT DECLARATION FORM])
    [Type of Award: #degree]
    if has(m("department")) {parbreak();[School: #m("department")]}
    parbreak()
    s("declaration")
    v(18mm)
    [Signature of Candidate: #box(width:60mm,line(length:100%))]
    parbreak()
    if names.len()>0 {[Print name: #names.join(", ")]}
  }
  part([Abstract],s("abstract"))
  if named {part([Dedication],s("dedication"))}
  context if query(heading.where(outlined:true)).len()>0 {
    flip()
    front-title([Table of Contents],listed:false)
    show outline.entry:e=>block(width:100%,above:if e.level==1 {6pt} else {0pt},below:2pt,e)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,t) in ((table,[List of Tables]),(image,[List of Figures])) {
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none) {
      flip()
      front-title(t)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  if named {part([Acknowledgements],s("acknowledgements"))}
  part([List of Abbreviations],s("abbreviations"))
  if has(s("body")) or has(s("appendix")) or has(s("bibliography")) {
    flip()
    if m("folio_style",d:"roman")=="roman" {counter(page).update(1)}
    set page(numbering:"1")
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1 {"Chapter "+str(ns.pos().first())+":"} else if ns.pos().len()<=3 {numbering("1.1",..ns.pos())} else {none})
    if has(s("introduction")) {
      front-title([Introduction])
      s("introduction")
    }
    show heading:set block(sticky:true,above:gap+3pt,below:gap)
    show heading.where(level:1):h=>{
      flip()
      block(width:100%,sticky:true,above:0pt,below:gap,text(size:15pt,weight:"bold",upper(h)))
    }
    show heading.where(level:2):set text(size:13pt,weight:"bold")
    show heading.where(level:3):set text(size:12pt,weight:"bold")
    show heading.where(level:4):set text(size:12pt,weight:"bold",style:"italic")
    set figure(gap:8pt)
    show figure.caption:set text(size:12pt)
    show figure.caption:set par(leading:lead,justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(leading:0pt,spacing:2pt)
    show quote.where(block:true):set par(leading:0pt,spacing:3pt)
    if has(s("body")) {s("body")}
    if has(s("bibliography")) {
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:gap,hanging-indent:.5in)
    }
    if has(s("appendix")) {
      flip()
      counter(page).update(1)
      set page(numbering:(..ns)=>"App-"+str(ns.pos().first()))
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1 {"Appendix "+numbering("A",ns.pos().first())} else {numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      s("appendix")
    }
  }
}
