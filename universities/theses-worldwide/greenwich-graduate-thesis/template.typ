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
  let people = if named { get("authors", d: ()).map(a => a.at("name", default: "")).filter(has) } else { () }
  let award = get("degree", d: "PhD")
  let degree = (
    PhD: "Doctor of Philosophy",
    MPhil: "Master of Philosophy",
    MRes: "Master of Research",
    EdD: "Professional Doctorate in Education",
    DSocSci: "Professional Doctorate in Social Science",
    "MA by Research": "Master of Arts by Research",
    "MSc by Research": "Master of Science by Research",
    "PhD by Published Work": "Doctor of Philosophy by Published Work",
  ).at(award, default: "Doctor of Philosophy")
  let lead = if get("spacing", d: "1.5") == "Double" { 15.6pt } else { 6pt }
  let pgap = lead + 8pt
  set document(title: get("title"), author: people)
  set page(paper: "a4", margin: (left: 40mm, right: 25mm, top: 25mm, bottom: 25mm), numbering: none,
    footer-descent: 6pt, footer: context if counter(page).get().first() > 1 {
      align(center, move(dx: -7.5mm, text(size: 12pt, counter(page).display("1"))))
    })
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, lang: "en", region: "GB", fill: black, top-edge: 12pt, bottom-edge: 0pt)
  set par(justify: false, first-line-indent: 0pt, leading: lead, spacing: pgap)
  let next() = pagebreak(weak: true)
  align(center, {
    set par(leading: 6pt, spacing: 8pt)
    v(1fr)
    if has(get("title")) {
      text(size: 16pt, weight: "bold", get("title"))
      parbreak()
    }
    v(.65fr)
    if people.len() > 0 {
      text(size: 14pt, weight: "bold", people.join(", "))
      parbreak()
    }
    v(.8fr)
    [A thesis submitted in partial fulfilment of the requirements of the University of Greenwich for the Degree of #degree]
    if has(get("discipline")) { linebreak(); get("discipline") }
    if named and has(get("collaborator")) {
      parbreak()
      [Research carried out in collaboration with #get("collaborator")]
    }
    v(1.15fr)
    if has(get("date")) { get("date") }
    v(.2fr)
  })
  let front-title(t, listed: true) = {
    set heading(numbering: none, outlined: listed)
    show heading: h => block(width: 100%, below: lead + 12pt, sticky: true,
      align(center, text(size: 14pt, weight: "bold", h)))
    heading(t)
  }
  let front(t, c) = if has(c) {
    next()
    front-title(t)
    c
  }
  if named and has(s("declaration")) {
    next()
    front-title([DECLARATION])
    s("declaration")
    block(above: 14pt, spacing: 6pt, breakable: false, {
      set par(leading: 5pt, spacing: 6pt)
      if people.len() > 0 { [Student Name: #people.join(", ")]; parbreak() }
      [Student Signature:]
      v(24pt)
      line(length: 48%, stroke: .5pt)
      [Date: #get("declaration_date")]
      parbreak()
      if has(get("supervisor")) { [First Supervisor’s Name: #get("supervisor")]; parbreak() }
      [First Supervisor’s Signature:]
      v(24pt)
      line(length: 48%, stroke: .5pt)
      [Date: #get("declaration_date")]
    })
  }
  if named {
    front([ACKNOWLEDGEMENTS], s("acknowledgements"))
    front([COLLABORATIONS], s("contributions"))
  }
  front([ABSTRACT], s("abstract"))
  context if query(heading.where(outlined: true)).len() > 0 {
    next()
    front-title([CONTENTS], listed: false)
    set par(leading: 4pt, spacing: 4pt)
    show outline.entry.where(level: 1): set text(weight: "bold")
    show outline.entry.where(level: 1): it => block(above: 6pt, below: 0pt, it)
    outline(title: none, target: heading.where(outlined: true))
  }
  context if query(figure.where(kind: table)).len() > 0 {
    next()
    front-title([LIST OF TABLES])
    set par(leading: 4pt, spacing: 4pt)
    outline(title: none, target: figure.where(kind: table))
  }
  context if query(figure.where(kind: image)).len() > 0 {
    next()
    front-title([LIST OF FIGURES])
    set par(leading: 4pt, spacing: 4pt)
    outline(title: none, target: figure.where(kind: image))
  }
  front([ABBREVIATIONS], s("abbreviations"))
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) or (named and has(s("publications"))) {
    next()
    show: oni-academic-defaults
    set heading(numbering: "1.1")
    show heading: set text(weight: "bold")
    show heading: set block(above: pgap + 8pt, below: pgap, sticky: true)
    show heading.where(level: 1): h => {
      if h.numbering != none and award != "PhD by Published Work" { next() }
      block(width: 100%, below: pgap + 8pt, sticky: true, text(size: 16pt, h))
    }
    show heading.where(level: 2): set text(size: 14pt)
    show heading.where(level: 3): set text(size: 12pt)
    show quote.where(block: true): set par(leading: 2pt, spacing: 4pt)
    set figure(gap: 6pt)
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show figure.caption: set text(size: 11pt)
    show figure.caption: set par(leading: 3pt, spacing: 3pt)
    show table.cell: set text(size: 11pt)
    show table.cell: set par(leading: 3pt, spacing: 3pt, justify: false)
    show footnote.entry: set text(size: 11pt)
    show footnote.entry: set par(leading: 2pt, spacing: 2pt)
    if award == "PhD by Published Work" and has(s("body")) { front-title([CRITICAL APPRAISAL]) }
    if has(s("body")) { s("body") }
    if has(s("bibliography")) {
      next()
      front-title([REFERENCES])
      render-bib(s("bibliography"), size: 12pt, leading: 3pt, entry-spacing: 6pt)
    }
    if has(s("appendix")) {
      next()
      counter(heading).update(0)
      set heading(numbering: "A.1", supplement: [Appendix])
      s("appendix")
    }
    if named { front([PUBLISHED WORKS], s("publications")) }
  }
}
