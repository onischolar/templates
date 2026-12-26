#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let m(k, fallback: "") = meta.at(k, default: fallback)
  let s(k) = slots.at(k, default: [])
  let has(k) = s(k) not in ([], none)
  let blind = m("is_blind", fallback: false)
  let people = if blind { () } else { m("authors", fallback: ()) }
  let title = m("title")
  let program = if m("program") == "ssg" { [Surgical Seed Grant Proposal] } else { [Big Data Grant Proposal] }
  let units(a) = a.at("affiliation_list", default: ()).map(u => {
    let en = u.at("name_en", default: "")
    if en not in ("", none) { en } else { u.at("name", default: "") }
  }).filter(u => u not in ("", none)).dedup()
  set document(title: title, author: people.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: none, footer: context align(right, text(
    font: latin-sans, size: 9pt, [#counter(page).display("1") / #counter(page).final().first()],
  )))
  set text(font: latin-sans, size: 11pt, fill: black, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set align(left)
  set par(justify: false, first-line-indent: 0pt, leading: 1.75pt, spacing: 1.75pt)
  set heading(numbering: none)
  show heading: set text(size: 11pt, weight: "bold")
  show heading: set block(sticky: true, above: 6.75pt, below: 1.75pt)
  show heading.where(level: 2): set text(weight: "regular")
  set table(align: left + top)
  show table.cell: set par(first-line-indent: 0pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set block(breakable: true)
  show figure.where(kind: image): it => context {
    let line = text.size + par.leading
    if it.placement == none { block(above: line, below: line, it) }
    else { set place(clearance: calc.max(line.to-absolute(), place.clearance.to-absolute())); it }
  }
  show figure.caption: c => block(width: 100%, sticky: c.kind == table, above: 1.75pt, below: 1.75pt, align(left, c))
  let prose(c) = {
    set par(spacing: 6.75pt)
    show figure.caption: set par(spacing: 1.75pt)
    show table.cell: set par(spacing: 1.75pt)
    show footnote.entry: set par(spacing: 1.75pt)
    c
  }
  let section(h, k) = if has(k) { heading(h); prose(s(k)) }
  block(width: 100%, sticky: true, below: 12pt, text(size: 14pt, weight: "bold", [Department of Surgery: #program]))
  heading[Research Program Title:]
  title
  section([Plain Language Abstract:], "abstract")
  section([Background and rationale:], "background")
  section([Overall aim and hypothesis of proposal:], "overall-aim")
  section([Specific objectives:], "objectives")
  section([Methodology overview:], "body")
  section([Timeline/milestones:], "timeline")
  if people.len() > 0 or (not blind and has("team")) {
    heading[Team:]
    for a in people {
      let f = units(a)
      [#a.name#if f.len() > 0 { [ (#f.join("; "))] }]
      parbreak()
    }
    if not blind and has("team") { prose(s("team")) }
  }
  section([Relevance and impact:], "impact")
  section([Dissemination:], "dissemination")
  section([Additional program funding:], "additional-funding")
  section([Budget:], "budget")
  if has("bibliography") and (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    heading[References:]
    render-bib(s("bibliography"), size: 11pt, leading: 1.75pt, entry-spacing: 1.75pt, hanging-indent: 0.5in)
  }
}
