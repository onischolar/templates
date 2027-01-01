#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align: left)
  let s(key) = slots.at(key, default: none)
  let present(v) = v not in (none, "", [], [ ], ())
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let part = meta.at("document_part", default: "manuscript")
  let safe(key) = s(if named { key } else { key + "-blind" })
  set document(title: meta.title, author: authors.map(a => a.name), keywords: meta.keywords_list)
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: center + bottom)
  set text(font: latin-serif, size: 12pt, lang: meta.lang_code, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 8.7pt, spacing: 8.7pt, justify: false)
  set par.line(numbering: n => text(size: 8pt, str(n)), numbering-scope: "document", number-margin: left, number-align: right, number-clearance: 6pt) if part != "supplement" and meta.at("line_numbers", default: false)
  set heading(numbering: "1.1")
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 12pt, below: 6pt, sticky: true)
  set figure(gap: 6pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set par(leading: 4pt, spacing: 4pt)
  set table(inset: 4pt, align: left + top)
  show table.cell: set par(leading: 4pt, spacing: 4pt)
  let title-block() = if present(meta.title) {
    block(width: 100%, below: 12pt, sticky: true, align(center, text(size: 16pt, weight: "bold", meta.title)))
  }
  let author-block() = if named {
    for a in authors {
      let units = a.at("affiliation_list", default: ()).map(u => if present(u.at("name_en", default: "")) { u.name_en } else { u.at("name", default: "") }).filter(present).dedup()
      block(width: 100%, below: 6pt, {
        set par(leading: 4pt, spacing: 4pt)
        strong(a.name)
        if a.at("corresponding", default: false) { [ (Corresponding author)] }
        if units.len() > 0 { linebreak(); units.join("; ") }
        for key in ("department", "location", "address", "country", "email", "orcid") {
          let v = a.at(key, default: "")
          if present(v) { linebreak(); if key == "email" { link("mailto:" + v, v) } else if key == "orcid" { [ORCID: #v] } else { v } }
        }
      })
    }
  }
  let section(label, content, required: false) = if present(content) or required {
    heading(numbering: none, outlined: false, label)
    if present(content) { content; parbreak() }
  }
  let abstracts() = {
    heading(numbering: none, outlined: false)[Abstract]
    if present(s("abstract")) { s("abstract"); parbreak() }
    for (key, label) in (
      ("abstract-purpose", [Purpose]),
      ("abstract-design", [Design/methodology/approach]),
      ("abstract-findings", [Findings]),
      ("abstract-limitations", [Research limitations]),
      ("abstract-implications", [Practical implications]),
      ("abstract-originality", [Originality/value]),
    ) {
      block(width: 100%, [#strong(label): #if present(s(key)) { s(key) }])
    }
    block([#strong[Keywords:] #meta.keywords_list.join("; ")])
  }
  let references() = {
    heading(numbering: none, outlined: false)[References]
    if present(s("bibliography")) or present(s("bib_manual")) {
      if present(s("bibliography")) { render-bib(s("bibliography"), size: 12pt, leading: 8.7pt, entry-spacing: 4pt, hanging-indent: 18pt) }
      else { s("bib_manual") }
    }
  }
  let supplement() = {
    heading(numbering: none, outlined: false)[Supplementary information]
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    set figure(numbering: "S1")
    if part == "supplement" and present(safe("supplementary-information")) { safe("supplementary-information"); parbreak() }
    if present(s("supplement")) { s("supplement") }
  }
  if part == "supplement" {
    title-block(); author-block(); supplement()
    return
  }
  title-block(); author-block(); abstracts()
  s("body"); s("figures"); s("tables")
  if present(s("appendix")) {
    let a = s("appendix")
    if not a.at("children", default: (a,)).any(x => x.func() == heading and x.at("depth", default: 1) == 1) { heading(numbering: none)[Appendix] }
    a
  }
  section([Acknowledgments], safe("acknowledgements"))
  section([Author contributions (CRediT)], safe("author-contributions"), required: named)
  section([Competing interests], safe("competing-interests"), required: named)
  section([Funding information], safe("funding"), required: named)
  section([Supplementary information], safe("supplementary-information"), required: named and present(s("supplement")))
  section([Data Availability Statement], safe("data-availability"), required: named)
  references()
  if part == "complete" and present(s("supplement")) { pagebreak(weak: true); supplement() }
}
