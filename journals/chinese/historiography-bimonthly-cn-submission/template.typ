#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  show: oni-figures
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(v) = v not in ("", none, [])
  let named = not meta.is_blind
  let people = if named { meta.authors } else { () }
  let star(_) = text("*")
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: 28mm, numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 12pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 7pt, spacing: 7pt, justify: true)
  set footnote.entry(separator: line(length: 38%, stroke: .4pt), indent: 0pt, gap: 3pt, clearance: 8pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt, top-edge: 9pt, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
  let front(c, size: 12pt, font: zh-serif, weight: "regular", where: left, sticky: false) = if has(c) {
    block(width: 100%, above: 7pt, below: 7pt, sticky: sticky, {
      set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: 7pt, spacing: 7pt, justify: where == left)
      align(where,c)
    })
  }
  front([#meta.title#if named and has(m("funding")) { footnote(numbering: star, m("funding")) }], size: 18pt, weight: "bold", where: center, sticky: true)
  counter(footnote).update(0)
  if people.len() > 0 { front(people.map(a => a.name).join("　"), font: zh-kai, size: 14pt, where: center, sticky: true) }
  if has(s("abstract")) { front([#strong[内容提要：]#s("abstract")], font: zh-kai) }
  if meta.keywords_list.len() > 0 { front([#strong[关键词：]#meta.keywords_list.join("　")], font: zh-kai) }
  let hnum(..args) = {
    let nums = args.pos()
    let n = nums.last()
    if nums.len() == 1 { numbering("一、", n) }
    else if nums.len() == 2 { numbering("（一）", n) }
    else if nums.len() == 3 { numbering("1.", n) }
    else if nums.len() == 4 { numbering("（1）", n) }
    else { numbering("①", n) }
  }
  set heading(numbering: hnum, supplement: [节])
  show heading: set text(font: zh-serif, size: 12pt, weight: "bold")
  show heading.where(level: 1): set text(size: 14pt, weight: "regular")
  show heading.where(level: 1): set align(center)
  show heading: set par(first-line-indent: 0pt, leading: 7pt, justify: false)
  show heading: set block(above: 12pt, below: 7pt, sticky: true)
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(font: zh-serif, size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption: set block(width: 100%, sticky: true)
  set table(align: left + top)
  show table.cell: set text(font: zh-serif, size: 10.5pt)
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
  if named and has(s("acknowledgements")) { front([致谢：#s("acknowledgements")]) }
  let manual=slots.at("bib_manual",default:none)
  let bibliography=slots.at("bibliography",default:none)
  let other-style=meta.at("style",default:none) not in (none,"","https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6.csl")
  let show-bib=bibliography not in (none,[],[ ]) and (manual not in (none,[],[ ]) or other-style)
  if show-bib {parbreak();bibliography}
  if named {
    if has(m("author_bio")) {
      front([〔作者：#m("author_bio")〕])
    } else if people.len() > 0 {
      for a in people {
        let units = a.affiliation_list.map(u => u.name).filter(has).dedup()
        if units.len() > 0 { front([〔作者：#a.name，#units.join("；")〕]) }
      }
    }
    let emails = people.map(a=>a.at("email", default: "")).filter(has).dedup()
    if emails.len() > 0 { front([电子邮箱：#emails.join("；")]) }
    if has(m("contact")) { front([联系方式：#m("contact")]) }
  }
  if has(m("title_en")) { front(m("title_en"), font: latin-serif, size: 14pt, weight: "bold", where: center, sticky: true) }
  if has(s("abstract-en")) { front([#strong[Abstract: ]#s("abstract-en")], font: latin-serif) }
}
