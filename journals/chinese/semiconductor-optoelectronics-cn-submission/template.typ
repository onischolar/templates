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
  show: oni-figures
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let good(v) = v not in (none, "", [], [ ])
  let signed = not meta.is_blind
  let authors = if signed { meta.authors } else { () }
  let affiliations = authors.map(a => a.affiliation_list).flatten()
  let units = affiliations.map(u => u.name).filter(good).dedup()
  let byline(en: false) = authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a => {
    let ids = a.affiliation_list.map(u => u.name).filter(n => n in units).dedup().map(n => str(units.position(x => x == n) + 1))
    let name = if en and good(a.at("name_en", default: "")) { a.name_en } else { a.name }
    [#name#if units.len() > 1 and ids.len() > 0 { super(ids.join(",")) }]
  }).join(if en { ", " } else { [　] })
  let addresses(en: false) = units.enumerate().map(((i,u)) => {
    let x = affiliations.find(r => r.name == u and good(r.at("name_en", default: "")))
    [#if units.len() > 1 [#(i + 1). ]#if en and x != none { x.name_en } else { u }]
  }).join(linebreak())
  set document(title: meta.title, author: authors.map(a => a.name))
  let frame = (paper: "a4", margin: (x: 25.4mm, top: 30mm, bottom: 25.4mm), numbering: "·1·", number-align: bottom + right,
    header: context {
      set text(font: zh-serif, size: 9pt)
      if calc.odd(counter(page).get().first()) {
        grid(columns: (1fr, 1fr), align: (left, right),
          [《半导体光电》],
          if authors.len() > 0 { text(font: zh-kai, authors.first().name + " 等：" + meta.title) } else { text(font: zh-kai, meta.title) })
      } else {
        text(font: latin-serif, weight: "bold", [SEMICONDUCTOR OPTOELECTRONICS])
      }
    })
  set page(..frame, columns: 2)
  set columns(gutter: 7.48mm)
  set text(font: zh-serif, lang: "zh", size: 10.5pt, top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 3.15pt, spacing: 3.15pt, justify: true)
  let row(c, size: 10.5pt, font: zh-serif, pos: left, weight: "regular", above: 0pt, below: 5.25pt, sticky: false) = block(width: 100%, above: above, below: below, sticky: sticky, {
    set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 3.15pt, spacing: 3.15pt, justify: pos == left)
    align(pos, c)
  })
  let front = {
    if good(m("section")) or good(m("doi")) { row([#if good(m("section")) { text(font: zh-kai, size: 14pt, m("section")) } #if good(m("doi")) [ DOI：#m("doi")]], below: 8pt) }
    row(meta.title, size: 22pt, font: zh-strong, pos: center, below: 9pt, sticky: true)
    if authors.len() > 0 { row(byline(), size: 14pt, font: zh-fangsong, pos: center, below: 6pt, sticky: true) }
    if units.len() > 0 { row([（#addresses()）], font: zh-kai, pos: center, below: 8pt) }
    if good(s("abstract")) { row([#h(2em)#text(font: zh-strong)[摘要：]#text(font: zh-kai, s("abstract"))]) }
    if meta.keywords_list.len() > 0 { row([#h(2em)#text(font: zh-strong)[关键词：]#meta.keywords_list.join("；")]) }
    let codes = ()
    for (k, label) in (("classification", "中图分类号"), ("document_type", "文献标识码"), ("article_id", "文章编号")) {
      if good(m(k)) { codes.push([#text(font: zh-strong)[#label：]#m(k)]) }
    }
    if codes.len() > 0 { row([#h(2em)#codes.join(h(1em))]) }
    if good(m("title_en")) or good(s("abstract-en")) or meta.keywords_en_list.len() > 0 or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {
      if good(m("title_en")) { row(m("title_en"), size: 12pt, font: latin-serif, weight: "bold", pos: center, above: 5pt, below: 9pt, sticky: true) }
      if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) { row(byline(en: true), size: 12pt, font: latin-serif, pos: center, below: 6pt, sticky: true) }
      if units.len() > 0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) { row([(#addresses(en: true))], size: 9pt, font: latin-serif, weight: "bold", pos: center, below: 8pt) }
      if good(s("abstract-en")) { row([#h(2em)*Abstract:* #s("abstract-en")], font: latin-serif) }
      if meta.keywords_en_list.len() > 0 { row([#h(2em)*Key words:* #meta.keywords_en_list.join("; ")], font: latin-serif) }
    }
  }
  let first-notes = {
    if signed and (good(m("received_date")) or good(m("funding"))) {
      row(line(length: 25%, stroke: .45pt), below: 4pt)
      if good(m("received_date")) { row([#text(font: zh-strong)[收稿日期：]#m("received_date")], size: 9pt, below: 3pt) }
      if good(m("funding")) { row([#text(font: zh-strong)[基金项目：]#m("funding")], size: 9pt, below: 3pt) }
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
  let first = if body == none { none } else { body.at("children", default: (body,)).find(v => v.func() == heading and v.depth == 1) }
  let intro = first != none and first.body in ([引言], [前言], [绪论], [Introduction])
  set heading(numbering: (..ns) => {
    let n = ns.pos()
    numbering("1.1.1", ..(if intro { (n.first() - 1,) + n.slice(1) } else { n }))
  }, supplement: [节])
  show heading: set text(font: zh-serif, size: 10.5pt)
  show heading.where(level: 1): set text(font: zh-serif, size: 14pt)
  show heading.where(level: 2): set text(font: zh-strong)
  show heading.where(level: 3): set text(font: zh-kai)
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 6pt, below: 5.25pt, sticky: true)
  set figure(numbering: "1", gap: 6pt)
  show figure.where(kind: table): set figure(supplement: [表], gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  set figure.caption(separator: h(.5em))
  show figure.caption: set text(font: zh-serif, size: 9pt)
  show figure.where(kind: table): it => { show figure.caption: set text(font: zh-strong, size: 9pt); it }
  show figure.caption: set par(first-line-indent: 0pt, leading: 3.15pt, spacing: 3.15pt, justify: false)
  show figure.caption: set align(center)
  show figure: set block(above: 6pt, below: 6pt)
  set table(align: left + top)
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3.15pt, spacing: 3.15pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  body
  if good(s("appendix")) { render-appendix(s("appendix")) }
  if signed and good(s("acknowledgements")) { row([致谢：#s("acknowledgements")]) }
  if good(s("bibliography")) {
    row([参考文献], font: zh-strong, above: 6pt, sticky: true)
    render-bib(s("bibliography"), size: 7.5pt, leading: 3.15pt, entry-spacing: 3.15pt)
  }
  if signed {
    if good(m("author_bio")) { row([#text(font: zh-strong)[作者简介：]#text(font: zh-kai, m("author_bio"))], above: 6pt) }
    if good(m("corresponding_bio")) { row([#text(font: zh-strong)[通信作者简介：]#text(font: zh-kai, m("corresponding_bio"))]) }
    for (k, label) in (("postal_contact", "通信地址"), ("postal_code", "邮编"), ("contact_phone", "联系电话")) {
      if good(m(k)) { row([#label：#m(k)]) }
    }
    let contacts = authors.filter(a => good(a.at("email", default: "")))
    if contacts.len() > 0 { row([电子邮箱：#contacts.map(a => [#a.name，#a.email]).join("；")]) }
  }
}
