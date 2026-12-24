#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let asset-content(x) = {
  if x.func() == figure { x.body }
  else if x.has("children") { x.children.map(asset-content).join() }
  else { x }
}
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults

  // Put the lower rule on the header row so it repeats with the header.
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let degree = meta.at("degree", default: "")
  let doc = "https://www.ucl.ac.uk/study/sites/study/files/doctoral_candidate_thesis_declaration_form_0.pdf"
  let front(h, c) = {
    pagebreak(weak: true)
    heading(numbering: none)[#h]
    c
  }
  let index(h, target) = context {
    if query(target).any(x => x.outlined) { front(h, outline(title: none, target: target)) }
  }
  set document(title: meta.title, author: names)
  set page(paper: "a4", binding: left, margin: if meta.twoside {
    (inside: 40mm, outside: 20mm, y: 20mm)
  } else { (left: 40mm, right: 20mm, y: 20mm) }, numbering: "1", number-align: center + bottom,
    footer-descent: 10pt)
  set text(font: latin-sans.slice(0, 3) + zh-serif, size: 12pt, lang: meta.lang_code, top-edge: 1em, bottom-edge: 0pt)
  let lead = if meta.at("double_spacing", default: false) { 12pt } else { 6pt }
  set par(leading: lead, spacing: calc.max(lead, 9pt))
  show quote.where(block: true): set par(leading: 0pt)
  show footnote.entry: set par(leading: 0pt)
  show footnote.entry: set text(size: 10pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 12pt)
  align(center, {
    v(1fr)
    block(text(size: 22pt, weight: "bold", meta.title))
    if names.len() > 0 {
      v(.9fr)
      block(text(size: if names.len() > 8 { 12pt } else { 14pt }, names.join(", ")))
    }
    v(.85fr)
    block[UCL]
    if degree != "" { v(.65fr); block[#degree] }
    v(1.4fr)
  })
  if named {
    let parts = ("declaration-part-a", "declaration-contributions", "declaration-publications")
    if parts.all(k => k in slots) {
      for k in parts {
        pagebreak(weak: true)
        block(above: 0pt, below: 0pt, {
          show image: set image(width: 100%, height: if k == parts.last() and "candidate-signature" in slots { 222mm } else { 250mm }, fit: "contain")
          asset-content(slots.at(k))
        })
        if k == parts.last() and "candidate-signature" in slots {
          block(above: 5pt, below: 0pt, {
            show image: set image(width: auto, height: 10mm, fit: "contain")
            asset-content(slots.at("candidate-signature"))
          })
        }
      }
    } else {
      front("Doctoral Candidate Thesis Declaration Form", [
        #link(doc)[Complete and insert the current UCL declaration form before submitting.]
      ])
    }
  }
  front("Abstract", slots.at("abstract", default: []))
  front("Impact Statement", slots.at("impact-statement", default: []))
  if named and "acknowledgements" in slots { front("Acknowledgements", slots.acknowledgements) }
  if named and "contributions-by-chapter" in slots { front("Contributions by Chapter", slots.at("contributions-by-chapter")) }
  front("Table of Contents", outline(title: none))
  index("List of Tables", figure.where(kind: table))
  index("List of Figures", figure.where(kind: image))
  index("List of Photographs", figure.where(kind: "photograph"))
  if "materials" in slots { front("List of Other and Separately Supplied Materials", slots.materials) }
  if "abbreviations" in slots { front("Abbreviations", slots.abbreviations) }

  pagebreak(weak: true)
  {
    set heading(numbering: "1.1")
    show heading.where(level: 1): h => { pagebreak(weak: true); h }
    slots.body
  }
  if slots.bibliography != none { front("References", render-bib(slots.bibliography)) }
  if "appendix" in slots { front("Appendices", slots.appendix) }
}
