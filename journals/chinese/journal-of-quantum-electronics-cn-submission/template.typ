#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let supplied(x) = x not in (none, "", [], [ ])
  let value(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let affiliations = authors.map(a => a.at("affiliation_list", default: ())).flatten()
  let units = affiliations.map(a => a.name).filter(supplied).dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  // Single-column, readable draft geometry. The editorial guide mandates
  // bilingual manuscript matter and full reference entries, not issue typesetting.
  set page(paper: "a4", margin: (x: 25mm, y: 25mm), numbering: "1", number-align: center + bottom)
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6pt, spacing: 6pt, justify: true)
  let line-row(c, face: zh-serif, size: 12pt, alignment: left, strong: false, gap: 6pt, sticky: false) = block(width: 100%, above: 0pt, below: gap, sticky: sticky, {
    set text(font: face, size: size, weight: if strong { "bold" } else { "regular" })
    set par(first-line-indent: 0pt, leading: size * .5, spacing: size * .5, justify: alignment == left)
    align(alignment, c)
  })
  let person(a, english: false) = {
    let en = a.at("name_en", default: "")
    let nm = if english and supplied(en) { en } else { a.name }
    let matches = a.at("affiliation_list", default: ()).map(u => u.name).filter(n => n in units).dedup()
    let marks = matches.map(n => str(units.position(x => x == n) + 1))
    [#nm#if units.len() > 1 and marks.len() > 0 { super(marks.join(",")) }]
  }
  let addresses(english: false) = {
    let list = ()
    for (i, n) in units.enumerate() {
      let record = affiliations.find(a => a.name == n and supplied(a.at("name_en", default: "")))
      let nm = if english { if record != none { record.name_en } else { none } } else { n }
      if supplied(nm) { list.push(if units.len() > 1 { [#(i + 1). #nm] } else { nm }) }
    }
    list.join(if english { "; " } else { "；" })
  }
  let notes = ()
  if named {
    for (k, label) in (("funding", "基金项目"), ("funding_en", "Foundation"), ("author_bio", "第一作者简介"), ("corresponding_info", "通信作者简介"), ("contact_address", "通信地址")) {
      if supplied(value(k)) { notes.push([#strong[#label：]#value(k)]) }
    }
  }
  let identities = notes.len() > 0
  set footnote(numbering: n => str(calc.max(1, n - if identities { 1 } else { 0 })))
  set footnote.entry(indent: 0pt, gap: 3pt, clearance: 9pt, separator: line(length: 34%, stroke: .5pt))
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
  line-row(meta.title, face: zh-strong, size: 18pt, alignment: center, gap: 9pt, sticky: true)
  if identities { footnote(numbering: _ => [], notes.join(linebreak())) }
  if authors.len() > 0 { line-row(authors.map(a => person(a)).join("，"), alignment: center, gap: 3pt) }
  let cn = addresses()
  if supplied(cn) { line-row([（#cn）], size: 10.5pt, alignment: center, gap: 8pt) }
  if supplied(slot("abstract")) { line-row([#strong[摘　要：]#slot("abstract")], size: 11pt) }
  if meta.keywords_list.len() > 0 { line-row([#strong[关键词：]#meta.keywords_list.join("；")], size: 11pt) }
  if supplied(value("clc")) { line-row([#strong[中图分类号：]#value("clc")], size: 10.5pt) }
  if supplied(value("title_en")) {
    line-row(value("title_en"), face: latin-serif, size: 14pt, alignment: center, strong: true, gap: 8pt, sticky: true)
    if authors.len() > 0 { line-row(authors.map(a => person(a, english: true)).join(", "), face: latin-serif, alignment: center, size: 11pt, gap: 3pt) }
    let en = addresses(english: true)
    if supplied(en) { line-row([(#en)], face: latin-serif, alignment: center, size: 10.5pt, gap: 8pt) }
  }
  if supplied(slot("abstract-en")) { line-row([#strong[Abstract: ]#slot("abstract-en")], face: latin-serif, size: 11pt) }
  if meta.keywords_en_list.len() > 0 { line-row([#strong[Key words: ]#meta.keywords_en_list.join("; ")], face: latin-serif, size: 11pt, gap: 9pt) }
  set heading(numbering: "1.1.1")
  show heading: set text(font: zh-strong, size: 12pt)
  show heading.where(level: 1): set text(size: 14pt)
  show heading: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
  show heading.where(level: 1): set par(leading: 4pt)
  show heading: set block(above: 6pt, below: 6pt, sticky: true)
  set figure(numbering: "1")
  show figure: set block(above: 8pt, below: 8pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(1em))
  show figure.caption: set text(font: zh-serif, size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt, justify: false)
  show figure.caption: set align(center)
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt, justify: false)
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  set math.equation(numbering: "(1)", number-align: end)
  show math.equation.where(block: true): set block(above: 6pt, below: 6pt)
  slot("body")
  if supplied(slot("appendix")) {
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
  if named and supplied(slot("acknowledgements")) {
    heading(numbering: none)[致谢]
    slot("acknowledgements")
  }
  if supplied(slot("bibliography")) {
    heading(numbering: none)[参考文献]
    render-bib(slot("bibliography"), size: 10.5pt, leading: 5.25pt, entry-spacing: 5.25pt)
  }
}
