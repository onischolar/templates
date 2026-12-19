#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k) = meta.at(k, default: "")
  let blind = meta.is_blind
  let names = if blind { () } else { meta.authors.map(a => a.name) }
  let has-author = names.len() > 0
  let who = names.join(", ")
  let degree = if g("degree") == "mphil" { "Master of Philosophy" } else { "Doctor of Philosophy" }
  let date = g("submission_month")
  let a = slots.at("abstract-en", default: slots.at("abstract", default: none))
  let et = slots.at("title-en", default: none)
  let long-title = if et == none { meta.title } else { [#et \ #meta.title] }
  set document(title: meta.title, author: names)
  set text(font: latin-serif + zh-serif, size: 12pt, lang: meta.lang_code, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: 6pt, spacing: 6pt)
  set page(paper: "a4", margin: (x: 35mm, y: 25mm), numbering: none, number-align: bottom + center)
  set heading(numbering: "1.1")
  show heading.where(level: 1): it => {
    block(above: 14pt, below: 12pt, sticky: true, text(size: 17pt, weight: "bold", it))
  }
  show heading.where(level: 2): set text(size: 14pt)
  show figure.caption: set par(leading: 3pt, spacing: 3pt)
  show table: set text(size: 10pt)
  show footnote.entry: set par(leading: 3pt, spacing: 3pt)
  let sect(title, body) = {
    pagebreak(weak: true)
    heading(level: 1, numbering: none)[#title]
    body
  }
  if a != none {
    align(center, [
      Abstract of thesis entitled \ “#if et == none { meta.title } else { et }”
      #if has-author { v(9pt); [Submitted by #who] }
      #v(9pt)
      for the degree of #degree \
      at The University of Hong Kong#if date != "" [ in #date]
    ])
    v(14pt)
    text(lang: "en", a)
    pagebreak(weak: true)
  }
  align(center, [
    #v(0.8fr)
    #block(text(size: 16pt, weight: "bold", long-title))
    #if has-author {
      v(18pt)
      [by \ #who]
      if g("prior_qualifications") != "" { linebreak(); g("prior_qualifications") }
    }
    #v(1fr)
    A thesis submitted in partial fulfilment \
    of the requirements for the degree of \ #degree \
    at The University of Hong Kong
    #if date != "" { v(18pt); date }
    #v(0.6fr)
  ])
  pagebreak(weak: true)
  set page(numbering: "i")
  counter(page).update(1)
  if has-author {
    sect("Declaration", slots.at("declaration", default: [
      I declare that this thesis represents my own work, except where due acknowledgement is made.
      It has not previously been submitted to this or any other institution for a degree, diploma or other qualification.
      #v(24pt)
      Signature: #line(length: 55mm, stroke: 0.5pt) \
      Date: #line(length: 55mm, stroke: 0.5pt)
    ]))
  }
  if not blind and "dedication" in slots {
    pagebreak(weak: true)
    align(center + horizon, slots.dedication)
  }
  if not blind and "acknowledgements" in slots { sect("Acknowledgements", slots.acknowledgements) }
  pagebreak(weak: true)
  outline(title: [Table of Contents], depth: 4)
  if g("list_figures") == true {
    pagebreak(weak: true)
    outline(title: [List of Figures], target: figure.where(kind: image))
  }
  if g("list_tables") == true {
    pagebreak(weak: true)
    outline(title: [List of Tables], target: figure.where(kind: table))
  }
  if "abbreviations" in slots { sect("List of Abbreviations", slots.abbreviations) }
  pagebreak(weak: true)
  set page(numbering: "1")
  counter(page).update(1)
  {
    show heading.where(level: 1): it => { pagebreak(weak: true); it }
    slots.body
  }
  if "glossary" in slots { sect("Glossary", slots.glossary) }
  if "appendix" in slots { sect("Appendix", { set heading(numbering: none); slots.appendix }) }
  if not blind and "publications" in slots { sect("List of Publications", slots.publications) }
  if "bibliography" in slots and slots.at("bib_entries", default: ()).len() > 0 {
    sect("References", render-bib(slots.bibliography))
  }
}
