#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let cont = block(width: 100%, align(left, text(size: 9pt)[（续表）]))
  show: oni-academic-defaults.with(continued: (none, cont, cont))
  let param(k, d: "") = meta.at(k, default: d)
  let slot(k) = slots.at(k, default: none)
  let ok(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let raw = authors.map(a => a.at("affiliation_list", default: ())).flatten()
  let units = raw.map(u => u.name).filter(ok).dedup()
  let unit-en(u) = {
    let match = raw.find(x => x.name == u and ok(x.at("name_en", default: "")))
    if match != none { match.name_en }
  }
  let author(a, en: false) = {
    let n = if en { a.at("name_en", default: "") } else {
      if a.name.match(regex("^[一-龥]{2}$")) != none { a.name.clusters().join("　") } else { a.name }
    }
    let ids = a.at("affiliation_list", default: ()).map(u => u.name).filter(u => u in units).dedup().map(u => str(units.position(x => x == u)+1))
    let marks = if units.len() > 1 { ids } else { () }
    if a.name == param("corresponding_author") { marks.push("*") }
    [#n#if marks.len() > 0 {super(marks.join(","))}]
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25mm, numbering: "1", number-align: center+bottom)
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6pt, spacing: 6pt, justify: true)
  let front(c, size: 10.5pt, font: zh-serif, weight: "regular", pitch: 16.5pt, after: 6pt, sticky: false) = block(width: 100%, above: 0pt, below: after, sticky: sticky, {
    set text(font: font, size: size, weight: weight, top-edge: 1em, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: pitch - size, spacing: pitch - size, justify: true)
    c
  })
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  let notes = ()
  if named {
    if ok(param("funding")) { notes.push([基金项目　#param("funding")]) }
    if ok(param("author_bio")) { notes.push([作者简介　#param("author_bio")]) }
    if ok(param("corresponding_info")) { notes.push([\*通讯作者　#param("corresponding_info")]) }
  }
  front(meta.title, size: 18pt, font: zh-strong, weight: "bold", pitch: 24pt, after: 8pt, sticky: true)
  if notes.len() > 0 { footnote(numbering: _ => [], notes.join(linebreak())) }
  if authors.len() > 0 { front(authors.map(a => author(a)).join("，"), size: 11pt, after: 5pt, sticky: units.len() > 0) }
  for (i,u) in units.enumerate() {
    front([#if units.len() > 1 {[#(i+1). ]}#u], after: 3pt)
  }
  if ok(slot("abstract")) {
    show regex("(目的|方法|结果|结论)[：: ]"): strong
    front([#strong[摘要] #h(1em)#slot("abstract")])
  }
  if meta.keywords_list.len() > 0 { front([#strong[关键词] #h(1em)#meta.keywords_list.join("；")]) }
  if ok(param("publication_doi")) { front([doi:#param("publication_doi")]) }
  if ok(param("title_en")) {
    front(param("title_en"), font: latin-serif, weight: "bold", size: 12pt, pitch: 18pt, sticky: true)
  }
  let en-au = authors.filter(a => ok(a.at("name_en", default: "")))
  if en-au.len() > 0 { front(en-au.map(a => author(a, en: true)).join(", "), font: latin-serif, after: 3pt) }
  for (i,u) in units.enumerate() {
    if ok(unit-en(u)) { front([#if units.len() > 1 {[#(i+1). ]}#unit-en(u)], font: latin-serif, after: 3pt) }
  }
  if named and ok(param("corresponding_en")) { front([#strong[\*Corresponding Author] #h(1em)#param("corresponding_en")], font: latin-serif, after: 3pt) }
  if ok(slot("abstract-en")) {
    show regex("(Objective|Methods|Results|Conclusion|Conclusions)[：: ]"): strong
    front([#strong[Abstract] #h(1em)#slot("abstract-en")], font: latin-serif)
  }
  if meta.keywords_en_list.len() > 0 {
    front([#strong[Keywords] #h(1em)#meta.keywords_en_list.join("; ")], font: latin-serif)
  }
  v(8pt)
  set heading(numbering: "1.1.1.1")
  show heading: set text(font: zh-strong, weight: "bold", size: 12pt)
  show heading: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
  show heading: set block(above: 6pt, below: 6pt, sticky: true)
  set figure(numbering: "1")
  show figure: set block(above: 6pt, below: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(1em))
  show figure.caption: set text(font: zh-strong, weight: "bold", size: 10pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  show figure.caption: set block(above: 3pt, below: 3pt)
  show figure.caption: set align(center)
  show table.cell: set text(size: 10pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  set math.equation(numbering: "(1)", number-align: end)
  show: oni-figures.with(translated: (image: [Figure], table: [Table]))
  slot("body")
  if ok(param("ethics_info")) { front([#strong[伦理审批：]#param("ethics_info")]) }
  if ok(param("competing_interests")) { front([#strong[利益冲突：]#param("competing_interests")]) }
  if named and ok(slot("acknowledgements")) {
    heading(numbering: none)[致谢]
    slot("acknowledgements")
  }
  if ok(slot("appendix")) {
    let app-label = [附录]
    let app = slot("appendix")
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }
    let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(numbering: app-item-number)
    show figure.where(kind: table): set figure(numbering: app-item-number)
    show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    app
  }
  if ok(slot("bibliography")) {
    heading(numbering: none)[参考文献：]
    render-bib(slot("bibliography"), size: 10.5pt, leading: 5pt, entry-spacing: 5pt)
  }
  if named and (ok(param("received_date")) or ok(param("revision_date"))) {
    let dates = ()
    if ok(param("received_date")) { dates.push([收稿日期：#param("received_date")]) }
    if ok(param("revision_date")) { dates.push([修回日期：#param("revision_date")]) }
    front(align(right,[（#dates.join("；")）]),size:9pt,pitch:14pt)
  }
}
