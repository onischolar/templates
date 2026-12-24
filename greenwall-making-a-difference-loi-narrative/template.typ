#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: [])
  let blind = meta.at("is_blind", default: false)
  let authors = if blind { () } else { meta.at("authors", default: ()) }
  let title = meta.at("title", default: "")
  let is-set(v) = v != none and v != ""
  let units(a) = a.at("affiliation_list", default: ()).map(u => {
    let en = u.at("name_en", default: "")
    if is-set(en) { en } else { u.at("name", default: "") }
  }).filter(is-set).dedup()
  set document(title: title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, header: none, footer: none)
  set text(font: latin-serif, size: 12pt, lang: "en", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 1.8pt, spacing: 1.8pt, first-line-indent: 0pt, justify: false)
  show raw: set text(size: 12pt)
  show footnote.entry: set text(size: 12pt)
  set table(align: left + top)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 1.8pt, below: 1.8pt, sticky: true)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set block(breakable: true)
  show figure.where(kind: image): it => context {
    let gap = text.size + par.leading
    if it.placement == none { block(above: gap, below: gap, it) }
    else { set place(clearance: calc.max(gap.to-absolute(), place.clearance.to-absolute())); it }
  }
  let sec(t, c) = { heading(level: 1, t); c }
  block(above: 0pt, below: 8pt, sticky: true, text(size: 14pt, weight: "bold", title))
  sec([Bioethics problem], s("background"))
  sec([Aims/research questions], s("specific-aims"))
  sec([Methods], s("body"))
  sec([Dissemination], s("dissemination"))
  sec([Innovation and impact], s("innovation-impact"))
  sec([Foundation's vision and mission], s("foundation-mission"))
  sec([Research team], {
    if not blind {
      for a in authors {
        let orgs = units(a)
        let role = a.at("role", default: "")
        let rank = a.at("title", default: "")
        block(above: 0pt, below: 1.8pt, {
          strong(a.name)
          if is-set(rank) { [, #rank] }
          if orgs.len() > 0 { [, #orgs.join("; ")] }
          if is-set(role) { [: #role] }
        })
      }
      s("team-details")
    }
  })
  if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    pagebreak(weak: true)
    sec([References], render-bib(s("bibliography"), size: 12pt, leading: 1.8pt, entry-spacing: 1.8pt, hanging-indent: .5in))
  }
}
