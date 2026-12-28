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
  let degree=m("degree",d:"Doctor of Philosophy (PhD)")
  let sans=m("font_kind",d:"serif")=="sans"
  let fs=if sans {11pt} else {12pt}
  let face=if sans {("Arial",) + latin-sans} else {("Times New Roman",) + latin-serif}
  let lead=if m("line_spacing",d:"1.5")=="2" {fs*1.3} else {fs*.725}
  let gap=lead+4pt
  let flip()=pagebreak(weak:true)
  set document(title:if has(m("title")) {m("title")} else {"Teesside University Research Degree Thesis"},author:names)
  set page(paper:"a4",margin:(left:40mm,right:15mm,top:15mm,bottom:15mm),numbering:none,number-align:center+bottom)
  set text(font:face,size:fs,lang:"en",region:"GB",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:gap,justify:true,first-line-indent:0pt)
  if m("output_mode",d:"thesis")=="abstract" {
    align(center,{
      if has(m("title")) {block(width:100%,text(size:14pt,weight:"bold",m("title")))}
      if names.len()>0 {names.join(", ");parbreak()}
      degree
      parbreak()
      [Teesside University]
      parbreak()
      text(size:14pt,weight:"bold")[Abstract]
    })
    if has(s("abstract")) {s("abstract")}
  } else {
  align(center,{
    set par(leading:6pt,spacing:12pt,justify:false)
    v(27mm)
    text(size:18pt,weight:"bold")[Teesside University]
    if has(m("department")) {parbreak();m("department")}
    v(12mm)
    if has(m("title")) {block(width:100%,text(size:14pt,m("title")))}
    v(17mm)
    if names.len()>0 {
      [By]
      parbreak()
      names.join(", ")
    }
    v(12mm)
    if has(m("supervisor")) {[Supervisor: #m("supervisor")];parbreak()}
    [Submitted in partial fulfilment of the requirements for the degree of]
    parbreak()
    text(weight:"bold",degree)
    if has(m("collaborating_establishment")) {parbreak();m("collaborating_establishment")}
    if has(m("submission_date")) {parbreak();m("submission_date")}
  })
  if has(s("abstract")) or has(s("body")) or has(s("appendix")) or has(s("bibliography")) or has(s("acknowledgements")) or has(s("declaration")) {
    flip()
    counter(page).update(1)
  }
  set page(numbering:"i")
  let front-title(t,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:h=>block(width:100%,sticky:true,above:0pt,below:gap,align(center,text(size:14pt,weight:"bold",h.body)))
    heading(t)
  }
  let part(t,c)=if has(c){
    flip()
    front-title(t)
    c
  }
  if named {
    part([Declaration],s("declaration"))
    part([Dedication],s("dedication"))
    part([Acknowledgements],s("acknowledgements"))
  }
  part([Abstract],s("abstract"))
  if named {part([Publications],s("publications"))}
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
  part([List of Abbreviations],s("abbreviations"))
  if has(s("body")) or has(s("appendix")) or has(s("bibliography")) {
    flip()
    counter(page).update(1)
    set page(numbering:"1")
    counter(heading).update(0)
    set heading(numbering:"1.1")
    show heading:set block(sticky:true,above:gap+3pt,below:gap)
    show heading.where(level:1):h=>{
      flip()
      block(width:100%,sticky:true,above:0pt,below:gap,align(center,text(size:14pt,weight:"bold",h)))
    }
    show heading.where(level:2):set text(size:fs,weight:"bold")
    show heading.where(level:3):set text(size:fs,weight:"bold")
    show heading.where(level:4):set text(size:fs,weight:"bold",style:"italic")
    set figure(gap:8pt)
    show figure.caption:set text(size:fs)
    show figure.caption:set par(leading:lead,justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set text(size:if sans {10pt} else {11pt})
    show footnote.entry:set par(leading:0pt,spacing:2pt)
    show quote.where(block:true):set par(leading:0pt,spacing:3pt)
    if has(s("body")) {s("body")}
    if has(s("bibliography")) {
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:fs,leading:lead,entry-spacing:gap,hanging-indent:.5in)
    }
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1 {"Appendix "+numbering("A",ns.pos().first())} else {numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      s("appendix")
    }
  }
  }
}
