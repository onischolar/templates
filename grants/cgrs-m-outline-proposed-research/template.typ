#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  // Earlier and alternate draft section names share one official destination.
  let aliases = ("methods": ("approach",), "significance": ("contribution",),)
  let src(k) = {
    let values = ((k,) + aliases.at(k, default: ())).map(key => slots.at(key, default: none))
    let unique = ()
    for value in values {
      if value not in (none, "", [], [ ]) and not unique.contains(value) {
        unique.push(value)
      }
    }
    if unique.len() == 0 { none } else { unique.join(parbreak()) }
  }
  let present(k) = src(k) not in (none, "", [], [ ])
  let paper = meta.at("paper", default: "us-letter")
  let fr = meta.at("document_language", default: "en") == "fr" or meta.at("lang", default: "en").starts-with("fr")
  let title = meta.at("title", default: "")
  let authors = if meta.at("is_blind", default: false) { () } else { meta.at("authors", default: ()) }
  let author = if authors.len() > 0 { authors.first().at("name", default: "") } else { "" }
  let heading1(name) = heading(numbering: none, level: 1, outlined: false, name)
  let section(k, name) = if present(k) {
    heading(numbering: none, level: 2, outlined: false, name)
    src(k)
  }
  set document(title: if title in (none, "") { "Research proposal" } else { title }, author: if author == "" { () } else { (author,) })
  set page(paper: paper, margin: 2cm, numbering: none, header: if author == "" { none } else { align(right, text(size: 12pt, author)) })
  set text(font: latin-serif, size: 12pt, fill: black, lang: if fr { "fr" } else { "en" }, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 3pt, spacing: 6pt, first-line-indent: 0pt, justify: false)
  set heading(numbering: none, outlined: false)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 9pt, below: 3pt, sticky: true)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(weight: "regular", style: "italic")
  show heading.where(level: 5): set text(weight: "regular", style: "italic")
  show heading.where(level: 6): set text(weight: "regular", style: "italic")
  // The Research Portal explicitly prohibits hyperlinks and bookmarks.
  show link: it => it.body
  set table(inset: (x: 4pt, y: 4pt), align: left + top)
  show table.cell: set par(leading: 3pt, spacing: 3pt)
  set figure(gap: 6pt)
  show figure: set block(above: 7pt, below: 7pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 12pt)
  show figure.caption: set par(leading: 3pt, spacing: 3pt)
  show footnote.entry: set text(size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  show footnote.entry: set par(leading: 3pt, spacing: 3pt)
  set math.equation(numbering: "(1)")
  heading1(if fr { [Résumé de la recherche proposée] } else { [Outline of proposed research] })
  if title != "" {
    text(weight: "bold", title)
    parbreak()
  }
  if present("abstract") { src("abstract") }
  section("background", if fr { [Contexte] } else { [Background] })
  section("objectives", if fr { [Objectifs et hypothèses] } else { [Objectives and hypotheses] })
  section("methods", if fr { [Méthodologie] } else { [Methods] })
  if present("body") { src("body") }
  section("significance", if fr { [Importance de la recherche] } else { [Significance] })
  if present("acknowledgements") and not meta.at("is_blind", default: false) { src("acknowledgements") }
  // Proposal and bibliography are two distinct maximum-one-page sections.
  // Do not clip, compress or silently remove excess content.
  if present("appendix") { src("appendix") }
  if present("bibliography") or slots.at("bib_manual", default: none) != none or slots.at("bib_entries", default: ()).len() > 0 {
    pagebreak(weak: true)
    heading1(if fr { [Bibliographie et citations] } else { [Bibliography and citations] })
    render-bib(slots.bibliography, size: 12pt, leading: 3pt, entry-spacing: 3pt)
  }
}
