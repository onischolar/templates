#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-figures
  let has(x) = x not in (none, "", [], [ ], ())
  let get(k, d: "") = {
    let x = meta.at(k, default: d)
    if x == none { d } else { x }
  }
  let s(k) = slots.at(k, default: none)
  let named = not get("is_blind", d: false)
  let authors = if named { get("authors", d: ()).map(a => a.at("name", default: "")).filter(has) } else { () }
  let award = get("degree", d: "PhD")
  let degree = (
    PhD: "Doctor of Philosophy",
    MPhil: "Master of Philosophy",
    MFA: "Master of Fine Arts",
    MRes: "Master of Research",
    "MD(Res)": "Doctor of Medicine by Research",
    DMus: "Doctor of Music",
    DPP: "Doctor of Public Policy",
    DMA: "Doctor of Musical Arts",
    DPsych: "Doctor of Psychology",
    DHealth: "Doctor of Health",
    DPSD: "Doctor of Practice and Services Development",
    DJourn: "Doctor of Journalism",
  ).at(award, default: "Doctor of Philosophy")
  if has(get("degree_title")) { degree = get("degree_title") }
  let institution = if named and has(get("institution")) { get("institution") } else { "City St George’s, University of London" }
  let lead = if get("spacing", d: "1.5") == "double" { 15.6pt } else { 8.7pt }
  let pg = lead + 8pt
  set document(title: get("title"), author: authors)
  set text(font: (get("font", d: "Arial"),) + latin-sans, size: 12pt, fill: black, lang: "en", region: "GB", top-edge: 1em, bottom-edge: 0pt)
  set page(paper: "a4", margin: 25mm, numbering: "1", number-align: bottom + center, footer-descent: 10.8mm)
  set par(leading: lead, spacing: pg, justify: false, first-line-indent: 0pt)
  let next() = pagebreak(weak: true)
  align(center, {
    set par(leading: 6pt, spacing: 6pt)
    v(.8fr)
    if named and has(s("cover-logo")) {
      show figure: set figure(numbering: none, outlined: false)
      show figure.caption: none
      show figure: f => {
        let parts = oni-parts(f)
        if parts == none { f } else { parts.body }
      }
      s("cover-logo")
      v(12pt)
    }
    if has(get("title")) {
      text(size: 22pt, weight: "bold", get("title"))
      parbreak()
    }
    v(.5fr)
    if authors.len() > 0 {
      text(size: 20pt, authors.join(", "))
      parbreak()
    }
    v(.65fr)
    [A thesis submitted for the degree of]
    linebreak()
    degree
    linebreak()
    institution
    if named and has(get("department")) {
      linebreak()
      get("department")
    }
    if named and has(get("supervisors")) {
      parbreak()
      [Supervisors: #get("supervisors")]
    }
    v(.65fr)
    if has(get("date")) { get("date") }
    v(.45fr)
  })
  let front-title(t, listed: true) = {
    set heading(numbering: none, outlined: listed)
    show heading: h => block(width: 100%, below: pg + 6pt, sticky: true, align(center, text(size: 16pt, weight: "bold", h)))
    heading(t)
  }
  let front(t, c, listed: true) = if has(c) {
    next()
    front-title(t, listed: listed)
    c
  }
  if named { front([Declaration], s("declaration")) }
  front([Abstract], s("abstract"))
  context if query(heading.where(outlined: true)).len() > 0 {
    next()
    front-title([Table of Contents], listed: false)
    set par(leading: 4pt, spacing: 4pt)
    show outline.entry.where(level: 1): set text(weight: "bold")
    show outline.entry.where(level: 1): it => block(above: 5pt, below: 0pt, it)
    outline(title: none, target: heading.where(outlined: true))
  }
  context if query(figure.where(kind: table, outlined: true)).len() > 0 {
    next()
    front-title([List of Tables])
    set par(leading: 4pt, spacing: 4pt)
    outline(title: none, target: figure.where(kind: table, outlined: true))
  }
  context if query(figure.where(kind: image, outlined: true)).len() > 0 {
    next()
    front-title([List of Figures])
    set par(leading: 4pt, spacing: 4pt)
    outline(title: none, target: figure.where(kind: image, outlined: true))
  }
  if named { front([Acknowledgements], s("acknowledgements")) }
  front([Abbreviations], s("abbreviations"))
  if named {
    front([Author Contributions], s("contributions"))
    front([Copyright Statement], s("copyright"))
    front([AI Use Declaration], s("ai-disclosure"))
  }
  if has(s("body")) or has(s("appendix")) or has(s("bibliography")) or has(s("index")) {
    show: oni-academic-defaults
    next()
    set heading(numbering: "1.1")
    show heading: set text(weight: "bold")
    show heading: set block(above: pg + 8pt, below: pg, sticky: true)
    show heading.where(level: 1): h => {
      if h.numbering != none { next() }
      block(width: 100%, below: pg + 10pt, sticky: true, align(center, text(size: 22pt, h)))
    }
    show heading.where(level: 2): set text(size: 14pt)
    show heading.where(level: 3): set text(size: 12pt, style: "italic")
    show quote.where(block: true): set par(leading: 4pt, spacing: 8pt)
    show figure: set par(first-line-indent: 0pt)
    set figure(gap: 6pt)
    show figure.where(kind: table): set figure.caption(position: bottom)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show figure.caption: set text(size: 12pt)
    show figure.caption: set par(leading: 3pt, spacing: 3pt, justify: false)
    show table.cell: set text(size: 12pt)
    show table.cell: set par(leading: 3pt, spacing: 3pt, justify: false)
    show footnote.entry: set text(size: 10pt)
    show footnote.entry: set par(leading: 2pt, spacing: 2pt)
    if has(s("body")) { s("body") }
    if has(s("appendix")) {
      next()
      counter(heading).update(0)
      set heading(numbering: "A.1", supplement: [Appendix])
      s("appendix")
    }
    if has(s("bibliography")) {
      next()
      front-title([References])
      render-bib(s("bibliography"), size: 12pt, leading: 4pt, entry-spacing: 8pt)
    }
    front([Index], s("index"))
  }
}
