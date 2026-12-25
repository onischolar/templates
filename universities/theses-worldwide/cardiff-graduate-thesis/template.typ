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
  let present(x) = x not in (none, "", [], [ ], ())
  let named = not m("is_blind", d: false)
  let authors = if named { m("authors", d: ()).map(a => a.at("name", default: "")).filter(present) } else { () }
  let degree = if m("degree", d: "Doctor of Philosophy") == "other" { m("degree_other") } else { m("degree", d: "Doctor of Philosophy") }
  set document(title: m("title"), author: authors)
  set text(size: 12pt, font: latin-sans, fill: black, lang: "en", region: "GB", top-edge: 1em, bottom-edge: 0pt)
  set par(justify: false, first-line-indent: 0pt, leading: 6pt, spacing: 6pt)
  set page(paper: "a4", margin: 25.4mm, numbering: none)
  let fresh() = pagebreak(weak: true)
  align(center, {
    set text(size: 20pt)
    v(28pt)
    if present(m("title")) { block(width: 100%, text(weight: "bold", m("title"))) }
    v(1fr)
    if authors.len() > 0 { authors.join(", ") }
    v(1.5fr)
    if present(degree) {
      [A thesis submitted for the degree of]
      linebreak()
      degree
    }
    v(2.5fr)
    [Cardiff University]
    if present(m("submission_date")) { v(16pt); m("submission_date") }
    v(20pt)
  })
  fresh()
  set page(numbering: "i", number-align: center + bottom)
  let front-title(x) = {
    set heading(numbering: none, outlined: false)
    show heading: it => block(width: 100%, sticky: true, above: 0pt, below: 6pt, align(left, text(size: 14pt, weight: "bold", it.body)))
    heading(x)
  }
  let front(x, body) = if present(body) {
    fresh()
    front-title(x)
    body
  }
  front([Summary], s("abstract"))
  context if query(heading.where(outlined: true)).len() > 0 {
    fresh()
    front-title([Contents])
    outline(title: none, target: heading.where(outlined: true), indent: 1.5em)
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
  if named {
    front([Acknowledgements], s("acknowledgements"))
    front([Dedication], s("dedication"))
    front([Preface], s("preface"))
  }
  if present(s("body")) or present(s("bibliography")) or present(s("appendix")) {
    fresh()
    counter(page).update(1)
    set page(numbering: "1", number-align: center + bottom)
    set heading(numbering: "1.1")
    show heading.where(level: 1): it => {
      fresh()
      block(width: 100%, sticky: true, above: 0pt, below: 6pt, text(size: 16pt, weight: "bold", it))
    }
    show heading.where(level: 2): set text(size: 14pt, weight: "bold")
    show heading.where(level: 3): set text(size: 12pt, weight: "bold")
    show heading.where(level: 4): set text(size: 12pt, weight: "bold")
    show heading: set block(sticky: true, above: 6pt + 12pt, below: 6pt)
    show heading.where(level: 2): set block(above: 4pt + 12pt)
    set figure(gap: 6pt)
    show figure.caption: set text(size: 11pt)
    show figure.caption: set par(leading: 3pt, justify: false)
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show table.cell: set text(size: 11pt)
    show table.cell: set par(leading: 3pt, spacing: 3pt, justify: false)
    show footnote.entry: set text(size: 11pt)
    show footnote.entry: set par(leading: 3pt, spacing: 3pt)
    set par(spacing: 6pt + 12pt*0.5)
    if present(s("body")) { s("body") }
    if present(s("bibliography")) {
      heading(numbering: none, [References])
      render-bib(s("bibliography"), size: 12pt, leading: 6pt, hanging-indent: .5in)
    }
    if present(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering: (..ns) => if ns.pos().len() == 1 { "Appendix " + numbering("A", ns.pos().first()) } else { numbering("A.1", ..ns.pos()) })
      show heading.where(level: 1): set heading(supplement: [Appendix])
      s("appendix")
    }
  }
}
