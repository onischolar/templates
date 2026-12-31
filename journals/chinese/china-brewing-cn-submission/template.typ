#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let meta = if meta.is_blind { meta + (ai_statement: meta.at("ai_statement_blind", default: "")) } else { meta }
  show: oni-academic-defaults
  let get(k, d: "") = meta.at(k, default: d)
  let slot(k) = slots.at(k, default: none)
  let filled(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let affiliations = authors.map(a => a.at("affiliation_list", default: ())).flatten()
  let units = affiliations.map(u => u.name).filter(filled).dedup()
  let en-unit(name) = {
    let u = affiliations.find(x => x.name == name and filled(x.at("name_en", default: "")))
    if u != none { u.name_en }
  }
  let corrs = get("corresponding_author").split("；")
  let mark-author(a, en: false) = {
    let n = if en { a.at("name_en", default: "") } else {
      if a.name.match(regex("^[一-龥]{2}$")) != none { a.name.clusters().join("　") } else { a.name }
    }
    let ids = a.at("affiliation_list", default: ()).map(u => u.name).filter(u => u in units).dedup().map(u => str(units.position(x => x == u)+1))
    let marks = if units.len() > 1 { ids } else { () }
    if a.name in corrs { marks.push("*") }
    [#n#if marks.len() > 0 {super(marks.join(","))}]
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (left: 90pt, right: 90pt, top: 72pt, bottom: 72pt))
  set text(font: zh-serif, size: 9.5pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 21.7pt, spacing: 21.7pt, justify: true)
  let line(c, size: 9pt, weight: "regular", at: left, pitch: 31.2pt, after: 0pt, sticky: false) = block(width: 100%, above: 0pt, below: after, sticky: sticky, {
    set text(font: zh-serif, size: size, weight: weight, top-edge: 1em, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: pitch - size, spacing: pitch - size, justify: at == left)
    align(at, c)
  })
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  let notes = ()
  if named {
    for (k, label) in (("received_date", "收稿日期"), ("first_author_phone", "执笔作者电话"), ("funding", "基金项目"), ("author_bio", "第一作者简介"), ("corresponding_info", "*通信作者简介")) {
      if filled(get(k)) { notes.push([#label：#get(k)]) }
    }
  }
  line(meta.title, size: 24pt, weight: "bold", at: center, pitch: 46.8pt, after: 7pt, sticky: true)
  if notes.len() > 0 { footnote(numbering: _ => [], notes.join(linebreak())) }
  if authors.len() > 0 {
    line(authors.map(a => mark-author(a)).join("，"), size: 10.5pt, at: center, after: 8pt, sticky: units.len() > 0)
  }
  if units.len() > 0 {
    let entries = units.enumerate().map(((i,u)) => [#if units.len() > 1 {[#(i+1). ]}#u])
    line([（#entries.join("；")）], at: center, after: 12pt)
  }
  if filled(slot("abstract")) {
    show regex("(目的|方法|结果|结论)[：: ]"): strong
    line([#strong[摘　要：]#slot("abstract")], after: 12pt)
  }
  if meta.keywords_list.len() > 0 {
    line([#strong[关键词：]#meta.keywords_list.join("；")], after: 20pt)
  }
  if filled(get("title_en")) {
    line(get("title_en"), size: 10.5pt, at: center, after: 8pt, sticky: true)
  }
  let en-authors = authors.filter(a => filled(a.at("name_en", default: "")))
  if en-authors.len() > 0 {
    line(en-authors.map(a => mark-author(a, en: true)).join(", "), size: 9pt, at: center, after: 8pt)
  }
  let en-units = ()
  for (i,u) in units.enumerate() {
    if filled(en-unit(u)) { en-units.push([#if units.len() > 1 {[#(i+1). ]}#en-unit(u)]) }
  }
  if en-units.len() > 0 { line([(#en-units.join("; "))], at: center, after: 12pt) }
  if filled(slot("abstract-en")) {
    line([#strong[Abstract: ]#slot("abstract-en")], after: 8pt)
  }
  if meta.keywords_en_list.len() > 0 {
    line([#strong[Keywords: ]#meta.keywords_en_list.join("; ")], after: 8pt)
  }
  if filled(get("publication_doi")) { line([DOI：#get("publication_doi")]) }
  let identifiers = ()
  if filled(get("clc")) { identifiers.push([中图分类号：#get("clc")]) }
  if filled(get("document_code",d:"A")) { identifiers.push([文献标志码：#get("document_code",d:"A")]) }
  if filled(get("article_number")) { identifiers.push([文章编号：#get("article_number")]) }
  if identifiers.len() > 0 { line(identifiers.join(h(2em))) }
  if filled(get("recommended_citation")) { line([引文格式：#get("recommended_citation")]) }
  v(15.6pt)
  set heading(numbering: (..n) => {
    let a = n.pos()
    if get("intro_heading", d: "numbered") == "unnumbered" {
      if a.first() == 1 and a.len() == 1 { [] }
      else { numbering("1.1.1.1",a.first() - 1,..a.slice(1)) }
    } else { numbering("1.1.1.1",..a) }
  })
  show heading: set text(size: 9.5pt, font: zh-serif, weight: "regular")
  show heading.where(level: 1): set text(weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: 21.7pt, spacing: 21.7pt, justify: false)
  show heading: set block(above: 21.7pt, below: 21.7pt, sticky: true)
  show heading.where(level: 1): set block(above: 37.3pt, below: 37.3pt, sticky: true)
  set figure(numbering: "1")
  show figure: set block(above: 15.6pt, below: 15.6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(1em))
  show figure.caption: set text(font: zh-serif, size: 7.5pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 7.5pt, spacing: 7.5pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption: set block(above: 7.15pt, below: 7.15pt)
  set table(stroke: (_, y) => if y == 0 { (top: 1.5pt, bottom: 0.75pt) })
  show table: it => align(center, block(breakable: true, stroke: (bottom: 1.5pt), it))
  show table.cell: set text(font: zh-serif, size: 7.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  set math.equation(numbering: "(1)", number-align: end)
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]), layout: p => {
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt)
    let note = if p.note != none {
      block(above: 3pt, below: 3pt, width: 100%, align(left, text(size: 7.5pt, p.note)))
    }
    if p.above {
      p.words
      p.captions
      p.body
      note
    } else {
      p.body
      note
      p.captions
    }
    p.footnotes
  })
  slot("body")
  if named and filled(slot("acknowledgements")) {
    heading(numbering: none)[致谢]
    slot("acknowledgements")
  }
  if filled(slot("appendix")) {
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
  if filled(slot("bibliography")) {
    heading(numbering: none)[参考文献：]
    render-bib(slot("bibliography"), size: 7.5pt, leading: 8.1pt, entry-spacing: 8.1pt)
  }
  if filled(get("ai_statement")) {
    heading(numbering: none)[人工智能工具使用声明]
    get("ai_statement")
  }
}
