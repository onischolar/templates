#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let signed = not meta.is_blind
  let authors = if signed { meta.authors } else { () }
  let units = authors.map(a => a.affiliation_list).flatten().map(u => u.name).filter(has).dedup()
  let eng-unit(n) = {
    let u = authors.map(a => a.affiliation_list).flatten().find(u => u.name == n and has(u.at("name_en", default: "")))
    if u == none { n } else { u.name_en }
  }
  let names(english: false) = authors.filter(a => not english or a.at("name_en", default: "") not in (none, "")).map(a => {
    let ns = a.affiliation_list.map(u => u.name).filter(n => n in units).dedup()
    let ids = ns.map(n => str(units.position(x => x == n) + 1))
    [#if english and has(a.at("name_en", default: "")) { a.name_en } else { a.name }#if units.len() > 1 and ids.len() > 0 { super(ids.join(",")) }#if a.at("corresponding", default: false) { super("*") }]
  }).join(if english { ", " } else { "，" })
  let orgs(english: false) = units.enumerate().map(((k, u)) => {
    [#if units.len() > 1 { [#(k + 1). ] }#if english { eng-unit(u) } else { u }]
  }).join(if english { "; " } else { "；" })
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 19.05mm, y: 25.4mm), numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 10.5pt * .15, spacing: 10.5pt * .15, justify: true)
  set footnote.entry(separator: line(length: 35%, stroke: .4pt), clearance: 6pt, gap: 3pt, indent: 0pt)
  show footnote.entry: set text(size: 9pt, font: zh-serif, top-edge: 9pt, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: true)
  let row(x, size: 10.5pt, font: zh-serif, weight: "regular", where: left, above: 0pt, below: 0pt, sticky: false) = block(width: 100%, sticky: sticky, above: above, below: below, {
    set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: size * .15, spacing: size * .15, justify: where == left)
    align(where, x)
  })
  let notes = if signed {
    (
      if has(m("received_date")) { [收稿日期：#m("received_date")] },
      if has(m("funding")) { [基金项目：#m("funding")] },
      if has(m("revised_date")) { [修回日期：#m("revised_date")] },
    ).filter(has)
  } else { () }
  row([#meta.title#if notes.len() > 0 { footnote(numbering: _ => [], notes.join(linebreak())) }], size: 16pt, weight: "bold", font: zh-serif, where: center, sticky: true, below: 7pt)
  if notes.len() > 0 { counter(footnote).update(0) }
  if authors.len() > 0 { row(names(), size: 12pt, font: zh-serif, weight: "bold", where: center, sticky: true, below: 3pt) }
  if units.len() > 0 { row([（#orgs()）], size: 10.5pt, where: center, below: 6pt) }
  if has(s("abstract")) { row([#text(font: zh-strong, weight: "bold")[摘要：]#s("abstract")], size: 10.5pt, font: zh-kai) }
  if meta.keywords_list.len() > 0 { row([#text(font: zh-strong, weight: "bold")[关键词：]#meta.keywords_list.join("；")], size: 10.5pt, font: zh-kai) }
  let codes = (
    if has(m("classification")) { [中图分类号：#m("classification")] },
    if has(m("document_code")) { [文献标识码：#m("document_code")] },
  ).filter(has)
  if codes.len() > 0 { row(codes.join("　"), size: 10.5pt) }
  if has(m("title_en")) { row(m("title_en"), size: 16pt, font: latin-serif, weight: "bold", where: center, above: 7pt, below: 5pt, sticky: true) }
  if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) { row(names(english: true), size: 12pt, font: latin-serif, weight: "bold", where: center, sticky: true) }
  if units.len() > 0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) { row([(#orgs(english: true))], size: 10.5pt, font: latin-serif, where: center, below: 5pt) }
  if has(s("abstract-en")) { row([#strong[Abstract: ]#s("abstract-en")], size: 10.5pt, font: latin-serif) }
  if meta.keywords_en_list.len() > 0 { row([#strong[Key words: ]#meta.keywords_en_list.join("; ")], size: 10.5pt, font: latin-serif, below: 6pt) }
  let hn(..args) = {
    let nums = args.pos()
    let ns = if m("intro_numbering") == "one" { nums } else { (nums.first() - 1,) + nums.slice(1) }
    ns.map(str).join(".")
  }
  set heading(numbering: hn, supplement: [节])
  show heading: set text(font: zh-kai, size: 10.5pt, weight: "bold")
  show heading.where(level: 1): set text(font: zh-strong)
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(sticky: true, above: 4pt, below: 4pt)
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.5em))
  show figure.caption: set text(size: 9pt, font: zh-serif)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  show figure.caption: set align(center)
  show figure: set block(above: 6pt, below: 6pt)
  set table(align: left + top)
  show table.cell: set text(size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  s("body")
  let render-appendix(doc) = {
    counter(heading).update(0)
    set heading(supplement: [附录], numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      content
    }
    if cuts.len() == 0 {
      heading(numbering: none)[附录 A]
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        let stop = cuts.at(i + 1, default: nodes.len())
        nodes.at(start)
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
      }
    }
  }
  if has(s("appendix")) { render-appendix(s("appendix")) }
  if signed and has(s("acknowledgements")) { row([#strong[致谢：]#s("acknowledgements")], font: zh-kai, above: 6pt) }
  let refs = if has(s("bibliography")) { s("bibliography") } else { s("bib_manual") }
  if has(refs) {
    row([参考文献：], font: zh-kai, weight: "bold", sticky: true, above: 8pt, below: 4pt)
    set par(justify: false)
    set text(font: zh-kai)
    render-bib(refs, size: 10.5pt, leading: 10.5pt * .15, entry-spacing: 10.5pt * .15)
  }
  if signed and has(m("author_bio")) {
    row([#strong[作者简介：]#m("author_bio")], font: zh-kai, above: 6pt)
  }
  if signed and has(m("corresponding_bio")) {
    row([#strong[通讯作者：]#m("corresponding_bio")], font: zh-kai, above: 3pt)
  }
}
