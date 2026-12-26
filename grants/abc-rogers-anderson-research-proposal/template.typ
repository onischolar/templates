#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, d: "") = meta.at(k, default: d)
  let slot(k) = slots.at(k, default: [])
  let present(x) = x not in (none, "", [])
  let title = get("title")
  let blind = get("is_blind", d: false)
  let investigators = if blind { () } else { get("authors", d: ()) }
  let affiliations(a) = a.at("affiliation_list", default: ()).map(u => {
    let en = u.at("name_en", default: "")
    if present(en) { en } else { u.at("name", default: "") }
  }).filter(present).dedup()
  set document(title: title, author: investigators.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, header: none,
    footer: context align(center, text(size: 10pt, counter(page).display("1"))))
  set text(font: latin-serif, size: 11pt, fill: black, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt, justify: false)
  set heading(numbering: none)
  show heading: set text(size: 11pt, weight: "bold")
  show heading: set block(sticky: true, above: 8pt, below: 3pt)
  set table(align: left + top)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set block(breakable: true)
  show figure.caption.where(kind: table): it => block(sticky: true, width: 100%, align(center, it))
  show figure.where(kind: image): it => context {
    let gap = text.size + par.leading
    if it.placement == none { block(above: gap, below: gap, it) }
    else { set place(clearance: calc.max(gap.to-absolute(), place.clearance.to-absolute())); it }
  }
  let prose(c) = {
    set par(spacing: 8pt)
    show figure.caption: set par(spacing: 3pt)
    show table.cell: set par(spacing: 3pt)
    show footnote.entry: set par(spacing: 3pt)
    c
  }
  let section(label, payload, depth: 1) = if present(payload) {
    heading(level: depth, label)
    prose(payload)
  }
  if present(title) {
    block(sticky: true, width: 100%, above: 0pt, below: 6pt, text(size: 15pt, weight: "bold", title))
  }
  if investigators.len() > 0 {
    block(sticky: true, above: 0pt, below: 6pt, {
      for a in investigators {
        let units = affiliations(a)
        let role = a.at("role", default: "")
        block(above: 0pt, below: 3pt, {
          strong(a.name)
          if units.len() > 0 { [, #units.join("; ")] }
          if present(role) { [ (#role)] }
        })
      }
    })
  }
  section([Abstract], slot("abstract"))
  section([Project Description], slot("project-description"))
  if ("scope-objectives" in slots) or ("research-questions" in slots) or ("body" in slots) {
    heading[Scope, Objectives, Research Questions, and Methods]
    section([Scope and Objectives], slot("scope-objectives"), depth: 2)
    section([Research Questions], slot("research-questions"), depth: 2)
    section([Research Methods], slot("body"), depth: 2)
  }
  section([Literature Review], slot("literature-review"))
  section([Significance], slot("significance"))
  section([Detailed Budget and Justification], slot("budget-justification"))
  section([Project Timeline], slot("timeline"))
  section([Dissemination Plan], slot("dissemination"))
  if present(slot("bibliography")) and (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    heading[References]
    render-bib(slot("bibliography"), size: 11pt, leading: 3pt, entry-spacing: 3pt, hanging-indent: 0.5in)
  }
}
