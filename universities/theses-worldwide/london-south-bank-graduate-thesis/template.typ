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
  let by-publication=degree=="Doctor of Philosophy by Publication"
  let face=if not by-publication and m("font_choice",d:"arial")=="calibri" {("Calibri",) + latin-sans} else {("Arial",) + latin-sans}
  let fs=if m("font_size",d:"11")=="12" {12pt} else {11pt}
  let lead=if m("line_spacing",d:"1.5")=="2" {fs*1.3} else {fs*.725}
  let gap=lead+6pt
  let flip()=pagebreak(weak:true)
  set document(title:if has(m("title")) {m("title")} else {"London South Bank University Research Degree Thesis"},author:names)
  set page(paper:"a4",margin:(left:40mm,right:15mm,top:15mm,bottom:15mm),numbering:none,number-align:center+bottom)
  set text(font:face,size:fs,lang:"en",region:"GB",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:gap,justify:false,first-line-indent:0pt)
  if has(s("cover_logo")) {
    align(left,{
      set figure(numbering:none,outlined:false)
      show figure:it=>{
        let p=oni-parts(it)
        if p==none {it} else {p.body}
      }
      block(width:45mm,s("cover_logo"))
    })
  }
  align(center,{
    set text(size:12pt)
    set par(leading:4pt,spacing:12pt)
    v(40mm)
    if has(m("title")) {block(width:100%,text(size:24pt,weight:"bold",upper(m("title"))))}
    v(8mm)
    if names.len()>0 {block(width:100%,text(size:24pt,weight:"bold",upper(names.join(", "))))}
    if has(m("orcid")) {m("orcid");parbreak()}
    v(3mm)
    [A thesis submitted in partial fulfillment of the requirements of London South Bank University for the degree of #degree]
    if has(m("collaborating_establishment")) {
      parbreak()
      [This research programme was carried out in collaboration with #m("collaborating_establishment")]
    }
    if has(m("submission_date")) {parbreak();m("submission_date")}
  })
  if has(s("abstract")) or has(s("body")) or has(s("appendix")) or has(s("bibliography")) or has(s("acknowledgements")) {
    flip()
    counter(page).update(1)
  }
  set page(numbering:"i")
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
  if named {part([Declaration],s("declaration"))}
  part([Abstract],s("abstract"))
  if named {part([Acknowledgements],s("acknowledgements"))}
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
    part([Publications],s("publications"))
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1 {"Appendix "+numbering("A",ns.pos().first())} else {numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      s("appendix")
    }
  }
}
