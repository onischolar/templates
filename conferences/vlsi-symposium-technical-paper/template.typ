#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], [ ])
  let authors = if meta.is_blind { () } else { meta.authors }
  let affiliations(a) = a.at("affiliation_list", default: ()).map(u => if u.at("name_en", default: "") != "" { u.name_en } else { u.name }).filter(u => u != "").dedup()
  let units = authors.map(affiliations).flatten().dedup()
  let marks(a) = affiliations(a).map(u => str(units.position(x => x == u) + 1)).join(",")
  let sec(k, title, lev: 1) = {
    if has(s(k)) {
      heading(level: lev, numbering: none, outlined: false, title)
      s(k)
    }
  }
  let bib(size: 10pt, lead: 3pt) = {
    if has(s("bibliography")) {
      heading(level: 1, numbering: none, outlined: false)[References]
      render-bib(s("bibliography"), size: size, leading: lead, entry-spacing: lead, hanging-indent: 12pt)
    }
  }

  let a4 = g("paper", d: "a4") == "a4"
  let margins = if a4 { (top: 20mm, bottom: 25mm, left: 14mm, right: 15mm) } else { (top: 10mm, bottom: 17.4mm, left: 17mm, right: 17.9mm) }
  set document(title: if has(meta.title) { meta.title } else { "VLSI paper" }, author: authors.map(a => a.name))
  set page(paper: if a4 { "a4" } else { "us-letter" }, margin: margins, columns: 2, numbering: none, header: none, footer: none)
  set columns(gutter: 5mm)

  set text(font: ("Times New Roman",) + latin-serif, lang: "en", size: 10pt, top-edge: 0.8em, bottom-edge: -0.2em, hyphenate: true)
  set par(justify: true, leading: 2pt, spacing: 2pt, first-line-indent: (amount: 10pt, all: true))
  let nums(..args) = {
    let n = args.pos()
    if n.len() == 1 { numbering("I.", n.last()) }
    else if n.len() == 2 { numbering("A.", n.last()) }
    else if n.len() == 3 { numbering("1)", n.last()) }
    else { numbering("a)", n.last()) }
  }
  set heading(numbering: nums)
  show heading: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
  show heading: set block(above: 7pt, below: 4pt, sticky: true)
  show heading: set text(size: 10pt, weight: "regular")
  show heading.where(level: 1): smallcaps
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(style: "italic")
  set math.equation(numbering: "(1)")
  set figure(gap: 4pt)
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.where(kind: table): set figure(supplement: [TABLE], numbering: "I")
  show figure.where(kind: table): set figure.caption(position: bottom)
  set figure.caption(separator: [. ])
  show figure.caption: set text(size: 8pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
  show figure.caption: set align(left)
  show table: set text(size: 8pt)
  set table(inset: (x: 3pt, y: 4pt))
  show table: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  show footnote.entry: set text(size: 8pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)

  set heading(numbering: none)
  show heading.where(level: 1): set text(size: 10pt, weight: "bold")
  show heading.where(level: 2): set text(size: 10pt, style: "italic")
  show heading: set block(above: 5pt, below: 3pt, sticky: true)
  show heading.where(level: 3): set text(size: 10pt, style: "italic")
  show heading.where(level: 4): set text(size: 9pt, style: "italic")
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 9pt)
  show figure.caption.where(position: top): set block(sticky: true)
  show table: set text(size: 9pt)
  if has(meta.title) or authors.len() > 0 {
    place(top + center, scope: "parent", float: true, block(width: 100%, below: 6pt, {
      set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
      if has(meta.title) { block(width: 100%, below: 3pt, align(center, text(size: 14pt, weight: "bold", meta.title))) }
      if authors.len() > 0 {
        block(width: 100%, below: 3pt, align(center, text(size: 12pt, authors.map(a => a.name).join(", "))))
        for u in units { block(width: 100%, below: 2pt, align(center, text(size: 10pt, u))) }
      }
    }))
  }
  sec("abstract", [Abstract])
  if meta.keywords_list.len() > 0 { block(above: 2pt, below: 3pt, [*Keywords:* #meta.keywords_list.join(", ")]) }
  s("body")
  if not meta.is_blind { sec("acknowledgements", [Acknowledgements]); sec("funding", [Funding]) }
  if not g("references_in_panel", d: false) { bib(size: 9pt, lead: 1pt) }
  if has(s("appendix")) { s("appendix") }
  let keys = range(1, 13).map(i => "figure-pane-" + str(i))

  let filled(k) = has(s(k))
  let panel(k, h) = layout(size => {
    let v = s(k)
    let measured = measure(v, width: size.width).height
    block(width: 100%, height: calc.max(h, measured), breakable: false, align(top + left, v))
  })
  let panel-grid(keys, h) = {
    grid(
      columns: (1fr, 1fr),
      rows: auto,
      stroke: 0.5pt,
      inset: 4pt,
      align: left + top,
      ..keys.map(k => panel(k, h)),
    )
  }

  if keys.any(k => filled(k)) or g("references_in_panel", d: false) {
    pagebreak(weak: true)
    set page(paper: if a4 { "a4" } else { "us-letter" }, margin: margins, columns: 1, numbering: none, header: none, footer: none)
    set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
    // The 714pt tall official area is divided into three 238pt rows.
    panel-grid(keys.slice(0, 6), 229pt)
    pagebreak()
    if g("references_in_panel", d: false) {
      grid(columns: (1fr, 1fr), rows: auto, stroke: .5pt, inset: 4pt, align: left + top,
        ..keys.slice(6, 11).map(k => panel(k, 229pt)),
        layout(size => {
          let contents = [#s(keys.at(11))#bib(size: 9pt, lead: 1pt)]
          block(width: 100%, height: calc.max(229pt, measure(contents, width: size.width).height), contents)
        }),
      )
    } else { panel-grid(keys.slice(6), 229pt) }
  }
}
