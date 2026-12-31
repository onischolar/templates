#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let mode = meta.at("document_mode", default: "preview")
  let named = mode == "preview" and not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.affiliation_list.map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let orgs = authors.map(units).flatten().dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in)
  set text(font: latin-sans, lang: "en", region: "US", size: 11pt)
  set par(first-line-indent: 0pt, justify: false, leading: 3.8pt, spacing: 6pt)
  set heading(numbering: none)
  show heading: set text(size: 11pt, weight: "bold")
  show heading: set block(above: 9pt, below: 5pt, sticky: true)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(weight: "regular", style: "italic")
  set figure(gap: 5pt)
  show figure: set block(above: 8pt, below: 8pt)
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.caption: set text(size: 10pt)
  show figure.caption.where(position: top): set block(sticky: true, below: 4pt)
  set table(align: left + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set par(leading: 3pt, justify: false, first-line-indent: 0pt)
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(leading: 2pt, first-line-indent: 0pt)
  set math.equation(numbering: "(1)")
  if mode == "preview" and has(meta.title) {
    block(width: 100%, below: 7pt, sticky: true, text(size: 13pt, weight: "bold", upper(meta.title)))
  }
  if authors.len() > 0 {
    block(width: 100%, below: 5pt, {
      authors.map(a => {
        let marks = units(a).map(u => str(orgs.position(v => v == u) + 1)).join(",")
        [#a.name#if has(marks) { super(marks) }]
      }).join([, ])
    })
  }
  if orgs.len() > 0 {
    block(width: 100%, below: 9pt, text(size: 10pt, orgs.enumerate().map(((i,u)) => [#super(str(i + 1)) #u]).join([; ])))
  }
  let sections = (
    (("abstract-background", "abstract-objective"), [INTRODUCTION]),
    (("abstract-methods",), [METHODS AND PROCEDURES]),
    (("abstract-results",), [RESULTS]),
    (("abstract-conclusion", "abstract-conclusions"), [CONCLUSION(S)]),
  )
  if has(s("abstract")) { s("abstract"); parbreak() }
  for (keys, title) in sections {
    if keys.any(k => has(s(k))) {
      heading(numbering: none, outlined: false, title)
      for k in keys {
        if has(s(k)) { s(k); parbreak() }
      }
    }
  }
  if has(s("body")) { s("body"); parbreak() }
  for k in ("figures", "tables", "ai-disclosure") {
    if has(s(k)) { s(k); parbreak() }
  }
  if has(s("bibliography")) or has(s("bib_manual")) {
    heading(numbering: none, outlined: false)[References]
    if has(s("bibliography")) { render-bib(s("bibliography"), size: 10pt, leading: 3pt, entry-spacing: 4pt) }
    else { s("bib_manual") }
  }
  let appendix-present = ("appendix", "supplementary").any(k => has(s(k)))
  if mode == "preview" {
    if appendix-present {
      pagebreak(weak: true)
      heading(numbering: none)[Additional material (not part of the submission abstract)]
      if has(s("appendix")) { s("appendix") }
      if has(s("supplementary")) { s("supplementary") }
    }
    if named and has(s("acknowledgements")) { heading(numbering: none)[Acknowledgements]; s("acknowledgements") }
  } else if appendix-present {
    block(width: 100%, above: 8pt, [Additional material is outside the 400-word scientific-session abstract. Choose Export mode → Full preview to review it before preparing the separate complete manuscript.])
  }
}
