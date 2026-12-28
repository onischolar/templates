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
  let lead=8.7pt
  let gap=lead+8pt
  let flip()=pagebreak(weak:true)
  set document(title:if has(m("title")) {m("title")} else {"University of Derby Research Degree Thesis"},author:names)
  set page(paper:"a4",margin:(left:20mm,right:20mm,top:20mm,bottom:20mm),numbering:none,number-align:center+bottom)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:gap,justify:false,first-line-indent:0pt)
  let full=has(s("body")) or has(s("appendix")) or has(s("bibliography"))
  if full {
    align(center, {
      set par(leading:6pt,spacing:8pt)
      v(25mm)
      text(size:22pt)[UNIVERSITY OF DERBY]
      v(30mm)
      if has(m("title")) {
        block(width:100%,inset:(left:10mm,right:10mm),align(left,text(size:22pt,upper(m("title")))))
      }
      v(25mm)
      if names.len()>0 {text(size:22pt,names.join(", "))}
      v(1fr)
      grid(columns:(1fr,auto),align:(left,right),text(size:21pt,degree),text(size:21pt,m("cover_year")))
      v(5mm)
    })
    flip()
  }
  align(center,{
    set par(leading:6pt,spacing:12pt)
    v(30mm)
    if has(m("title")) {block(width:100%,text(size:18pt,weight:"bold",m("title")))}
    v(20mm)
    if names.len()>0 {text(size:14pt,names.join(", "));parbreak()}
    v(16mm)
    [A submission in partial fulfillment of the requirements of the University of Derby for the award of the degree of #degree]
    if m("published_works",d:"no")=="yes" {[ by Published Works]}
    v(12mm)
    if has(m("department")) {m("department");parbreak()}
    if has(m("submission_date")) {m("submission_date")}
  })
  if full or has(s("abstract")) or has(s("declaration")) or has(s("acknowledgements")) {
    flip()
    counter(page).update(if full {2} else {2})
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
  part([Glossary of Nomenclature],s("abbreviations"))
  if named and (has(s("declaration")) or has(s("ethical_approval"))) {
    flip()
    front-title([Preface])
    if has(s("declaration")) {s("declaration")}
    if has(s("ethical_approval")) {parbreak();s("ethical_approval")}
  }
  part([Abstract],s("abstract"))
  if named {part([Acknowledgements],s("acknowledgements"))}
  if has(s("body")) or has(s("appendix")) or has(s("bibliography")) {
    flip()
    counter(page).update(1)
    set page(numbering:"1")
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1 {"Chapter "+str(ns.pos().first())+":"} else {numbering("1.1",..ns.pos())})
    show heading:set block(sticky:true,above:gap+3pt,below:gap)
    show heading.where(level:1):h=>{
      flip()
      block(width:100%,sticky:true,above:0pt,below:gap,text(size:15pt,weight:"bold",h))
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
    show footnote.entry:set text(size:12pt)
    show footnote.entry:set par(leading:0pt,spacing:2pt)
    show quote.where(block:true):set par(leading:0pt,spacing:3pt)
    if has(s("body")) {s("body")}
    if has(s("bibliography")) {
      heading(numbering:none,if m("bibliography_title",d:"References")=="Bibliography" {[Bibliography]} else {[References]})
      render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:gap,hanging-indent:.5in)
    }
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1 {"Appendix "+numbering("A",ns.pos().first())} else {numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      s("appendix")
    }
  }
}
