#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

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
  show: oni-figures.with(layout: p => {
    let cap = block(width: 100%, sticky: p.above, above: if p.above {0pt} else {5pt}, below: if p.above {5pt} else {0pt}, {
      set text(font: zh-strong, size: 9pt, top-edge: 9pt, bottom-edge: 0pt, weight: "bold")
      set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
      align(center, p.captions)
    })
    if p.above { p.words; cap; align(center, p.body) } else { align(center, p.body); cap }
    if p.note != none {
      block(width: 100%, above: 3pt, align(left, text(font: zh-serif, size: 7.5pt, p.note)))
    }
    p.footnotes
  })
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let has(v) = v not in (none, "", [], [ ], ())
  let people = if meta.is_blind {()} else {meta.authors}
  let units = people.map(a => a.affiliation_list).flatten().filter(u => has(u.name)).dedup(key: u => u.name)
  let names = people.map(a => {
    let ids = a.affiliation_list.filter(u => has(u.name)).map(u => str(units.position(v => v.name == u.name) + 1)).dedup()
    if has(a.name) { [#a.name#if units.len() > 1 and ids.len() > 0 {super(ids.join(","))}] }
  }).filter(has).join([，])
  let addresses = units.enumerate().map(((i, u)) => [#if units.len() > 1 { [#(i+1). ] }#u.name]).join([；])
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: (x: 90pt, y: 72pt), numbering: "1", number-align: center)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 5.25pt, spacing: 5.25pt, justify: true)
  let row(c, fs: 10.5pt, face: zh-serif, where: left, pitch: 15.75pt, gap: 2pt, weight: "regular", sticky: false) = if has(c) {
    block(width: 100%, above: gap, below: gap, sticky: sticky, {
      set text(font: face, size: fs, weight: weight, top-edge: fs, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: pitch - fs, spacing: pitch - fs, justify: where == left)
      align(where, c)
    })
  }
  // The official manuscript Word file places these identity fields above the title.
  if not meta.is_blind {
    for (k, label) in (("received", "收稿日期："), ("funding", "基金项目："), ("author_bio", "作者简介：")) {
      if has(get(k)) { row([#strong(label)#get(k)], fs: 9pt, pitch: 13.5pt) }
    }
    let mails = people.filter(a => a.at("corresponding", default: false)).map(a => a.at("email", default: "")).filter(has).dedup()
    let contact = (get("correspondence"), get("contact"), mails.join("；")).filter(has).join("；")
    if has(contact) { row([#strong[通信作者：]#contact], fs: 9pt, pitch: 13.5pt) }
  }
  row(meta.title, fs: 15pt, face: zh-strong, pitch: 22.5pt, where: center, gap: 10pt, sticky: true, weight: "bold")
  row(names, fs: 12pt, face: zh-kai, pitch: 18pt, where: center, gap: 3pt)
  if has(addresses) { row([（#addresses）], fs: 7.5pt, pitch: 11.25pt) }
  if has(slot("abstract")) { row([#strong[摘　要：]#slot("abstract")], fs: 9pt, pitch: 13.5pt) }
  if meta.keywords_list.len() > 0 { row([#strong[关键词：]#meta.keywords_list.join("；")], fs: 9pt, pitch: 13.5pt) }
  let marks = ()
  for (k, l) in (("clc", "中图分类号："),("document_code", "文献标志码："),("article_number", "文章编号：")) {
    if has(get(k)) { marks.push([#strong(l)#get(k)]) }
  }
  if marks.len() > 0 { row(marks.join(h(1.5em)), fs: 9pt, pitch: 13.5pt) }
  if has(get("title_en")) { row(get("title_en"), fs: 15pt, face: latin-serif, pitch: 22.5pt, where: center, weight: "bold", gap: 6pt) }
  if people.len() > 0 and has(people.first().at("name_en", default: "")) {
    row(people.first().name_en, fs: 9pt, face: latin-serif, pitch: 13.5pt, where: center)
  }
  // The journal does not require an English abstract. If the author supplies one, retain it.
  if has(slot("abstract-en")) { row([#strong[Abstract: ]#slot("abstract-en")], fs: 9pt, face: latin-serif, pitch: 13.5pt) }
  if meta.keywords_en_list.len() > 0 { row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")], fs: 9pt, face: latin-serif, pitch: 13.5pt) }
  v(6pt, weak: true)
  set footnote.entry(separator: line(length: 35%, stroke: .5pt), clearance: 7pt, gap: 4pt)
  show footnote.entry: set text(font: zh-serif, size: 7.5pt, top-edge: 7.5pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3.75pt, spacing: 3.75pt, justify: false)
  set heading(numbering: "1.1", supplement: [节])
  show heading.where(level: 1): set text(font: zh-serif, size: 12pt, weight: "bold", top-edge: 12pt)
  show heading.where(level: 1): set par(first-line-indent: 0pt, leading: 6pt, justify: false)
  show heading.where(level: 1): set block(above: 12pt, below: 6pt, sticky: true)
  show heading.where(level: 1): h => {
    if h.numbering != none and h.body in ([前言], [引言], [序言]) {
      counter(heading).update(0)
      text(font: zh-serif, size: 10.5pt, weight: "regular", h.body)
    } else { h }
  }
  show heading.where(level: 2): set text(font: zh-serif, size: 10.5pt, weight: "bold")
  show heading.where(level: 2): set par(first-line-indent: 0pt, leading: 5.25pt, justify: false)
  show heading.where(level: 2): set block(above: 5.25pt, below: 5.25pt, sticky: true)
  show heading.where(level: 3): it => [#h(-21pt)#text(font: zh-kai, size: 10.5pt)[#if it.numbering != none {counter(heading).display(it.numbering); h(.5em)}#it.body　]]
  show heading.where(level: 4): set text(font: zh-serif, size: 10.5pt, weight: "bold")
  show heading.where(level: 4): set par(first-line-indent: 0pt, leading: 5.25pt, justify: false)
  show heading.where(level: 4): set block(above: 5.25pt, below: 5.25pt, sticky: true)
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.5em))
  show figure: set block(above: 6pt, below: 6pt)
  set table(align: left + top)
  show table.cell: set text(font: zh-serif, size: 7.5pt, top-edge: 7.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3.75pt, spacing: 3.75pt, justify: false)
  set math.equation(numbering: "(1)", number-align: end)
  if has(slot("body")) { oni-run-in-headings(slot("body"), levels: (3,)) }
  if not meta.is_blind and has(slot("acknowledgements")) { row([#strong[致谢：]#slot("acknowledgements")]) }
  if has(slot("appendix")) { render-appendix(oni-run-in-headings(slot("appendix"), levels: (3,))) }
  if has(slot("bibliography")) {
    block(width: 100%, sticky: true, above: 9pt, below: 5pt, text(font: zh-strong, size: 10.5pt)[参考文献：])
    render-bib(slot("bibliography"), size: 9pt, leading: 4.5pt, hanging-indent: 1.5em)
  }
}
