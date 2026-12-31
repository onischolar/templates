#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  let meta = if meta.is_blind { meta + (ai_statement: meta.at("ai_statement_blind", default: "")) } else { meta }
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
  show: oni-figures.with(layout: p => {
    let cap = block(width: 100%, sticky: p.above, above: if p.above {0pt} else {5pt}, below: if p.above {5pt} else {0pt}, {
      set text(font: zh-strong, size: 9pt, weight: "bold", top-edge: 9pt, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
      align(center, p.captions)
    })
    if p.above { p.words; cap; align(center, p.body) } else { align(center, p.body); cap }
    if p.note != none { block(width: 100%, above: 3pt, align(left, text(font: zh-kai, size: 9pt, p.note))) }
    p.footnotes
  })
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let has(v) = v not in (none, "", [], [ ], ())
  let people = if meta.is_blind {()} else {meta.authors}
  let units = people.map(a => a.affiliation_list).flatten()
  let cn-units = units.map(u => u.name).filter(has).dedup()
  let cn-names = people.map(a => a.name).filter(has).join("　")
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: (x: 76pt, y: 72pt), numbering: "1", number-align: center)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6.5pt, spacing: 6.5pt, justify: true)
  set footnote(numbering: "①")
  set footnote.entry(separator: line(length: 36%, stroke: .5pt), clearance: 8pt, gap: 4pt)
  show footnote.entry: set text(font: zh-serif, size: 7.5pt, top-edge: 7.5pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  show footnote.entry: it => { show super: s => s.body; it }
  let notes = ()
  let fund = not meta.is_blind and has(get("funding"))
  if not meta.is_blind {
    if has(get("author_bio")) { notes.push([#strong[作者简介：]#get("author_bio")]) }
    if fund { notes.push([#strong[基金项目：]#get("funding")]) }
    if cn-units.len() > 0 { notes.push([#strong[作者单位：]#cn-units.join("；")]) }
    let mails = people.map(a => a.at("email", default: "")).filter(has).dedup()
    let contact = (get("contact"), mails.join("；")).filter(has).join("；")
    if has(contact) { notes.push([#strong[联系方式：]#contact]) }
  }
  let note = if notes.len() > 0 { footnote(numbering: _ => [], { for n in notes { n; parbreak() } }) }
  let row(c, fs: 12pt, face: zh-serif, where: left, pitch: 18pt, gap: 3pt, weight: "regular", inset: 0pt, sticky: false) = if has(c) {
    block(width: 100%, above: gap, below: gap, inset: (x: inset), sticky: sticky, {
      set text(font: face, size: fs, weight: weight, top-edge: fs, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: pitch - fs, spacing: pitch - fs, justify: where == left)
      align(where, c)
    })
  }
  row([#meta.title#note], fs: 24pt, face: zh-serif, pitch: 32pt, where: center, gap: 12pt, weight: "bold", sticky: true)
  if notes.len() > 0 { counter(footnote).update(0) }
  if has(get("subtitle")) { row([——#get("subtitle")], fs: 16pt, face: zh-fangsong, pitch: 24pt, where: center) }
  row(cn-names, fs: 12pt, face: zh-kai, where: center, gap: 5pt)

  if has(slot("abstract")) { row([#strong[［摘　要］]#slot("abstract")], fs: 10pt, face: zh-kai, pitch: 16.5pt, inset: 23pt) }
  if meta.keywords_list.len() > 0 { row([#strong[［关键词］]#meta.keywords_list.join("；")], fs: 10pt, face: zh-kai, pitch: 16.5pt, inset: 23pt) }
  let marks = ()
  for (k, l) in (("clc", "［中图分类号］"), ("document_code", "［文献标识码］")) {
    if has(get(k)) { marks.push([#strong(l)#get(k)]) }
  }
  if marks.len() > 0 { row(marks.join(h(1.5em)), fs: 10pt, pitch: 16pt, inset: 23pt) }
  v(8pt, weak: true)
  let hnum(..args) = {
    let n = args.pos()
    if n.len() == 1 { numbering("一、", n.last()) }
    else if n.len() == 2 { numbering("（一）", n.last()) }
    else if n.len() == 3 { numbering("1.", n.last()) }
    else if n.len() == 4 { numbering("（1）", n.last()) }
    else { numbering("1.1", ..n) }
  }
  set heading(numbering: hnum, supplement: [节])
  show heading.where(level: 1): set text(font: zh-strong, size: 10.5pt, weight: "bold", top-edge: 10.5pt)
  show heading.where(level: 1): set align(left)
  show heading.where(level: 1): set par(first-line-indent: 0pt, leading: 6pt, justify: false)
  show heading.where(level: 1): set block(above: 10pt, below: 9pt, sticky: true)
  show heading.where(level: 2): set text(font: zh-kai, size: 10.5pt, weight: "regular")
  show heading.where(level: 2): set par(first-line-indent: 0pt, leading: 6pt, justify: false)
  show heading.where(level: 2): set block(above: 4pt, below: 4pt, sticky: true)
  show heading.where(level: 3): it => text(font: zh-strong, weight: "bold")[#if it.numbering != none {counter(heading).display(it.numbering); h(.5em)}#it.body　]
  show heading.where(level: 4): it => text(font: zh-serif, weight: "bold")[#if it.numbering != none {counter(heading).display(it.numbering); h(.5em)}#it.body　]
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.5em))
  show figure: set block(above: 6pt, below: 6pt)
  set table(align: left + top, stroke: .5pt)
  show table: it => block(breakable: true, stroke: 1pt, it)
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  set math.equation(numbering: "(1)", number-align: end)
  if has(slot("body")) { oni-run-in-headings(slot("body"), levels: (3, 4)) }
  if not meta.is_blind and has(slot("acknowledgements")) { row([#strong[致谢：]#slot("acknowledgements")]) }
  if has(slot("appendix")) { render-appendix(oni-run-in-headings(slot("appendix"), levels: (3, 4))) }
  if has(get("ai_statement")) { row([#strong[AI使用说明：]#get("ai_statement")], fs: 10.5pt, pitch: 17pt) }
  if has(get("title_en")) { row(get("title_en"), fs: 14pt, face: latin-serif, pitch: 20pt, where: center, gap: 8pt, weight: "bold", sticky: true) }
  if has(slot("abstract-en")) { row([#strong[Abstract: ]#slot("abstract-en")], fs: 10pt, face: latin-serif, pitch: 16pt) }
  if meta.keywords_en_list.len() > 0 { row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")], fs: 10pt, face: latin-serif, pitch: 16pt) }
  let manual = slot("bib_manual")
  if has(manual) { footnote(manual) }
}
