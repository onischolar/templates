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
  let people = if named { m("authors", d: ()).map(a => a.at("name", default: "")).filter(has) } else { () }
  let degree = if m("degree", d: "Doctor of Philosophy") == "other" { m("degree_other") } else { m("degree", d: "Doctor of Philosophy") }
  let step = 24pt
  set document(title: m("title"), author: people)
  set text(font: latin-sans, size: 12pt, fill: black, lang: "en", region: "GB", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 15.6pt, spacing: 15.6pt, justify: false, first-line-indent: 0pt)
  set page(paper: "a4", margin: (left: 30mm, right: 20mm, top: 30mm, bottom: 30mm), number-align: center + bottom, numbering: if m("prelim_numbering") == "none" { none } else { "i" })
  let next() = pagebreak(weak: true)
  let front-heading(x) = {
    set heading(numbering: none, outlined: false)
    show heading: h => block(width: 100%, sticky: true, above: 0pt, below: 12pt, align(center, strong(h.body)))
    heading(x)
  }
  let front(title, body) = if has(body) {
    next()
    front-heading(title)
    body
  }
  align(center, {
    v(1fr)
    if has(m("title")) { block(width: 100%, upper(m("title"))) }
    if has(m("volume")) { m("volume"); parbreak() }
    if people.len() > 0 {
      [by]
      parbreak()
      upper(people.join(", "))
    }
    v(20pt)
    if has(degree) {
      [A thesis submitted to the University of Birmingham for the degree of]
      parbreak()
      upper(degree)
    }
    v(1.1fr)
    align(right, {
      if named {
        for k in ("department", "school", "college") {
          if has(m(k)) { m(k); parbreak() }
        }
      }
      [University of Birmingham]
      if has(m("date")) { parbreak(); m("date") }
    })
  })
  front([Abstract], s("abstract"))
  if named {
    front([Dedication], s("dedication"))
    front([Acknowledgements], s("acknowledgements"))
  }
  context if query(heading.where(outlined: true)).len() > 0 {
    next()
    front-heading([Table of Contents])
    outline(title: none, target: heading.where(outlined: true), indent: 1.5em)
  }
  context {
    for (kind, title) in ((image, [List of Figures]), (table, [List of Tables])) {
      if query(figure.where(kind: kind, outlined: true)).any(f => f.caption != none) {
        next()
        front-heading(title)
        outline(title: none, target: figure.where(kind: kind), indent: 0pt)
      }
    }
  }
  front([List of Abbreviations], s("abbreviations"))
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) {
    next()
    counter(page).update(1)
    set page(numbering: "1")
    set heading(numbering: "1.1")
    show heading.where(level: 1): it => context {
      next()
      let mark = if it.numbering == none { [] } else { [#numbering(it.numbering, ..counter(heading).at(it.location())) #h(.4em)] }
      block(width: 100%, sticky: true, above: 0pt, below: 12pt, align(center, text(size: 14pt, weight: "bold", mark + upper(it.body))))
    }
    show heading.where(level: 2): set text(size: 12pt, weight: "bold")
    show heading.where(level: 3): set text(size: 12pt, weight: "bold")
    show heading.where(level: 4): set text(size: 12pt, weight: "bold")
    show heading.where(level: 5): set text(size: 12pt, weight: "bold")
    show heading: set block(sticky: true, above: 12pt + 12pt, below: 12pt)
    set figure(gap: 6pt)
    show figure.caption: set par(leading: 2pt)
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show table.cell: set par(leading: 3pt, spacing: 3pt)
    show footnote.entry: set text(size: 10pt)
    show footnote.entry: set par(leading: 2pt, spacing: 2pt)
    set par(spacing: 12pt + 12pt*0.5)
    if has(s("body")) { s("body") }
    if has(s("bibliography")) {
      heading(numbering: none, [References])
      render-bib(s("bibliography"), size: 12pt, leading: 2pt, hanging-indent: 0.5in)
    }
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering: (..ns) => if ns.pos().len() == 1 { "Appendix " + str(ns.pos().first()) } else { numbering("1.1", ..ns.pos()) })
      show heading.where(level: 1): set heading(supplement: [Appendix])
      show heading.where(level: 1): it => context {
        next()
        let n=counter(heading).at(it.location()).first()
        block(width: 100%, sticky: true, below: 12pt, align(center, text(size: 14pt, weight: "bold", [APPENDIX #n: #upper(it.body)])))
      }
      s("appendix")
    }
  }
}
