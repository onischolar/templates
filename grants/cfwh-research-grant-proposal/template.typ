#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let field(k, d: "") = meta.at(k, default: d)
  let text-slot(k) = slots.at(k, default: [])
  let valid(x) = x not in ("", [], none)
  let french = field("proposal_language", d: "en") == "fr"
  let local(en, fr) = if french { fr } else { en }
  let title = field("title")
  let team = if field("is_blind", d: false) { () } else { field("authors", d: ()) }
  let units(a) = a.at("affiliation_list", default: ()).map(u => {
    let name = u.at("name", default: "")
    let en = u.at("name_en", default: "")
    if french { if valid(name) { name } else { en } }
    else { if valid(en) { en } else { name } }
  }).filter(valid).dedup()
  set document(title: title, author: team.map(a => a.name))
  set text(font: latin-serif, size: 11pt, fill: black, lang: local("en", "fr"), region: "CA", top-edge: 1em, bottom-edge: 0pt)
  set page(paper: "us-letter", margin: 1in, header: none,
    footer: context align(center, text(size: 10pt, counter(page).display("1"))))
  set par(first-line-indent: 0pt, justify: false, leading: 3pt, spacing: 8.5pt)
  set heading(numbering: none)
  show heading: set text(size: 11pt, weight: "bold")
  show heading: set block(above: 8.5pt, below: 3pt, sticky: true)
  set table(align: left + top)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set block(breakable: true)
  show figure.caption.where(kind: table): it => block(width: 100%, sticky: true, align(center, it))
  show figure.where(kind: image): it => context {
    let gap = text.size + par.leading
    if it.placement == none { set block(above: gap, below: gap);it }
    else { set place(clearance: calc.max(gap.to-absolute(), place.clearance.to-absolute())); it }
  }
  let section(k, en, fr) = if valid(text-slot(k)) { heading(local(en, fr)); text-slot(k) }
  if valid(title) { block(sticky: true, above: 0pt, below: 6pt, text(size: 15pt, weight: "bold", title)) }
  if team.len() > 0 {
    for a in team {
      let aff = units(a)
      block(sticky: true, above: 0pt, below: 3pt, {
        strong(a.name)
        if aff.len() > 0 { [, #aff.join("; ")] }
      })
    }
  }
  if valid(text-slot("abstract")) {
    section("abstract", [Abstract], [Résumé])
    pagebreak(weak: true)
  }
  section("background", [Background], [Contexte])
  section("objective", [Objective], [Objectif])
  section("rationale", [Rationale and Need], [Justification du projet ou besoins auxquels il répond])
  section("body", [Methods], [Méthodes])
  section("analysis-plan", [Analysis Plan], [Plan d’analyse])
  section("impact", [Implications and Impact], [Retombées attendues des résultats])
  section("dissemination", [Dissemination Plan], [Plan de diffusion])
  section("timeline", [Timeline], [Échéancier])
  if valid(text-slot("bibliography")) and (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    pagebreak(weak: true)
    heading(local([References], [Références]))
    render-bib(text-slot("bibliography"), size: 11pt, leading: 3pt, entry-spacing: 3pt, hanging-indent: 0.5in)
  }
}
