#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let records = authors.map(a => a.affiliation_list).flatten()
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: [])
  let has(x) = x not in (none, "", [])
  let units = records.map(u => u.name).filter(has).dedup()
  let face = zh-serif
  let size = 9.6pt
  let pitch = 15.4pt
  let lead = pitch - size
  let width = 210mm - 134pt
  let gutter = 19pt
  let row(c, fs: size, pp: pitch, font: face, weight: "regular", where: left,
      above: 0pt, below: 0pt) = if has(c) {
    block(width: 100%, above: above, below: below, {
      set text(font: font, size: fs, weight: weight, top-edge: fs, bottom-edge: 0pt)
      let ld = calc.max(2pt, pp - fs)
      set par(first-line-indent: 0pt, leading: ld, spacing: ld, justify: where == left)
      align(where, c)
    })
  }
  let names(en: false) = authors.filter(a => not en or has(a.at("name_en", default: ""))).map(a => {
    let n = if en { a.name_en } else { a.name }
    let ids = a.affiliation_list.map(u => units.position(v => v == u.name)).filter(i => i != none).dedup()
    [#n#if units.len() > 1 and ids.len() > 0 { super(ids.map(i => str(i + 1)).join(",")) }]
  }).join(if en { [　] } else { [　　] })
  let affiliation(en: false) = units.enumerate().map(((i, u)) => {
    let rec = records.find(x => x.name == u and has(x.at("name_en", default: "")))
    let n = if en { if rec == none { "" } else { rec.name_en } } else { u }
    if has(n) { if units.len() > 1 { [#(i + 1). #n] } else { [#n] } }
  }).filter(x => x != none).join(if en { [; ] } else { [；] })
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 67pt, top: 60pt, bottom: 70pt), columns: 2,
    header-ascent: 6pt, footer-descent: 45%,
    header: context {
      let physical = counter(page).get().first()
      let folio = physical + calc.max(0, g("start_page") - 1)
      set text(font: face, size: 7.5pt, top-edge: 7.5pt, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
      if physical == 1 {
        grid(columns: (1fr, auto, 1fr), align: (left, center, right), row-gutter: 2pt,
          [#if has(g("volume")) { [第 #g("volume") 卷] } #if has(g("issue")) { [第 #g("issue") 期] }],
          [管　理　学　报],
          text(font: latin-serif, [#if has(g("volume")) { [Vol. #g("volume")] } #if has(g("issue")) { [ No. #g("issue")] }]),
          [#if has(g("year")) { [#g("year") 年] } #if has(g("month")) { [#g("month") 月] }],
          text(font: latin-serif, [Chinese Journal of Management]),
          text(font: latin-serif, [#g("month_en") #g("year")]))
      } else {
        let running = if has(g("running_title")) { g("running_title") } else { meta.title }
        if calc.odd(folio) or not named {
          align(right, [管理学报 #if has(g("volume")){[#g("volume") 卷]} #if has(g("issue")){[#g("issue") 期]} #g("year")])
        } else {
          align(left, [#running #if authors.len() > 0 { [——#authors.map(a => a.name).join("　")] }])
        }
      }
      line(length: 100%, stroke: .55pt)
    },
    footer: context {
      let n = counter(page).get().first() + calc.max(0, g("start_page") - 1)
      align(if calc.odd(n) { right } else { left }, text(font: latin-serif, size: 8pt, [· #n ·]))
    })
  set columns(gutter: gutter)
  set text(font: face, size: size, lang: "zh", top-edge: size, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: lead, spacing: lead, justify: true)
  let front = {
    if has(g("doi")) { row([DOI编码：#g("doi")], font: latin-serif, fs: 8.2pt, pp: 14pt) }
    row(meta.title, fs: 19.7pt, pp: 26.2pt, font: zh-strong, where: center, above: 20pt, below: 18pt)
    if has(g("subtitle")) { row([——#g("subtitle")], fs: 16pt, pp: 22pt, font: zh-strong, where: center) }
    if authors.len() > 0 {
      row(names(), fs: 13.1pt, pp: 18pt, font: zh-fangsong, where: center, below: 3pt)
      if has(affiliation()) { row([（#affiliation()）], fs: 11.2pt, pp: 16pt, where: center, below: 8pt) }
    }
    pad(x: 21pt, {
      if has(s("abstract")) {
        row([#text(font: zh-strong)[摘要：]#s("abstract")], fs: 9.7pt, pp: 15.7pt, font: zh-kai)
      }
      if meta.keywords_list.len() > 0 {
        row([#text(font: zh-strong)[关键词：]#meta.keywords_list.join("；")], fs: 9.7pt, pp: 15.7pt, font: zh-kai)
      }
      let metadata = (
        if has(g("classification")) { [中图法分类号：#g("classification")] } else { [] },
        if has(g("document_code")) { [文献标志码：#g("document_code")] } else { [] },
        if has(g("article_number")) { [文章编号：#g("article_number")] } else { [] },
      ).filter(has)
      if metadata.len() > 0 { row(metadata.join(h(1em)), fs: 9.7pt, pp: 15.7pt) }
    })
    if has(g("title_en")) {
      row(g("title_en"), fs: 9.7pt, pp: 15.7pt, font: latin-serif,
        weight: "bold", where: center, above: 18pt)
    }
    if authors.len() > 0 and has(names(en: true)) {
      row(names(en: true), fs: 9.7pt, pp: 15.7pt, font: latin-serif, where: center)
    }
    if authors.len() > 0 and has(affiliation(en: true)) {
      row([(#affiliation(en: true))], fs: 9.7pt, pp: 15.7pt, font: latin-serif, where: center)
    }
    if has(s("abstract-en")) {
      row([#strong[Abstract:] #s("abstract-en")], fs: 9.7pt, pp: 15.7pt, font: latin-serif, above: 4pt)
    }
    if meta.keywords_en_list.len() > 0 {
      row([#strong[Key words:] #meta.keywords_en_list.join("; ")], fs: 9.7pt, pp: 15.7pt, font: latin-serif)
    }
  }
  let notes = {
    if named and has(g("received")) { row([#text(font: zh-strong)[收稿日期：]#g("received")], fs: 8.2pt, pp: 14pt) }
    if named and has(g("funding")) { row([#text(font: zh-strong)[基金项目：]#g("funding")], fs: 8.2pt, pp: 14pt) }
    if named and has(g("author_bio")) { row([#text(font: zh-strong)[作者简介：]#g("author_bio")], fs: 8.2pt, pp: 14pt) }
  }
  context {
    if measure(front, width: width).height + measure(notes, width: width).height < 665pt {
      place(top, scope: "parent", float: true, clearance: 16pt, front)
      if has(notes) { place(bottom, scope: "parent", float: true, clearance: 9pt, { line(length: 15%, stroke: .4pt); notes }) }
    } else {
      set page(columns: 1)
      front
      if has(notes) { line(length: 15%, stroke: .4pt); notes }
      pagebreak(weak: true)
    }
  }
  set heading(numbering: "1.1")
  show heading: h => context block(width: 100%, sticky: true, above: lead, below: lead, {
    let fs = if h.level == 1 { 11.2pt } else { 9.7pt }
    set text(font: zh-strong, size: fs, top-edge: fs, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: pitch - fs, spacing: lead)
    h
  })
  set footnote(numbering: "①")
  set footnote.entry(clearance: 12pt, gap: 4pt)
  show footnote.entry: set text(size: 8.2pt, top-edge: 8.2pt, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  set figure(numbering: "1", gap: 4pt)
  set figure.caption(separator: h(.6em))
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(scope: "column"): f => { place.flush(); f }
  show figure: set block(above: pitch, below: pitch)
  show figure.caption: f => block(width: 100%, sticky: f.position == top, align(center, {
    set text(font: zh-strong, size: 8.2pt, top-edge: 8.2pt, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
    f
  }))
  set table(align: left + top, inset: (x: 2pt, y: 2pt))
  show table: set text(size: 8.2pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  s("body")
  if has(s("appendix")) {
    let app-label = [附录]
    let app = s("appendix")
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
  if named and has(s("acknowledgements")) { row([致谢：#s("acknowledgements")]) }
  if has(s("bibliography")) {
    row([参　考　文　献], font: zh-strong, where: center, fs: 9.6pt, above: lead)
    render-bib(s("bibliography"), size: 8.2pt, leading: 6.2pt, hanging-indent: 14pt)
  }
  if named and has(g("editor")) { row([（编辑　#g("editor")）], fs: 8.2pt, pp: 14.4pt, where: right) }
  if named and has(g("corresponding_author")) { row([通讯作者：#g("corresponding_author")], fs: 8.2pt, pp: 14.4pt) }
}
