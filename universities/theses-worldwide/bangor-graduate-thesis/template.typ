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
  let fs=if sans {10pt} else {12pt}
  let lead=fs*.725
  let stage=m("submission_stage",d:"repository")
  let gap=lead+4pt
  let flip()=pagebreak(weak:true)
  set document(title:if has(m("title")) {m("title")} else {"Bangor University Research Degree Thesis"},author:names)
  set page(paper:"a4",margin:(inside:25mm,outside:15mm,top:15mm,bottom:15mm),numbering:none,number-align:center+bottom)
  set text(font:if sans {latin-sans} else {latin-serif},size:fs,lang:"en",region:"GB",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:gap,justify:false,first-line-indent:0pt)
  align(center,{
    set par(leading:5.5pt,spacing:14pt)
    v(1fr)
    if has(m("title")) {block(width:100%,text(size:16pt,weight:"bold",m("title")))}
    v(1fr)
    if names.len()>0 {names.join(", ");parbreak()}
    [Bangor University]
    parbreak()
    if has(m("department")) {m("department");parbreak()}
    [A thesis submitted in fulfilment of the requirements for the degree of #degree]
    if has(m("submission_date")) {parbreak();m("submission_date")}
    v(2fr)
  })
  if has(s("abstract")) or has(s("body")) or has(s("appendix")) or has(s("bibliography")) or has(s("declaration")) or has(m("declaration")) {
    flip()
    counter(page).update(1)
  }
  set page(numbering:"i")
  let front-title(t,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:h=>block(width:100%,sticky:true,above:0pt,below:gap,text(size:fs+2pt,weight:"bold",h.body))
    heading(t)
  }
  let part(t,c)=if has(c){
    flip()
    front-title(t)
    c
  }
  if named and (has(s("declaration")) or has(m("declaration")) or has(s("declaration_cy")) or has(m("declaration_cy"))) {
    flip()
    front-title([Declaration])
    if has(s("declaration")) {s("declaration")} else if has(m("declaration")) {m("declaration")}
    if has(s("declaration_cy")) or has(m("declaration_cy")) {
      v(gap)
      set text(lang:"cy")
      if has(s("declaration_cy")) {s("declaration_cy")} else {m("declaration_cy")}
    }
    if stage=="examination" {
      v(14mm)
      [Signature: #box(width:55mm,line(length:100%)) #h(6mm) Date: #box(width:32mm,line(length:100%))]
    }
  }
  {
    set par(leading:0pt,spacing:4pt)
    part([Abstract],s("abstract"))
    if has(s("abstract_cy")) {
      set text(lang:"cy")
      part([Crynodeb],s("abstract_cy"))
    }
  }
  if named {
    part([Acknowledgements],s("acknowledgements"))
    part([Dedication],s("dedication"))
    part([Publications],s("publications"))
  }
  context if query(heading.where(outlined:true)).len()>0 {
    flip()
    front-title([Table of Contents],listed:false)
    show outline.entry:e=>block(width:100%,above:if e.level==1 {6pt} else {0pt},below:2pt,e)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,t) in ((table,[List of Tables]),(image,[List of Illustrations])) {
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
      block(width:100%,sticky:true,above:0pt,below:gap,text(size:fs+4pt,weight:"bold",h))
    }
    show heading.where(level:2):set text(size:fs+2pt,weight:"bold")
    show heading.where(level:3):set text(size:fs,weight:"bold")
    show heading.where(level:4):set text(size:fs,weight:"bold",style:"italic")
    set figure(gap:8pt)
    show figure.caption:set text(size:fs)
    show figure.caption:set par(leading:lead,justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set text(size:if sans {8pt} else {10pt})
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
