#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k, d: "") = { let x = meta.at(k, default: d); if x == none { d } else { x } }
  let s(k) = slots.at(k, default: none)
  let present(x) = x != none and x != "" and x != [] and x != [ ]
  let blind = m("is_blind", d: false)
  let term = m("paper_type", d: "thesis") == "term"
  let hide-supervisor = blind or m("omit_supervisor", d: false)
  let names = if blind { "" } else { m("authors", d: ()).map(a => a.at("name", default: "")).filter(present).join(", ") }
  let doc-type = if term { "Term Paper" } else { "Thesis" }
  let title = m("title")
  set document(title: str(meta.title), author: if blind { () } else { meta.authors.map(a => a.name) })
  set text(font: latin-serif, size: 12pt, fill: black, lang: "en")
  set par(justify: true, leading: 10.14pt, spacing: 10.14pt, first-line-indent: 0pt)
  set page(paper: "a4", margin: (left: if term { 1in } else { 1.5in }, right: 1in, top: 1in, bottom: 1in), numbering: none)
  let start-page() = pagebreak(weak: true)
  let preliminary(t) = block(width: 100%, sticky: true, above: 0pt, below: 6pt, align(center, strong(t)))
  let field(label, value) = if present(value) { block(width: 100%, align(center, [#label: #value])) }
  align(center, {
    v(58pt)
    text(size: 12pt, weight: "bold", title)
    v(30pt)
    strong(doc-type)
    linebreak()
    [MASTER OF PUBLIC AFFAIRS (MPA)]
    v(40pt)
    if not blind {
      if present(names) { block(names) }
      field("Student ID", m("student_id"))
    }
    field("Programme", m("programme"))
    if not term and not hide-supervisor { field("Supervisor", m("supervisor")) }
    field("Submission date", m("submission_date"))
    v(1fr)
    strong[Bangladesh Institute of Governance and Management]
  })
  start-page()
  set page(numbering: if term { "1" } else { "i" }, number-align: center + bottom)
  let front-section(t, b) = if present(b) { preliminary(t); b; start-page() }
  if not hide-supervisor { front-section([Supervisor’s Recommendation], s("supervisor-recommendation")) }
  if not blind { front-section([Declaration by the Student], s("declaration")) }
  if not hide-supervisor { front-section([Declaration from the Supervisor], s("supervisor-declaration")) } else if not blind { front-section([Declaration from the Supervisor], s("supervisor-declaration-anonymous")) }
  if not blind and not hide-supervisor and present(s("supervisor-declaration-anonymous")) {
    block(width:100%,above:6pt,below:6pt,[The anonymised supervisor declaration is exported when Omit supervisor name is enabled.])
  }
  if not blind { front-section([Acknowledgement], s("acknowledgements")) }
  
  context {
    if query(heading.where(outlined: true)).len() > 0 {
      preliminary([Table of Contents])
      outline(title: none, target: heading.where(outlined: true), indent: 1em)
      start-page()
    }
  }
  context {
    for (kind, name) in ((table, [List of Tables]), (image, [List of Figures])) {
      if query(figure.where(kind: kind, outlined: true)).any(f => f.caption != none) {
        
        preliminary(name)
        outline(title: none, target: figure.where(kind: kind), indent: 0pt)
        start-page()
      }
    }
  }
  front-section([Abstract], s("abstract"))
  if not term { counter(page).update(1) }
  set page(numbering: "1", number-align: center + bottom)
  set heading(numbering: if term { "1.1" } else { (..n) => if n.pos().len() == 1 { [Chapter #n.pos().first():] } else { numbering("1.1", ..n.pos()) } })
  show heading: set text(size: 12pt, weight: "bold")
  show heading.where(level: 1): it => {
    pagebreak(weak: true)
    block(width: 100%, sticky: true, above: 0pt, below: 10.14pt, strong(it))
  }
  show heading.where(level: 2): set block(above: 19.14pt, below: 10.14pt, sticky: true)
  show heading.where(level: 3): set block(above: 19.14pt, below: 10.14pt, sticky: true)
  set figure(gap: 6pt)
  show figure.caption: set text(size: 12pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show table.cell: set par(justify: false, leading: 3pt, spacing: 3pt)
  if present(s("body")) {
    set par(spacing: 19.14pt)
    s("body")
  }
  if present(s("bibliography")) {
    start-page()
    heading(outlined: true, numbering: none, [References])
    render-bib(s("bibliography"), size: 12pt, leading: 10.14pt, hanging-indent: 0.5in)
  }
  if present(s("appendix")) {
    start-page()
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: [Appendix])
    s("appendix")
  }
}
