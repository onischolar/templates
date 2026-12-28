#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(continued: (i, last) => if i > 0 { block({ [（续）]; v(4pt) }) }, repeat-caption: true)
  set footnote(numbering: page-footnotes("①"))
  show: oni-figures
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let present(x) = x not in (none, "", [])
  let signed = not meta.is_blind
  let authors = if signed { meta.authors } else { () }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (top: 25mm, bottom: 25mm, left: 28mm, right: 28mm), numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6pt, spacing: 6pt, justify: true)
  
  set footnote.entry(separator: line(length: 42mm, stroke: .5pt), gap: 3pt, clearance: 8pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt, top-edge: 9pt, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt)
  show footnote.entry: it => { show super: f => f.body; it }
  let line-block(c, size: 10.5pt, font: zh-serif, weight: "regular", pos: left, above: 4pt, below: 4pt, sticky: false) = if present(c) {
    block(width: 100%, above: above, below: below, sticky: sticky, {
      set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: pos == left)
      align(pos, c)
    })
  }
  let notices = (if present(m("funding")) { [#m("funding")] }, if present(m("translator")) { [译者：#m("translator")] }).filter(present)
  let title = if signed and notices.len() > 0 {
    [#meta.title#footnote(numbering: "*", notices.join([；]))]
  } else { meta.title }
  line-block(title, size: 22pt, weight: "bold", pos: center, below: 12pt, sticky: true)
  if authors.len() > 0 {
    line-block(authors.map(a => a.name).join("　"), font: zh-kai, size: 13pt, pos: center, below: 10pt, sticky: true)
  }
  if present(s("abstract")) or meta.keywords_list.len() > 0 {
    pad(x: 2em, {
      if present(s("abstract")) { line-block([#text(font: zh-strong, weight: "bold")[摘 要：]#s("abstract")], font: zh-fangsong) }
      if meta.keywords_list.len() > 0 { line-block([#text(font: zh-strong, weight: "bold")[关键词：]#meta.keywords_list.join("　")], font: zh-fangsong) }
    })
  }
  set heading(numbering: (..v) => {
    let ns = v.pos()
    let forms = if m("heading_depth") == "three" { ("一、", "1．", "（1）") } else { ("一、", "（一）", "1．", "（1）", "1)") }
    numbering(forms.at(calc.min(ns.len() - 1, forms.len() - 1)), ns.last())
  })
  show heading: set text(font: zh-strong, size: 11pt, weight: "bold")
  show heading.where(level: 1): set text(size: 14.5pt)
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: it => block(width: 100%, above: 6pt, below: 6pt, sticky: true, if it.level == 1 { align(center, it) } else { pad(left: 2em, it) })
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: 6pt, below: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.5em))
  show figure.caption: c => block(width: 100%, sticky: c.position == top, {
    set text(size: 10.5pt)
    set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
    align(center, c)
    if c.position == top { v(4pt) }
  })
  show figure: set text(size: 10.5pt)
  set table(align: center + top)
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  s("body")
  if present(s("appendix")) {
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
  if present(s("notes")) { s("notes") }
  if present(s("bib_manual")) { footnote(s("bib_manual")) }
  if signed {
    if present(s("acknowledgements")) { line-block([致谢：#s("acknowledgements")], size: 9pt) }
    let units = authors.map(a => a.at("affiliation_list", default: ()).map(u => u.name).filter(present)).flatten().dedup()
    if present(m("author_bio")) { line-block([作者简介：#m("author_bio")], font: zh-kai) }
    if units.len() > 0 { line-block([作者单位：#units.join("；")], font: zh-kai) }
    if present(m("contact")) { line-block([联系方式：#m("contact")], font: zh-kai) }
  }
  if present(m("title_en")) or present(s("abstract-en")) or meta.keywords_en_list.len() > 0 {
    line-block(m("title_en"), font: latin-serif, size: 14pt, weight: "bold", pos: center, above: 12pt, sticky: true)
    if signed {
      let names = authors.map(a => a.at("name_en", default: "")).filter(present)
      if names.len() > 0 { line-block(names.join(", "), font: latin-serif, size: 12pt, pos: center) }
    }
    if present(s("abstract-en")) { line-block([#strong[Abstract:] #s("abstract-en")], font: latin-serif, size: 10.5pt) }
    if meta.keywords_en_list.len() > 0 { line-block([#strong[Keywords:] #meta.keywords_en_list.join("; ")], font: latin-serif, size: 10.5pt) }
  }
}
