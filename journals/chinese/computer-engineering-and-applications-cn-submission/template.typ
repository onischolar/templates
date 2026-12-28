#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let all-units = authors.map(units).flatten()
  let unit-names = all-units.map(u => u.name).dedup()
  let author-line(en: false) = authors.filter(a => has(a.at(if en { "name_en" } else { "name" }, default: ""))).map(a => {
    let key = if en { "name_en" } else { "name" }
    let indexes = units(a).map(u => unit-names.position(x => x == u.name) + 1).dedup()
    let corr = if a.at("corresponding", default: false) { "+" } else { "" }
    [#a.at(key)#if indexes.len() > 0 or corr != "" { super(indexes.map(str).join(",") + corr) }]
  }).join(if en { [,　] } else { [，] })
  let addresses(en: false) = {
    let result = ()
    for (i, name) in unit-names.enumerate() {
      let unit = if en { all-units.find(u => u.name == name and has(u.at("name_en", default: ""))) } else { none }
      let value = if en { if unit != none { unit.name_en } else { "" } } else { name }
      if has(value) { result.push([#(i + 1).#value]) }
    }
    result.join(linebreak())
  }
  let emails = authors.filter(a => a.at("corresponding", default: false) and has(a.at("email", default: ""))).map(a => a.email).dedup()
  let notes = if named {
    (
      if has(get("funding")) { [*基金项目：* #get("funding")] },
      if has(get("author_bio")) { [*作者简介：* #get("author_bio")] },
    ).filter(has)
  } else { () }
  let journal-name = [#text(font: latin-serif, style: "italic")[Computer Engineering and Applications]　计算机工程与应用]
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(
    paper: "a4",
    margin: (top: 32mm, bottom: 32mm, left: 14mm, right: 20mm),
    columns: 2,
    numbering: "1",
    header: context {
      let no = counter(page).get().first()
      set text(font: zh-serif, size: 9.5pt)
      set par(first-line-indent: 0pt)
      let short = if named and authors.len() > 0 and has(get("short_title")) { [#authors.first().name#if authors.len() > 1 [ 等]：#get("short_title")] } else { journal-name }
      grid(columns: (1fr, 8fr, 1fr),
        align(left, if calc.even(no) { counter(page).display() }),
        align(center, if no > 1 and calc.odd(no) { short } else { journal-name }),
        align(right, if calc.odd(no) { counter(page).display() }),
      )
      line(length: 100%, stroke: 0.9pt)
      v(-1.8pt)
      line(length: 100%, stroke: 0.4pt)
    },
    footer: [],
  )
  set columns(gutter: 16pt)
  set text(font: zh-serif, size: 10pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 20pt, all: true), leading: 6.4pt, spacing: 6.4pt, justify: true)
  let row(content, size: 10.5pt, font: zh-serif, language: "zh", weight: "regular", gap: 5pt, sticky: false, justify: false) = if has(content) {
    block(width: 100%, below: gap, sticky: sticky, {
      set text(font: font, size: size, lang: language, weight: weight)
      set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: justify)
      align(left, content)
    })
  }
  let front = {
    row(meta.title, size: 16pt, weight: "bold", gap: 24pt, sticky: true)
    if authors.len() > 0 {
      row(author-line(), size: 12pt, font: zh-fangsong, gap: 7pt, sticky: true)
      row(addresses(), font: zh-serif, gap: 3pt)
      if emails.len() > 0 { row([#text("+") 通信作者 E-mail：#emails.join("；")], gap: 12pt) }
    }
    if has(slot("abstract")) { row([#text(font: zh-strong, weight: "bold")[摘　要：]#slot("abstract")], font: zh-kai, gap: 2pt, justify: true) }
    if meta.keywords_list.len() > 0 { row([#text(font: zh-strong, weight: "bold")[关键词：]#meta.keywords_list.join("；")], font: zh-kai, gap: 2pt) }
    let indexing = (
      if has(get("document_code")) { [文献标志码：#get("document_code")] },
      if has(get("classification")) { [中图分类号：#get("classification")] },
    ).filter(has)
    if indexing.len() > 0 { row(indexing.join([　　]), gap: 10pt) }
    if has(meta.at("title_en", default: "")) or has(slot("abstract-en")) {
      v(10pt)
      row(meta.at("title_en", default: ""), font: latin-serif, language: "en", size: 12pt, weight: "bold", gap: 8pt, sticky: true)
      if authors.len() > 0 {
        row(author-line(en: true), font: latin-serif, language: "en", sticky: true, gap: 8pt)
        row(addresses(en: true), font: latin-serif, language: "en", gap: 12pt)
      }
      if has(slot("abstract-en")) { row([*Abstract:* #slot("abstract-en")], font: latin-serif, language: "en", gap: 3pt, justify: true) }
      if meta.keywords_en_list.len() > 0 { row([*Key words:* #meta.keywords_en_list.join("; ")], font: latin-serif, language: "en") }
    }
  }
  let notes-block = if notes.len() > 0 {
    block(width: 100%, {
      line(length: 25%, stroke: 0.7pt)
      for note in notes {
        row(note, size: 9pt, gap: 2pt, justify: true)
      }
    })
  } else { [] }
  context {
    if oni-exceeds-page(front + notes-block, share: 0.9) {
      set page(columns: 1)
      if notes.len() > 0 { place(bottom, float: true, clearance: 7pt, notes-block) }
      front
    } else {
      place(top, scope: "parent", float: true, clearance: 10pt, front)
      if notes.len() > 0 { place(bottom, scope: "parent", float: true, clearance: 7pt, notes-block) }
    }
  }
  set heading(numbering: "1.1.1", supplement: [节])
  show heading: set par(first-line-indent: 0pt, leading: 6.4pt, spacing: 6.4pt, justify: false)
  show heading: set block(above: 6.4pt, below: 6.4pt, sticky: true)
  show heading.where(level: 1): set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading.where(level: 2): set text(font: zh-strong, size: 11pt, weight: "bold")
  show heading.where(level: 3): set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show heading.where(level: 4): set text(font: zh-serif, size: 10pt, weight: "bold")
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  set figure(numbering: "1", gap: 3pt)
  show figure: set block(above: 6.4pt, below: 6.4pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  set figure.caption(separator: [　])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set text(font: zh-strong, size: 9pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  show table.cell: set text(font: zh-serif, size: 7.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.8pt, spacing: 4.8pt, justify: false)
  set table(align: left + top, inset: (x: 3pt, y: 2pt))
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  slot("body")
  if has(slot("appendix")) {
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
  if named and has(slot("acknowledgements")) {
    heading(numbering: none)[致谢]
    slot("acknowledgements")
  }
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    set page(columns: 1)
    heading(numbering: none)[参考文献：]
    render-bib(slot("bibliography"), size: 9pt, leading: 9.5pt, entry-spacing: 9.5pt, hanging-indent: 2em)
  }
}
