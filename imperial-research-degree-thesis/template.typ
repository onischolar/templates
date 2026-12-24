#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let asset-content(x) = {
  if x.func() == figure { x.body }
  else if x.has("children") { x.children.map(asset-content).join() }
  else { x }
}
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let degree = meta.at("degree", default: "")
  let department = if named { meta.at("department", default: "") } else { "" }
  let archive = meta.at("archive_layout", default: false)
  let cc = (by: "Attribution", by-sa: "Attribution-ShareAlike", by-nd: "Attribution-NoDerivatives",
    by-nc: "Attribution-NonCommercial", by-nc-sa: "Attribution-NonCommercial-ShareAlike",
    by-nc-nd: "Attribution-NonCommercial-NoDerivatives")
  let choice = meta.at("cc_license", default: "by-nc")
  let licence = if choice in cc { choice } else { "by-nc" }
  let front(h, c) = {
    pagebreak(weak: true)
    heading(numbering: none)[#h]
    c
  }
  let index(h, target) = context {
    if query(target).any(x => x.outlined) { front(h, outline(title: none, target: target)) }
  }
  set document(title: meta.title, author: names)
  set page(paper: "a4", margin: 28mm, numbering: "1", number-align: center + bottom, footer-descent: 18pt)
  set text(font: latin-serif + zh-serif, size: 12pt, lang: meta.lang_code, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: if meta.at("double_spacing", default: false) { 12pt } else { 6pt }, spacing: 10pt)
  show quote.where(block: true): set par(leading: 0pt)
  show footnote.entry: set par(leading: 0pt)
  show footnote.entry: set text(size: 10pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 11pt)

  align(center, {
    v(1fr)
    block(text(size: 22pt, weight: "bold", meta.title))
    if names.len() > 0 {
      v(.8fr)
      block(text(size: if names.len() > 8 { 11pt } else { 14pt }, names.join(", ")))
    }
    v(.9fr)
    block[Imperial College London]
    if department != "" { block[#department] }
    if degree != "" { v(.55fr); block[A thesis submitted for the degree of #degree] }
    v(1fr)
  })
  front("Abstract", slots.at("abstract", default: []))
  front("Table of Contents", outline(title: none))
  index("List of Tables", figure.where(kind: table))
  index("List of Figures", figure.where(kind: image))
  index("List of Photographs", figure.where(kind: "photograph"))
  if "materials" in slots { front("List of Other and Separately Supplied Materials", slots.materials) }

  if named {
    front("Statement of Originality", {
      if "originality" in slots { slots.originality; parbreak() }
      if "author-contributions" in slots {
        heading(level: 2, numbering: none, outlined: false)[Contributions to Co-authored Work]
        slots.at("author-contributions")
      }
      if "genai-disclosure" in slots {
        heading(level: 2, numbering: none, outlined: false)[Use of Generative AI]
        slots.at("genai-disclosure")
      }
    })
    front("Copyright Declaration", {
      if "copyright-statement" in slots { slots.at("copyright-statement") }
      else [
        The author retains copyright. Except where otherwise noted, the thesis is made available under
        the #link("https://creativecommons.org/licenses/" + licence + "/4.0/")[Creative Commons #cc.at(licence) 4.0 International Licence].
        Follow the linked licence terms, credit the author and identify any changes. Separate permission is required
        for uses not covered by that licence or permitted by law.
      ]
    })
    if not archive and "covid-impact" in slots { front("COVID-19 Thesis Impact Statement", slots.at("covid-impact")) }
    if "acknowledgements" in slots { front("Acknowledgements", slots.acknowledgements) }
  }
  pagebreak(weak: true)
  {
    set heading(numbering: "1.1")
    show heading.where(level: 1): h => { pagebreak(weak: true); h }
    set par(spacing: if meta.at("double_spacing", default: false) { 12pt } else { 10pt })
    slots.body
  }
  if slots.bibliography != none { front("Bibliography", render-bib(slots.bibliography)) }
  if "appendix" in slots { front("Appendices", slots.appendix) }
  if named and "permission-documents" in slots {
    front("Permissions for Third-party Material", {
      show image: set image(width: 100%, height: 190mm, fit: "contain")
      asset-content(slots.at("permission-documents"))
    })
  }
}
