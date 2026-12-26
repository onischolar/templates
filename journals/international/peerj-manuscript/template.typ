#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let authors = if meta.is_blind { () } else { meta.authors }
  let units = authors.map(a => a.affiliation_list.map(i => i.name)).flatten().filter(s => s != "").dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: none)
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: 0.8em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, justify: false, leading: 6.3pt, spacing: 6.3pt)
  set par.line(numbering: "1")
  set heading(numbering: none)
  show heading: set text(font: latin-sans, size: 12pt, weight: "bold")
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(weight: "regular", style: "italic")
  show heading: set block(above: 16pt, below: 6.3pt, sticky: true)
  show ref: it => if it.element != none and it.element.func() == heading and it.element.numbering == none {
    link(it.target, it.element.body)
  } else { it }
  set figure(numbering: "1", gap: 7pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: table): f => { set figure.caption(position: bottom); f }
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure: set block(above: 15.9pt, below: 15.9pt)
  show figure.caption: it => block(width: 100%, sticky: it.position == top, align(center, it))
  set table(align: left + top, inset: (x: 4pt, y: 3pt), stroke: (_, y) => (
    top: if y == 0 { 0.75pt } else { none },
    bottom: if y == 0 { 0.5pt } else { none }
  ))
  show table.cell: set par(first-line-indent: 0pt, justify: false, leading: 6.3pt, spacing: 6.3pt)
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set block(above: 15.9pt, below: 15.9pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  set footnote.entry(clearance: 15.9pt, gap: 4pt)
  block(width: 100%, below: 15.9pt, text(font: latin-sans, size: 18pt, weight: "bold", meta.title))
  if authors.len() > 0 {
    block(width: 100%, below: 15.9pt, {
      for (i, a) in authors.enumerate() {
        if i > 0 [, ]
        a.name
        let ns = a.affiliation_list.map(x => units.position(n => n == x.name)).filter(x => x != none).map(n => str(n + 1)).dedup()
        if ns.len() > 0 { super(ns.join(",")) }
      }
    })
    for (i, u) in units.enumerate() {
      block(above: 0pt, below: 6.3pt, [#super(str(i + 1)) #u])
    }
    let choice = meta.at("corresponding_index", default: none)
    let emails = authors.filter(a => a.at("email", default: none) not in (none, ""))
    let recipient = if choice != none and choice >= 1 and choice <= authors.len() {
      authors.at(int(choice) - 1)
    } else if emails.len() == 1 { emails.first() } else { none }
    if recipient != none {
      block(above: 15.9pt, below: 15.9pt, {
        [Corresponding Author:]
        linebreak()
        recipient.name
        let addr = meta.at("correspondence_address", default: "")
        if addr != "" { linebreak(); addr }
        let mail = recipient.at("email", default: none)
        if mail not in (none, "") { linebreak(); [Email address: #mail] }
      })
    }
  }
  else if not meta.is_blind {
    let addr = meta.at("correspondence_address", default: "")
    if addr not in (none, "") {
      block(above: 15.9pt, below: 15.9pt, [Corresponding Author: #addr])
    }
  }
  if authors.len() > 0 or "abstract" in slots { pagebreak() }
  if "abstract" in slots {
    heading(numbering: none)[Abstract]
    slots.abstract
  }
  {
    set par(spacing:14.25pt)
    slots.at("body", default: [])
  }
  if "acknowledgements" in slots and not meta.is_blind {
    heading(numbering: none)[Acknowledgments]
    slots.acknowledgements
  }
  if slots.at("bibliography", default: []) not in ([], none, "") or slots.at("bib_entries", default: ()).len() > 0 {
    heading(numbering: none)[References]
    render-bib(slots.at("bibliography", default: []), size: 12pt, hanging-indent: 1.5em, leading: 6.3pt, entry-spacing: 6.3pt)
  }
  if "appendix" in slots {
    heading(numbering: none)[Supplemental Information]
    slots.appendix
  }
}
