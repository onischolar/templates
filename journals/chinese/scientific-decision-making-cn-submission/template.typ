#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(continued: (i, last) => if i > 0 { block({ [（续）]; v(4pt) }) }, repeat-caption: true)
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let signed = not meta.is_blind
  let authors = if signed { meta.authors } else { () }
  let units = authors.map(a => a.at("affiliation_list", default: ())).flatten().filter(u => has(u.name))
  let names = units.map(u => u.name).dedup()
  let en-unit(n) = units.find(u => u.name == n and has(u.at("name_en", default: "")))
  let indices(a) = a.at("affiliation_list", default: ()).map(u => names.position(n => n == u.name)).filter(i => i != none).map(i => str(i + 1)).dedup()
  let auth(a, english: false) = {
    let name = if english { a.at("name_en", default: "") } else { a.name }
    let ix = indices(a)
    if has(name) { [#name#if names.len() > 1 and ix.len() > 0 { super(ix.join(",")) }] }
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (left: 31.2pt, right: 36pt, top: 31.2pt, bottom: 36pt), numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 12pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6pt, spacing: 6pt, justify: true)
  set footnote.entry(separator: line(length: 50mm, stroke: .7pt), gap: 3pt, clearance: 7pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt, top-edge: 9pt, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  let front(c, font: zh-serif, size: 10.5pt, weight: "regular", pos: left, above: 6pt, below: 6pt, sticky: false) = if has(c) {
    block(width: 100%, above: above, below: below, sticky: sticky, {
      set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: 18pt - size, spacing: 18pt - size, justify: pos == left)
      align(pos, c)
    })
  }
  let foot-items = ()
  if signed {
    if has(m("funding")) { foot-items.push([基金项目：#m("funding")]) }
    if has(m("author_bio")) { foot-items.push([作者简介：#m("author_bio")]) }
    if authors.len() > 1 and has(m("corresponding")) { foot-items.push([（通信作者：#m("corresponding")）]) }
    if has(m("contact")) { foot-items.push([联系方式：#m("contact")]) }
  }
  let title = if foot-items.len() > 0 { [#meta.title#footnote(numbering: n => [], foot-items.join(linebreak()))] } else { meta.title }
  front(title, font: zh-strong, size: 14pt, weight: "bold", pos: center, above: 10pt, below: 12pt, sticky: true)
  if foot-items.len() > 0 { counter(footnote).update(0) }
  if authors.len() > 0 {
    front(authors.map(a => auth(a)).filter(has).join([，]), font: zh-fangsong, size: 12pt, pos: center, sticky: true)
    if names.len() > 0 {
      let lines = names.enumerate().map(((i, n)) => if names.len() > 1 { [#(i + 1). #n] } else { n })
      front([（#lines.join([；])）], pos: center)
    }
  }
  if has(s("abstract")) { front([#strong[摘　要：]#s("abstract")], above: 12pt) }
  if meta.keywords_list.len() > 0 { front([#strong[关键词：]#meta.keywords_list.join("；")]) }
  let codes = (if has(m("clc")) { [中图分类号：#m("clc")] }, if has(m("document_code")) { [文献标识码：#m("document_code")] }).filter(has)
  if codes.len() > 0 { front(codes.join([#h(2em)])) }
  if has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len() > 0 {
    front(m("title_en"), font: latin-serif, size: 14pt, weight: "bold", pos: center, above: 15pt, sticky: true)
    if authors.len() > 0 {
      let en = authors.map(a => auth(a, english: true)).filter(has)
      if en.len() > 0 { front(en.join([, ]), font: latin-serif, pos: center) }
      let eus = names.enumerate().map(((i, n)) => {
        let u = en-unit(n)
        if u != none { if names.len() > 1 { [#(i + 1). #u.name_en] } else { u.name_en } }
      }).filter(has)
      if eus.len() > 0 { front([( #eus.join([; ]) )], font: latin-serif, pos: center) }
    }
    if has(s("abstract-en")) { front([#strong[Abstract:] #s("abstract-en")], font: latin-serif) }
    if meta.keywords_en_list.len() > 0 { front([#strong[Key words:] #meta.keywords_en_list.join("; ")], font: latin-serif) }
  }
  set heading(numbering: "1.1")
  show heading: set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: it => block(width: 100%, above: 6pt, below: 6pt, sticky: true, {
    pad(left: 1em, it)
  })
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: 6pt, below: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(1em))
  show figure.caption: c => block(width: 100%, sticky: c.position == top, {
    set text(font: zh-serif, size: 10.5pt)
    set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
    align(center, c)
    if c.position == top { v(4pt) }
  })
  set table(align: center + top)
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  s("body")
  if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering: (..v) => {
      let n = v.pos()
      if n.len() == 1 { [附录#numbering("A", n.first())] } else { numbering("A.1", ..n) }
    })
    s("appendix")
  }
  if has(s("notes")) { s("notes") }
  if signed and has(s("acknowledgements")) { front([致谢：#s("acknowledgements")]) }
  if has(s("bibliography")) {
    front([参考文献：], font: zh-strong, size: 10.5pt, weight: "bold", sticky: true)
    set text(font: zh-serif, size: 10.5pt)
    set par(first-line-indent: 0pt, leading: 7.5pt, spacing: 7.5pt)
    s("bibliography")
  }
}
