#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let blind = meta.is_blind
  let authors = if blind { () } else { meta.authors }
  let brief = meta.at("paper_type", default: "regular") == "brief"
  let title = if brief and not meta.title.starts-with("Brief Announcement:") and meta.title != "" {"Brief Announcement: " + meta.title} else { meta.title }
  let slot(k) = slots.at(k, default: [])
  let section(title, value) = {
    if value not in (none, [], "") {
      heading(numbering: none, title)
      value
    }
  }
  set document(title: title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: center + bottom)
  set text(font: latin-serif, size: 11pt, lang: "en", top-edge: .8em, bottom-edge: -.2em, hyphenate: true)
  set par(justify: true, leading: 2.2pt, spacing: 6pt, first-line-indent: 0pt)
  set heading(numbering: "1.1")
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(sticky: true, above: 13pt, below: 6pt)
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 3): set text(size: 11pt)
  show heading.where(level: 4): set text(size: 11pt, style: "italic")
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [: ])
  show figure.caption: set text(size: 11pt)
  show figure.caption: set par(justify: false, first-line-indent: 0pt)
  show footnote.entry: set text(size: 11pt)
  show table: set text(size: 11pt)
  set math.equation(numbering: "(1)")
  align(center, {
    set par(justify: false, leading: 3pt, spacing: 4pt)
    if title != "" { text(size: 18pt, weight: "bold", title); v(9pt) }
    if authors.len() > 0 {
      for row in authors.chunks(3) {
        grid(columns: row.map(_ => 1fr), column-gutter: 10pt,
          ..row.map(a => block({
            a.name
            let units = a.at("affiliation_list", default: ()).map(u => if u.at("name_en", default: "") != "" {u.name_en} else {u.name}).filter(u => u != "")
            if units.len() > 0 { linebreak(); units.join("; ") }
          })))
        v(3pt)
      }
    }
  })
  section([Abstract], slot("abstract"))
  if meta.keywords_list.len() > 0 {
    block[#strong[Keywords:] #meta.keywords_list.join(", ")]
  }
  slots.body
  if not blind { section([Acknowledgments], slot("acknowledgements")) }
  section([Ethical Considerations], slot("ethics-considerations"))
  section([Data Availability], slot("data-availability"))
  section([AI Use], slot("ai-use"))
  if slot("bibliography") not in (none, []) {
    heading(numbering: none)[References]
    render-bib(slots.bibliography, size: 11pt, leading: 2.2pt, entry-spacing: 2.2pt)
  }
  if slot("appendix") not in (none, []) {
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: [Appendix])
    slot("appendix")
  }
}
