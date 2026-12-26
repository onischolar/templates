#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let authors = if meta.is_blind { () } else { meta.authors }
  let author-name(a) = {
    let en = a.at("name_en", default: "")
    if en != "" and en != a.name { [#en (#a.name)] } else { a.name }
  }
  let unit-name(u) = {
    let en = u.at("name_en", default: "")
    if en != "" { en } else { u.name }
  }
  let units = authors.map(a => a.affiliation_list.map(unit-name)).flatten().filter(s => s != "").dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: none,
    footer: context if counter(page).get().first() > 1 { align(right, counter(page).display("1")) })
  set text(font: latin-serif, size: 12pt, top-edge: 0.8em, bottom-edge: 0pt, lang: "en")
  set par(first-line-indent: 0pt, justify: false, leading: 14.4pt, spacing: 14.4pt)
  set par.line(numbering: n => text(size: 10pt, str(n))) if meta.at("line_numbers", default: false)
  show raw: set par.line(numbering: none)
  show figure: set par.line(numbering: none)
  show footnote.entry: set par.line(numbering: none)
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
  set table(align: left + top, fill: none, inset: (x: 4pt, y: 7.2pt), stroke: (_, y) => (
    top: if y == 0 { 0.75pt } else { none }, bottom: if y == 0 { 0.5pt } else { none }))
  show table.cell: set par(first-line-indent: 0pt, justify: false, leading: 14.4pt, spacing: 14.4pt)
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set block(above: 24pt, below: 24pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  set footnote.entry(clearance: 24pt, gap: 5pt)
  block(width: 100%, below: 14.4pt, text(weight: "bold", meta.title))
  if authors.len() > 0 {
    block(width: 100%, below: 14.4pt, {
      for (i, a) in authors.enumerate() {
        if i > 0 [, ]
        author-name(a)
        let degree = a.at("degree", default: "")
        if degree != "" { [, #degree] }
        let ns = a.affiliation_list.map(x => units.position(u => u == unit-name(x))).filter(x => x != none).map(n => str(n + 1)).dedup()
        if ns.len() > 0 { super(ns.join(",")) }
      }
    })
    for (i,u) in units.enumerate() {
      block(width:100%, above: 0pt, below: 14.4pt, [#super(str(i + 1)) #u])
    }
  }
  let short = meta.at("short_title", default: "")
  if short != "" { [*Short Title:* #short]; parbreak() }
  if authors.len() > 0 {
    let choice = meta.at("corresponding_index", default: none)
    let emails = authors.filter(a => a.at("email", default: none) not in (none, ""))
    let recipient = if choice != none and choice >= 1 and choice <= authors.len() {
      authors.at(int(choice) - 1)
    } else if emails.len() == 1 { emails.first() } else { none }
    if recipient != none {
      [*Corresponding Author:* #author-name(recipient)]
      parbreak()
      let adr = meta.at("correspondence_address", default: "")
      if adr != "" { adr; parbreak() }
      let mail = recipient.at("email", default: none)
      if mail not in (none,"") { [E-mail: #mail]; parbreak() }
      let additional = (meta.at("co_corresponding_index_2", default:none), meta.at("co_corresponding_index_3", default:none)).filter(n => n != none and n >= 1 and n <= authors.len() and n != choice).dedup()
      for n in additional {
        let a = authors.at(int(n) - 1)
        if a != recipient {
          [*Co-corresponding Author:* #author-name(a)]
          parbreak()
          let mail = a.at("email", default:none)
          if mail not in (none,"") { [E-mail: #mail]; parbreak() }
        }
      }
    }
  }
  else if not meta.is_blind {
    let adr = meta.at("correspondence_address", default: "")
    if adr not in (none, "") { [*Corresponding Author:* #adr]; parbreak() }
  }
  let wc = meta.at("word_count", default: none)
  if wc != none and wc > 0 { [*Total Word Count:* #str(int(wc))]; parbreak() }
  if "abstract" in slots {
    pagebreak()
    heading[Abstract]
    slots.abstract
    if "trial-registration" in slots {
      parbreak()
      [*Clinical Trial Registration:* #slots.at("trial-registration")]
    }
    if meta.at("keywords", default:"") != "" { parbreak(); [*Key Words:* #meta.keywords]; parbreak() }
    pagebreak()
  }
  set par(spacing: 20.4pt)
  show heading: set block(above: 20.4pt, below: 14.4pt, sticky: true)
  if "clinical-perspective" in slots { heading[Clinical Perspective]; slots.at("clinical-perspective") }
  if "abbreviations" in slots { heading[Non-standard Abbreviations and Acronyms]; slots.abbreviations }
  slots.at("body", default: [])
  if "acknowledgements" in slots and not meta.is_blind {
    heading[Acknowledgments]
    slots.acknowledgements
  }
  if "funding" in slots and not meta.is_blind { heading[Sources of Funding]; slots.funding }
  if "disclosures" in slots and not meta.is_blind { heading[Disclosures]; slots.disclosures }
  if "supplemental-material" in slots { heading[Supplemental Material]; slots.at("supplemental-material") }
  if slots.at("bibliography", default: []) not in ([], none, "") or slots.at("bib_entries", default: ()).len() > 0 {
    pagebreak(weak: true)
    heading[References]
    render-bib(slots.at("bibliography", default: []), size: 12pt, hanging-indent: 1.5em, leading: 14.4pt, entry-spacing: 14.4pt)
  }
  if "tables" in slots { pagebreak(weak: true); slots.tables }
  if "figures" in slots {
    pagebreak(weak: true)
    show figure.where(kind: image): f => { pagebreak(weak: true); f }
    slots.figures
  }
  if "appendix" in slots { pagebreak(weak: true); heading[Appendix]; slots.appendix }
  if "novelty-significance" in slots { heading[Novelty and Significance]; slots.at("novelty-significance") }
}
