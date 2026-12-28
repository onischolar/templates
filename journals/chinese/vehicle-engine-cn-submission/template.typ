#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let valid(x) = x not in (none, "", [], [ ])
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let addr = authors.map(a => a.at("affiliation_list", default: ())).flatten()
  let units = addr.map(a => a.name).filter(valid).dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  // A4 manuscript with single-column body; the available instructions do not mandate composition columns.
  set page(paper: "a4", margin: (x: 25mm, y: 25mm), numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, lang: "zh", size: 11pt, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6pt, spacing: 6pt, justify: true)
  let names(english: false) = authors.map(a => {
    let roman = a.at("name_en", default: "")
    if english and valid(roman) {
      let words = roman.split(" ").filter(x => x != "")
      if a.name.match(regex("[一-龥]")) != none and words.len() > 0 {
        (upper(words.first()), ..words.slice(1)).join(" ")
      } else { roman }
    } else { a.name }
    let own = a.at("affiliation_list", default: ()).map(x => x.name).filter(x => x in units).dedup()
    if units.len() > 1 and own.len() > 0 {
      super(own.map(n => str(units.position(u => u == n) + 1)).join(","))
    }
  }).join(if english { ", " } else { "，" })
  let addresses(english: false) = {
    let rows = ()
    for (idx, name) in units.enumerate() {
      let tr = addr.find(x => x.name == name and valid(x.at("name_en", default: "")))
      let actual = if english { if tr == none { none } else { tr.name_en } } else { name }
      if valid(actual) {
        rows.push(if units.len() > 1 { [#(idx + 1). #actual] } else { actual })
      }
    }
    rows.join(if english { "; " } else { "；" })
  }
  let centered(c, family, size, weight: "regular", keep: false, after: 6pt) = block(width: 100%, sticky: keep, above: 0pt, below: after, {
    set text(font: family, size: size, weight: weight)
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
    align(center, c)
  })
  let introductory(label, c, english: false) = if valid(c) {
    block(width: 100%, above: 1pt, below: 5pt, {
      set text(font: if english { latin-serif } else { zh-serif }, size: 10.5pt)
      set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: true)
      [#text(font: if english { latin-serif } else { zh-strong }, weight: "bold", label)#c]
    })
  }
  let notes = ()
  if valid(m("received_date")) { notes.push([收稿日期：#m("received_date")]) }
  if not meta.is_blind {
    for (key, label) in (("funding", "基金项目"), ("funding_en", "Funding"), ("author_bio", "作者简介"), ("corresponding_info", "通信作者"), ("contact_address", "通信地址")) {
      if valid(m(key)) { notes.push([#label：#m(key)]) }
    }
  }
  set footnote(numbering: n => str(calc.max(1, n - if notes.len() > 0 { 1 } else { 0 })))
  set footnote.entry(indent: 0pt, gap: 3pt, clearance: 8pt, separator: line(length: 35%, stroke: .5pt))
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: true)
  centered(meta.title, zh-strong, 20pt, weight: "bold", keep: true, after: 12pt)
  if notes.len() > 0 { footnote(numbering: _ => [], notes.join(linebreak())) }
  if authors.len() > 0 {
    centered(names(), zh-kai, 12pt, keep: true)
    let u = addresses()
    if valid(u) { centered([（#u）], zh-serif, 10pt) }
  }
  introductory("摘　要：", s("abstract"))
  if meta.keywords_list.len() > 0 { introductory("关键词：", meta.keywords_list.join("；")) }
  let codes = ()
  if valid(m("clc")) { codes.push([中图分类号：#m("clc")]) }
  if valid(m("document_code")) { codes.push([文献标志码：#m("document_code")]) }
  if codes.len() > 0 { introductory("", codes.join(h(2em))) }
  if valid(m("title_en")) {
    centered(m("title_en"), latin-serif, 14pt, weight: "bold", keep: true, after: 8pt)
    if authors.len() > 0 {
      centered(names(english: true), latin-serif, 11pt, keep: true)
      let u = addresses(english: true)
      if valid(u) { centered([(#u)], latin-serif, 10pt) }
    }
  }
  introductory("Abstract: ", s("abstract-en"), english: true)
  if meta.keywords_en_list.len() > 0 { introductory("Key words: ", meta.keywords_en_list.join("; "), english: true) }
  set heading(numbering: (..args) => {
    let ns = args.pos()
    let top = query(heading.where(level: 1)).filter(h => h.numbering != none)
    let unnumbered = top.len() > 0 and top.first().body == [引言]
    if unnumbered { ns.at(0) = ns.first() - 1 }
    if ns.first() == 0 { [] } else { numbering("1.1.1", ..ns) }
  })
  show heading: set text(font: zh-strong, size: 11pt, weight: "bold")
  show heading.where(level: 1): set text(size: 13pt)
  show heading: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
  show heading: set block(above: 7pt, below: 6pt, sticky: true)
  // Full-bordered table layout is explicitly required by the available detailed guide.
  set table(stroke: .45pt, inset: (x: 5pt, y: 4pt))
  show table.cell: set text(font: zh-serif, size: 10pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  set figure(numbering: "1")
  show figure: set block(above: 7pt, below: 7pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(1em))
  show figure.caption: set text(font: zh-serif, size: 10pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  show figure.caption: set align(center)
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  set math.equation(numbering: "(1)", number-align: end)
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
  if valid(s("appendix")) { render-appendix(s("appendix")) }
  if not meta.is_blind and valid(s("acknowledgements")) {
    heading(numbering: none)[致谢]
    s("acknowledgements")
  }
  if valid(s("bibliography")) {
    heading(numbering: none)[参考文献：]
    set par(justify: false)
    render-bib(s("bibliography"), size: 9.5pt, leading: 5pt, entry-spacing: 5pt)
  }
}
