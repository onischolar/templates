#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let authors = if meta.is_blind { () } else { meta.authors }
  let units = authors.map(a => a.affiliation_list.map(i => i.name)).flatten().filter(s => s != "").dedup()
  let bodyfont = latin-sans
  let headfont = latin-serif
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (left: 2.5cm, right: 2.5cm, top: 2.5cm, bottom: 100pt), numbering: none, footer-descent: 15pt,
    footer: context align(right, text(font: bodyfont, size: 11pt, str(counter(page).get().first()))))
  set text(font: bodyfont, size: 11pt, lang: "en", top-edge: 0.8em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, justify: false, leading: 11.35pt, spacing: 17.35pt)
  set par.line(numbering: n => text(size: 10pt, str(n)), number-clearance: 14pt)
  show raw: set par.line(numbering: none)
  show figure: set par.line(numbering: none)
  show footnote.entry: set par.line(numbering: none)
  set heading(numbering: none)
  show heading: set text(font: headfont, size: 12pt, weight: "bold")
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(weight: "regular", style: "italic")
  show heading: set block(above: 16pt, below: 17.35pt, sticky: true)
  show ref: it => if it.element != none and it.element.func() == heading and it.element.numbering == none {
    link(it.target, it.element.body)
  } else { it }
  set figure(numbering: "1", gap: 10pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure: set block(above: 20.15pt, below: 20.15pt)
  show figure.caption: it => block(width: 100%, sticky: it.position == top, align(left, {
    if it.kind == image { [Fig. #it.counter.display(it.numbering). #it.body] } else { it }
  }))
  set table(align: left + top, inset: (x: 4pt, y: 2.4pt), stroke: (_, y) => (
    top: if y == 0 { 0.75pt } else { none }, bottom: if y == 0 { 0.5pt } else { none }))
  show table.cell: set par(first-line-indent: 0pt, justify: false, leading: 9pt, spacing: 9pt)
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set block(above: 20.15pt, below: 20.15pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  set footnote.entry(clearance: 20.15pt, gap: 5pt)
  let major(body) = {
    set heading(numbering: none)
    show heading: set text(size: 13pt)
    heading(body)
  }
  let type = meta.at("article_type", default: "Research Article")
  align(center, {
    set text(font: headfont, size: 14pt, weight: "bold", style: "italic")
    set par(leading: 11.2pt, spacing: 11.2pt)
    type
    parbreak()
    meta.title
  })
  if authors.len() > 0 {
    v(22pt)
    align(center, {
      for (i, a) in authors.enumerate() {
        if i > 0 [, ]
        a.name
        let ns = a.affiliation_list.map(x => units.position(n => n == x.name)).filter(x => x != none).map(n => numbering("a", n + 1)).dedup()
        if ns.len() > 0 { super(ns.join(",")) }
      }
    })
    v(26pt)
    for (i, u) in units.enumerate() {
      block(width: 100%, above: 0pt, below: 17.35pt, [#super(numbering("a", i + 1)) #u])
    }
  }
  let short = meta.at("short_title", default: "")
  if short != "" { v(18pt); [Short Title: #short]; parbreak() }
  if authors.len() > 0 {
    let choice = meta.at("corresponding_index", default: none)
    let emails = authors.filter(a => a.at("email", default: none) not in (none, ""))
    let recipient = if choice != none and choice >= 1 and choice <= authors.len() {
      authors.at(int(choice) - 1)
    } else if emails.len() == 1 { emails.first() } else { none }
    if recipient != none {
      [Corresponding Author:]
      parbreak()
      recipient.name
      parbreak()
      let mail = recipient.at("email", default: none)
      if mail not in (none, "") { [E-mail address: #mail]; parbreak() }
    }
  }
  let keywords = meta.at("keywords", default: "")
  if keywords.len() > 0 { [Keywords: #keywords]; parbreak() }
  if "abstract" in slots {
    pagebreak()
    major[Abstract]
    slots.abstract
    pagebreak()
  }
  slots.at("body", default: [])
  let extracts = (
    ("acknowledgements", "Acknowledgement"),
    ("statement-of-ethics", "Statement of Ethics"),
    ("conflict-of-interest", "Conflict of Interest Statement"),
    ("funding", "Funding Sources"),
    ("author-contributions", "Author Contributions"),
    ("data-availability", "Data Availability Statement"),
  ).filter(x => x.first() in slots and not meta.is_blind)
  if extracts.len() > 0 {
    pagebreak(weak: true)
    major[Statements]
    for (key, title) in extracts {
      heading(title)
      slots.at(key)
    }
  }
  if slots.at("bibliography", default: []) not in ([], none, "") or slots.at("bib_entries", default: ()).len() > 0 {
    pagebreak(weak: true)
    major[References]
    render-bib(slots.at("bibliography", default: []), size: 11pt, hanging-indent: 1.5em, leading: 11.35pt, entry-spacing: 17.35pt)
  }
  if "appendix" in slots { pagebreak(weak: true); major[Appendix]; slots.appendix }
  if "figure-legends" in slots { pagebreak(weak: true); major[Figure Legends]; slots.at("figure-legends") }
  if "tables" in slots { pagebreak(weak: true); slots.tables }
}
