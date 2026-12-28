#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let slot(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let authors = if meta.is_blind { () } else { meta.authors }
  let body-font = ("Times New Roman",) + latin-serif
  let head-font = ("Arial",) + latin-sans
  set document(title: if has(meta.title) { meta.title } else { "Proceedings paper" }, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 1in, y: 1.25in), numbering: none)
  set text(font: body-font, size: 10pt, top-edge: 10pt, bottom-edge: 0pt, lang: "en")
  set par(first-line-indent: .5in, leading: 2pt, spacing: 2pt, justify: true)
  set heading(numbering: none)
  show heading: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
  show heading: set block(width: 100%, above: 10pt, below: 2pt, sticky: true)
  show heading: set text(font: head-font, size: 10pt, weight: "regular")
  show heading.where(level: 1): set text(size: 12pt, top-edge: 12pt, weight: "bold")
  show heading.where(level: 1): set block(above: 12pt)
  show heading.where(level: 2): set text(size: 12pt, top-edge: 12pt)
  show heading.where(level: 3): h => underline(h)
  show heading.where(level: 4): h => underline(h)
  show heading.where(level: 5): h => underline(h)
  show heading.where(level: 6): h => underline(h)
  show quote.where(block: true): q => block(above: 12pt, below: 12pt, inset: (x: .5in), {
    set par(first-line-indent: 0pt, justify: true)
    q.body
  })
  set figure(gap: 4pt)
  show figure: set align(center)
  show figure: set block(above: 12pt, below: 12pt)
  show figure.where(kind: image): set figure.caption(position: top)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: c => block(width: 100%, sticky: true, below: 4pt, {
    set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
    if c.numbering != none {
      strong([#c.supplement #c.counter.display(c.numbering)])
      parbreak()
    }
    emph(c.body)
  })
  show: oni-figures.with(layout: p => context {
    let content-width = 210mm - 2in
    let measured-width = measure(p.body, width: content-width).width
    let w = calc.min(content-width, measured-width)
    align(center, block(width: w, sticky: true, align(left, p.captions)))
    align(center, p.body)
    if p.note != none { align(center, block(width: w, align(left, p.note))) }
    p.footnotes
  })
  set table(align: left + top)
  show table.cell: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  set math.equation(numbering: "(1)")
  let anchor(n) = label("aect-endnote-" + str(n))
  set footnote(numbering: "(1)")
  set footnote.entry(separator: none, gap: 0pt, clearance: 0pt)
  show footnote.entry: _ => []
  show footnote: f => context {
    let n = counter(footnote).at(f.location()).first()
    link(anchor(n), [(#n)])
    [#metadata((number: n, body: f.body)) <aect-endnote>]
  }
  if has(meta.title) {
    block(width: 100%, sticky: true, below: 4pt, align(center, { set par(leading: 2.8pt, spacing: 2.8pt, justify: false, first-line-indent: 0pt); text(font: head-font, size: 14pt, top-edge: 14pt, weight: "bold", meta.title) }))
  }
  for a in authors {
    let units = a.affiliation_list.map(u => u.at("name", default: "")).filter(has).dedup()
    let fields = (a.name, units.join("; "), a.at("email", default: "")).filter(has)
    align(center, { set par(justify: false, first-line-indent: 0pt); fields.join(", ") })
  }
  if has(slot("abstract")) {
    block(width: 100%, inset: (x: .5in), above: 12pt, {
      set par(first-line-indent: 0pt, justify: true)
      [#strong[Abstract:] #slot("abstract")]
    })
  }
  if meta.keywords_list.len() > 0 {
    block(width: 100%, inset: (x: .5in), {
      set par(first-line-indent: 0pt, justify: true)
      [#strong[Keywords:] #meta.keywords_list.join("; ")]
    })
  }
  slot("body")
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
  context {
    let notes = query(<aect-endnote>)
    if notes.len() > 0 or has(slot("notes")) {
      heading(numbering: none)[Endnotes]
      set text(size: 9pt, top-edge: 9pt)
      set par(first-line-indent: 0pt, hanging-indent: .25in, leading: 2pt, spacing: 2pt, justify: true)
      for item in notes {
        let n = item.value.number
        [#metadata(none)#anchor(n)#[(#n)] #h(.12in) #item.value.body]
        parbreak()
      }
      if has(slot("notes")) { slot("notes") }
    }
  }
  if has(slot("bibliography")) {
    heading(numbering: none)[References]
    set par(first-line-indent: 0pt, justify: true)
    render-bib(slot("bibliography"), size: 10pt, leading: 2pt, entry-spacing: 2pt, hanging-indent: .5in)
  }
  if not meta.is_blind and has(slot("acknowledgements")) {
    heading(numbering: none)[Acknowledgments]
    set par(first-line-indent: 0pt, justify: true)
    slot("acknowledgements")
  }
}
