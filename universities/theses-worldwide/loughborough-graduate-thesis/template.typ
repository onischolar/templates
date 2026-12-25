#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k, d: "") = {
    let x = meta.at(k, default: d)
    if x == none { d } else { x }
  }
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let named = not m("is_blind", d: false)
  let names = if named { m("authors", d: ()).map(a => a.at("name", default: "")).filter(has) } else { () }
  let degree = m("degree", d: "Doctor of Philosophy")
  let lead = 6pt
  let final = m("output_mode", d: "draft") == "final"
  set document(title: m("title"), author: names)
  set text(font: latin-serif, size: 12pt, lang: "en", region: "GB", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set page(paper: "a4", margin: 25mm, numbering: none)
  set par(leading: lead, spacing: lead, justify: true, first-line-indent: 0pt)
  let fresh() = pagebreak(weak: true)
  align(center, {
    set par(justify: false, leading: lead, spacing: lead)
    v(1fr)
    if has(m("title")) { block(width:100%, text(size:18pt, weight:"bold", m("title"))) }
    v(.6fr)
    if names.len() > 0 {
      [by]
      parbreak()
      names.join(", ")
    }
    v(.6fr)
    if degree == "Master of Philosophy" { [A Master's Thesis] } else { [A Doctoral Thesis] }
    parbreak()
    [Submitted in partial fulfilment of the requirements]
    linebreak()
    [for the award of]
    parbreak()
    [#degree of Loughborough University]
    v(.5fr)
    if has(m("submission_date")) { m("submission_date"); parbreak() }
    if names.len() > 0 and has(m("copyright_year")) { [© by #names.join(", ") #m("copyright_year")] }
    v(1fr)
  })
  fresh()
  set page(numbering: "1", number-align: center + bottom)
  if final {
    let raw = m("official_form_pages",d:"0")
    if raw.match(regex("^\d+$")) != none { counter(page).update(2 + int(raw)) }
  }
  let front-title(x, listed:true) = {
    set heading(numbering:none, outlined:listed)
    show heading: it => block(width:100%,sticky:true,above:0pt,below:lead,text(size:14pt,weight:"bold",it.body))
    heading(x)
  }
  let front(x,body) = if has(body) {
    fresh()
    front-title(x)
    body
  }
  if named and not final {
    if has(s("originality")) {
      fresh()
      front-title([Certificate of Originality])
      if names.len() > 0 { [Author: #names.join(", ")]; parbreak() }
      if has(m("title")) { [Title: #m("title")]; parbreak() }
      if has(m("school")) { [School: #m("school")]; parbreak() }
      s("originality")
    }
    front([Thesis Access Conditions],s("access-form"))
  }
  if named { front([Statement of Contribution],s("contribution")) }
  front([Abstract],s("abstract"))
  if named { front([Acknowledgements],s("acknowledgements")) }
  context if query(heading.where(outlined:true)).len() > 0 {
    fresh()
    front-title([Table of Contents],listed:false)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,title) in ((table,[List of Tables]),(image,[List of Figures])) {
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption != none) {
      fresh()
      front-title(title)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) {
    fresh()
    counter(heading).update(0)
    set heading(numbering:"1.1")
    set par(spacing: lead + (lead + 12pt) / 2)
    show heading: set block(sticky:true,above: lead + ((lead + 12pt) / 2),below:lead)
    show heading.where(level:1): it => {
      fresh()
      block(width:100%,sticky:true,above:0pt,below:lead,text(size:16pt,weight:"bold",it))
    }
    show heading.where(level:2): set text(size:14pt,weight:"bold")
    show heading.where(level:2): set block(above:lead - 2pt + ((lead + 12pt) / 2))
    show heading.where(level:3): set text(size:12pt,weight:"bold")
    show heading.where(level:4): set text(size:12pt,weight:"bold",style:"italic")
    set figure(gap:6pt)
    show figure: set par(spacing:6pt)
    show figure.caption: set text(size:11pt)
    show figure.caption: set par(leading:3pt,justify:false)
    show figure.where(kind:table): set figure.caption(position:top)
    show figure.where(kind:image): set figure.caption(position:bottom)
    show table.cell: set text(size:11pt)
    show table.cell: set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry: set text(size:11pt)
    show footnote.entry: set par(leading:0pt,spacing:0pt)
    if has(s("body")) { s("body") }
    if has(s("bibliography")) {
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)
    }
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1 { "Appendix "+numbering("A",ns.pos().first()) } else { numbering("A.1",..ns.pos()) })
      show heading.where(level:1): set heading(supplement:[Appendix])
      s("appendix")
    }
  }
}
