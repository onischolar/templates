#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let title = meta.at("title", default: "")
  let present(k) = has(s(k))
  let put(k) = if present(k) { s(k); parbreak() }
  let authors = if meta.at("is_blind", default: false) { () } else { meta.at("authors", default: ()) }
  let author = if authors.len() > 0 { authors.first().at("name", default: "") } else { "" }
  let bib = present("bibliography") or slots.at("bib_manual", default: none) != none or slots.at("bib_entries", default: ()).len() > 0
  set document(title: if has(title) { title } else { "Research proposal" })
  let part = meta.at("part", default: "project")
  let fontsize = 10pt
  let fontset = ("Arial",) + latin-sans
  set page(paper: "a4", margin: 20mm, numbering: "1", number-align:center+bottom)
  set text(font: fontset, size: fontsize, lang: "en", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 2pt, spacing: 6pt, first-line-indent: 0pt, justify: false)
  set heading(numbering: none, outlined: false)
  show heading: set text(size: fontsize, weight: "bold")
  show heading: set block(above: 10pt, below: 5pt, sticky: true)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(weight: "regular", style: "italic")
  show heading.where(level: 5): set text(weight: "regular", style: "italic")
  show heading.where(level: 6): set text(weight: "regular", style: "italic")
  set table(align: left + top, inset: (x: 4pt, y: 4pt))
  show table.cell: set par(leading: 2pt, spacing: 3pt, first-line-indent: 0pt)
  set figure(gap: 6pt)
  show figure: set block(above: 6pt, below: 6pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: fontsize)
  show footnote.entry: set text(size: fontsize)
  set math.equation(numbering: "(1)")
  let h1(label) = heading(level: 1, label)
  let h2(label) = heading(level: 2, label)
  let sec(k, label) = if present(k) { h2(label); put(k) }
  let refs() = if bib { h2("References"); render-bib(slots.bibliography, size: fontsize, leading: 2pt, entry-spacing: 3pt) }
  let project() = {
    h1(if title!="" {title}else{"Research project"})
    h2("Context of the work")
    put("abstract")
    put("background")
    h2("Hypotheses and objectives")
    put("objectives")
    h2("Methodology")
    put("methods")
    put("body")
    h2("Outcomes")
    put("outcomes")
    put("appendix")
    refs()
  }
  let cv(co:false) = {
    if not meta.at("is_blind",default:false) {
      let i = if co {1} else {0}
      if authors.len() > i and has(authors.at(i).at("name",default:"")) { h1(authors.at(i).at("name",default:"")) } else { h1("Curriculum vitae") }
    } else { h1("Curriculum vitae") }
    if co { put("co-cv") }
    else {
      put("lead-cv")
      sec("employment","Current and previous employment")
      sec("education","Education and qualifications")
      sec("awards","Previous funds and awards")
      sec("current-funding","Current grant income")
      sec("publications","Relevant publications (up to five)")
    }
  }
  if part == "project" { project() }
  else if part == "cv" { cv(); if not present("lead-cv") and not ("employment","education","awards","current-funding","publications").any(present) { put("body") } }
  else if part == "co-cv" { cv(co:true); if not present("co-cv") { put("body") } }
  else {
    project()
    if ( "lead-cv", "employment","education","awards","current-funding","publications").any(present) { pagebreak(weak:true); cv() }
    if present("co-cv") { pagebreak(weak:true); cv(co:true) }
    if ("case-support","career-benefit","expenditure","other-expenses").any(present) {
      pagebreak(weak:true)
      h1("Online application working notes")
      sec("case-support","Case for support")
      sec("career-benefit","Career benefit")
      sec("expenditure","Proposed expenditure (GBP)")
      sec("other-expenses","Other expenses")
    }
  }
}
