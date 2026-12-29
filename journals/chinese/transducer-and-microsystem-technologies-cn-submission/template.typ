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
  show: oni-figures.with(translated: (image: [Fig], table: [Tab]))
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let good(v) = v not in (none, "", [], [ ])
  let signed = not meta.is_blind
  let authors = if signed { meta.authors } else { () }
  let affiliations = authors.map(a => a.affiliation_list).flatten()
  let units = affiliations.map(u => u.name).filter(good).dedup()
  let english-authors = authors.filter(a => good(a.at("name_en", default: "")))
  let byline(en: false) = (if en { english-authors } else { authors }).map(a => {
    let ids = a.affiliation_list.map(u => u.name).filter(n => n in units).dedup().map(n => str(units.position(x => x == n) + 1))
    let name = if en and good(a.at("name_en", default: "")) { a.name_en } else { a.name }
    [#name#if units.len() > 1 and ids.len() > 0 { super(ids.join(",")) }]
  }).join(if en { ", " } else { [　] })
  let addresses(en: false) = units.enumerate().map(((i,u)) => {
    let x = affiliations.find(r => r.name == u and good(r.at("name_en", default: "")))
    [#if units.len() > 1 [#(i + 1). ]#if en and x != none { x.name_en } else { u }]
  }).join(linebreak())
  set document(title: meta.title, author: authors.map(a => a.name))
  let frame = (paper: "a4", margin: (x: 25mm, y: 25mm), numbering: "1", number-align: bottom + center,
    header: context {
      set text(font: zh-serif, size: 9pt)
      align(center, [传感器与微系统])
      grid(columns: (1fr,1fr), align: (left,right), text("https://sensor.iisci.net"), text("st_chinasensor@vip.126.com"))
    })
  set page(..frame, columns: 2)
  set columns(gutter: 7mm)
  set text(font: zh-serif, lang: "zh", size: 10.5pt, top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 5.25pt, spacing: 5.25pt, justify: true)
  let row(c, size: 10.5pt, font: zh-serif, pos: left, weight: "regular", above: 0pt, below: 5.25pt, sticky: false) = block(width: 100%, above: above, below: below, sticky: sticky, {
    set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt, justify: pos == left)
    align(pos, c)
  })
  let front = {
    row(meta.title, size: 18pt, font: zh-strong, pos: center, below: 9pt, sticky: true)
    if authors.len() > 0 { row(byline(), font: zh-kai, pos: center, below: 6pt, sticky: true) }
    if units.len() > 0 { row([（#addresses()）], font: zh-strong, pos: center, below: 8pt) }
    if good(s("abstract")) { row([*摘 要：*#s("abstract")]) }
    if meta.keywords_list.len() > 0 { row([*关键词：*#meta.keywords_list.join("；")]) }
    if good(m("classification")) { row([*中图分类号：*#m("classification")]) }
    if good(m("document_type")) { row([*文献标识码：*#m("document_type")]) }
    if good(m("title_en")) or good(s("abstract-en")) or meta.keywords_en_list.len() > 0 or english-authors.len() > 0 {
      if good(m("title_en")) { row(m("title_en"), size: 18pt, font: latin-serif, weight: "bold", pos: center, above: 5pt, below: 9pt, sticky: true) }
      if english-authors.len() > 0 { row(byline(en: true), font: latin-serif, pos: center, below: 6pt, sticky: true) }
      if units.len() > 0 and (english-authors.len() > 0 or affiliations.any(a => good(a.at("name_en", default: "")))) { row([(#addresses(en: true))], font: latin-serif, weight: "bold", pos: center, below: 8pt) }
      if good(s("abstract-en")) { row([*Abstract:* #s("abstract-en")], font: latin-serif) }
      if meta.keywords_en_list.len() > 0 { row([*Keywords:* #meta.keywords_en_list.join("; ")], font: latin-serif) }
    }
  }
  let first-notes = {
    if signed and (good(m("received_date")) or good(m("funding"))) {
      row(line(length: 25%, stroke: .45pt), below: 4pt)
      if good(m("received_date")) { row([收稿日期：#m("received_date")], below: 3pt) }
      if good(m("funding")) { row([基金项目：#m("funding")], below: 3pt) }
    }
  }
  let body = s("body")
  context {
    let front-height = measure(front, width: 160mm).height
    let note-height = measure(first-notes, width: 160mm).height
    if not good(body) {
      set page(..frame, columns: 1)
      front
      first-notes
    } else if front-height + note-height > 600pt {
      set page(..frame, columns: 1)
      if note-height > 0pt and note-height < 170pt {
        place(bottom, float: true, clearance: 7pt, first-notes)
        front
      } else {
        front
        first-notes
      }
    } else {
      place(top, scope: "parent", float: true, clearance: 8pt, front)
      if note-height > 0pt { place(bottom, scope: "parent", float: true, clearance: 7pt, first-notes) }
    }
  }
  set heading(numbering: "1.1.1", supplement: [节])
  show heading: set text(font: zh-serif, size: 10.5pt)
  show heading.where(level: 1): set text(font: zh-strong)
  show heading.where(level: 2): set text(font: zh-kai)
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 6pt, below: 5.25pt, sticky: true)
  set figure(numbering: "1", gap: 6pt)
  show figure.where(kind: table): set figure(supplement: [表], gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  set figure.caption(separator: h(.5em))
  show figure.caption: set text(font: zh-serif, size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt, justify: false)
  show figure.caption: set align(center)
  show figure: set block(above: 6pt, below: 6pt)
  set table(align: left + top)
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  body
  if good(s("appendix")) { render-appendix(s("appendix")) }
  if signed and good(s("acknowledgements")) { row([致谢：#s("acknowledgements")]) }
  if good(s("bibliography")) {
    row([参考文献], font: zh-strong, above: 6pt, sticky: true)
    render-bib(s("bibliography"), size: 10.5pt, leading: 5.25pt, entry-spacing: 5.25pt)
  }
  if signed {
    if good(m("author_bio")) { row([第一作者中文简介：#m("author_bio")], above: 6pt) }
    if good(m("corresponding_bio")) { row([通信作者简介：#m("corresponding_bio")]) }
    let contacts = authors.filter(a => a.at("corresponding", default: false) and good(a.at("email", default: "")))
    if not good(m("corresponding_bio")) and contacts.len() > 0 { row([通信作者：#contacts.map(a => [#a.name，#a.email]).join("；")]) }
  }
}
