#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let mode = meta.at("export_part", default: "complete")
  let authors = meta.authors
  set document(title: meta.title, author: if named { authors.map(a => a.name) } else { () })
  set page(paper: "a4", margin: (left: 30mm, right: 30mm, top: 25mm, bottom: 25mm), numbering: "1", number-align: bottom + center)
  set text(font: ("Times New Roman",) + latin-serif, lang: "en", region: "US", size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 1.8pt, spacing: 7.8pt, justify: true, first-line-indent: 12.7mm)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(sticky: true, above: 18pt, below: 6pt)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(style: "italic", weight: "regular")
  show heading.where(level: 4): h => text(size: 12pt, style: "italic", weight: "regular", h.body + [.])
  show heading.where(level: 5): h => text(size: 12pt, style: "italic", weight: "regular", h.body)
  show heading.where(level: 6): h => text(size: 12pt, style: "italic", weight: "regular", h.body)
  show figure.where(kind: table): set block(breakable: true)
  show figure: set block(above: 8pt, below: 8pt)
  set figure(gap: 6pt)
  set figure.caption(separator: [. ])
  show figure.caption: set text(size: 9pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 1.35pt)
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set align(left)
  set table(align: left + top)
  show table: set text(size: 10pt)
  show table: set par(leading: 1.5pt, first-line-indent: 0pt, spacing: 3pt)
  let field(title, value) = if has(value) {
    heading(numbering: none, title)
    value
  }
  let title-page() = {
    set par(first-line-indent: 0pt, justify: false, leading: 8.7pt, spacing: 12pt)
    block(width: 100%, text(size: 14pt, weight: "bold", meta.title))
    if named {
      let afs = authors.map(a => a.at("affiliation", default: "")).filter(has).dedup()
      block(width: 100%, text(size: 14pt, {
        authors.map(a => {
          a.name
          let n = afs.position(x => x == a.at("affiliation", default: ""))
          if n != none { super(numbering("a", n + 1)) }
          if a.at("corresponding", default: false) { super("*") }
        }).join([ and ])
      }))
      for (i, af) in afs.enumerate() {
        block(width: 100%, emph([#super(numbering("a", i+1)) #af]))
      }
      for a in authors {
        if a.at("corresponding", default: false) {
          if has(a.at("email", default: "")) { block(width: 100%, [*Corresponding author:* #a.name, #a.email]) }
        }
      }
      s("author-note")
    }
  }
  if mode == "title" { title-page() }
  else {
    if mode == "complete" and named and (authors.len() > 0 or has(s("author-note"))) {
      title-page()
      pagebreak(weak: true)
    }
    block(width: 100%, text(size: 14pt, weight: "bold", meta.title))
    if mode == "manuscript" and named {
      block(width: 100%, authors.map(a => a.name).join(", "))
      for a in authors {
        if has(a.at("affiliation", default: "")) { block(width: 100%, emph(a.affiliation)) }
        if has(a.at("email", default: "")) and a.at("corresponding", default: false) { block(width: 100%, a.email) }
      }
      s("author-note")
    }
    if has(s("abstract")) or meta.keywords_list.len() > 0 {
      pad(left: 12.7mm, right: 10mm, {
        set text(size: 11pt)
        set par(first-line-indent: 0pt, leading: 1.65pt, spacing: 8pt)
        if has(s("abstract")) { block(above: 18pt, below: 8pt, [*Abstract:* #s("abstract")]) }
        if meta.keywords_list.len() > 0 { block(above: 8pt, below: 8pt, [*Keywords:* #meta.keywords_list.join("; ")]) }
      })
    }
    field("Introduction", s("introduction"))
    if has(s("body")) { oni-run-in-headings(s("body"), levels: (4,)) }
    field("Conclusion", s("conclusion"))
    if named {
      field("Acknowledgements", s("acknowledgements"))
      if has(s("funding")) { field("Funding", s("funding")) }
      else if meta.at("funding_status", default: "unspecified") == "none" {
        field("Funding", [This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors.])
      }
    } else if meta.at("funding_status", default: "unspecified") == "none" {
      field("Funding", [This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors.])
    }
    if has(s("bibliography")) {
      heading(numbering: none)[References]
      render-bib(s("bibliography"), size: 12pt, leading: 1.8pt, entry-spacing: 4pt)
    }
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering: (..ns) => [Appendix #numbering("A.1", ..ns.pos())])
      s("appendix")
    }
  }
}
