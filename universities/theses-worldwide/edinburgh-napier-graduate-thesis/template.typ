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
  let degree = (PhD: "Doctor of Philosophy", ProfDoc: "Professional Doctorate", DBA: "Doctor of Business Administration", LLMRes: "Master of Laws by Research", MRes: "Master by Research", "Published Works": "PhD by Published Works").at(award, default: "Doctor of Philosophy")
  let next() = pagebreak(weak: true)
  set document(title: m("title"), author: authors)
  set page(paper: "a4", margin: (left: 23mm, right: 25mm, top: 25mm, bottom: 25mm), numbering: none)
  set text(font: if m("face", d: "serif") == "sans" { latin-sans } else { latin-serif }, size: 12pt, lang: "en", region: "GB", fill: black, top-edge: 12pt, bottom-edge: 0pt)
  set par(justify: true, leading: 8.7pt, spacing: 14pt)
  {
    set text(font: ("Calibri",) + latin-sans, weight: "regular")
    set par(justify: false, leading: 8pt, spacing: 8pt)
    let crowded = authors.len() > 2
    v(if crowded { 50pt } else { 75pt })
    if has(m("title")) {
      text(size: 36pt, top-edge: 1em, m("title"))
      parbreak()
    }
    v(if crowded { 42pt } else { 90pt })
    if authors.len() > 0 {
      text(size: 28pt, top-edge: 1em, authors.join(", "))
      parbreak()
    }
    v(14pt)
    v(1fr)
    pad(left: 10pt, {
      set text(size: 14pt, top-edge: 1em)
      [A thesis submitted in partial fulfilment of the requirements of Edinburgh Napier University, for the award of #degree]
      if has(m("date")) {
        v(20pt)
        m("date")
      }
    })
    v(if crowded { 70pt } else { 140pt })
  }
  next()
  set page(numbering: "1", number-align: bottom + center)
  let title(t, listed: true) = {
    set heading(numbering: none, outlined: listed)
    show heading: h => block(width: 100%, sticky: true, below: 18pt, text(weight: "bold", size: 16pt, h))
    heading(t)
  }
  let front(t, c) = if has(c) {
    next()
    title(t)
    c
  }
  if named { front([Declaration], s("declaration")) }
  front([Abstract], s("abstract"))
  if named { front([Acknowledgements], s("acknowledgements")) }
  context if query(heading.where(outlined: true)).len() > 0 {
    next()
    title([Contents], listed: false)
    set text(size: 11pt)
    set par(leading: 4pt, spacing: 4pt, justify: false)
    show outline.entry.where(level: 1): set text(weight: "bold")
    show outline.entry.where(level: 1): it => block(above: 7pt, below: 0pt, it)
    outline(title: none, target: heading.where(outlined: true))
  }
  context if query(figure.where(kind: table)).len() > 0 {
    next()
    title([List of Tables])
    set par(leading: 4pt, spacing: 4pt, justify: false)
    outline(title: none, target: figure.where(kind: table))
  }
  context if query(figure.where(kind: image)).len() > 0 {
    next()
    title([List of Figures])
    set par(leading: 4pt, spacing: 4pt, justify: false)
    outline(title: none, target: figure.where(kind: image))
  }
  front([Abbreviations], s("abbreviations"))
  front([List of Materials], s("materials"))
  if has(s("body")) or has(s("appendix")) or has(s("bibliography")) or has(s("appraisal-after")) or (named and has(s("publications"))) {
    next()
    show: oni-academic-defaults
    set heading(numbering: "1.1")
    show heading: set text(weight: "bold")
    show heading: set block(sticky: true, above: 16pt, below: 8pt)
    show heading.where(level: 1): h => {
      if h.numbering != none and award != "Published Works" { next() }
      block(width: 100%, sticky: true, below: 18pt, text(size: 18pt, h))
    }
    show heading.where(level: 2): set text(size: 14pt)
    show heading.where(level: 3): set text(size: 12pt)
    show quote.where(block: true): q => {
      set par(leading: 0pt, spacing: 0pt, justify: true)
      pad(left: 7mm, right: 7mm, q)
    }
    set figure(gap: 6pt)
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show figure.caption: set text(size: 11pt)
    show figure.caption: set par(leading: 3pt, spacing: 3pt, justify: false)
    show table.cell: set text(size: 11pt)
    show table.cell: set par(leading: 3pt, spacing: 3pt, justify: false)
    show footnote.entry: set text(size: 11pt, top-edge: 11pt)
    show footnote.entry: set par(leading: 0pt, spacing: 0pt, justify: false)
    if award == "Published Works" and has(s("body")) { title([Critical Appraisal]) }
    if has(s("body")) { s("body") }
    if award == "Published Works" and named { front([Published Works], s("publications")) }
    front([Further Critical Appraisal], s("appraisal-after"))
    if has(s("bibliography")) {
      next()
      title([References])
      render-bib(s("bibliography"), size: 12pt, leading: 3pt, entry-spacing: 6pt)
    }
    if has(s("appendix")) {
      next()
      counter(heading).update(0)
      set heading(numbering: "A.1", supplement: [Appendix])
      s("appendix")
    }
    if award != "Published Works" and named { front([Appendix: Associated Publications], s("publications")) }
  }
}
