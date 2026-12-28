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
  let lead = 8.7pt
  set document(title: m("title"), author: names)
  set text(font: latin-serif, size: 12pt, fill: black, lang: "en", region: "GB", top-edge: 1em, bottom-edge: 0pt)
  set page(paper: "a4", margin: (inside: 30mm, outside: 20mm, top: 20mm, bottom: 20mm), binding: left, numbering: "i", number-align: center + bottom)
  set par(justify: false, leading: lead, spacing: lead)
  let fresh() = pagebreak(weak: true)
  align(center, {
    v(1fr)
    if has(m("title")) { text(size: 18pt, weight: "bold", m("title")); parbreak() }
    if has(m("subtitle")) { text(size: 16pt, m("subtitle")); parbreak() }
    if has(m("volume_number")) and has(m("volumes")) { [Volume #m("volume_number") of #m("volumes")]; parbreak() }
    v(1fr)
    if names.len() > 0 { names.join(", "); parbreak() }
    v(1fr)
    if has(degree) { [Submitted for the degree of #degree]; parbreak() }
    if has(m("academic_unit")) { m("academic_unit"); parbreak() }
    [Newcastle University]
    parbreak()
    if has(m("submission_date")) { m("submission_date") }
    v(1fr)
  })
  fresh()
  let front-title(x, listed: true) = {
    set heading(numbering: none, outlined: listed)
    show heading: it => block(width: 100%, sticky: true, above: 0pt, below: lead, align(center, text(size: 14pt, weight: "bold", it.body)))
    heading(x)
  }
  let front(x, body) = if has(body) {
    fresh()
    front-title(x)
    body
  }
  if named { front([Thesis Restriction], s("restriction")) }
  front([Abstract], s("abstract"))
  if named {
    front([Dedication], s("dedication"))
    front([Acknowledgements], s("acknowledgements"))
  }
  context if query(heading.where(outlined: true)).len() > 0 {
    fresh()
    front-title([Table of Contents], listed: false)
    outline(title: none, target: heading.where(outlined: true), indent: 1.5em)
  }
  context for (kind, title) in ((table, [List of Tables]), (image, [List of Figures])) {
    if query(figure.where(kind: kind, outlined: true)).any(f => f.caption != none) {
      fresh()
      front-title(title)
      outline(title: none, target: figure.where(kind: kind), indent: 0pt)
    }
  }
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) or has(s("index")) {
    fresh()
    set page(numbering: "1")
    counter(page).update(1)
    counter(heading).update(0)
    set heading(numbering: (..ns) => if ns.pos().len() == 1 { "Chapter " + str(ns.pos().first()) + "." } else { numbering("1.1", ..ns.pos()) })
    set par(spacing: lead + (lead + 12pt) / 2)
    show heading: set block(sticky: true, above: lead + ((lead + 12pt) / 2), below: lead)
    show heading.where(level: 1): it => {
      fresh()
      block(width: 100%, sticky: true, above: 0pt, below: lead, align(center, text(size: 14pt, weight: "bold", it)))
    }
    show heading.where(level: 2): set text(size: 12pt, weight: "bold")
    show heading.where(level: 3): set text(size: 12pt, weight: "bold", style: "italic")
    show heading.where(level: 4): set heading(numbering: none, outlined: false)
    show heading.where(level: 4): set text(size: 12pt, weight: "bold", style: "italic")
    set figure(gap: 6pt)
    show figure: set par(spacing: 6pt)
    show figure.caption: set text(size: 12pt)
    show figure.caption: set par(leading: 0pt, justify: false)
    show figure.where(kind: table): set figure.caption(position: bottom)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show table.cell: set text(size: 12pt)
    show table.cell: set par(leading: lead, spacing: lead, justify: false)
    show footnote.entry: set text(size: 12pt)
    show footnote.entry: set par(leading: 0pt, spacing: 0pt)
    show quote.where(block: true): set par(leading: 0pt)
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
    if has(s("index")) {
      heading(numbering: none, [Index])
      s("index")
    }
  }
}
