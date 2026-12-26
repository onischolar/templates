#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let mode = meta.at("export_part", default: "all")
  let title = meta.at("title", default: "")
  let acronym = meta.at("acronym", default: "")
  let expertise = meta.at("expertise", default: "")
  let keywords = meta.at("keywords", default: "")
  let src(k) = slots.at(k, default: none)
  let has(k) = src(k) not in (none, "", [], [ ])
  let bib = has("bibliography") or slots.at("bib_manual", default: none) != none or slots.at("bib_entries", default: ()).len() > 0
  let put(k, parent: 2) = if has(k) {
    set heading(offset: parent)
    src(k)
    parbreak()
  }
  set document(title: title)
  set page(paper: "a4", margin: 20mm, numbering: "1", number-align: center + bottom)
  set text(font: latin-sans, size: 11pt, fill: black, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 3pt, spacing: 6pt, first-line-indent: 0pt, justify: false)
  set heading(numbering: none, outlined: false)
  show heading: set text(size: 11pt, weight: "bold")
  show heading: set block(above: 9pt, below: 4pt, sticky: true)
  show heading.where(level: 1): set text(size: 12pt, weight: "bold")
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(weight: "regular", style: "italic")
  show heading.where(level: 5): set text(weight: "regular", style: "italic")
  show heading.where(level: 6): set text(weight: "regular", style: "italic")
  show heading.where(level: 7): set text(weight: "regular", style: "italic")
  show heading.where(level: 8): set text(weight: "regular", style: "italic")
  set table(align: left + top, inset: (x: 4pt, y: 4pt))
  show table.cell: set text(size: 11pt, hyphenate: true)
  show table.cell: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
  set figure(gap: 6pt)
  show figure: set block(above: 7pt, below: 7pt)
  show figure.caption: set text(size: 11pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show footnote.entry: set text(size: 10pt, top-edge: 1em, bottom-edge: 0pt)
  show footnote.entry: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
  set math.equation(numbering: "(1)")
  let group(name) = heading(level: 1, name)
  let item(name, key) = {
    heading(level: 2, name)
    put(key)
  }
  let features = {
    group("General Features")
    if title != "" { text(weight: "bold", [Title: ]); title; parbreak() }
    if acronym != "" { text(weight: "bold", [Acronym: ]); acronym; parbreak() }
    if has("abstract") {
      heading(level: 2, "Summary")
      put("abstract", parent: 2)
    }
    if expertise != "" { text(weight: "bold", [Key expertise needed for evaluation: ]); expertise; parbreak() }
    if keywords.len() > 0 { text(weight: "bold", [Keywords: ]); keywords; parbreak() }
  }
  let technical = {
    group("1. EXCELLENCE IN S&T AND NETWORKING")
    item("A. Main challenge", "challenge")
    put("body")
    item("B. Objectives", "objectives")
    item("C. State-of-the-art", "state-of-art")
    item("D. Rationale for choosing networking to address the main challenge", "networking-rationale")
    item("E. Critical mass of the network", "critical-mass")
    group("2. IMPACT")
    item("A. Impact related to objectives", "impact")
    item("B. Involvement of stakeholders", "stakeholders")
    item("C. Communication, dissemination and valorisation", "communication")
    group("3. IMPLEMENTATION")
    item("A. Action Structure", "action-structure")
    item("B. Work plan (tasks, activities and timeframe)", "work-plan")
    item("C. Deliverables", "deliverables")
    item("D. Gantt chart", "gantt")
  }
  let refs = {
    group("References")
    if bib { render-bib(slots.bibliography, size: 11pt, leading: 3pt, entry-spacing: 3pt) }
  }
  if mode == "features" { features }
  else if mode == "technical" { technical }
  else if mode == "references" { refs }
  else {
    features
    pagebreak(weak: true)
    technical
    if bib {
      pagebreak(weak: true)
      refs
    }
  }
}
