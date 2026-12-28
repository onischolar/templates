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
  let kind=m("font_kind",d:"a")
  let face=if kind=="t" {("Tahoma",) + latin-sans} else if kind=="v" {("Verdana",) + latin-sans} else {("Arial",) + latin-sans}
  let lead=if m("line_spacing",d:"1.5")=="2" {15.6pt} else {8.7pt}
  let gap=lead+4pt
  let flip()=pagebreak(weak:true)
  set document(title:if has(m("title")) {m("title")} else {"University of Wolverhampton Research Degree Thesis"},author:names)
  set page(paper:"a4",margin:(left:40mm,right:15mm,top:15mm,bottom:15mm),numbering:none,number-align:center+bottom)
  set text(font:face,size:12pt,lang:"en",region:"GB",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:gap,justify:false,first-line-indent:0pt)
  {
    set par(leading:3pt,spacing:12pt,justify:false)
    align(center,{
      v(30mm)
      if has(m("title")) {block(width:100%,upper(m("title")))}
      v(18mm)
      if names.len()>0 {
        upper(names.join(", "))
        if has(m("author_qualification")) {[ #m("author_qualification")]}
      }
      v(12mm)
      [A thesis submitted in partial fulfilment of the requirements of the University of Wolverhampton for the degree of #degree]
      if has(m("collaborating_establishment")) {
        parbreak()
        [This research programme was carried out in collaboration with #m("collaborating_establishment")]
      }
      if has(m("submission_date")) {parbreak();m("submission_date")}
    })
    if has(m("cover_declaration")) or has(m("cover_copyright")) {
      v(5mm)
      if has(m("cover_declaration")) {m("cover_declaration");parbreak()}
      if has(m("cover_copyright")) {m("cover_copyright");parbreak()}
      v(10mm)
      [Signature: #box(width:50mm,line(length:100%))]
      parbreak()
      v(3mm)
      [Date: #box(width:35mm,line(length:100%))]
    }
  }
  if has(s("abstract")) or has(s("body")) or has(s("appendix")) or has(s("bibliography")) or has(s("acknowledgements")) {
    flip()
    counter(page).update(1)
  }
  set page(numbering:"1")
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
  if named {part([Acknowledgements],s("acknowledgements"))}
  if has(s("abstract")) {
    flip()
    front-title([Abstract])
    set par(leading:0pt,spacing:6pt)
    s("abstract")
    if has(m("abstract_keywords")) {
      parbreak()
      [Keywords: #m("abstract_keywords")]
    }
  }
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
  part([Third-party Copyright Declaration],s("copyright_declaration"))
  part([List of Abbreviations],s("abbreviations"))
  if has(s("body")) or has(s("appendix")) or has(s("bibliography")) {
    flip()
    counter(heading).update(0)
    set heading(numbering:"1.1")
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
      heading(numbering:none,[References])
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
