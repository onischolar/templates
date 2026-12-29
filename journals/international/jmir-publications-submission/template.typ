#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let part = meta.at("document_part", default: "complete")
  let authors = if meta.is_blind { () } else { meta.authors }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: (x: 1.25in, y: 1in), numbering: none)
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: 0.8em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, justify: false, leading: 4.5pt, spacing: 18.6pt)
  set par.line(numbering: "1") if meta.at("line_numbers", default: false)
  set heading(numbering: none)
  show heading: set text(font: latin-sans, size: 12pt, weight: "bold", fill: rgb("#4F81BD"))
  show heading.where(level: 1): set text(size: 13pt)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(weight: "regular", style: "italic")
  show heading: set par(first-line-indent: 0pt, justify: false, leading: 4.5pt)
  show heading: set block(above: 10pt, below: 4.5pt, sticky: true)
  show ref: it => if it.element != none and it.element.func() == heading and it.element.numbering == none {
    link(it.target, it.element.body)
  } else { it }
  set figure(numbering: "1", gap: 7pt)
  set figure.caption(separator: [. ])
  show figure: set block(above: 14.4pt, below: 14.4pt)
  show figure.caption: set text(size: 12pt)
  show figure.caption: it => block(width: 100%, sticky: it.kind == table, align(left, it))
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  set table(align: left + top, inset: (x: 3pt, y: 4pt), stroke: 0.4pt)
  show table: it => align(left, it)
  show table.cell: set par(first-line-indent: 0pt, justify: false, leading: 4.5pt, spacing: 4.5pt)
  show math.equation.where(block: true): set block(above: 14.4pt, below: 14.4pt)
  set math.equation(numbering: "(1)")
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  set footnote.entry(clearance: 14.4pt, gap: 4pt)
  let section(name, body) = {
    heading(level: 1, numbering: none, text(size: 12pt, name))
    body
  }
  let references() = {
    if slots.at("bibliography", default: []) not in ([], none, "") or slots.at("bib_entries", default: ()).len() > 0 {
      heading(level: 1, numbering: none)[References]
      render-bib(slots.at("bibliography", default: []), size: 12pt, leading: 4.5pt, entry-spacing: 4.5pt)
    }
  }
  let multimedia() = {
    heading(level: 1, numbering: none)[Multimedia Appendix 1]
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    {
      set figure(numbering: "S1")
      set math.equation(numbering: "(S1)")
      slots.at("appendix", default: [])
    }
  }
  if part == "supplement" {
    if slots.at("appendix", default: []) not in ([], none, "") {
      multimedia()
      references()
    } else { [No multimedia appendix has been supplied.] }
    return
  }
  if meta.at("article_type", default: "") != "" {
    block(above: 10pt, below: 4.5pt, text(font: latin-sans, size: 13pt, weight: "bold", fill: rgb("#4F81BD"), meta.article_type))
  }
  block(width: 100%, below: 14.4pt, text(font: latin-sans, size: 16pt, weight: "bold", fill: rgb("#345A8A"), meta.title))
  if authors.len() > 0 {
    let institutions = authors.map(a => a.affiliation_list.map(i => i.name)).flatten().filter(s => s != "").dedup()
    block(width: 100%, below: 9.6pt, {
      set par(leading: 4.5pt, spacing: 4.5pt)
      for (i, a) in authors.enumerate() {
        if i > 0 [, ]
        a.name
        let ns = a.affiliation_list.map(x => institutions.position(n => n == x.name)).filter(x => x != none).map(n => str(n + 1)).dedup()
        if ns.len() > 0 { super(ns.join(",")) }
      }
      parbreak()
      for (i, a) in institutions.enumerate() {
        [#super(str(i + 1))#a]
        linebreak()
      }
      for a in authors {
        if a.at("email", default: "") != "" { [#a.name: #a.email]; linebreak() }
      }
    })
  }
  if "abstract" in slots {
    heading(level: 1, numbering: none)[Abstract]
    {
      set par(spacing: 4.5pt)
      slots.abstract
    }
  }
  if meta.keywords_list.len() > 0 {
    parbreak()
    [*Keywords:* #meta.keywords_list.join("; ")]
  }
  slots.at("body", default: [])
  if "acknowledgements" in slots and not meta.is_blind { section([Acknowledgments], slots.acknowledgements) }
  if "funding" in slots and not meta.is_blind { section([Funding], slots.funding) }
  let coi = if meta.is_blind { "conflict-of-interest-blind" } else { "conflict-of-interest" }
  if coi in slots { section([Conflicts of Interest], slots.at(coi)) }
  let das = if meta.is_blind { "data-availability-blind" } else { "data-availability" }
  if das in slots { section([Data Availability], slots.at(das)) }
  if "author-contributions" in slots and not meta.is_blind { section([Authors’ Contributions], slots.at("author-contributions")) }
  if "abbreviations" in slots { section([Abbreviations], slots.abbreviations) }
  if slots.at("appendix", default: []) not in ([], none, "") {
    if part == "complete" { multimedia() } else {
      heading(level: 1, numbering: none, text(size: 12pt)[Multimedia Appendix 1])
      [Multimedia appendix provided separately.]
    }
  }
  references()
}
