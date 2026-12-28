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
    "MA by Research": "Master of Arts by Research",
    "MSc by Research": "Master of Science by Research",
    "LLM by Research": "Master of Law by Research",
    MRes: "Master of Research",
    "PhD by Published Work": "Doctor of Philosophy by Published Work",
    EdD: "Doctor of Education",
    DCM: "Doctor of Coaching and Mentoring",
    DNurs: "Doctor in Nursing",
    DMid: "Doctor in Midwifery",
    EngD: "Doctor in Engineering",
  ).at(award, default: "Doctor of Philosophy")
  let face = if get("face", d: "serif") == "serif" { latin-serif } else { latin-sans }
  let size = if get("size", d: "12") == "11" { 11pt } else { 12pt }
  let double = get("spacing", d: "1.5") == "Double"
  let lead = if double { if size == 11pt { 16pt } else { 15.6pt } } else { size*.725 }
  let pg = lead + 8pt
  let binding = get("binding", d: "Electronic") == "Bound hard copy"
  let left-margin = if binding { 40mm } else { 25mm }
  set document(title: get("title"), author: authors)
  set text(font: face, size: size, fill: black, lang: "en", region: "GB", top-edge: 1em, bottom-edge: 0pt)
  set page(paper: "a4", margin: (left: left-margin, right: 25mm, top: 25mm, bottom: 25mm), numbering: none,
    footer-descent: 6pt, footer: context align(center, move(dx: -(left-margin - 25mm) / 2, text(size: 12pt, counter(page).display("1")))))
  set par(leading: lead, spacing: pg, justify: false, first-line-indent: 0pt)
  let next() = pagebreak(weak: true)
  align(center, {
    set par(leading: 6pt, spacing: 6pt)
    v(1.15fr)
    if has(get("title")) {
      text(size: 16pt, weight: "bold", get("title"))
      parbreak()
    }
    v(.5fr)
    if authors.len() > 0 {
      [By]
      parbreak()
      text(size: 14pt, authors.join(", "))
      parbreak()
    }
    if named and has(get("student_id")) { [Student number: #get("student_id")] }
    v(1.1fr)
    text(size: 14pt, [Oxford Brookes University])
    parbreak()
    v(12pt)
    [Thesis submitted in partial fulfilment of the requirements of the award of]
    linebreak()
    degree
    if has(get("discipline")) {
      linebreak()
      [#award in #get("discipline")]
    }
    if named and has(get("collaborator")) {
      parbreak()
      [Collaborating establishment: #get("collaborator")]
    }
    v(1.05fr)
    if has(get("date")) { get("date") }
    v(.3fr)
  })
  let front-title(t, listed: true) = {
    set heading(numbering: none, outlined: listed)
    show heading: h => block(width: 100%, below: pg + 6pt, sticky: true, text(size: 18pt, weight: "bold", h))
    heading(t)
  }
  let front(t, c, listed: true) = if has(c) {
    next()
    front-title(t, listed: listed)
    c
  }
  front([Abstract], s("abstract"))
  front([Summary in English], s("summary-en"))
  if named {
    front([Acknowledgements], s("acknowledgements"))
    front([Declaration], s("declaration"))
  }
  context if query(heading.where(outlined: true)).len() > 0 {
    next()
    front-title([Table of Contents], listed: false)
    set par(leading: 4pt, spacing: 4pt)
    show outline.entry.where(level: 1): set text(weight: "bold")
    show outline.entry.where(level: 1): it => block(above: 6pt, below: 0pt, it)
    outline(title: none, target: heading.where(outlined: true))
  }
  context if query(figure.where(kind: image)).len() > 0 {
    next()
    front-title([List of Figures])
    set par(leading: 4pt, spacing: 4pt)
    outline(title: none, target: figure.where(kind: image))
  }
  context if query(figure.where(kind: table)).len() > 0 {
    next()
    front-title([List of Tables])
    set par(leading: 4pt, spacing: 4pt)
    outline(title: none, target: figure.where(kind: table))
  }
  front([Abbreviations], s("abbreviations"))
  if named {
    front([Statement of Contributions], s("contributions"))
    front([List of Published Works], s("published-works"))
  }
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) or (named and has(s("publications"))) {
    show: oni-academic-defaults
    next()
    set heading(numbering: "1.1")
    show heading: set text(weight: "bold")
    show heading: set block(above: pg + 8pt, below: pg, sticky: true)
    show heading.where(level: 1): h => {
      if h.numbering != none and award != "PhD by Published Work" { next() }
      block(width: 100%, below: pg + 10pt, sticky: true, text(size: 20pt, h))
    }
    show heading.where(level: 2): set text(size: 14pt)
    show heading.where(level: 3): set text(size: 12pt)
    show quote.where(block: true): set par(leading: 2pt, spacing: 4pt)
    show figure: set par(first-line-indent: 0pt)
    set figure(gap: 6pt)
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show figure.caption: set text(size: 11pt)
    show figure.caption: set par(leading: 3pt, spacing: 3pt)
    show table.cell: set text(size: 11pt)
    show table.cell: set par(leading: 3pt, spacing: 3pt, justify: false)
    show footnote.entry: set text(size: 10pt)
    show footnote.entry: set par(leading: 2pt, spacing: 2pt)
    if award == "PhD by Published Work" and has(s("body")) { front-title([Critical Appraisal]) }
    if has(s("body")) { s("body") }
    if has(s("bibliography")) {
      next()
      front-title([References])
      render-bib(s("bibliography"), size: size, leading: 3pt, entry-spacing: 6pt)
    }
    if has(s("appendix")) {
      next()
      counter(heading).update(0)
      set heading(numbering: "A.1", supplement: [Appendix])
      s("appendix")
    }
    if named { front([Published Works], s("publications")) }
  }
}
