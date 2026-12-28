#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(continued: (none, [(continued)#v(4pt)], [(continued)#v(4pt)]), repeat-caption: true)
  show: oni-figures
  let filled(c) = c not in (none, "", [], [ ], ())
  let g(k, d: "") = {
    let v = meta.at(k, default: d)
    if v == none { d } else { v }
  }
  let s(k) = slots.at(k, default: none)
  let named = not g("is_blind", d: false)
  let names = if named { g("authors", d: ()).map(a => a.at("name", default: "")).filter(filled) } else { () }
  let award = g("degree", d: "PhD")
  let professional = award == "Professional Doctorate"
  let full = if award == "MPhil" { "Master of Philosophy" } else if professional { if filled(g("professional_award")) { g("professional_award") } else { "Professional Doctorate" } } else { "Doctor of Philosophy" }
  let short = if professional and filled(g("professional_short")) { g("professional_short") } else { award }
  let kind = if professional and g("work_type", d: "thesis") == "portfolio" { "portfolio" } else { "thesis" }
  let face = if g("font", d: "arial") == "serif" { ("Times New Roman",) + latin-serif } else { ("Arial",) + latin-sans }
  let size = int(g("size", d: "12")) * 1pt
  let pitch = if g("spacing", d: "double") == "double" { 2.3 * size } else { 1.725 * size }
  let lead = pitch - size
  let pg = lead + 6pt
  let date = (g("month"), g("year")).filter(filled).join(" ")
  let cover-name = if named and filled(g("cover_name")) { g("cover_name") } else { names.join(", ") }
  set document(title: g("title"), author: names)
  set page(paper: "a4", margin: 20mm, numbering: none)
  set text(font: face, size: 24pt, fill: black, lang: "en", region: "GB", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 10pt, spacing: 10pt, justify: false, first-line-indent: 0pt)
  let jump() = pagebreak(weak: true)
  align(center, {
    v(0.85fr)
    if filled(g("title")) { text(weight: "bold", g("title")); parbreak() }
    v(1.05fr)
    if filled(cover-name) { cover-name; parbreak() }
    v(1.2fr)
    short
    parbreak()
    v(0.2fr)
    if filled(g("year")) { g("year") }
    v(1.1fr)
  })
  jump()
  align(center, {
    v(0.2fr)
    if filled(g("title")) { text(weight: "bold", g("title")); parbreak() }
    v(0.65fr)
    if names.len() > 0 {
      names.join(", ")
      if filled(g("qualifications")) { linebreak(); g("qualifications") }
      parbreak()
    }
    v(0.65fr)
    [A #kind submitted in partial fulfilment of the requirements of the University of Northumbria at Newcastle for the degree of]
    parbreak()
    full
    v(0.65fr)
    if filled(g("school")) { [Research undertaken in the]; linebreak(); g("school"); parbreak() }
    if filled(g("collaboration")) { [and in collaboration with]; linebreak(); g("collaboration"); parbreak() }
    v(0.4fr)
    if filled(date) { date }
    v(0.2fr)
  })
  jump()
  // Count and print the abstract as page 1, consistent with the official MPhil sample.
  counter(page).update(1)
  set page(margin: (left: 40mm, right: 25mm, top: 25mm, bottom: 25mm), numbering: "1", number-align: bottom + center)
  set text(size: size)
  set par(leading: lead, spacing: pg, justify: false)
  let front-heading(c, listed: true, centered: false) = {
    set heading(numbering: none, outlined: listed)
    show heading: h => block(width: 100%, below: pg, sticky: true, align(if centered { center } else { left }, text(size: size + 2pt, weight: "bold", h)))
    heading(c)
  }
  let front(c, content, listed: true) = if filled(content) {
    jump()
    front-heading(c, listed: listed)
    content
  }
  front([Abstract], s("abstract"))
  context if query(heading.where(outlined: true)).len() > 0 {
    jump()
    front-heading([Table of Contents], listed: false)
    set par(leading: 4pt, spacing: 4pt)
    outline(title: none, target: heading.where(outlined: true))
  }
  context if query(figure.where(kind: table)).len() > 0 {
    jump()
    front-heading([List of Tables])
    set par(leading: 4pt, spacing: 4pt)
    outline(title: none, target: figure.where(kind: table))
  }
  context if query(figure.where(kind: image)).len() > 0 {
    jump()
    front-heading([List of Figures])
    set par(leading: 4pt, spacing: 4pt)
    outline(title: none, target: figure.where(kind: image))
  }
  front([List of Accompanying Material], s("accompanying-material"))
  front([Preface], s("preface"))
  if named { front([Acknowledgements], s("acknowledgements")) }
  if named and (filled(s("declaration")) or filled(g("word_count"))) {
    jump()
    front-heading([Declaration], centered: true)
    if filled(s("declaration")) { s("declaration"); parbreak() }
    if filled(g("word_count")) {
      v(12pt)
      strong([Word count: #g("word_count") words])
      parbreak()
    }
    if names.len() > 0 { v(12pt); [Name: #names.join(", ")]; parbreak() }
    if filled(g("declaration_date")) { v(12pt); [Date: #g("declaration_date")] }
  }
  front([Abbreviations], s("abbreviations"))
  if filled(s("body")) or filled(s("appendix")) or filled(s("bibliography")) or filled(s("glossary")) or filled(s("index")) {
    jump()
    set heading(numbering: "1.1")
    show heading: set block(above: pg + 8pt, below: pg, sticky: true)
    show heading: set text(weight: "bold")
    show heading: set par(first-line-indent: 0pt)
    show heading.where(level: 1): h => {
      if h.numbering != none { jump() }
      block(width: 100%, below: pg, sticky: true, text(size: size + 3pt, h))
    }
    show heading.where(level: 3): set text(style: "italic")
    show quote.where(block: true): set par(leading: 0.15 * size, spacing: 0.15 * size, first-line-indent: 0pt)
    show figure: set par(first-line-indent: 0pt)
    set figure(gap: 6pt)
    set figure.caption(separator: [. ])
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show figure.caption: set text(size: size - 1pt)
    show figure.caption: set par(leading: 2pt, spacing: 2pt, first-line-indent: 0pt)
    show table.cell: set text(size: size - 1pt)
    show table.cell: set par(leading: 2pt, spacing: 2pt, first-line-indent: 0pt, justify: false)
    show footnote.entry: set text(size: 10pt)
    show footnote.entry: set par(leading: 1.5pt, spacing: 2pt, first-line-indent: 0pt)
    if filled(s("body")) { s("body") }
    if filled(s("appendix")) {
      jump()
      counter(heading).update(0)
      set heading(numbering: "A.1", supplement: [Appendix])
      s("appendix")
    }
    front([Glossary], s("glossary"))
    if filled(s("bibliography")) {
      jump()
      front-heading([References])
      render-bib(s("bibliography"), size: size, leading: 2pt, entry-spacing: 6pt)
    }
    front([Bibliography], s("further-reading"))
    front([Index], s("index"))
  }
}
