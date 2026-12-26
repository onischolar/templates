#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let selected = meta.at("attachment", default: "draft")
  let grant = meta.at("grant_type", default: "standard")
  let program = meta.at("program", default: "fas")
  let application = meta.at("application_type", default: "new")
  let resubmission = application in ("resubmission", "renewal-resubmission")
  let renewal = application in ("renewal", "renewal-resubmission")
  let previous = meta.at("previous_number", default: "")
  let commodity = meta.at("commodity_topic", default: "")
  let title = meta.at("title", default: "")
  let authors = if meta.at("is_blind", default: false) { () } else { meta.at("authors", default: ()) }
  let src(k) = slots.at(k, default: none)
  let present(k) = src(k) not in (none, "", [], [ ])
  let bib = present("bibliography") or slots.at("bib_manual", default: none) != none or slots.at("bib_entries", default: ()).len() > 0
  let affiliation(a) = {
    let names = a.at("affiliation_list", default: ()).map(u => {
    if u.at("name_en", default: "") != "" { u.name_en } else { u.at("name", default: "") }
    }).filter(x => x != "").dedup()
    if names.len() > 0 { names.join("; ") } else { a.at("affiliation", default: "") }
  }
  let put(k, parent: 1) = if present(k) {
    set heading(offset: parent)
    src(k)
    parbreak()
  }
  let header = (
    draft: "AFRI – Combined working draft",
    summary: "Project Summary",
    narrative: "Project Narrative",
    references: "Bibliography & References Cited",
  ).at(selected, default: "Project Narrative")
  set document(title: title)
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: center + bottom,
    header: if selected == "summary" { none } else { align(center, text(size: 12pt, header)) })
  set text(font: latin-serif, size: 12pt, fill: black, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 3pt, spacing: 6pt, first-line-indent: 0pt, justify: false)
  set heading(numbering: none, outlined: false)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 9pt, below: 4pt, sticky: true)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(weight: "regular", style: "italic")
  show heading.where(level: 5): set text(weight: "regular", style: "italic")
  show heading.where(level: 6): set text(weight: "regular", style: "italic")
  show heading.where(level: 7): set text(weight: "regular", style: "italic")
  show heading.where(level: 8): set text(weight: "regular", style: "italic")
  show link: it => it.body
  set table(align: left + top, inset: (x: 4pt, y: 4pt))
  show table.cell: set text(size: 12pt, hyphenate: true)
  show table.cell: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
  set figure(gap: 6pt)
  show figure: set block(above: 7pt, below: 7pt)
  show figure.caption: set text(size: 12pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show footnote.entry: set text(size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  show footnote.entry: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
  set math.equation(numbering: "(1)")
  let major(name) = heading(numbering: none, level: 1, outlined: false, name)
  let subsection(name, key) = {
    heading(numbering: none, level: 2, outlined: false, name)
    put(key, parent: 2)
  }
  let section(name, key) = {
    major(name)
    put(key)
  }
  let summary = {
    block(width: 100%, stroke: 1.5pt, inset: 9pt, align(center, text(size: 14pt, weight: "bold", [PROJECT SUMMARY])))
    v(4pt)
    grid(columns: (auto, 1fr), column-gutter: 5pt, text(weight: "bold", [Title:]), title)
    let rows = if authors.len() == 0 { (text(weight: "bold", [PD:]), [ ], text(weight: "bold", [Institution:]), [ ]) } else {
      authors.enumerate().map(((i, a)) => (
        text(weight: "bold", if i == 0 { [PD:] } else { [CO-PD:] }),
        a.at("name", default: ""),
        text(weight: "bold", [Institution:]),
        affiliation(a),
      )).flatten()
    }
    table(columns: (auto, 1fr, auto, 1.25fr), align: left + top, inset: (x: 3pt, y: 3pt),
      stroke: (bottom: 0.4pt + luma(180)), ..rows)
    block(width: 100%, stroke: 0.55pt, inset: 5pt, {
      if present("abstract") { src("abstract") }
      else if selected == "summary" and present("body") { src("body") }
      if program == "fas" and commodity != "" {
        parbreak()
        [This proposal is submitted in response to the commodity board topic: #commodity.]
      }
    })
  }
  let narrative = {
    if resubmission or present("previous-review") {
      if previous != "" { [Previous proposal number: #previous]; parbreak() }
      section("Response to Previous Review", "previous-review")
      // The required response is the first page and is excluded from the narrative limit.
      pagebreak(weak: true)
    }
    if title != "" { text(weight: "bold", title); parbreak() }
    if program == "fas" and (renewal or present("progress-report")) { section("Progress Report", "progress-report") }
    section("Introduction", "introduction")
    section("Rationale and Significance", "rationale")
    major("Approach")
    if program == "fas" and grant == "workshop" {
      subsection("Justification for the meeting", "workshop-justification")
      put("body", parent: 2)
      put("objectives", parent: 2)
      put("methods", parent: 2)
      put("timetable", parent: 2)
      subsection("Recent meetings", "previous-meetings")
      subsection("Organising committee and affiliations", "organising-committee")
      subsection("Proposed programme or agenda", "workshop-agenda")
      subsection("Announcement or invitation method", "workshop-announcement")
    } else if program == "fas" and grant == "sabbatical" {
      subsection("Applicant interests and goals", "sabbatical-interests")
      put("body", parent: 2)
      put("objectives", parent: 2)
      put("methods", parent: 2)
      put("timetable", parent: 2)
      subsection("Proposed sabbatical project", "sabbatical-project")
      subsection("Enhancement of capabilities", "sabbatical-capabilities")
      subsection("Future goals and objectives", "sabbatical-future")
    } else {
      subsection("Objectives", "objectives")
      subsection("Methods", "methods")
      put("body", parent: 2)
      subsection("Project Timetable", "timetable")
      if program == "fas" and grant == "equipment" { subsection("Equipment need and use", "equipment-need") }
      if program == "fas" and grant == "seed" { subsection("Future AFRI competitiveness", "seed-competitiveness") }
    }
    if present("additional-project-types") { section("Additional information for specific project and grant types", "additional-project-types") }
    if not meta.at("is_blind", default: false) { put("acknowledgements") }
    put("appendix")
    if present("center-of-excellence") { section("Center of Excellence", "center-of-excellence") }
  }
  let references = {
    if selected == "draft" { major("Bibliography & References Cited") }
    if bib { render-bib(slots.bibliography, size: 12pt, leading: 3pt, entry-spacing: 3pt) }
  }
  if selected == "summary" { summary }
  else if selected == "narrative" { narrative }
  else if selected == "references" { references }
  else {
    if present("abstract") or authors.len() > 0 {
      summary
      pagebreak(weak: true)
    }
    narrative
    if bib { pagebreak(weak: true); references }
  }
}
