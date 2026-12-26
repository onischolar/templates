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
  let roman=m("numbering_style",d:"roman")=="roman"
  let fs=if m("font_size",d:"12")=="11" {11pt} else {12pt}
  let factor=float(m("line_spacing",d:"1.5"))
  let lead=fs * (factor - 1)
  let gap=lead+6pt
  let flip()=pagebreak(weak:true)
  set document(title:if has(m("title")) {m("title")} else {"University of Brighton Research Degree Thesis"},author:names)
  set page(paper:"a4",margin:1in,numbering:none,number-align:center+bottom)
  set text(font:latin-sans,size:fs,lang:"en",region:"GB",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:gap,justify:false,first-line-indent:0pt)
  align(center,{
    set text(font:latin-serif,size:24pt)
    set par(leading:4pt,spacing:18pt)
    v(58mm)
    if has(m("title")) {block(width:100%,text(weight:if roman {"regular"} else {"bold"},m("title")))}
    v(8mm)
    if names.len()>0 {text(size:if roman {24pt} else {18pt},names.join(", "));parbreak()}
    v(4mm)
    text(size:if roman {24pt} else {18pt})[A thesis submitted in partial fulfilment of the requirements of the University of Brighton for the degree of #degree]
    if has(m("submission_date")) {parbreak();m("submission_date")}
  })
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
  let declaration()=if named and (has(s("declaration")) or has(s("ai_declaration"))) {
    flip()
    front-title([Declaration],listed:not roman)
    if has(s("declaration")) {s("declaration");parbreak()}
    if has(s("ai_declaration")) {s("ai_declaration");parbreak()}
    v(12mm)
    [Signed: #box(width:60mm,line(length:100%))]
    parbreak()
    v(4mm)
    [Date: #box(width:40mm,line(length:100%))]
  }
  if roman {declaration()}
  if has(s("abstract")) or has(s("body")) or has(s("appendix")) or has(s("bibliography")) or has(s("acknowledgements")) {
    flip()
    if roman {counter(page).update(1)}
  }
  set page(numbering:if roman {"i"} else {"1"})
  part([Abstract],s("abstract"))
  context if query(heading.where(outlined:true)).len()>0 {
    flip()
    front-title([Table of Contents],listed:false)
    show outline.entry:e=>block(width:100%,above:if e.level==1 {6pt} else {0pt},below:2pt,e)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,t) in ((image,[List of Figures]),(table,[List of Tables])) {
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none) {
      flip()
      front-title(t)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  part([Abbreviations and Glossary of Terms],s("abbreviations"))
  if named {part([Acknowledgements],s("acknowledgements"))}
  if not roman {declaration()}
  if has(s("body")) or has(s("appendix")) or has(s("bibliography")) {
    flip()
    if roman {counter(page).update(1)}
    set page(numbering:"1")
    counter(heading).update(0)
    set heading(numbering:"1.1")
    show heading:set block(sticky:true,above:gap+3pt,below:gap)
    show heading.where(level:1):h=>{
      flip()
      block(width:100%,sticky:true,above:0pt,below:gap,text(size:15pt,weight:"bold",h))
    }
    show heading.where(level:2):set text(size:13pt,weight:"bold")
    show heading.where(level:3):set text(size:fs,weight:"bold")
    show heading.where(level:4):set text(size:fs,weight:"bold",style:"italic")
    set figure(gap:8pt)
    show figure.caption:set text(size:11pt)
    show figure.caption:set par(leading:lead,justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set text(size:11pt)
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
