#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, d) = meta.at(k, default: d)
  let part(k) = slots.at(k, default: [])
  let present(k) = part(k) not in (none, [])
  let blind = get("is_blind", false)
  let team = if blind { () } else { get("authors", ()) }
  let title = get("title", "")
  let affiliations(a) = a.at("affiliation_list", default: ()).map(u => {
    let en = u.at("name_en", default: "")
    if en in (none, "") { u.at("name", default: "") } else { en }
  }).filter(u => u not in (none, "")).dedup()
  let gap = 1.65pt
  set document(title: title, author: team.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: none, header: none, footer: none)
  set text(font: latin-serif, size: 11pt, lang: "en", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: gap, spacing: gap, first-line-indent: 0pt, justify: false)
  set heading(numbering: none)
  show heading: set text(size: 11pt, weight: "bold")
  show heading: set block(above: gap, below: gap, sticky: true)
  show heading.where(level: 3): set text(style: "italic")
  show table: set par(first-line-indent: 0pt)
  set table(align: left + top)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set block(breakable: true)
  show figure.caption.where(kind: table): it => block(width: 100%, sticky: true, align(center, it))
  show figure.where(kind: image): it => context {
    let gap = text.size + par.leading
    if it.placement == none { block(above: gap, below: gap, it) }
    else { set place(clearance: calc.max(gap.to-absolute(), place.clearance.to-absolute())); it }
  }
  let narrative(key) = {
    set par(first-line-indent: (amount: 22pt, all: false))
    show heading: set block(above: gap + 6.3pt)
    part(key)
  }
  let section(label, key) = if present(key) { heading(level: 2, label); narrative(key) }
  heading(level: 1, title)
  if team.len() > 0 or (not blind and present("project-team")) {
    heading(level: 2)[Key Project Personnel]
    for a in team {
      let units = affiliations(a)
      block(above: gap, below: gap, [#a.name#if units.len() > 0 { [ · #units.join("; ")] }])
    }
    if present("project-team") { narrative("project-team") }
  }
  section([Project Abstract], "abstract")
  section([Background and Problem Statement], "background")
  section([Proposed Innovation and Hypothesis], "innovation")
  section([Research Plan and Timeline], "body")
  section([Intellectual Contributions and Broader Impact], "broader-impact")
  section([Ethical and Societal Risks], "ethical-risks")
  section([Accelerator Studio Support], "studio-support")
  section([Budget Narrative], "budget-justification")
  if present("bibliography") and (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    heading(level: 2)[References]
    render-bib(part("bibliography"), size: 11pt, leading: gap, entry-spacing: gap, hanging-indent: 0.25in)
  }
}
