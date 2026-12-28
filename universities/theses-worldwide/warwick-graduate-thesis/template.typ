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
  if degree == "Other" { degree = m("other_degree") }
  let qualification = degree
  if has(degree) and has(m("subject")) { qualification += " in " + m("subject") }
  let lead = 8.7pt
  let roman = m("front_numbering") == "roman"
  set document(title: m("title"), author: names)
  set text(font: latin-serif, size: 12pt, lang: "en", region: "GB", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set page(paper: "a4", margin: 25mm, numbering: none)
  set par(leading: lead, spacing: lead, justify: false, first-line-indent: 0pt)
  let fresh() = pagebreak(weak: true)
  align(center, {
    set text(font: latin-sans)
    set par(leading: 6pt, spacing: 6pt)
    if m("cover_graphics", d: "yes") == "yes" and has(s("cover-crest")) {
      show image: set image(alt: "University of Warwick crest")
      show figure.where(kind: image): set figure(numbering: none, outlined: false)
      show figure.where(kind: image): it => it.body
      s("cover-crest")
    } else {
      text(size: 16pt, [University of Warwick])
    }
    v(1.5fr)
    if has(m("title")) { block(width: 100%, text(size: 20pt, m("title"))) }
    if has(m("subtitle")) { text(size: 20pt, m("subtitle")); parbreak() }
    if has(m("volume_number")) and has(m("volumes")) { [Volume #m("volume_number") of #m("volumes")]; parbreak() }
    if names.len() > 0 {
      text(size: 18pt, style: "italic", [by])
      parbreak()
      text(size: 20pt, names.join(", "))
      if has(m("qualifications")) { [ #m("qualifications")] }
    }
    v(0.5fr)
    if has(qualification) {
      text(size: 16pt, [A thesis submitted in partial fulfilment of the requirements for the degree of])
      parbreak()
      text(size: 16pt, qualification)
    }
    v(0.5fr)
    text(size: 16pt, [University of Warwick#if has(m("department")) { [, #m("department")] }])
    v(0.5fr)
    if has(m("submission_date")) { text(size: 16pt, m("submission_date")) }
    v(0.5fr)
    if m("cover_graphics", d: "yes") == "yes" and has(s("cover-wordmark")) {
      show image: set image(alt: "University of Warwick wordmark")
      show figure.where(kind: image): set figure(numbering: none, outlined: false)
      show figure.where(kind: image): it => it.body
      s("cover-wordmark")
    }
  })
  fresh()
  counter(figure.where(kind: image)).update(0)
  set page(numbering: if roman { "i" } else { "1" }, number-align: center + bottom, footer-descent: 10%)
  let front-title(x, listed: true) = {
    set heading(numbering: none, outlined: listed)
    show heading: it => block(width: 100%, sticky: true, above: 0pt, below: lead, text(size: 14pt, weight: "bold", it.body))
    heading(x)
  }
  let front(x, body) = if has(body) {
    fresh()
    front-title(x)
    body
  }
  context if query(heading.where(outlined: true)).len() > 0 {
    fresh()
    front-title([Table of Contents], listed: false)
    outline(title: none, target: heading.where(outlined: true), indent: 1.5em)
  }
  context for (kind, title) in ((image, [List of Figures]), (table, [List of Tables])) {
    if query(figure.where(kind: kind, outlined: true)).any(f => f.caption != none) {
      fresh()
      front-title(title)
      outline(title: none, target: figure.where(kind: kind, outlined: true), indent: 0pt)
    }
  }
  if named {
    front([Acknowledgements], s("acknowledgements"))
    if m("declaration_confirm") == "confirm" or has(s("declaration")) or has(s("collaborations")) or has(s("publications")) {
      fresh()
      front-title([Declaration])
      if m("declaration_confirm") == "confirm" {
        [This thesis is submitted to the University of Warwick in support of my application for the degree of #degree. It has been composed by myself and has not been submitted in any previous application for any degree#text(if has(m("prior_work")) { ", apart from the material identified below." } else { "." })]
        if has(m("prior_work")) { parbreak(); m("prior_work") }
        parbreak()
        [The work presented (including data generated and data analysis) was carried out by the author except in the cases outlined below:]
      }
      if has(s("collaborations")) { parbreak(); s("collaborations") }
      if has(s("publications")) {
        parbreak()
        [Parts of this thesis have been published by the author:]
        parbreak()
        s("publications")
      }
      if has(s("declaration")) { parbreak(); s("declaration") }
    }
  }
  if has(s("abstract")) {
    fresh()
    let a-lead = if m("abstract_spacing") == "1" { 0pt } else { lead }
    set par(leading: a-lead, spacing: a-lead)
    front-title([Abstract])
    s("abstract")
  }
  front([List of Abbreviations], s("abbreviations"))
  if has(s("body")) or has(s("appendix")) or has(s("bibliography")) {
    fresh()
    set page(numbering: "1")
    if roman { counter(page).update(1) }
    counter(heading).update(0)
    set par(spacing: lead + 6pt)
    set heading(numbering: "1.1")
    show heading: set block(sticky: true, above: lead + 12pt, below: lead)
    show heading.where(level: 1): it => {
      fresh()
      block(width: 100%, sticky: true, above: 0pt, below: lead, text(size: 16pt, weight: "bold", it))
    }
    show heading.where(level: 2): set text(size: 14pt, weight: "bold")
    show heading.where(level: 2): set block(above: lead + 12pt)
    show heading.where(level: 3): set text(size: 12pt, weight: "bold")
    show heading.where(level: 4): set text(size: 12pt, weight: "bold")
    set figure(gap: 6pt)
    show figure: set par(spacing: 6pt)
    show figure.caption: set text(size: 11pt)
    show figure.caption: set par(leading: 3pt, justify: false)
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show table.cell: set text(size: 11pt)
    show table.cell: set par(leading: 3pt, spacing: 3pt, justify: false)
    show footnote.entry: set text(size: 11pt)
    show footnote.entry: set par(leading: 0pt, spacing: 0pt)
    if has(s("body")) { s("body") }
    if has(s("bibliography")) {
      heading(numbering: none, [References])
      render-bib(s("bibliography"), size: 12pt, leading: lead, entry-spacing: lead, hanging-indent: .5in)
    }
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering: (..ns) => if ns.pos().len() == 1 { "Appendix " + numbering("A", ns.pos().first()) } else { numbering("A.1", ..ns.pos()) })
      show heading.where(level: 1): set heading(supplement: [Appendix])
      s("appendix")
    }
  }
}
