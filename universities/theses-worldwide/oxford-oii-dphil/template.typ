#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let g(k) = meta.at(k, default: "")
  let programme = if meta.at("social_data_science", default: false) { [Social Data Science] }
    else { [Information, Communication and the Social Sciences] }
  let front(h, c) = {
    pagebreak(weak: true)
    heading(numbering: none)[#h]
    c
  }
  let optional(h, k) = { if k in slots { front(h, slots.at(k)) } }
  let index(t, kind) = context {
    let sel = figure.where(kind: kind)
    if query(sel).any(f => f.outlined) { front(t, outline(title: none, target: sel)) }
  }
  let particulars = {
    if names.len() > 0 { block(text(size: if names.len() > 8 { 11pt } else { 12pt }, names.join(", "))) }
    if named and g("college") != "" { block[#g("college")] }
    block[
      Thesis submitted in partial fulfilment of the requirements for the degree of DPhil in
      #programme in the Oxford Internet Institute at the University of Oxford
    ]
    if g("submission_date") != "" { block[#g("submission_date")] }
    if g("word_count") != "" { block[Word count: #g("word_count")] }
  }

  set document(title: meta.title, author: names)
  set page(paper: "a4", binding: left, margin: if meta.twoside {
    (inside: 32mm, outside: 25mm, y: 25mm)
  } else { (left: 32mm, right: 25mm, y: 25mm) },
    numbering: "1", number-align: right + top, header-ascent: 10pt)
  set text(font: latin-serif + zh-serif, lang: meta.lang_code, size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 8mm - 12pt, spacing: 11pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 0pt)
  show quote.where(block: true): set par(leading: 0pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 11pt)
  align(center, {
    v(.8fr)
    block(text(size: 24pt, weight: "bold", meta.title))
    if g("subtitle") != "" { block(text(size: 16pt, g("subtitle"))) }
    v(.9fr)
    particulars
    v(1.1fr)
  })
  front("Abstract", {
    align(center, {
      set par(leading: 0pt, spacing: 6pt)
      block(text(size: 15pt, weight: "bold", meta.title))
      if g("subtitle") != "" { block[#g("subtitle")] }
      particulars
    })
    v(14pt)
    slots.at("abstract", default: [])
  })
  if named {
    optional("Acknowledgements", "acknowledgements")
    optional("Co-author Contributions", "coauthor-contributions")
    optional("Generative AI Disclosure", "genai-disclosure")
  }
  front("Table of Contents", outline(title: none))
  index("List of Tables", table)
  index("List of Figures", image)
  optional("Additional Documents", "additional-documents")
  optional("Abbreviations", "abbreviations")
  pagebreak(weak: true)
  {
    set heading(numbering: "1.1")
    show heading.where(level: 1): set align(center)
    show heading.where(level: 1): h => { pagebreak(weak: true); h }
    set par(spacing:8mm - 12pt + 6pt)
    slots.body
  }
  optional("Endnotes", "endnotes")
  if slots.bibliography != none { front("References", render-bib(slots.bibliography, leading: 2pt, entry-spacing: 7pt)) }
  if "appendix" in slots { front("Appendices", {set par(spacing:8mm - 12pt + 6pt); slots.appendix}) }
}
