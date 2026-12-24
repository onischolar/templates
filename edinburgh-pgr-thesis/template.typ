#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let unwrap(x) = {
  if x.func() == figure { x.body }
  else if x.has("children") { x.children.map(unwrap).join() }
  else { x }
}
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let degree = meta.at("degree", default: "")
  let year = meta.at("presentation_year", default: "")
  let final = meta.at("final_copy", default: false)
  let front(h, c) = {
    pagebreak(weak: true)
    heading(numbering: none)[#h]
    c
  }
  let index(h, target) = context {
    if query(target).any(x => x.outlined) { front(h, outline(title: none, target: target)) }
  }
  let has(k)=slots.at(k,default:none) not in (none,[],[ ])
  let declaration-title(h, key) = {
    if has(key) {
      heading(level: 2, numbering: none, outlined: false)[#h]
      slots.at(key)
    }
  }
  set document(title: meta.title, author: names)
  set page(paper: "a4", margin: 25mm, numbering: none, footer-descent: 20pt)
  set text(font: latin-sans.slice(0, 3) + zh-serif, lang: meta.lang_code, size: 12pt, hyphenate: false,
    top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 6pt, spacing: 9pt, justify: false)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 2pt)
  show quote.where(block: true): set par(leading: 2pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 11pt)
  align(center, {
    v(.55fr)
    block(text(size: 22pt, weight: "bold", meta.title))
    if names.len() > 0 {
      v(.45fr)
      block(text(size: if names.len() > 8 { 12pt } else { 15pt }, names.join(", ")))
    }
    v(1.9fr)
    if degree != "" { block[#degree] }
    block[The University of Edinburgh]
    if year != "" { block[#year] }
  })
  pagebreak(weak: true)
  set page(numbering: "i", number-align: center + bottom)
  counter(page).update(1)
  if named and not final {
    front("Declaration", {
      if has("declaration") { slots.declaration }
      declaration-title("Collaborative Contribution", "collaborative-contribution")
      declaration-title("Previous Degree or Qualification", "degree-exception")
      declaration-title("Published Work and Author Contributions", "published-work")
      declaration-title("Use of Generative AI", "genai-disclosure")
      if has("candidate-signature") {
        block(above: 8pt, {
          show image: set image(width: auto, height: 9mm, fit: "contain")
          unwrap(slots.at("candidate-signature"))
        })
      }
    })
  }
  front("Abstract", slots.at("abstract", default: []))
  front("Lay Summary", slots.at("lay-summary", default: []))
  if named and has("acknowledgements") { front("Acknowledgements", slots.acknowledgements) }
  pagebreak(weak:true);heading(numbering:none,outlined:false)[Table of Contents];outline(title:none)
  index("List of Tables", figure.where(kind: table))
  index("List of Figures", figure.where(kind: image))
  index("List of Photographs", figure.where(kind: "photograph"))
  if has("materials") { front("List of Other Materials", slots.materials) }
  if has("abbreviations") { front("List of Abbreviations", slots.abbreviations) }

  pagebreak(weak: true)
  set page(numbering: "1")
  counter(page).update(1)
  {
    set heading(numbering: "1.1")
    show heading.where(level: 1): h => { pagebreak(weak: true); h }
    slots.body
  }
  if has("endnotes") { front("Endnotes", slots.endnotes) }
  if slots.bibliography not in (none,[],[ ]) { front("Bibliography", render-bib(slots.bibliography)) }
  if has("appendix") { front("Appendices", slots.appendix) }
  if final and has("exhibit-record") {
    front("Permanent Exhibit Record", {
      show image: set image(width: 100%, height: 175mm, fit: "contain")
      unwrap(slots.at("exhibit-record"))
    })
  }
}
