#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: [])
  let blind = meta.at("is_blind", default: false)
  let team = if blind { () } else { meta.at("authors", default: ()) }
  let title = meta.at("title", default: "")
  let filled(x) = x != none and x != ""
  let units(a) = a.at("affiliation_list", default: ()).map(u => {
    let en = u.at("name_en", default: "")
    if filled(en) { en } else { u.at("name", default: "") }
  }).filter(filled).dedup()
  set document(title: title, author: team.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, header: none, numbering: "1", number-align: center + bottom)
  set text(font: latin-serif, size: 11pt, fill: black, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 3pt, spacing: 8.5pt, first-line-indent: 0pt, justify: false)
  set table(align: left + top)
  set heading(numbering: none)
  show heading: set text(size: 11pt, weight: "bold")
  show heading: set block(above: 8.5pt, below: 3pt, sticky: true)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set block(breakable: true)
  show figure.where(kind: image): it => context {
    let gap = text.size + par.leading
    if it.placement == none { block(above: gap, below: gap, it) }
    else { set place(clearance: calc.max(gap.to-absolute(), place.clearance.to-absolute())); it }
  }
  let sec(t, c) = { heading(level: 1, t); c }
  block(above: 0pt, below: 9pt, sticky: true, text(size: 14pt, weight: "bold", title))
  sec([Area of Inquiry and Rationale], { s("abstract"); s("background") })
  sec([Alignment with Oregon State Priorities], s("institutional-priorities"))
  sec([Communities, Stakeholders, and Partners], s("stakeholder-engagement"))
  sec([Research Team, Roles, and Expertise], {
    for a in team {
      let orgs = units(a)
      let rank = a.at("title", default: "")
      let role = a.at("role", default: "")
      block(above: 0pt, below: 3pt, {
        strong(a.name)
        if filled(rank) { [, #rank] }
        if orgs.len() > 0 { [, #orgs.join("; ")] }
        if filled(role) { [: #role] }
      })
    }
    if not blind { s("team-details") }
  })
  sec([Project Management and Inclusive Collaboration], s("body"))
  sec([One-Year Work Plan and Timeline], s("timeline"))
  sec([Outcomes, Metrics, and Deliverables], s("outcomes"))
  if s("future-funding") != [] { sec([Future Funding Opportunities], s("future-funding")) }
  sec([Prior Work and Readiness], s("prior-work"))
  sec([Long-Term Trajectory], s("long-term-trajectory"))
  if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    sec([References], render-bib(s("bibliography"), size: 11pt, leading: 3pt, entry-spacing: 3pt, hanging-indent: .5in))
  }
}
