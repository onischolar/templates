#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-figures
  let has(v) = v not in (none, "", [], [ ], ())
  let m(k, d: "") = {
    let v = meta.at(k, default: d)
    if v == none { d } else { v }
  }
  let s(k) = slots.at(k, default: none)
  let named = not m("is_blind", d: false)
  let authors = if named { m("authors", d: ()).map(a => a.at("name", default: "")).filter(has) } else { () }
  let award = m("degree", d: "PhD")
  let degree = (PhD: "Doctor of Philosophy", MPhil: "Master of Philosophy", MD: "Doctor of Medicine", "PhD by Published Work": "Doctor of Philosophy by Published Work").at(award, default: "Doctor of Philosophy")
  let sans-face = ("Arial",) + latin-sans
  let lead = if m("spacing", d: "1.5") == "Double" { 15.6pt } else { 8.7pt }
  let baseline = 12pt + lead
  let paragraph-gap = lead + baseline
  let next() = pagebreak(weak: true)
  set document(title: m("title"), author: authors)
  set page(paper: "a4", margin: (left: 40mm, right: 25mm, top: 25mm, bottom: 25mm), numbering: none)
  set text(font: if m("face", d: "sans") == "serif" { latin-serif } else { sans-face }, size: 12pt, lang: "en", region: "GB", fill: black, top-edge: 12pt, bottom-edge: 0pt)
  set par(justify: true, leading: lead, spacing: paragraph-gap, first-line-indent: 0pt)
  align(center, {
    set par(justify: false, leading: 6pt, spacing: 6pt)
    v(.85fr)
    if has(m("title")) {
      text(size: 18pt, m("title"))
      parbreak()
    }
    if has(m("volume")) { m("volume") }
    v(.6fr)
    if authors.len() > 0 {
      text(size: 16pt, authors.join(", "))
      parbreak()
    }
    if named and has(m("qualifications")) { m("qualifications") }
    v(.75fr)
    if has(m("faculty")) { m("faculty"); linebreak() }
    [Ulster University]
    v(.7fr)
    [Thesis submitted for the degree of]
    linebreak()
    degree
    if named and has(m("collaborator")) { parbreak(); m("collaborator") }
    v(.5fr)
    if has(m("date")) { m("date") }
    if has(m("word_count_statement")) {
      v(.7fr)
      align(left, text(size: 12pt, style: "italic", m("word_count_statement")))
    }
    v(.15fr)
  })
  counter(page).update(0)
  next()
  set page(numbering: "i", number-align: top + right)
  let front-title(t, listed: true) = {
    set heading(numbering: none, outlined: listed)
    show heading: h => block(width: 100%, sticky: true, below: baseline, text(weight: "bold", size: 16pt, h))
    heading(t)
  }
  let front(t, c) = if has(c) {
    next()
    front-title(t)
    c
  }
  front([Abstract], s("abstract"))
  front([English Digest], s("summary-en"))
  context if query(heading.where(outlined: true)).len() > 0 {
    next()
    front-title([Table of Contents], listed: false)
    set text(size: 11pt)
    set par(leading: 4pt, spacing: 4pt, justify: false)
    show outline.entry.where(level: 1): set text(weight: "bold")
    show outline.entry.where(level: 1): it => block(above: 6pt, below: 0pt, it)
    outline(title: none, target: heading.where(outlined: true))
  }
  context if query(figure.where(kind: table)).len() > 0 {
    next()
    front-title([List of Tables])
    set par(leading: 4pt, spacing: 4pt, justify: false)
    outline(title: none, target: figure.where(kind: table))
  }
  context if query(figure.where(kind: image)).len() > 0 {
    next()
    front-title([List of Figures])
    set par(leading: 4pt, spacing: 4pt, justify: false)
    outline(title: none, target: figure.where(kind: image))
  }
  if named {
    front([Dedication], s("dedication"))
    front([Acknowledgements], s("acknowledgements"))
    front([Statement of Contribution], s("contributions"))
    front([Note on Access to Contents], s("access-note"))
  }
  front([Abbreviations], s("abbreviations"))
  if has(s("body")) or has(s("appendix")) or has(s("bibliography")) or (named and has(s("publications"))) {
    context if query(heading.where(outlined: true)).len() > 0 or query(figure.where(kind: table)).len() > 0 or query(figure.where(kind: image)).len() > 0 {
      counter(page).update(0)
      next()
    }
    set page(numbering: "1", number-align: top + right)
    show: oni-academic-defaults
    set heading(numbering: "1.1")
    show heading: set text(weight: "bold")
    show heading: set block(sticky: true, above: paragraph-gap, below: lead + 4pt)
    show heading.where(level: 1): h => {
      if h.numbering != none and award != "PhD by Published Work" { next() }
      block(width: 100%, sticky: true, below: baseline, text(size: 18pt, h))
    }
    show heading.where(level: 2): set text(size: 14pt)
    show heading.where(level: 3): set text(size: 12pt)
    show quote.where(block: true): q => {
      set par(leading: 2pt, spacing: 2pt, justify: true)
      pad(left: 7mm, right: 7mm, q)
    }
    set figure(gap: 6pt)
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show figure.caption: set text(size: 11pt)
    show figure.caption: set par(leading: 3pt, spacing: 3pt, justify: false)
    show table.cell: set text(size: 11pt)
    show table.cell: set par(leading: 3pt, spacing: 3pt, justify: false)
    show footnote.entry: set text(size: 11pt)
    show footnote.entry: set par(leading: 2pt, spacing: 2pt, justify: false)
    if award == "PhD by Published Work" and has(s("body")) { front-title([Critical Appraisal]) }
    if has(s("body")) { s("body") }
    if has(s("appendix")) {
      next()
      counter(heading).update(0)
      set heading(numbering: "A.1", supplement: [Appendix])
      s("appendix")
    }
    if named { front([Published Works], s("publications")) }
    if has(s("bibliography")) {
      next()
      front-title([References])
      render-bib(s("bibliography"), size: 12pt, leading: 3pt, entry-spacing: 6pt)
    }
  }
}
