#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let present(x) = x not in (none, "", [], [ ], ())
  let get(k, default: "") = {
    let v = meta.at(k, default: default)
    if v == none { default } else { v }
  }
  let slot(k) = slots.at(k, default: none)
  let named = not get("is_blind", default: false)
  let candidates = if named { get("authors", default: ()).map(a => a.at("name", default: "")).filter(present) } else { () }
  let family = if get("body_font", default: "arial") == "serif" { ("Times New Roman",) + latin-serif } else { ("Arial",) + latin-sans }
  let fs = int(get("body_size", default: "12")) * 1pt
  let line = 1.725 * fs
  let gap = line - fs
  let heading-space = gap + 8pt
  let degree = get("degree", default: "Doctor of Philosophy")
  set document(title: get("title"), author: candidates)
  set text(font: family, size: fs, lang: "en", region: "GB", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: gap, spacing: gap, justify: false, first-line-indent: 0pt)
  set page(paper: "a4", margin: 1in, numbering: none)
  align(center, {
    v(30pt)
    block(width: 100%, height: 631pt, stroke: 0.35pt, inset: 26pt, {
      set text(font: ("Arial",) + latin-sans, size: 12pt, weight: "bold")
      set par(leading: 6pt, spacing: 6pt)
      v(0.75fr)
      if present(get("title")) { block(width: 100%, text(size: 14pt, get("title"))) }
      v(0.75fr)
      [A Thesis Submitted for the]
      linebreak()
      [Degree of #degree]
      v(0.55fr)
      if candidates.len() > 0 { [By]; parbreak(); candidates.join(", ") }
      v(0.65fr)
      if present(get("department")) { get("department"); parbreak() }
      [Brunel University of London]
      v(0.75fr)
      if present(get("date")) { get("date") }
      v(0.7fr)
    })
  })
  let turn() = pagebreak(weak: true)
  turn()
  set page(numbering: "1", number-align: bottom + center)
  let front-heading(c, listed: false) = {
    set heading(numbering: none, outlined: listed)
    show heading: h => block(width: 100%, sticky: true, below: gap, text(size: fs + 2pt, weight: "bold", h))
    heading(c)
  }
  let front(c, body, listed: false) = if present(body) {
    turn()
    front-heading(c, listed: listed)
    body
  }
  front([Abstract], slot("abstract"))
  context if query(heading.where(outlined: true)).len() > 0 {
    turn()
    front-heading([Table of Contents])
    set par(leading: 4pt, spacing: 4pt)
    outline(title: none, target: heading.where(outlined: true))
  }
  if named {
    front([Acknowledgements], slot("acknowledgements"), listed: true)
    front([Declaration], slot("declaration"), listed: true)
  }
  front([Author Contributions], slot("contributions"), listed: true)
  context if query(figure.where(kind: image)).len() > 0 {
    turn()
    front-heading([List of Figures], listed: true)
    set par(leading: 4pt, spacing: 4pt)
    outline(title: none, target: figure.where(kind: image))
  }
  context if query(figure.where(kind: table)).len() > 0 {
    turn()
    front-heading([List of Tables], listed: true)
    set par(leading: 4pt, spacing: 4pt)
    outline(title: none, target: figure.where(kind: table))
  }
  front([Abbreviations], slot("abbreviations"), listed: true)
  if present(slot("body")) or present(slot("bibliography")) or present(slot("appendix")) {
    turn()
    set heading(numbering: "1.1")
    show heading: set block(above: heading-space, below: gap, sticky: true)
    show heading: set par(justify: false, first-line-indent: 0pt)
    show heading: set text(weight: "bold")
    show heading.where(level: 1): h => {
      if h.numbering != none { turn() }
      block(width: 100%, sticky: true, below: gap, text(size: fs + 2pt, h))
    }
    show heading.where(level: 3): set text(style: "italic")
    let paragraphs(c) = {
      set par(first-line-indent: (amount: 36pt, all: true))
      c
    }
    show quote.where(block: true): set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
    show figure: set par(first-line-indent: 0pt)
    set figure(gap: 6pt)
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show figure.caption: set text(size: fs - 1pt)
    show figure.caption: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
    show table.cell: set text(size: fs - 1pt)
    show table.cell: set par(first-line-indent: 0pt, justify: false, leading: 2pt, spacing: 2pt)
    show footnote.entry: set text(size: 10pt)
    show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
    if present(slot("body")) { paragraphs(slot("body")) }
    if present(slot("bibliography")) {
      turn()
      front-heading([References], listed: true)
      render-bib(slot("bibliography"), size: fs, leading: 3pt, entry-spacing: 6pt)
    }
    if present(slot("appendix")) {
      turn()
      counter(heading).update(0)
      set heading(numbering: "A.1", supplement: [Appendix])
      paragraphs(slot("appendix"))
    }
  }
}
