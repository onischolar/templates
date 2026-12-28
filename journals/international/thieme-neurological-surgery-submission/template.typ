#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let authors = if meta.is_blind { () } else { meta.authors }
  let units = authors.map(a => a.affiliation_list.map(i => i.name)).flatten().filter(s => s != "").dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: right + bottom)
  set text(font: latin-serif, size: 12pt, top-edge: 1em, bottom-edge: 0pt, lang: "en")
  set par(first-line-indent: 0pt, justify: false, leading: 15.6pt, spacing: 15.6pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(weight: "regular", style: "italic")
  show heading.where(level: 4): set text(weight: "regular", style: "italic")
  show heading: set block(above: 14.4pt, below: 14.4pt, sticky: true)
  show ref: it => if it.element != none and it.element.func() == heading and it.element.numbering == none {
    link(it.target, it.element.body)
  } else { it }
  set figure(numbering: "1", gap: 14.4pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure: set block(above: 24pt, below: 24pt)
  show figure.caption: it => block(width: 100%, sticky: it.position == top, align(left, it))
  set table(align: left + top, inset: (x: 4pt, y: 7.2pt), stroke: (_, y) => (
    top: if y == 0 { 0.75pt } else { none }, bottom: if y == 0 { 0.5pt } else { none }))
  show table.cell: set par(first-line-indent: 0pt, justify: false, leading: 15.6pt, spacing: 15.6pt)
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set block(above: 24pt, below: 24pt)
  show footnote.entry: set text(size: 12pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt)
  set footnote.entry(clearance: 24pt, gap: 5pt)

  block(width: 100%, below: 14.4pt, text(weight: "bold", meta.title))
  if authors.len() > 0 {
    block(width: 100%, below: 14.4pt, {
      for (i, a) in authors.enumerate() {
        if i > 0 [, ]
        a.name
        let degree = a.at("degree", default: "")
        let position = a.at("title", default: "")
        if degree != "" { [, #degree] }
        if position != "" { [, #position] }
        let ns = a.affiliation_list.map(x => units.position(u => u == x.name)).filter(x => x != none).map(n => str(n + 1)).dedup()
        if ns.len() > 0 { super(ns.join(",")) }
      }
    })
    for (i,u) in units.enumerate() {
      block(width:100%, above: 0pt, below: 14.4pt, [#super(str(i + 1)) #u])
    }
    let choice = meta.at("corresponding_index", default: none)
    let emails = authors.filter(a => a.at("email", default: none) not in (none, ""))
    let recipient = if choice != none and choice >= 1 and choice <= authors.len() {
      authors.at(int(choice) - 1)
    } else if emails.len() == 1 { emails.first() } else { none }
    if recipient != none {
      [*Corresponding Author:* #recipient.name]
      parbreak()
      let adr = meta.at("correspondence_address", default: "")
      if adr != "" { adr; parbreak() }
      let tel = meta.at("correspondence_phone", default: "")
      if tel != "" { [Telephone: #tel]; parbreak() }
      let mail = recipient.at("email", default: none)
      if mail not in (none,"") { [E-mail: #mail]; parbreak() }
    }
  }
  else if not meta.is_blind {
    let adr = meta.at("correspondence_address", default: "")
    let tel = meta.at("correspondence_phone", default: "")
    if adr not in (none, "") or tel not in (none, "") {
      [*Corresponding Author:*]
      parbreak()
      if adr not in (none, "") { adr; parbreak() }
      if tel not in (none, "") { [Telephone: #tel]; parbreak() }
    }
  }
  if "abstract" in slots {
    heading[Abstract]
    slots.abstract
  }
  if meta.at("keywords", default:"") != "" { parbreak(); [*Keywords:* #meta.keywords]; parbreak() }
  set par(spacing: 20.4pt)
  show heading: set block(above: 20.4pt, below: 14.4pt, sticky: true)
  slots.at("body", default: [])
  if ("funding" in slots or "acknowledgements" in slots) and not meta.is_blind {
    heading[Acknowledgments]
    if "funding" in slots { slots.funding; parbreak() }
    slots.at("acknowledgements", default: [])
  }
  if "conflict-of-interest" in slots and not meta.is_blind {
    heading[Conflict of Interest]
    slots.at("conflict-of-interest")
  }
  if "informed-consent" in slots and not meta.is_blind {
    heading[Informed Consent]
    slots.at("informed-consent")
  }
  if slots.at("bibliography", default: []) not in ([], none, "") or slots.at("bib_entries", default: ()).len() > 0 {
    pagebreak(weak: true)
    heading[References]
    {
      show emph: it => it.body
      render-bib(slots.at("bibliography", default: []), size: 12pt, hanging-indent: 1.5em, leading: 15.6pt, entry-spacing: 15.6pt)
    }
  }
  if "figure-captions" in slots { pagebreak(weak: true); heading[Figure Captions]; slots.at("figure-captions") }
  if "tables" in slots { pagebreak(weak: true); slots.tables }
  if "appendix" in slots { pagebreak(weak: true); heading[Appendix]; slots.appendix }
}
