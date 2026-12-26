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
  let kind=m("manuscript_type",d:"thesis")
  let fulfilment=m("fulfilment",d:"fulfilment")
  let numbered=m("heading_numbers",d:"yes")=="yes"
  let binding=m("binding",d:"yes")=="yes"
  let font=m("font_choice",d:"current")
  let fs=if font=="old" {11pt} else {12pt}
  let font-stack=if font=="serif" {
    ("Times New Roman",) + latin-serif
  } else if font=="old" {
    ("Calibri",) + latin-sans
  } else {
    ("Aptos",) + latin-sans
  }
  let lead=if m("line_spacing",d:"1.5")=="2" {fs} else {fs/2}
  let gap=lead+12pt
  let flip()=pagebreak(weak:true)
  set document(title:if has(m("title")) {m("title")} else {"University of Hull Graduate Thesis"},author:names)
  set page(paper:"a4",margin:(left:if binding {40mm} else {20mm},right:20mm,top:20mm,bottom:20mm),numbering:none,number-align:center+bottom)
  set text(font:font-stack,size:fs,lang:"en",region:"GB",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:gap,justify:false,first-line-indent:0pt)
  align(center,{
    set text(size:18pt)
    set par(leading:9pt,spacing:21pt)
    v(24mm)
    if has(m("title")) {block(width:100%,text(weight:"bold",m("title")))}
    [being a #kind submitted in #fulfilment of the requirements for the degree of]
    parbreak()
    degree
    parbreak()
    [in the University of Hull]
    parbreak()
    if names.len()>0 {
      [by]
      parbreak()
      names.join(", ")
      parbreak()
    }
    if has(m("submission_date")) {m("submission_date")}
    if has(m("copyright")) {
      v(1fr)
      text(size:12pt,weight:"bold",m("copyright"))
    }
  })
  if has(s("abstract")) or has(s("body")) or has(s("appendix")) or has(s("bibliography")) or has(s("acknowledgements")) {
    flip()
    counter(page).update(1)
  }
  set page(numbering:"i")
  let front-title(t,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:h=>block(width:100%,sticky:true,above:0pt,below:gap,text(size:16pt,weight:"bold",h.body))
    heading(t)
  }
  let part(t,c)=if has(c){
    flip()
    front-title(t)
    c
  }
  if named {
    part([Dedication],s("dedication"))
    part([Acknowledgements],s("acknowledgements"))
    part([Publications and Conferences],s("publications"))
  }
  part([Abstract],s("abstract"))
  context if query(heading.where(outlined:true)).len()>0 {
    flip()
    front-title([Contents],listed:false)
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
  part([Funding],s("funding"))
  part([List of Abbreviations],s("abbreviations"))
  if has(s("body")) or has(s("appendix")) or has(s("bibliography")) {
    flip()
    counter(page).update(1)
    set page(numbering:"1")
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1 {"Chapter "+str(ns.pos().first())} else if numbered {numbering("1.1",..ns.pos())} else {[]})
    // Word Normal has 12pt after; preserve that interval before section headings.
    show heading:set block(sticky:true,above:gap,below:lead+6pt)
    show heading.where(level:4):set block(below:lead+2pt)
    show heading.where(level:5).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set block(below:lead)
    show heading:set par(leading:0pt)
    show heading.where(level:1):h=>{
      flip()
      block(width:100%,sticky:true,above:0pt,below:gap,text(size:16pt,weight:"bold",h))
    }
    show heading.where(level:2):set text(size:14pt,weight:"bold")
    show heading.where(level:3):set text(size:13pt,weight:"bold")
    show heading.where(level:4):set text(size:12pt,weight:"regular")
    set figure(gap:8pt)
    show figure.caption:set text(size:11pt)
    show figure.caption:set par(leading:0pt,justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(leading:0pt,spacing:2pt)
    show quote.where(block:true):set par(leading:0pt,spacing:3pt)
    if has(s("body")) {s("body")}
    if has(s("bibliography")) {
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:fs,leading:lead,entry-spacing:gap,hanging-indent:.5in)
    }
    if has(s("appendix")) {
      flip()
      counter(page).update(1)
      set page(numbering:"I")
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1 {"Appendix "+str(ns.pos().first())} else {numbering("1.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      s("appendix")
    }
  }
}
