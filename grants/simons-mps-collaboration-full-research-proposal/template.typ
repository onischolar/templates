#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: [])
  let blind = meta.at("is_blind", default: false)
  let authors = if blind { () } else { meta.at("authors", default: ()) }
  let title = meta.at("title", default: "")
  let filled(x) = x != none and x != ""
  let units(a) = a.at("affiliation_list", default: ()).map(u => {
    let en = u.at("name_en", default: "")
    if filled(en) { en } else { u.at("name", default: "") }
  }).filter(filled).dedup()
  set document(title: title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 0.75in, header: none, numbering: "1", number-align: center + bottom)
  set text(font: latin-serif, size: 11pt, fill: black, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 2pt, spacing: 2pt, first-line-indent: 0pt, justify: false)
  show raw:set text(size:11pt)
  show footnote.entry:set text(size:11pt)
  set table(align: left + top)
  set heading(numbering: none)
  show heading: set text(size: 11pt, weight: "bold")
  show heading: set block(above: 2pt, below: 2pt, sticky: true)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set block(breakable: true)
  show figure.where(kind: image): it => context {
    let gap = text.size + par.leading
    if it.placement == none { block(above: gap, below: gap, it) }
    else { set place(clearance: calc.max(gap.to-absolute(), place.clearance.to-absolute())); it }
  }
  let narrative(k) = {
    set par(first-line-indent: (amount: 22pt, all: false))
    show heading: set block(above: 8.5pt)
    s(k)
  }
  let sec(t, c) = { heading(level: 1, t); c }
  block(above: 0pt, below: 9pt, sticky: true, text(size: 14pt, weight: "bold", title))
  sec([Scientific Questions and Research Goals], { narrative("abstract"); narrative("specific-aims") })
  sec([Relevant Prior Work], {
    narrative("background")
    if not blind {
      for a in authors {
        let orgs = units(a)
        let role = a.at("role", default: "")
        block(above: 0pt, below: 2pt, {
          strong(a.name)
          if orgs.len() > 0 { [, #orgs.join("; ")] }
          if filled(role) { [: #role] }
        })
      }
      narrative("team-contributions")
    }
  })
  sec([Planned Research], narrative("body"))
  if s("preliminary-results") != [] { sec([Preliminary Results], narrative("preliminary-results")) }
  sec([Coordination Across Investigators], narrative("coordination"))
  if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    sec([References], render-bib(s("bibliography"), size: 11pt, leading: 2pt, entry-spacing: 2pt, hanging-indent: .5in))
  }
}
