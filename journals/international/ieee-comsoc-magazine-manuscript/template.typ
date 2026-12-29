#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(v) = v not in (none, "", [], (), [ ])
  let s(k) = slots.at(k, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let mode = g("document_part", d: "main")
  let sec(t, v) = if has(v) { heading(numbering: none, t); v }
  let private-field(k) = if named { s(k) } else { s(k + "-blind") }
  let refs() = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading(numbering: none)[References]
      if has(s("bibliography")) { render-bib(s("bibliography"), size: 10pt, leading: 3pt, entry-spacing: 3pt) }
      else { s("bib_manual") }
    }
  }
  set document(title: meta.title, author: authors.map(a => a.name), keywords: meta.keywords_list)
  // A 20-pica column is 240pt; with an 18pt gutter, letter paper has 57pt side margins.
  set page(paper: "us-letter", columns: 2, margin: (x: 57pt, y: 56pt), numbering: "1", number-align: center)
  set columns(gutter: 18pt)
  set text(font: latin-serif, size: 12pt, top-edge: .85em, bottom-edge: -.15em)
  set par(leading: 1.8pt, spacing: 5pt, justify: true, first-line-indent: (amount: 1em, all: false))
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 12pt, below: 5pt, sticky: true)
  show heading.where(level: 1): h => align(center, smallcaps(h))
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): it => [#strong(it.body): #h(.5em)]
  show heading.where(level: 4): it => [#emph(it.body): #h(.5em)]
  set math.equation(numbering: "(1)")
  set figure(gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.where(kind: table): set figure(supplement: [Table], numbering: "1")
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 10pt)
  show figure.caption: set par(first-line-indent: 0pt, justify: false)
  show figure.caption: it => context {
    let mark = if it.kind == image { [Figure] } else { it.supplement }
    if it.numbering != none { strong[#mark #it.counter.display(it.numbering).]; h(.35em) }
    it.body
  }
  show table: set text(size: 10pt)
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(leading: 2pt, spacing: 3pt, first-line-indent: 0pt)
  set footnote.entry(separator: line(length: 1in, stroke: .5pt), clearance: 8pt, gap: 4pt)
  let first-page-note() = {
    if named and (authors.any(a => units(a).len() > 0 or has(a.at("email", default: ""))) or has(s("author-note")) or has(s("contact-details"))) {
      footnote(numbering: n => "", emph({
        for a in authors {
          if units(a).len() > 0 or has(a.at("email", default: "")) {
            [#a.name#if units(a).len() > 0 { [ is with #units(a).join("; ")] }#if has(a.at("email", default: "")) { [ (#a.email)] }.]
            parbreak()
          }
          if has(a.at("note", default: "")) { a.note; parbreak() }
        }
        s("author-note")
        s("contact-details")
      }))
      counter(footnote).update(0)
    }
  }
  let front() = {
    set par(first-line-indent: 0pt, justify: false, leading: 4pt, spacing: 6pt)
    if has(meta.title) { block(width: 100%, below: 10pt, align(center, text(size: 20pt, weight: "bold", meta.title))) }
    if authors.len() > 0 { block(width: 100%, align(center, authors.map(a => a.name).join(", ", last: " and "))) }
  }
  if mode == "supplement" {
    set page(columns: 1, margin: 1in)
    front()
    sec([Supplementary material], s("supplementary"))
    refs()
  } else {
    if has(meta.title) or authors.len() > 0 {
      place(top, scope: "parent", float: true, clearance: 15pt, block(width: 100%, front()))
    }
    first-page-note()
    sec([Abstract], s("abstract"))
    if meta.keywords_list.len() > 0 { block(width: 100%, below: 6pt, [*Index Terms:* #meta.keywords_list.join(", ")]) }
    oni-run-in-headings(s("body"), levels: (3, 4))
    sec([Figures], s("figures"))
    sec([Tables], s("tables"))
    if has(s("appendix")) {
      counter(heading).update(0)
      {
        set heading(supplement: [Appendix], numbering: (..ns) => {
          let n = ns.pos()
          if n.len() == 1 { [Appendix #numbering("A", n.first())] }
          else { numbering("A.1", ..n) }
        })
        s("appendix")
      }
    }
    if named { sec([Acknowledgment], s("acknowledgements")); sec([Funding], s("funding")); sec([Author contributions], s("author-contributions")) }
    sec([Competing interests], private-field("competing-interests"))
    sec([Data availability], private-field("data-availability"))
    sec([AI use disclosure], private-field("ai-declaration"))
    refs()
    if named {
      heading(numbering: none)[Biographies]
      s("biography")
      s("author-biographies")
    }
    if has(s("supplementary")) {
      if mode == "complete" {
        set page(columns: 1)
        sec([Supplementary material], s("supplementary"))
      } else {
        [Supplementary material is supplied separately.]
      }
    }
  }
}
