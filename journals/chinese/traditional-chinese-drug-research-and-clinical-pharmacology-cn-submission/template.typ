#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let continued-mark = context {
    let tables = query(selector(figure.where(kind: table)).before(here()))
    if tables.len() > 0 {
      let t = tables.last()
      text(size: 9pt)[续表#numbering(t.numbering, ..t.counter.at(t.location()))]
    }
  }
  show: oni-academic-defaults.with(continued: (none, continued-mark, continued-mark))
  let p(k, d: "") = meta.at(k, default: d)
  let s(k) = slots.at(k, default: none)
  let filled(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let all-units = authors.map(a => a.at("affiliation_list", default: ())).flatten()
  let units = all-units.map(a => a.name).filter(filled).dedup()
  let en-unit(name) = {
    let u = all-units.find(x => x.name == name and filled(x.at("name_en", default: "")))
    if u != none { u.name_en }
  }
  let author-name(a, en: false) = {
    let ids = a.at("affiliation_list", default: ()).map(u => u.name).filter(n => n in units).dedup().map(n => str(units.position(x => x == n)+1))
    let n = if en { a.at("name_en", default: "") } else { a.name }
    [#n#if units.len() > 1 and ids.len() > 0 { super(ids.join(",")) }]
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
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(leading: 4pt, spacing: 4pt, first-line-indent: 0pt)
  let notes = ()
  if named {
    for (k, label) in (("received_date","收稿日期"),("author_bio","作者简介"),("corresponding_info","通信作者"),("funding","基金项目")) {
      if filled(p(k)) { notes.push([#label：#p(k)]) }
    }
  }
  front(meta.title, size: 18pt, font: zh-strong, weight: "bold", pitch: 24pt, after: 12pt, sticky: true)
  if notes.len() > 0 { footnote(numbering: _ => [], notes.join(linebreak())) }
  if authors.len() > 0 {
    let entries = units.enumerate().map(((i,u)) => [#if units.len() > 1 {[#(i+1). ]}#u])
    front([#authors.map(a => author-name(a)).join("，")#if entries.len() > 0 {[，［#entries.join("；")］]}], size: 11pt, pitch: 17pt)
  }
  if filled(s("abstract")) {
    show regex("(目的|方法|结果|结论)[：: ]"): strong
    front([#strong[摘要：]#s("abstract")])
  }
  if meta.keywords_list.len() > 0 { front([#strong[关键词：]#meta.keywords_list.join("；")]) }
  if filled(p("clinical_registration")) { front([临床试验注册：#p("clinical_registration")]) }
  let codes = ()
  if filled(p("clc")) { codes.push([中图分类号：#p("clc")]) }
  if filled(p("document_code")) { codes.push([文献标志码：#p("document_code")]) }
  if filled(p("article_number")) { codes.push([文章编号：#p("article_number")]) }
  if codes.len() > 0 { front(codes.join(h(2em))) }
  if filled(p("publication_doi")) { front([doi：#p("publication_doi")]) }
  if filled(p("title_en")) {
    front(p("title_en"), font: latin-serif, weight: "bold", size: 12pt, pitch: 18pt, after: 5pt, sticky: true)
  }
  let en-authors = authors.filter(a => filled(a.at("name_en", default: "")))
  if en-authors.len() > 0 {
    front(en-authors.map(a => author-name(a, en: true)).join(", "), font: latin-serif)
  }
  let en-entries = ()
  for (i,u) in units.enumerate() {
    if filled(en-unit(u)) { en-entries.push([#if units.len() > 1 {[#(i+1). ]}#en-unit(u)]) }
  }
  if en-entries.len() > 0 { front([［#en-entries.join("; ")］], font: latin-serif) }
  if filled(s("abstract-en")) {
    show regex("(Objective|Methods|Results|Conclusion|Conclusions)[：: ]"): strong
    front([#strong[Abstract: ]#s("abstract-en")], font: latin-serif)
  }
  if meta.keywords_en_list.len() > 0 { front([#strong[Keywords: ]#meta.keywords_en_list.join("; ")], font: latin-serif) }
  v(8pt)
  set heading(numbering: (..n) => {
    let a = n.pos()
    numbering("1.1.1.1", a.first() - if p("intro_heading", d: "one") == "zero" {1} else {0}, ..a.slice(1))
  })
  show heading: set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
  show heading: set block(above: 6pt, below: 6pt, sticky: true)
  set figure(numbering: "1")
  show figure: set block(above: 6pt, below: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(1em))
  show figure.caption: set text(size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
  show figure.caption: set block(above: 3pt, below: 3pt)
  show figure.caption: set align(center)
  show table: it => align(center, block(breakable: true, stroke: (bottom: 0.5pt), it))
  show table.cell: set text(size: 10pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)", number-align: end)
  show: oni-figures.with(translated: (image: [Figure], table: [Table]))
  s("body")
  if named and filled(s("acknowledgements")) {
    heading(numbering: none)[致谢]
    s("acknowledgements")
  }
  if named and filled(p("author_contributions")) {
    heading(numbering: none)[作者贡献]
    p("author_contributions")
  }
  if filled(p("competing_interests")) {
    heading(numbering: none)[利益冲突]
    p("competing_interests")
  }
  if filled(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering: "附录 A.1")
    s("appendix")
  }
  if filled(s("bibliography")) {
    heading(numbering: none)[参考文献：]
    render-bib(s("bibliography"), size: 10.5pt, leading: 5pt, entry-spacing: 5pt)
  }
}
