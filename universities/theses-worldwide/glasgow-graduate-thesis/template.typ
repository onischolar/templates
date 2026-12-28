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
  let degree = if m("degree", d: "Doctor of Philosophy") == "other" { m("degree_other") } else { m("degree", d: "Doctor of Philosophy") }
  set document(title: m("title"), author: names)
  set page(paper: "a4", margin: (left: 40mm, right: 15mm, top: 18mm, bottom: 18mm), numbering: none)
  set text(font: ("Trebuchet MS",) + latin-sans, size: 12pt, fill: black, lang: "en", region: "GB", top-edge: 1em, bottom-edge: 0pt)
  set par(justify: false, leading: 8.7pt, spacing: 24pt, first-line-indent: 0pt)
  let fresh() = pagebreak(weak: true)
  align(center, {
    set par(leading: 8.7pt, spacing: 6pt)
    v(1fr)
    if has(m("title")) {
      block(width: 100%, text(size: 16pt, weight: "bold", m("title")))
    }
    if has(m("volume")) { m("volume") }
    v(24pt)
    if names.len() > 0 { text(weight: "bold", names.join(", ")) }
    if named and has(m("qualifications")) { linebreak(); m("qualifications") }
    v(36pt)
    if has(degree) {
      [Submitted in fulfilment of the requirements of the Degree of]
      linebreak()
      degree
    }
    v(30pt)
    let units = (m("school"), m("college")).filter(has)
    if units.len() > 0 { units.join(", "); linebreak() }
    [University of Glasgow]
    if has(m("submission_date")) { v(12pt); m("submission_date") }
    v(2fr)
  })
  fresh()
  set page(numbering: "1", number-align: right + bottom)
  let front-title(x, listed: true) = {
    set heading(numbering: none, outlined: listed)
    show heading: it => block(width: 100%, sticky: true, above: 0pt, below: 24pt, text(size: 14pt, weight: "bold", it.body))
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
    front-title([Table of Contents], listed: false)
    set par(leading: 8.7pt, spacing: 6pt)
    outline(title: none, target: heading.where(outlined: true), indent: 1.5em)
  }
  context for (kind, title) in ((table, [List of Tables]), (image, [List of Figures])) {
    if query(figure.where(kind: kind, outlined: true)).any(f => f.caption != none) {
      fresh()
      front-title(title)
      set par(leading: 8.7pt, spacing: 6pt)
      outline(title: none, target: figure.where(kind: kind), indent: 0pt)
    }
  }
  front([List of Accompanying Material], s("accompanying_material"))
  if named {
    front([Preface], s("preface"))
    front([Acknowledgements], s("acknowledgements"))
    front([Author’s Declaration], s("declaration"))
  }
  front([Definitions and Abbreviations], s("abbreviations"))
  if has(s("body")) or has(s("appendix")) or has(s("bibliography")) or has(s("glossary")) {
    fresh()
    counter(heading).update(0)
    set heading(numbering: "1.1")
    show heading: set block(sticky: true, above: 24pt, below: 24pt)
    show heading.where(level: 1): it => {
      fresh()
      block(width: 100%, sticky: true, above: 0pt, below: 24pt, text(size: 16pt, weight: "bold", it))
    }
    show heading.where(level: 2): set text(size: 14pt, weight: "bold")
    show heading.where(level: 2): set block(above: 22pt)
    show heading.where(level: 3): set text(size: 12pt, weight: "bold")
    show heading.where(level: 4): set text(size: 12pt, weight: "bold")
    set figure(gap: 6pt)
    show figure: set par(spacing: 6pt)
    show figure.caption: set text(size: 11pt)
    show figure.caption: set par(leading: 3pt, spacing: 3pt, justify: false)
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show table.cell: set text(size: 11pt)
    show table.cell: set par(leading: 3pt, spacing: 3pt, justify: false)
    show footnote.entry: set text(size: 10pt)
    show footnote.entry: set par(leading: 3pt, spacing: 3pt)
    show quote.where(block: true): set par(leading: 0pt)
    if has(s("body")) { s("body") }
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering: (..ns) => if ns.pos().len() == 1 { "Appendix " + numbering("A", ns.pos().first()) } else { numbering("A.1", ..ns.pos()) })
      show heading.where(level: 1): set heading(supplement: [Appendix])
      s("appendix")
    }
    if has(s("glossary")) {
      heading(numbering: none, [Glossary])
      s("glossary")
    }
    if has(s("bibliography")) {
      heading(numbering: none, [List of References])
      render-bib(s("bibliography"), size: 12pt, leading: 8.7pt, entry-spacing: 6pt, hanging-indent: .5in)
    }
  }
}
