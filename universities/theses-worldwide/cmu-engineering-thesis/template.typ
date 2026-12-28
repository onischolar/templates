#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k) = meta.at(k, default: "")
  let date = g("award_date")
  let year = date.match(regex("\\b[0-9]{4}\\b"))
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let front(h, c) = { pagebreak(weak: true); heading(numbering: none)[#h]; c }
  let index(h, target) = context {
    if query(target).any(x => x.outlined) { front(h, outline(title: none, target: target)) }
  }
  let supplement(h, key) = {
    if key in slots { heading(level: 2, numbering: none, outlined: false)[#h]; slots.at(key) }
  }

  set document(title: meta.title, author: names)
  set page(paper: "us-letter", margin: 1in, numbering: none, footer-descent: 0pt)
  set text(font: latin-serif + zh-serif, lang: meta.lang_code, size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 15.6pt, spacing: 10pt)
  set footnote.entry(separator: line(length: 1.5in, stroke: .5pt), indent: .5in)
  show footnote.entry: set par(leading: 0pt)
  show footnote.entry: set text(size: 10pt)
  show quote.where(block: true): set par(leading: 0pt)
  show table: set par(leading: 0pt)
  show figure.where(kind: table): set figure.caption(position: top)

  align(center, {
    set par(leading: 5pt, spacing: 4pt)
    v(.8fr)
    block(text(size: 15pt, weight: "bold", meta.title))
    v(.8fr)
    block[Submitted in partial fulfillment of the requirements for]
    block[the degree of]
    if g("degree") != "" { block[#g("degree")] }
    if named and g("department") != "" { block[in]; block[#g("department")] }
    v(.8fr)
    if names.len() > 0 {
      block(text(size: if names.len() > 8 { 11pt } else { 12pt }, names.join(", ")))
      if "previous-degrees" in slots { slots.at("previous-degrees") }
    }
    v(1fr)
    block[Carnegie Mellon University \ Pittsburgh, PA]
    if date != "" { v(.55fr); block[#date] }
    v(.4fr)
  })
  let copyright=named and not meta.at("no_copyright_page", default: false) and names.len()>0
  if copyright {
    pagebreak(weak: true)
    align(center, {
      v(1fr)
      block[© #names.join(", ")#if year != none [, #year.text]]
      block[All Rights Reserved]
      v(1.6fr)
    })
  }
  pagebreak(weak: true)
  set page(numbering: "i", number-align: center + bottom)
  set par(spacing: 12pt)
  counter(page).update(if copyright{3}else{2})
  if named {
    front("ACKNOWLEDGEMENTS", {
      if "acknowledgements" in slots { slots.acknowledgements }
      supplement("Funding and Rights Acknowledgements", "funding")
      supplement("Committee Chair", "committee-chair")
      supplement("Doctoral Committee", "committee-members")
    })
  }
  let abstract-without-notes(c) = {
    if c.func() == footnote {
      [ (Footnote omitted from the abstract in this format; move it to the main text.)]
    } else if c.has("children") {
      c.children.map(abstract-without-notes).join()
    } else if c.func() in (strong, emph, underline, strike, box, block, link, text, quote) and c.has("body") {
      let fields = c.fields()
      let original = fields.remove("body")
      let cleaned = abstract-without-notes(original)
      if cleaned == original {c} else {c.func()(..fields, cleaned)}
    } else {c}
  }
  front("ABSTRACT", {
    abstract-without-notes(slots.at("abstract", default: []))
  })
  front("Table of Contents", outline(title: none))
  index("List of Tables", figure.where(kind: table))
  index("List of Figures and Illustrations", figure.where(kind: image).or(figure.where(kind: "illustration")).or(figure.where(kind: "photograph")).or(figure.where(kind: "plate")))
  pagebreak(weak: true)
  set page(numbering: "1")
  counter(page).update(1)
  {
    set par(first-line-indent:(amount:36pt,all:true))
    show heading:set par(first-line-indent:0pt)
    show table.cell:set par(first-line-indent:0pt)
    show figure.caption:set par(first-line-indent:0pt)
    show footnote.entry:set par(first-line-indent:0pt)
    show quote.where(block:true):set par(first-line-indent:0pt)
    set heading(numbering: "1.1")
    show heading.where(level: 1): h => {
      pagebreak(weak: true)
      counter(footnote).update(0)
      h
    }
    slots.body
  }
  if slots.bibliography != none { front("References", render-bib(slots.bibliography, leading: 0pt, entry-spacing: 8pt)) }
  if "appendix" in slots { front("Appendices", slots.appendix) }
}
