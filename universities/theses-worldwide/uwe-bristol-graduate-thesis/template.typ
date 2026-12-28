#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-figures
  let has(x) = x not in (none, "", [], [ ], ())
  let value(k, d: "") = {
    let x=meta.at(k, default: d)
    if x == none { d } else { x }
  }
  let slot(k) = slots.at(k, default: none)
  let named = not value("is_blind", d: false)
  let names = if named { value("authors", d: ()).map(a=>a.at("name",default:"")).filter(has) } else { () }
  let award = value("award", d: "PhD")
  let published = award in ("DPhil by publication", "MPhil by publication")
  let degree = if award == "PhD" { "Doctor of Philosophy" } else if award == "MPhil" { "Master of Philosophy" } else if award == "DPhil by publication" { "Doctor of Philosophy by publication (DPhil)" } else if award == "MPhil by publication" { "Master of Philosophy by publication (MPhil)" } else if has(value("professional_award")) { value("professional_award") } else { "Professional Doctorate" }
  let size=12pt
  let lead=if value("spacing",d:"1.5")=="double" {15.6pt} else {8.7pt}
  let baseline=size+lead
  let pg=lead+baseline
  set document(title: value("title"), author: names)
  set page(paper:"a4", margin:(left:40mm,right:20mm,top:20mm,bottom:20mm), numbering:none)
  set text(font:("Calibri",)+latin-sans,size:size,lang:"en",region:"GB",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:pg,justify:false,first-line-indent:0pt)
  let next()=pagebreak(weak:true)
  align(center, {
    set text(font:("Arial",)+latin-sans,size:10pt)
    set par(leading:3pt,spacing:3pt)
    v(145pt)
    if has(value("title")) { upper(value("title")); parbreak() }
    v(38pt)
    if names.len()>0 { upper(names.join(", ")); parbreak() }
    v(22pt)
    if published {
      [Published work and a critical commentary submitted in partial fulfilment of the requirements of the University of the West of England, Bristol for the degree of #degree]
    } else {
      [A thesis submitted in partial fulfilment of the requirements of the University of the West of England, Bristol for the degree of #degree]
    }
    parbreak()
    if named and has(value("collaborator")) {
      v(22pt)
      [This research programme was carried out in collaboration with the #value("collaborator")]
      parbreak()
    }
    v(48pt)
    if named and has(value("college")) { value("college"); linebreak() }
    if has(value("submission_date")) { value("submission_date") }
    if value("stage", d:"examination")=="examination" and has(value("word_count")) {
      parbreak()
      v(22pt)
      [Word count: #value("word_count")]
    }
  })
  next()
  set page(numbering:"1",number-align:bottom+right)
  let front-title(t, listed:true) = {
    set heading(numbering:none,outlined:listed)
    show heading: h=>block(width:100%,below:pg,sticky:true,text(size:18pt,weight:"bold",h))
    heading(t)
  }
  let front(t,c,listed:true) = if has(c) {
    next()
    front-title(t,listed:listed)
    c
  }
  front([Abstract],slot("abstract"))
  front([Translated abstract],slot("abstract-other"))
  if named { front([Acknowledgements],slot("acknowledgements")) }
  if published and named { front([Works submitted for the award],slot("submitted-works")) }
  context if query(heading.where(outlined:true)).len()>0 {
    next()
    front-title([Table of Contents],listed:false)
    set par(leading:3pt,spacing:3pt)
    show outline.entry.where(level:1): it=>block(above:5pt,below:1pt,it)
    outline(title:none,target:heading.where(outlined:true))
  }
  context if query(figure.where(kind:image)).len()>0 {
    next()
    front-title([List of Figures])
    set par(leading:3pt,spacing:3pt)
    outline(title:none,target:figure.where(kind:image))
  }
  context if query(figure.where(kind:table)).len()>0 {
    next()
    front-title([List of Tables])
    set par(leading:3pt,spacing:3pt)
    outline(title:none,target:figure.where(kind:table))
  }
  front([Abbreviations],slot("abbreviations"))
  if named { front([Declaration],slot("declaration")) }
  if has(slot("body")) or has(slot("appendix")) or has(slot("bibliography")) {
    show: oni-academic-defaults
    next()
    set heading(numbering:"1.1")
    show heading: set text(weight:"bold")
    show heading: set block(above:pg+baseline/2,below:pg,sticky:true)
    show heading.where(level:1): h=>{
      if h.numbering!=none { next() }
      block(width:100%,below:pg,sticky:true,text(size:18pt,h))
    }
    show heading.where(level:2): set text(size:14pt)
    show quote.where(block:true): set par(leading:1.8pt,spacing:4pt,first-line-indent:0pt)
    show figure: set par(first-line-indent:0pt)
    set figure(gap:6pt)
    show figure.where(kind:table): set figure.caption(position:top)
    show figure.where(kind:image): set figure.caption(position:bottom)
    show figure.caption: set text(size:12pt)
    show figure.caption: set par(leading:2pt,spacing:2pt)
    show table.cell: set text(size:12pt)
    show table.cell: set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry: set text(size:12pt)
    show footnote.entry: set par(leading:1.8pt,spacing:2pt)
    if has(slot("body")) { slot("body") }
    if published and named {
      front([Individual contribution],slot("contribution"))
      front([Submission for other academic awards],slot("other-awards"))
      front([Training completed],slot("training"))
    }
    if has(slot("bibliography")) {
      next()
      front-title([References])
      render-bib(slot("bibliography"),size:12pt,leading:3pt,entry-spacing:6pt)
    }
    if has(slot("appendix")) {
      next()
      counter(heading).update(0)
      set heading(numbering:"A.1", supplement: [Appendix])
      slot("appendix")
    }
    front([Other publications],slot("publications"))
  }

  if (not published) and not meta.is_blind and ("submitted-works", "contribution", "other-awards", "training",).any(k=>slots.at(k,default:none) not in (none,"",[],[ ],())) {
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text("The by-publication sections are not part of this award format. Choose DPhil by publication or MPhil by publication to review them."))
  }
}
