#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let has(x) = x not in (none, "", [], [ ])
  let val(key) = meta.at(key, default: "")
  let section(key) = slots.at(key, default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let affiliation-data = authors.map(a => a.at("affiliation_list", default: ())).flatten()
  let distinct = affiliation-data.map(a => a.name).filter(has).dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 25mm, y: 25mm), numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6pt, spacing: 6pt, justify: true)
  let identity(a, en: false) = {
    let v = a.at("name_en", default: "")
    if en and has(v) { v } else { a.name }
    let related = a.at("affiliation_list", default: ()).map(u => u.name).filter(n => n in distinct).dedup()
    if distinct.len() > 1 and related.len() > 0 {
      super(related.map(n => str(distinct.position(v => v == n) + 1)).join(","))
    }
  }
  let units(en: false) = {
    let rows = ()
    for (i, n) in distinct.enumerate() {
      let u = affiliation-data.find(a => a.name == n and has(a.at("name_en", default: "")))
      let a = if en { if u != none { u.name_en } else { none } } else { n }
      if has(a) { rows.push(if distinct.len() > 1 { [#(i+1). #a] } else { a }) }
    }
    rows.join(linebreak())
  }
  let centered(content, family: zh-serif, size: 12pt, weight: "regular", gap: 6pt, sticky: true) = block(width: 100%, above: 0pt, below: gap, sticky: sticky, {
    set text(font: family, size: size, weight: weight)
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
    align(center, content)
  })
  let labeled(label, body, en: false) = block(width: 100%, above: 0pt, below: 5pt, {
    set text(font: if en { latin-serif } else { zh-serif }, size: 11pt)
    set par(first-line-indent: 0pt, leading: 5.5pt, spacing: 5.5pt, justify: true)
    text(font: if en { latin-serif } else { zh-strong }, weight: "bold", label)
    body
  })
  let notes = ()
  if not meta.is_blind {
    for (key,label) in (("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","联系方式：")) {
      if has(val(key)) { notes.push([#label#val(key)]) }
    }
  }
  // Circular superscript references are numbered by the actual page of
  // their semantic note anchors; unnumbered identification is excluded.
  set footnote.entry(separator: line(length: 35%, stroke: .5pt), indent: 0pt, clearance: 8pt, gap: 4pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
  centered(meta.title, family: zh-strong, size: 20pt, weight: "bold", gap: 10pt)
  if notes.len() > 0 { footnote(numbering: _ => [], notes.join(linebreak())) }
  counter(footnote).update(0)
  if authors.len() > 0 {
    centered(authors.map(a => identity(a)).join("　"), size: 12pt)
    if distinct.len() > 0 { centered(units(), size: 11pt, gap: 9pt, sticky: false) }
  }
  if has(section("abstract")) { labeled("摘要：", section("abstract")) }
  if meta.keywords_list.len() > 0 { labeled("关键词：", meta.keywords_list.join("；")) }
  let marks = ()
  if has(val("clc")) { marks.push([#strong[中图分类号：]#val("clc")]) }
  if has(val("document_code")) { marks.push([#strong[文献标志码：]#val("document_code")]) }
  if marks.len() > 0 { labeled("", marks.join(h(2em))) }
  set heading(numbering: (..nums) => {
    let n=nums.pos()
    if n.len()==1 { numbering("一、", n.last()) }
    else if n.len()==2 { numbering("（一）", n.last()) }
    else if n.len()==3 { numbering("1.", n.last()) }
    else if n.len()==4 { numbering("(1)", n.last()) }
    else { numbering("1.1.1", ..n) }
  })
  show heading: set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading.where(level: 1): set text(size: 14pt)
  show heading: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
  show heading: set block(above: 9pt, below: 6pt, sticky:true)
  set figure(numbering:"1")
  show figure: set block(above:6pt,below:6pt)
  show figure.where(kind:image): set figure(supplement:[图])
  show figure.where(kind:table): set figure(supplement:[表])
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.where(kind:table): set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption: set text(font:zh-serif,size:10.5pt)
  show figure.caption: set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:false)
  show figure.caption: set align(center)
  show table.cell: set text(font:zh-serif,size:10.5pt)
  show table.cell: set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  show math.equation.where(block:true): set block(above:6pt,below:6pt)
  section("body")
  if has(section("appendix")) {
    let app-label = [附录]
    let app = section("appendix")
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
  if not meta.is_blind and has(section("acknowledgements")) {
    heading(numbering:none)[致谢]
    section("acknowledgements")
  }
  // The normal published citation form is notes, not a repeated bibliography.
  // Explicitly supplied hand-written supplementary references remain intact.
  if has(section("bib_manual")) {
    heading(numbering:none)[参考文献]
    section("bib_manual")
  }
  if has(val("title_en")) {
    centered(val("title_en"), family:latin-serif,size:14pt,weight:"bold",gap:7pt)
    if authors.len()>0 {
      centered(authors.map(a=>identity(a,en:true)).join(", "),family:latin-serif,size:11pt)
      let en-units=units(en:true)
      if has(en-units) {centered(en-units,family:latin-serif,size:10.5pt,sticky:false)}
    }
  }
  if has(section("abstract-en")) { labeled("Abstract: ",section("abstract-en"),en:true) }
  if meta.keywords_en_list.len()>0 { labeled("Keywords: ",meta.keywords_en_list.join("; "),en:true) }
}
