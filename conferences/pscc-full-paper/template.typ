#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let has(x) = x not in (none, [], [ ], "", ())
  let s(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.affiliation_list.map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let nums(..args) = {
    let n = args.pos()
    numbering(("I.", "A.", "1)", "a)").at(calc.min(n.len(), 4) - 1), n.last())
  }
  let section(k, title) = {
    if has(s(k)) {
      heading(numbering: none, title)
      s(k)
    }
  }
  set document(title: meta.title, author: authors.map(a => a.name), keywords: meta.keywords_list)
  let sheet-width = 8.5in
  let sheet-height = 11in
  let text-width = 43 * 12 * 72 / 72.27 * 1pt
  let text-height = 56 * 12 * 72 / 72.27 * 1pt
  let top-margin = 54pt + (9.25in - text-height) / 2
  set page(width: sheet-width, height: sheet-height, margin: (x: (sheet-width - text-width) / 2, top: top-margin, bottom: sheet-height - text-height - top-margin), columns: 2, footer: {
    set text(font: ("Times New Roman",) + latin-serif, size: 9pt)
    set par(first-line-indent: 0pt, leading: 2pt)
    line(length: 100%, stroke: .5pt)
    v(4pt)
    grid(columns: (1fr, auto, 1fr), column-gutter: 6pt, align: (left, center, right), [#meta.at("conference_edition", default: "") Power Systems Computation Conference], [PSCC #meta.at("conference_year", default: "")], meta.at("conference_venue", default: ""))
  })
  set columns(gutter: 12 * 72 / 72.27 * 1pt)
  set text(font: ("Times New Roman",) + latin-serif, size: 10pt, lang: "en", top-edge: .85em, bottom-edge: -.15em)
  set par(first-line-indent: (amount: 10pt, all: true), justify: true, leading: 2pt, spacing: 2pt)
  set heading(numbering: nums)
  show heading: set text(size: 10pt, weight: "regular")
  show heading: set block(width: 100%, above: 8pt, below: 3pt, sticky: true)
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 1): h => align(center, smallcaps(h))
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(style: "italic")
  set math.equation(numbering: "(1)")
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.where(kind: image): set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure(supplement: [TABLE], numbering: "I")
  show figure.where(kind: table): set figure.caption(position: top, separator: linebreak())
  show figure.caption: set text(size: 8pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
  show figure.caption.where(kind: table): set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set figure(gap: 5pt)
  show table: set text(size: 8pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  set table(inset: (x: 3pt, y: 3pt), align: left + top)
  show footnote.entry: set text(size: 8pt)
  show footnote.entry: set par(first-line-indent: (amount: 10pt, all: true), leading: 1.2pt, spacing: 1.2pt)
  place(top, scope: "parent", float: true, clearance: 14pt, block(width: 100%)[
    #set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
    #block(width: 100%, below: 12pt, align(center, text(size: 24pt, meta.title)))
    #if authors.len() > 0 {
      let row(a) = align(center)[
        #text(size: 11pt, a.name)
        #for u in units(a) { linebreak(); text(size: 10pt, style: "italic", u) }
        #if has(a.at("email", default: "")) { linebreak(); text(size: 10pt, a.email) }
      ]
      grid(columns: (1fr,) * calc.min(3, authors.len()), gutter: 9pt, row-gutter: 8pt, ..authors.map(row))
    }
  ])
  if has(s("abstract")) {
    block(width: 100%, below: 6pt, text(size: 9pt, weight: "bold", [#emph[Abstract]—#s("abstract")]))
  }
  if meta.keywords_list.len() > 0 {
    block(width: 100%, below: 6pt, text(size: 9pt, weight: "bold", [#emph[Index Terms]—#meta.keywords_list.sorted(key: lower).join(", ")]))
  }
  s("body")
  if has(s("appendix")) {
    counter(heading).update(0)
    {
      set heading(numbering: "A.1", supplement: [Appendix])
      show heading.where(level: 1): h => context align(center, smallcaps([Appendix #numbering("A", counter(heading).at(h.location()).first()) — #h.body]))
      s("appendix")
    }
  }
  section("figures", [Figures])
  section("tables", [Tables])
  if named and (has(s("acknowledgements")) or has(s("funding")) or has(s("author-note"))) or has(s("ai-use")) {
    heading(numbering: none)[Acknowledgment]
    if named {
      if has(s("funding")) { s("funding"); parbreak() }
      if has(s("author-note")) { s("author-note"); parbreak() }
      if has(s("acknowledgements")) { s("acknowledgements"); parbreak() }
    }
    if has(s("ai-use")) { s("ai-use") }
  }
  if has(s("bibliography")) {
    heading(numbering: none)[References]
    render-bib(s("bibliography"), size: 8pt, leading: 2pt, entry-spacing: 2pt)
  }
}
