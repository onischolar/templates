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
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let good(v) = v not in (none, "", [], [ ])
  let signed = not meta.is_blind
  let authors = if signed { meta.authors } else { () }
  let affiliations = authors.map(a => a.affiliation_list).flatten()
  let units = affiliations.map(u => u.name).filter(good).dedup()
  let names(en: false) = authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a => {
    let ids = a.affiliation_list.map(u => u.name).filter(n => n in units).dedup().map(n => str(units.position(x => x == n) + 1))
    let name = if en and good(a.at("name_en", default: "")) { a.name_en } else { a.name }
    [#name#if units.len() > 1 and ids.len() > 0 { super(ids.join(",")) }#if a.at("corresponding", default: false) { super("*") }]
  }).join(if en { ", " } else { [，] })
  let addresses(en: false) = units.enumerate().map(((i,u)) => {
    let v = affiliations.find(a => a.name == u and good(a.at("name_en", default: "")))
    [#if units.len() > 1 [#(i + 1). ]#if en and v != none { v.name_en } else { u }]
  }).join(if en { "; " } else { "；" })
  let corresponding = authors.filter(a => a.at("corresponding", default: false) and good(a.at("email", default: "")))
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 25mm, y: 25mm), numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, lang: "zh", size: 12pt, top-edge: 12pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 7pt, spacing: 7pt, justify: true)
  let row(c, size: 10.5pt, font: zh-serif, pos: left, weight: "regular", above: 0pt, below: 6pt, sticky: false, style: "normal") = block(width: 100%, above: above, below: below, sticky: sticky, {
    set text(font: font, size: size, weight: weight, style: style, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: pos == left)
    align(pos, c)
  })
  let categories = (research: "论著", special: "专题研究", review: "综述", editorial: "述评", report: "研究报道", case: "病例报告")
  let article = m("article_type")
  if article in categories.keys() and (good(s("body")) or good(s("abstract"))) { row([·#categories.at(article)·], pos: right, sticky: true) }
  row(meta.title, size: 20pt, font: zh-serif, weight: "bold", pos: center, below: 10pt, sticky: true)
  if authors.len() > 0 { row(names(), size: 12pt, font: zh-kai, pos: center, below: 6pt, sticky: true) }
  if units.len() > 0 { row(addresses(), size: 10.5pt, pos: center, below: 8pt) }
  let notes = ()
  if signed {
    for (k,label) in (("funding", "基金项目"), ("author_bio", "作者简介"), ("equal_contribution", "共同第一作者")) {
      if good(m(k)) { notes.push([#text(weight: "bold", label)：#m(k)]) }
    }
    let cor-notes = ()
    if corresponding.len() > 0 { cor-notes.push(corresponding.map(a => [#a.name，E-mail：#a.email]).join("；")) }
    if good(m("corresponding_bio")) { cor-notes.push(m("corresponding_bio")) }
    if cor-notes.len() > 0 { notes.push([*通信作者：*#cor-notes.join("；")]) }
  }
  if notes.len() > 0 {
    footnote(numbering: n => [], {
      set text(font: zh-serif, size: 9pt, top-edge: 9pt, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
      notes.join(linebreak())
    })
    counter(footnote).update(0)
  }
  if good(s("abstract")) { row([*摘要：*#s("abstract")]) }
  if meta.keywords_list.len() > 0 { row([*关键词：*#meta.keywords_list.join("；")]) }
  if good(m("doi")) { row([DOI：#m("doi")], size: 9pt) }
  if good(m("title_en")) or good(s("abstract-en")) or meta.keywords_en_list.len() > 0 or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {
    if good(m("title_en")) { row(m("title_en"), size: 16pt, font: latin-serif, weight: "bold", pos: center, above: 8pt, below: 8pt, sticky: true) }
    if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) { row(names(en: true), font: latin-serif, pos: center, below: 6pt, sticky: true) }
    if units.len() > 0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) { row(addresses(en: true), font: latin-serif, style: "italic", pos: center) }
    if corresponding.len() > 0 { row([Corresponding author: #corresponding.map(a => [#if good(a.at("name_en", default: "")) { a.name_en } else { a.name }, E-mail: #a.email]).join("; ")], font: latin-serif, size: 9pt, style: "italic", pos: center) }
    if good(s("abstract-en")) { row([*Abstract:* #s("abstract-en")], font: latin-serif) }
    if meta.keywords_en_list.len() > 0 { row([*Keywords:* #meta.keywords_en_list.join("; ")], font: latin-serif, below: 12pt) }
  }
  let body = s("body")
  let first = if body == none { none } else { body.at("children", default: (body,)).find(v => v.func() == heading and v.depth == 1) }
  let intro = first != none and first.body in ([引言], [前言], [绪论], [Introduction])
  set heading(numbering: (..args) => {
    let n = args.pos()
    if intro and n.len() == 1 and n.first() == 1 { [] }
    else { numbering("1.1.1", ..(if intro { (n.first() - 1,) + n.slice(1) } else { n })) }
  }, supplement: [节])
  show heading: set text(font: zh-strong, size: 12pt)
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 3): set text(font: zh-serif, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 8pt, below: 7pt, sticky: true)
  show heading.where(level: 1): it => if intro and it.body == first.body { [] } else { it }
  set figure(numbering: "1", gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表], gap: 6pt)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.5em))
  show figure.caption: set text(font: zh-strong, size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  show figure.caption: set align(center)
  show figure: set block(above: 7pt, below: 7pt)
  set table(align: left + top)
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  body
  if good(s("appendix")) { render-appendix(s("appendix")) }
  if signed and good(s("acknowledgements")) { row([致谢：#s("acknowledgements")]) }
  let ethics=if signed{m("ethics")}else{m("anonymous_ethics")}
  if good(ethics) { row([*伦理审查与知情同意*　#ethics]) }
  if good(m("conflict")) { row([*利益冲突声明*　#m("conflict")]) }
  if good(s("bibliography")) {
    row([参考文献], size: 12pt, font: zh-strong, above: 8pt, sticky: true)
    render-bib(s("bibliography"), size: 10.5pt, leading: 5pt, entry-spacing: 5pt)
  }
  if signed and good(m("received_date")) { row([收稿日期：#m("received_date")], size: 9pt, pos: right) }
}
