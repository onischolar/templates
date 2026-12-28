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
  if degree=="Other" {degree=m("other_degree")}
  let lead=if m("line_spacing",d:"1.5")=="2" {15.6pt} else {8.7pt}
  let font=if m("font_family",d:"serif")=="sans" {("Arial",)+latin-sans} else {("Times New Roman",)+latin-serif}
  let gap=lead+4pt
  let flip()=pagebreak(weak:true)
  set document(title:if has(m("title")) {m("title")} else {"University of East London Thesis"},author:names)
  set page(paper:"a4",margin:(left:40mm,right:20mm,top:20mm,bottom:20mm),numbering:"i",number-align:center+bottom)
  set text(font:font,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:lead,spacing:gap,justify:false,first-line-indent:0pt)
  align(center,{
    set par(leading:6pt,spacing:14pt)
    v(1fr)
    if has(m("title")) {block(width:100%,text(size:16pt,weight:"bold",m("title")))}
    v(1fr)
    if names.len()>0 {names.join(", ");parbreak()}
    [A thesis submitted in partial fulfilment of the requirements of the University of East London for the degree of #degree]
    parbreak()
    if has(m("school")) {m("school");parbreak()}
    [University of East London]
    if has(m("submission_date")) {parbreak();m("submission_date")}
    v(2fr)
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
  part([Abstract],s("abstract"))
  part([Summary in English],s("abstract-en"))
  if named {
    part([Declaration],s("declaration"))
    part([Statement of Contribution],s("contribution"))
  }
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
  part([List of Accompanying Material],s("accompanying_material"))
  part([Definitions],s("definitions"))
  part([List of Abbreviations],s("abbreviations"))
  if named {
    part([Acknowledgements],s("acknowledgements"))
    part([Dedication],s("dedication"))
  }
  if has(s("body")) or has(s("appendix")) or has(s("bibliography")) or has(s("glossary")) or has(s("index")) or has(s("objectives")) {
    flip()
    set page(numbering:"1")
    counter(page).update(1)
    counter(heading).update(0)
    set heading(numbering:"1.1")
    show heading:set text(size:12pt,weight:"bold")
    show heading:set block(sticky:true,above:gap+3pt,below:gap)
    show heading.where(level:1):h=>{
      flip()
      block(width:100%,sticky:true,above:0pt,below:gap,text(size:16pt,weight:"bold",h))
    }
    show heading.where(level:2):set text(size:14pt,weight:"bold")
    show heading.where(level:4):set text(size:12pt,weight:"bold",style:"italic")
    show heading.where(level:5):set text(size:12pt,weight:"regular",style:"italic")
    show heading.where(level:6):set text(size:12pt,weight:"regular")
    set figure(gap:8pt)
    show figure.caption:set text(size:12pt)
    show figure.caption:set par(leading:lead,justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set text(size:12pt)
    show footnote.entry:set par(leading:0pt,spacing:2pt)
    show quote.where(block:true):set par(leading:0pt,spacing:3pt)
    if has(s("objectives")) {heading(numbering:none,[Research Objectives]);s("objectives")}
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
    if has(s("glossary")) {heading(numbering:none,[Glossary]);s("glossary")}
    if has(s("index")) {heading(numbering:none,[Index]);s("index")}
  }
}
