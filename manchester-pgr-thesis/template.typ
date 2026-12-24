#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k) = meta.at(k, default: "")
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let final = meta.at("final_copy", default: false)
  let paper = "https://documents.manchester.ac.uk/display.aspx?DocID=7420"
  let h(t) = heading(numbering: none)[#t]
  let front(t, body) = { pagebreak(weak: true); h(t); body }
  let optional(t, k) = { if k in slots { front(t, slots.at(k)) } }
  let index(t, sel) = context {
    if query(sel).any(x => x.outlined) { front(t, outline(title: none, target: sel)) }
  }
  set document(title: meta.title, author: names)
  set page(paper: "a4", binding: left, margin: if meta.twoside {
    (inside: 40mm, outside: 15mm, top: 20mm, bottom: 20mm + 20pt)
  } else { (left: 40mm, right: 15mm, top: 20mm, bottom: 20mm + 20pt) }, numbering: none, footer-descent: 20pt)
  set text(font: latin-sans.slice(0, 3) + zh-serif, lang: meta.lang_code, size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 0pt, spacing: 9pt, justify: false)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 0pt)
  show quote.where(block: true): set par(leading: 0pt)
  show figure.where(kind: table): set figure.caption(position: top)

  if named and not final {
    if "thesis-revisions" in slots {
      pagebreak(weak: true)
      {
        set page(numbering: "1", number-align: center + bottom)
        heading(numbering: none, outlined: false)[List of Thesis Revisions]
        slots.at("thesis-revisions")
        pagebreak(weak: true)
      }
    }
    if "covid-impact" in slots {
      pagebreak(weak: true)
      heading(numbering: none, outlined: false)[COVID-19 Impact Statement]
      slots.at("covid-impact")
    }
  }
  pagebreak(weak: true)
  counter(page).update(1)
  align(center, {
    v(.85fr)
    block(text(size: 23pt, weight: "bold", meta.title))
    v(.75fr)
    if g("degree") != "" {
      block[A thesis submitted to The University of Manchester for the degree of]
      block[#g("degree")]
      if named and g("faculty") != "" { block[in the #g("faculty")] }
    } else [The University of Manchester]
    v(.65fr)
    if g("presentation_year") != "" { block[#g("presentation_year")] }
    if names.len() > 0 {
      block(text(size: if names.len() > 8 { 11pt } else { 14pt }, names.join(", ")))
      if g("native_name") != "" { block[#g("native_name")] }
      if g("department") != "" { block[#g("department")] }
    }
    v(.95fr)
  })
  pagebreak(weak: true)
  set page(numbering: "1", number-align: center + bottom)
  front("List of Contents", {
    outline(title: none)
    if g("word_count") != "" {
      v(.75fr)
      align(left, [Word count: #g("word_count")])
    }
  })
  index("List of Tables", figure.where(kind: table))
  index("List of Figures", figure.where(kind: image))
  index("List of Diagrams", figure.where(kind: "diagram"))
  index("List of Photographs", figure.where(kind: "photograph"))
  optional("List of Abbreviations", "abbreviations")
  optional("List of Other Materials", "materials")
  front("Abstract", slots.at("abstract", default: []))
  optional("Abstract in English", "abstract-en")
  if named {
    front("Declaration", if "prior-degree" in slots { slots.at("prior-degree") }
      else if meta.at("no_prior_degree_use", default: false) [
        No portion of this work has been submitted in support of an application for another degree or qualification.
      ] else [
        Complete the declaration of any prior degree or qualification use before submission.
      ])
  }
  front("Copyright Statement", slots.at("copyright-statement", default: [
    #link(paper)[Insert the four required paragraphs from section 8.1(g) before submitting.]
  ]))
  optional("Lay Abstract", "lay-summary")
  if named {
    optional("Dedication", "dedication")
    optional("Acknowledgements", "acknowledgements")
    optional("The Author", "about-author")
    optional("Generative AI Disclosure", "genai-disclosure")
  }
  optional("Content Notification", "content-notification")
  optional("Extended English Summary", "extended-english-summary")

  pagebreak(weak: true)
  {
    set par(leading: if meta.at("double_spacing", default: false) { 12pt } else { 6pt }, spacing: if meta.at("double_spacing", default: false) { 12pt } else { 9pt })
    set heading(numbering: "1.1")
    show heading.where(level: 1): x => { pagebreak(weak: true); x }
    slots.body
    optional("Business Plan", "business-plan")
  }
  optional("Endnotes", "endnotes")
  if slots.bibliography != none { front("References", render-bib(slots.bibliography, leading: 0pt, entry-spacing: 8pt)) }
  if "appendix" in slots { front("Appendices", slots.appendix) }
}
