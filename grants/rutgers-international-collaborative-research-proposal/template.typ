#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: [])
  let blind = meta.at("is_blind", default: false)
  let team = if blind { () } else { meta.at("authors", default: ()) }
  let title = meta.at("title", default: "")
  let filled(v) = v != none and v != ""
  let affiliations(a) = a.at("affiliation_list", default: ()).map(u => {
    let en = u.at("name_en", default: "")
    if filled(en) { en } else { u.at("name", default: "") }
  }).filter(filled).dedup()
  set document(title: title, author: team.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, header: none, footer: none)
  set text(font: latin-serif, size: 11pt, fill: black, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt, justify: false)
  set table(align: left + top)
  set heading(numbering: none)
  show heading: set text(size: 11pt, weight: "bold")
  show heading: set block(sticky: true, above: 3pt, below: 3pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set block(breakable: true)
  show figure.where(kind: image): it => context {
    let gap = text.size + par.leading
    if it.placement == none { block(above: gap, below: gap, it) }
    else { set place(clearance: calc.max(gap.to-absolute(), place.clearance.to-absolute())); it }
  }
  let narrative(k) = {
    set par(first-line-indent: (amount: 22pt, all: false))
    show heading: set block(above: 10pt)
    s(k)
  }
  let section(t, c) = { heading(level: 1, t); c }
  let subsection(t, c) = { if c != [] {
    heading(level: 2, t)
    set par(first-line-indent: (amount: 22pt, all: false))
    show heading: set block(above: 10pt)
    c
  } }
  block(above: 0pt, below: 10pt, sticky: true, text(size: 14pt, weight: "bold", title))
  section([Statement of Need], narrative("background"))
  section([Specific Project Objectives], narrative("specific-aims"))
  section([Project Design], {
    narrative("body")
    subsection([Timeline and Activities], s("timeline"))
    subsection([Evaluation and Success Measures], s("evaluation"))
  })
  section([Potential for Beneficial Partnership], {
    narrative("partnership")
    for a in team {
      let units = affiliations(a)
      let role = a.at("role", default: "")
      block(above: 0pt, below: 3pt, {
        strong(a.name)
        if units.len() > 0 { [, #units.join("; ")] }
        if filled(role) { [: #role] }
      })
    }
    if not blind { narrative("partner-roles") }
  })
  section([Sustainability Plans], narrative("sustainability"))
  if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    section([References], render-bib(s("bibliography"), size: 11pt, leading: 3pt, entry-spacing: 3pt, hanging-indent: 0.5in))
  }
}
