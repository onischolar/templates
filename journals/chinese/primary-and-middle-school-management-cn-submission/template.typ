#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(v) = v not in ("", none, [])
  let named = not meta.is_blind
  let people = if named { meta.authors } else { () }
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: 25mm, numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 5.25pt, spacing: 5.25pt, justify: true)
  let front(c, font: zh-serif, size: 10.5pt, weight: "regular", sticky: false, above: 4pt, below: 4pt) = if has(c) {
    block(width: 100%, above: above, below: below, sticky: sticky, {
      set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt, justify: false)
      align(left, c)
    })
  }
  set footnote(numbering: "①")
  set footnote.entry(separator: [注释：], indent: 0pt, gap: 3pt, clearance: 8pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt, top-edge: 9pt, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
  front([#meta.title#if named and has(m("funding")) { footnote([#m("funding")]) }], font: zh-strong, size: 18pt, weight: "bold", sticky: true, above: 9pt, below: 9pt)
  for a in people {
    let names = a.affiliation_list.map(u => u.name).filter(has).dedup()
    front([#a.name#if names.len() > 0 { [（#names.join("；")）] }], sticky: true)
  }
  if has(s("abstract")) {
    front(grid(columns: (4em, 1fr), column-gutter: 0pt, align: left + top,
      text(font: zh-strong)[摘要], s("abstract")
    ))
  }
  if meta.keywords_list.len() > 0 {
    front(grid(columns: (4em, 1fr), align: left + top,
      text(font: zh-strong)[关键词], meta.keywords_list.join("；")
    ))
  }
  for (k, label) in (("classification", "中图分类号"), ("document_code", "文献标识码"), ("article_number", "文章编号")) {
    if has(m(k)) and (k != "article_number" or named) {
      front(grid(columns: (6em, 1fr), align: left + top, text(font: zh-strong, label), m(k)), size: 9pt, above: 1pt, below: 1pt)
    }
  }
  if named {
    let emails = people.map(a => a.at("email", default: "")).filter(has).dedup()
    if has(m("contact")) { front([联系电话：#m("contact")]) }
    if emails.len() > 0 { front([电子邮箱：#emails.join("；")]) }
    if has(m("author_bio")) { front([作者简介：#m("author_bio")]) }
    if has(m("rights_statement")) { front([版权声明：#m("rights_statement")]) }
  }
  let hnum(..args) = {
    let nums = args.pos()
    let n = nums.last()
    if nums.len() == 1 { numbering("一、", n) }
    else if nums.len() == 2 { numbering("1.", n) }
    else if nums.len() == 3 { numbering("（1）", n) }
    else { numbering("①", n) }
  }
  set heading(numbering: hnum, supplement: [节])
  show heading: set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show heading.where(level: 1): set text(size: 12pt)
  show heading: set par(first-line-indent: 0pt, leading: 5.25pt, justify: false)
  show heading: set block(above: 5.25pt, below: 5.25pt, sticky: true)
  set figure(numbering: "1", gap: 4pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [：])
  show figure.caption: set text(font: zh-strong, size: 9pt, weight: "bold", top-edge: 9pt, bottom-edge: 0pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption: set block(width: 100%, sticky: true)
  set table(align: left + top, stroke: .4pt)
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  if has(s("body")) { s("body") }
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
  if named and has(s("acknowledgements")) { heading(numbering: none)[致谢]; s("acknowledgements") }
  let refs = if has(s("bibliography")) { s("bibliography") } else { s("bib_manual") }
  if has(refs) {
    heading(numbering: none)[参考文献：]
    set par(justify: false)
    render-bib(refs, size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt)
  }
}
