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
  let authors = if named { m("authors", d: ()).map(a => a.at("name", default: "")).filter(has) } else { () }
  let degree = if m("degree", d: "Doctor of Philosophy") == "other" { m("degree_other") } else { m("degree", d: "Doctor of Philosophy") }
  let lead = if m("line_spacing", d: "1.5") == "2" { 12pt } else { 6pt }
  set document(title: m("title"), author: authors)
  set page(paper: "a4", margin: 25mm, numbering: none)
  set text(font: latin-sans, size: 12pt, fill: black, lang: "en", region: "GB", top-edge: 1em, bottom-edge: 0pt)
  set par(justify: false, leading: lead, spacing: lead, first-line-indent: 0pt)
  let fresh() = pagebreak(weak: true)
  align(center, {
    v(1fr)
    if has(m("title")) {
      block(width: 100%, text(size: 20pt, weight: "bold", m("title")))
    }
    v(1fr)
    if authors.len() > 0 { text(size: 14pt, authors.join(", ")) }
    v(1fr)
    if has(degree) {
      [A thesis submitted for the degree of]
      linebreak()
      degree
    }
    v(1fr)
    if has(m("department")) { m("department"); linebreak() }
    [Durham University]
    if has(m("submission_date")) { linebreak(); m("submission_date") }
    v(1fr)
  })
  fresh()
  set page(numbering: "i", number-align: center + bottom)
  let front-title(x) = {
    set heading(numbering: none, outlined: false)
    show heading: it => block(sticky: true, width: 100%, above: 0pt, below: lead, text(size: 14pt, weight: "bold", it.body))
    heading(x)
  }
  let front(x, body) = if has(body) {
    fresh()
    front-title(x)
    body
  }
  front([Abstract], s("abstract"))
  context if query(heading.where(outlined: true)).len() > 0 {
    fresh()
    front-title([Table of Contents])
    outline(title: none, target: heading.where(outlined: true), indent: 1.5em)
  }
  context for (kind, title) in ((table, [List of Tables]), (image, [List of Figures])) {
    if query(figure.where(kind: kind, outlined: true)).any(f => f.caption != none) {
      fresh()
      front-title(title)
      outline(title: none, target: figure.where(kind: kind), indent: 0pt)
    }
  }
  if named {
    front([Declaration], s("declaration"))
    front([Statement of Copyright], s("copyright"))
    front([Acknowledgements], s("acknowledgements"))
    front([Dedication], s("dedication"))
  }
  front([Abbreviations], s("abbreviations"))
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) {
    fresh()
    counter(page).update(1)
    set page(numbering: "1", number-align: center + bottom)
    set heading(numbering: "1.1")
    show heading: set block(sticky: true, above: lead + 12pt, below: lead)
    show heading.where(level: 1): it => {
      fresh()
      block(width: 100%, sticky: true, above: 0pt, below: lead, text(size: 16pt, weight: "bold", it))
    }
    show heading.where(level: 2): set text(size: 14pt, weight: "bold")
    show heading.where(level: 2): set block(above: lead - 2pt + 12pt)
    show heading.where(level: 3): set text(size: 12pt, weight: "bold")
    show heading.where(level: 4): set text(size: 12pt, weight: "bold")
    set figure(gap: 6pt)
    show figure.caption: set text(size: 11pt)
    show figure.caption: set par(leading: 3pt, justify: false)
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show table.cell: set text(size: 11pt)
    show table.cell: set par(leading: 3pt, spacing: 3pt, justify: false)
    show footnote.entry: set text(size: 11pt)
    show footnote.entry: set par(leading: 3pt, spacing: 3pt)
    set par(spacing: lead + 12pt*0.5)
    if has(s("body")) { s("body") }
    if has(s("bibliography")) {
      heading(numbering: none, [References])
      render-bib(s("bibliography"), size: 12pt, leading: lead, hanging-indent: .5in)
    }
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering: (..ns) => if ns.pos().len() == 1 { "Appendix " + numbering("A", ns.pos().first()) } else { numbering("A.1", ..ns.pos()) })
      show heading.where(level: 1): set heading(supplement: [Appendix])
      s("appendix")
    }
  }
}
