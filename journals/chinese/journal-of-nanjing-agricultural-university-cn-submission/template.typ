#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).filter(u => has(u.at("name", default: "")))
  let all-units = authors.map(units).flatten()
  let unit-names = all-units.map(u => u.name).dedup()
  let author-line(en: false) = {
    let key = if en { "name_en" } else { "name" }
    authors.filter(a => has(a.at(key, default: ""))).map(a => {
      let indexes = units(a).map(u => str(unit-names.position(x => x == u.name) + 1)).dedup()
      [#a.at(key)#if indexes.len() > 0 and unit-names.len() > 1 { super(indexes.join(",")) }#if a.at("corresponding", default: false) { super(text("*")) }]
    }).join([, ])
  }
  let addresses(en: false) = {
    let result = ()
    for (i, name) in unit-names.enumerate() {
      let unit = if en { all-units.find(u => u.name == name and has(u.at("name_en", default: ""))) } else { none }
      let address = if en { if unit != none { unit.name_en } else { "" } } else { name }
      if has(address) { result.push([#if unit-names.len() > 1 { [#(i + 1). ] }#address]) }
    }
    result.join(if en { "; " } else { "；" })
  }
  let corresponding = authors.filter(a => a.at("corresponding", default: false) and has(a.at("email", default: ""))).map(a => [#a.name，E-mail: #a.email])
  let notes = if named {
    (
      if has(get("funding")) { [基金项目：#get("funding")] } else { none },
      if has(get("author_bio")) { [作者简介：#get("author_bio")] } else { none },
      if has(get("correspondence")) { [通信作者：#get("correspondence")] }
      else if corresponding.len() > 0 { [通信作者：#corresponding.join([；])] } else { none },
    ).filter(has)
  } else { () }
  set footnote.entry(separator: line(length: 38%, stroke: 0.4pt), clearance: 6pt, gap: 2pt)
  show footnote.entry: set text(font: zh-serif, size: 7.5pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt)
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25mm, numbering: "1", number-align: center)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: 2.1pt, spacing: 2.1pt, justify: true)
  let line-row(body, font: zh-serif, size: 10.5pt, weight: "regular", language: "zh", gap: 4pt, sticky: false, align-to: center) = if has(body) {
    block(width: 100%, below: gap, sticky: sticky, {
      set text(font: font, size: size, lang: language, weight: weight)
      set par(first-line-indent: 0pt, leading: 0.2 * size, spacing: 0.2 * size, justify: align-to == left)
      align(align-to, body)
    })
  }
  line-row([#meta.title#if notes.len() > 0 { footnote(numbering: _ => [], notes.join(linebreak())) }], font: zh-strong, size: 22pt, weight: "bold", gap: 8pt, sticky: true)
  if notes.len() > 0 { counter(footnote).update(0) }
  if authors.len() > 0 { line-row(author-line(), font: zh-fangsong, size: 12pt, gap: 5pt, sticky: true) }
  if unit-names.len() > 0 { line-row([（#addresses()）], size: 10.5pt, gap: 7pt) }
  if has(slot("abstract")) { line-row([#text(font: zh-strong)[摘要：]#slot("abstract")], size: 10.5pt, align-to: left) }
  if meta.keywords_list.len() > 0 { line-row([#text(font: zh-strong)[关键词：]#meta.keywords_list.join("；")], size: 9pt, align-to: left) }
  if has(get("classification")) { line-row([#text(font: zh-strong)[中图分类号：]#get("classification")], size: 9pt, align-to: left) }
  if has(meta.at("title_en", default: "")) or has(slot("abstract-en")) {
    v(6pt)
    line-row(meta.at("title_en", default: ""), font: latin-serif, size: 16pt, weight: "bold", language: "en", gap: 8pt, sticky: true)
    if authors.len() > 0 { line-row(author-line(en: true), font: latin-serif, size: 12pt, language: "en", gap: 5pt, sticky: true) }
    let english-address = addresses(en: true)
    if has(english-address) { line-row([(#english-address)], font: latin-serif, size: 10.5pt, language: "en", gap: 7pt) }
    if has(slot("abstract-en")) { line-row([*Abstract:* #slot("abstract-en")], font: latin-serif, size: 9pt, language: "en", align-to: left) }
    if meta.keywords_en_list.len() > 0 { line-row([*Keywords:* #meta.keywords_en_list.join("; ")], font: latin-serif, size: 9pt, language: "en", align-to: left) }
  }
  if has(slot("abstract")) or has(slot("abstract-en")) { v(7pt) }
  set heading(numbering: "1.1", supplement: [节])
  show heading: set par(first-line-indent: 0pt, leading: 2.1pt, spacing: 2.1pt, justify: false)
  show heading: set block(above: 6pt, below: 2.1pt, sticky: true)
  show heading.where(level: 1): set text(font: zh-fangsong, size: 14pt, weight: "regular")
  show heading.where(level: 2): set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show heading.where(level: 3): set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show heading.where(level: 4): set text(font: zh-serif, size: 10.5pt, weight: "regular")
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  set figure(numbering: "1", gap: 3pt)
  show figure: set block(above: 6pt, below: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-strong, size: 9pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  show table.cell: set text(font: zh-serif, size: 7.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt, justify: false)
  set table(align: left + top, inset: (x: 3pt, y: 2pt))
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  slot("body")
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
  if has(slot("appendix")) { render-appendix(slot("appendix")) }
  if named and has(slot("acknowledgements")) {
    heading(numbering: none)[致谢]
    slot("acknowledgements")
  }
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    heading(numbering: none)[参考文献]
    render-bib(slot("bibliography"), size: 7.5pt, leading: 1.5pt, entry-spacing: 1.5pt)
  }
}
