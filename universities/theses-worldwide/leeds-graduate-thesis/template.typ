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
  let lead = if m("line_spacing", d: "1.5") == "2" { 12pt } else { 6pt }
  set document(title: m("title"), author: names)
  set text(font: latin-sans, size: 12pt, fill: black, lang: "en", region: "GB", top-edge: 1em, bottom-edge: 0pt)
  set page(paper: "a4", margin: (left: 40mm, right: 20mm, top: 20mm, bottom: 20mm), numbering: "1", number-align: center + top)
  set par(justify: false, leading: lead, spacing: lead, first-line-indent: 0pt)
  let fresh() = pagebreak(weak: true)
  align(center, {
    set text(weight: "bold")
    v(35mm)
    if has(m("title")) { block(width: 100%, m("title")) }
    v(18mm)
    if names.len() > 0 { names.join(", ") }
    if has(degree) {
      v(12pt)
      [Submitted in accordance with the requirements for the degree of]
      linebreak()
      degree
    }
    v(12pt)
    [The University of Leeds]
    if has(m("institution")) { linebreak(); m("institution") }
    if has(m("school")) { v(12pt); m("school") }
    if has(m("submission_date")) { v(12pt); m("submission_date") }
  })
  fresh()
  let front-title(x) = {
    set heading(numbering: none, outlined: false)
    show heading: it => block(sticky: true, width: 100%, above: 0pt, below: lead, align(center, text(size: 14pt, weight: "bold", it.body)))
    heading(x)
  }
  let front(x, body) = if has(body) {
    fresh()
    front-title(x)
    body
  }
  if has(s("body")) or has(s("abstract")) or has(s("publication_contribution")) or m("authorship") in ("sole", "joint", "alternative") {
    fresh()
    front-title([Intellectual Property Rights Statement])
    if named and m("authorship") in ("sole", "alternative") {
      [I confirm that the work submitted is my own and that appropriate credit has been given where reference has been made to the work of others.]
      parbreak()
    } else if named and m("authorship") == "joint" {
      [I confirm that the work submitted is my own, except where work which has formed part of jointly authored publications has been included. My contribution and the other authors to this work has been explicitly indicated below. I confirm that appropriate credit has been given within the thesis where reference has been made to the work of others.]
      parbreak()
    }
    if named and has(s("publication_contribution")) {
      s("publication_contribution")
      parbreak()
    }
    [This copy has been supplied on the understanding that it is copyright material and that no quotation from the thesis may be published without proper acknowledgement.]
    if named and names.len() > 0 and m("moral_rights") == "assert" {
      parbreak()
      [The right of #names.join(", ") to be identified as Author of this work has been asserted by #names.join(", ") in accordance with the Copyright, Designs and Patents Act 1988.]
    }
  }
  if named { front([Acknowledgements], s("acknowledgements")) }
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
  front([List of Abbreviations], s("abbreviations"))
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) {
    fresh()
    set heading(numbering: (..ns) => if ns.pos().len() == 1 { "Chapter " + str(ns.pos().first()) + "." } else { numbering("1.1", ..ns.pos()) })
    set figure(numbering: n => [#counter(heading).get().first().#n])
    set math.equation(numbering: n => [(#counter(heading).get().first().#n)])
    set par(spacing: lead + (lead + 12pt) / 2)
    show heading: set block(sticky: true, above: lead + ((lead + 12pt) / 2), below: lead)
    show heading.where(level: 1): it => {
      fresh()
      counter(figure.where(kind: table)).update(0)
      counter(figure.where(kind: image)).update(0)
      counter(math.equation).update(0)
      block(width: 100%, sticky: true, above: 0pt, below: lead, text(size: 16pt, weight: "bold", it))
    }
    show heading.where(level: 2): set text(size: 14pt, weight: "bold")
    show heading.where(level: 2): set block(above: lead - 2pt + ((lead + 12pt) / 2))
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
    show footnote.entry: set par(leading: 0pt, spacing: 0pt)
    show quote.where(block: true): set par(leading: 0pt)
    if has(s("body")) { s("body") }
    if has(s("bibliography")) {
      heading(numbering: none, [Bibliography])
      render-bib(s("bibliography"), size: 12pt, leading: lead, entry-spacing: lead, hanging-indent: .5in)
    }
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering: (..ns) => if ns.pos().len() == 1 { "Appendix " + numbering("A", ns.pos().first()) } else { numbering("A.1", ..ns.pos()) })
      set figure(numbering: n => [#numbering("A", counter(heading).get().first()).#n])
      set math.equation(numbering: n => [(#numbering("A", counter(heading).get().first()).#n)])
      show heading.where(level: 1): set heading(supplement: [Appendix])
      s("appendix")
    }
  }
}
