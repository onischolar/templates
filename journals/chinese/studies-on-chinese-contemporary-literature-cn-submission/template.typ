#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show: oni-academic-defaults
  show: oni-figures
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let good(v) = v not in (none, "", [], [ ])
  let signed = not meta.is_blind
  let authors = if signed { meta.authors } else { () }
  let units = authors.map(a => a.affiliation_list).flatten().map(u => u.name).filter(good).dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 31.75mm, y: 25.4mm))
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 20.7pt, spacing: 20.7pt, justify: true)
  // Consecutive native endnotes, including explanatory notes and citation notes.
  let target(n) = label("ccl-endnote-" + str(n))
  let mark(n) = numbering("1", n)
  let bib-targets = slots.bib_entries.filter(e => e.target != none).map(e => label(e.target))
  show link: it => if it.dest in bib-targets { it.body } else { it }
  set footnote(numbering: mark)
  set footnote.entry(separator: [], clearance: 0pt, gap: 0pt)
  show footnote.entry: _ => []
  show footnote: f => context {
    let n = counter(footnote).at(f.location()).first()
    super(link(target(n), mark(n)))
  }
  let row(c, size: 10.5pt, font: zh-serif, pos: left, weight: "regular", pitch: 31.2pt, above: 0pt, below: 0pt, sticky: false) = block(width: 100%, above: above, below: below, sticky: sticky, {
    set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: calc.max(1pt, pitch - size), spacing: calc.max(1pt, pitch - size), justify: pos == left)
    align(pos, c)
  })
  row(meta.title, size: 20pt, font: zh-strong, weight: "bold", pos: center, pitch: 46.8pt, below: 10pt, sticky: true)
  if good(m("subtitle")) { row([——#m("subtitle")], size: 18pt, font: zh-kai, pos: center, pitch: 46.8pt, below: 10pt, sticky: true) }
  if authors.len() > 0 { row(authors.map(a => a.name).join("　"), size: 12pt, font: zh-kai, pos: center, pitch: 31.2pt, below: 10pt, sticky: true) }
  if good(s("abstract")) { row([#text(font: zh-strong)[内容提要：]#s("abstract")], font: zh-fangsong, below: 20.7pt) }
  if meta.keywords_list.len() > 0 { row([#text(font: zh-strong)[关键词：]#meta.keywords_list.join("　")], below: 26pt) }
  set heading(numbering: (..args) => {
    let n = args.pos()
    if n.len() == 1 { numbering("一、", n.last()) }
    else if n.len() == 2 { numbering("（一）", n.last()) }
    else if n.len() == 3 { numbering("1.", n.last()) }
    else { numbering("（1）", n.last()) }
  }, supplement: [节])
  show heading: set text(font: zh-serif, weight: "bold", size: 10.5pt)
  show heading.where(level: 1): set text(size: 14pt, top-edge: 14pt)
  show heading.where(level: 1): set align(center)
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 19pt, below: 17.2pt, sticky: true)
  show quote.where(block: true): set text(font: zh-kai, size: 10.5pt)
  show quote.where(block: true): set block(width: 100%, inset: (left: 2em), above: 20.7pt, below: 20.7pt)
  show quote.where(block: true): set par(first-line-indent: 0pt, leading: 20.7pt, spacing: 20.7pt)
  set figure(numbering: "1", gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表], gap: 6pt)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.5em))
  show figure.caption: set text(font: zh-serif, size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  show figure.caption: set align(center)
  show figure: set block(above: 8pt, below: 8pt)
  set table(align: left + top)
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  s("body")
  if good(s("appendix")) { render-appendix(s("appendix")) }
  if signed and good(m("funding")) { row([#m("funding")], above: 20.7pt) }
  if signed and good(s("acknowledgements")) { row(s("acknowledgements"), above: 20.7pt) }
  context {
    let notes = query(footnote)
    let manual = s("bib_manual")
    if notes.len() > 0 or good(manual) {
      row([注释：], above: 20.7pt, below: 20.7pt, sticky: true)
      for f in notes {
        let n = counter(footnote).at(f.location()).first()
        row([#mark(n)#target(n) #f.body], below: 20.7pt)
      }
      if good(manual) { row(manual) }
    }
  }
  if good(m("title_en")) { row(m("title_en"), font: latin-serif, size: 14pt, weight: "bold", pos: center, above: 20.7pt, below: 5pt, sticky: true) }
  if good(s("abstract-en")) { row([*Abstract:* #s("abstract-en")], font: latin-serif, below: 20.7pt) }
  if meta.keywords_en_list.len() > 0 { row([*Keywords:* #meta.keywords_en_list.join("; ")], font: latin-serif) }
  if units.len() > 0 { row([〖作者单位：#units.join("；")〗], pos: right, above: 20.7pt) }
}
