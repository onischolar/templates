#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k, d: "") = {
    let v = meta.at(k, default: d)
    if v == none { d } else { v }
  }
  let s(k) = slots.at(k, default: none)
  let has(v) = v not in (none, "", [], [ ], ())
  let named = not m("is_blind", d: false)
  let names = if named { m("authors", d: ()).map(a => a.at("name", default: "")).filter(has) } else { () }
  let degree = if m("degree", d: "Doctor of Philosophy") == "other" { m("degree_other") } else { m("degree", d: "Doctor of Philosophy") }
  let gap = if m("line_spacing", d: "one-half") == "double" { 15.6pt } else { 8.7pt }
  set document(title: m("title"), author: names)
  set text(font: latin-serif, size: 12pt, fill: black, lang: "en", region: "GB", top-edge: 1em, bottom-edge: 0pt)
  set par(justify: false, leading: gap, spacing: gap, first-line-indent: 0pt)
  set page(paper: "a4", margin: 25.4mm, numbering: "i", number-align: center + bottom)
  let fresh() = pagebreak(weak: true)
  let front-title(x, listed: false) = {
    set heading(numbering: none, outlined: listed)
    show heading: h => block(width: 100%, sticky: true, above: 0pt, below: gap, align(center, text(size: 14pt, weight: "bold", h.body)))
    heading(x)
  }
  let front(x, body, listed: false) = if has(body) {
    fresh()
    front-title(x, listed: listed)
    body
  }
  align(center, {
    v(18pt)
    if has(m("title")) { text(size: 18pt, weight: "bold", m("title")) }
    v(1fr)
    if names.len() > 0 { names.join(", ") }
    v(1fr)
    if has(degree) {
      [A dissertation submitted to the University of Bristol in accordance with the requirements for award of the degree of #degree#if named and has(m("faculty")) [ in the Faculty of #m("faculty")]]
    }
    if named and has(m("school")) { parbreak(); m("school") }
    if has(m("date")) { parbreak(); m("date") }
    v(30pt)
    if has(m("word_count")) { align(right, [Word count: #m("word_count")]) }
  })
  front([Abstract], s("abstract"))
  if named and (has(s("dedication")) or has(s("acknowledgements"))) {
    fresh()
    if has(s("dedication")) { front-title([Dedication]); s("dedication") }
    if has(s("acknowledgements")) { front-title([Acknowledgements]); s("acknowledgements") }
  }
  front([Covid-19 statement], s("covid-statement"))
  if named and (m("published_work", d: "unset") != "unset" or m("collaborative_work", d: "unset") != "unset" or has(s("work-statement"))) {
    fresh()
    front-title([Statement on the inclusion of published and collaborative work])
    if m("published_work", d: "unset") != "unset" {
      [My dissertation #if m("published_work") == "yes" [does] else [does not] include work that has been published, submitted or prepared for publication with me as an author.]
      parbreak()
    }
    if m("collaborative_work", d: "unset") != "unset" {
      [My dissertation #if m("collaborative_work") == "yes" [does] else [does not] include non-published collaborative work that contains data or contributions from others.]
      parbreak()
    }
    if has(s("work-statement")) {
      show table.cell: set align(left + top)
      show table.cell: set par(justify: false, leading: 3pt, spacing: 3pt)
      s("work-statement")
    }
  }
  if named and has(s("declaration")) {
    fresh()
    front-title([Author’s declaration])
    s("declaration")
    if names.len() > 0 { parbreak(); [SIGNED: #names.join(", ")] }
    if has(m("declaration_date")) { parbreak(); [DATE: #m("declaration_date")] }
  }
  context if query(heading.where(outlined: true)).len() > 0 {
    fresh()
    front-title([Table of Contents])
    outline(title: none, target: heading.where(outlined: true), indent: 1.4em)
  }
  context {
    for (kind, title) in ((table, [List of Tables]), (image, [List of Figures])) {
      if query(figure.where(kind: kind, outlined: true)).any(f => f.caption != none) {
        fresh()
        front-title(title)
        outline(title: none, target: figure.where(kind: kind), indent: 0pt)
      }
    }
  }
  front([List of Abbreviations], s("abbreviations"), listed: true)
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) {
    fresh()
    counter(page).update(1)
    set page(numbering: "1")
    set heading(numbering: "1.1")
    show heading.where(level: 1): it => {
      fresh()
      block(width: 100%, sticky: true, above: 0pt, below: gap, text(size: 16pt, weight: "bold", it))
    }
    show heading.where(level: 2): set text(size: 14pt, weight: "bold")
    show heading.where(level: 3): set text(size: 12pt, weight: "bold")
    show heading.where(level: 4): set text(size: 12pt, weight: "bold")
    show heading: set block(sticky: true, above: gap + 12pt, below: gap)
    set figure(gap: 6pt)
    show figure.caption: set par(leading: 2pt)
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show table.cell: set par(justify: false, leading: 3pt, spacing: 3pt)
    show footnote.entry: set text(size: 10pt)
    show footnote.entry: set par(leading: 2pt, spacing: 2pt)
    set par(spacing: gap + 12pt*0.5)
    if has(s("body")) { s("body") }
    if has(s("bibliography")) {
      heading(numbering: none, [References])
      render-bib(s("bibliography"), size: 12pt, leading: gap, hanging-indent: 0.5in)
    }
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering: (..ns) => if ns.pos().len() == 1 { "Appendix " + numbering("A", ns.pos().first()) } else { numbering("A.1", ..ns.pos()) })
      show heading.where(level: 1): set heading(supplement: [Appendix])
      s("appendix")
    }
  }
}
