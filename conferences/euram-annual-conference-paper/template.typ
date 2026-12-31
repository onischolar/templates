#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let get(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let title = meta.title
  let lead = 15.6pt
  set document(title: if has(title) { title } else { "Conference paper" }, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: top + right)
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, top-edge: 12pt, bottom-edge: 0pt, lang: "en")
  set par(first-line-indent: (amount: .5in, all: true), leading: lead, spacing: lead, justify: false)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead)
  show heading: set block(width: 100%, above: lead, below: lead, sticky: true)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(style: "italic", weight: "regular")
  show heading.where(level: 5): set text(style: "italic", weight: "regular")
  show heading.where(level: 6): set text(style: "italic", weight: "regular")
  set figure(gap: 5pt)
  show figure.caption: set text(size: 12pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: lead, spacing: lead)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show table.cell: set par(first-line-indent: 0pt, leading: lead, spacing: lead)
  set table(align: left + top)
  set math.equation(numbering: "(1)")
  show: oni-figures.with(layout: p => {
    if p.kind == table { p.captions; p.body }
    else { p.body; p.captions }
    if p.note != none { align(left, p.note) }
    p.footnotes
  })
  let title-line() = if has(title) {
    block(width: 100%, sticky: true, below: lead, align(center, strong(title)))
  }
  title-line()
  if authors.len() > 0 {
    align(center, authors.map(a => a.name).join(", "))
    for a in authors {
      let units = a.affiliation_list.map(u => u.at("name", default: "")).filter(has).dedup()
      if units.len() > 0 { align(center, [#a.name — #units.join("; ")]) }
    }
  }
  if has(slot("abstract")) {
    align(center, strong[Abstract])
    set par(first-line-indent: 0pt)
    slot("abstract")
  }
  if meta.keywords_list.len() > 0 {
    block(width: 100%, above: lead, [#emph[Keywords:] #meta.keywords_list.join("; ")])
  }
  if has(slot("body")) {
    pagebreak(weak: true)
    title-line()
    slot("body")
  }
  if has(slot("ai-declaration")) {
    heading(numbering: none)[Disclosure of AI use]
    slot("ai-declaration")
  }
  if named and has(slot("acknowledgements")) {
    heading(numbering: none)[Acknowledgments]
    slot("acknowledgements")
  }
  if has(slot("bibliography")) {
    heading(numbering: none)[References]
    render-bib(slot("bibliography"), size: 12pt, leading: lead, entry-spacing: lead, hanging-indent: .5in)
  }
  if has(slot("appendix")) {
    counter(heading).update(0)
    set heading(supplement: [Appendix], numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "Appendix " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    let doc = slot("appendix")
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(body, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: n => letter + str(n))
      set math.equation(numbering: n => "(" + letter + str(n) + ")")
      body
    }
    if cuts.len() == 0 {
      heading(numbering: none)[Appendix A]
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        let stop = cuts.at(i + 1, default: nodes.len())
        nodes.at(start)
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
      }
    }
  }
}
