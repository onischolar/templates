#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let exists(x) = x not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let section(k) = slots.at(k, default: none)
  let researchers = if meta.is_blind { () } else { meta.authors }
  let addresses = researchers.map(a => a.at("affiliation_list", default: ())).flatten()
  let index = addresses.map(u => u.name).filter(exists).dedup()
  set document(title: meta.title, author: researchers.map(a => a.name))
  // Match the current printed hierarchy/column layout on practical manuscript
  // A4 pages, without editorial volume, article numbers, or a fabricated DOI.
  let paper-settings = (paper: "a4", margin: 20mm, numbering: "1", number-align: bottom + center)
  set page(..paper-settings, columns: 2)
  set columns(gutter: 6mm)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 5.1pt, spacing: 5.1pt, justify: true)
  let centered(content, font: zh-serif, size: 10.5pt, weight: "regular", style: "normal", gap: 5pt, keep: false) = block(width: 100%, above: 0pt, below: gap, sticky: keep, {
    set text(font: font, size: size, weight: weight, style: style)
    set par(first-line-indent: 0pt, leading: size * .55, spacing: size * .55, justify: false)
    align(center, content)
  })
  let summary(label, content, en: false, gap: 5pt) = block(width: 100%, inset: (x: 6mm), above: 0pt, below: gap, {
    set text(font: if en { latin-serif } else { zh-serif }, size: 9pt)
    set par(first-line-indent: 0pt, leading: 5.5pt, spacing: 5.5pt, justify: true)
    [#text(font: if en { latin-serif } else { zh-strong }, weight: "bold", label)#content]
  })
  let person(a, en: false) = {
    let translated = a.at("name_en", default: "")
    let n = if en and exists(translated) { translated } else { a.name }
    let units = a.at("affiliation_list", default: ()).map(u => u.name).filter(x => x in index).dedup()
    n
    if index.len() > 1 and units.len() > 0 { super(units.map(u => str(index.position(x => x == u) + 1)).join(",")) }
  }
  let unit-list(en: false) = {
    let result = ()
    for (i, n) in index.enumerate() {
      let match = addresses.find(u => u.name == n and exists(u.at("name_en", default: "")))
      let text-name = if en { if match != none { match.name_en } else { none } } else { n }
      if exists(text-name) { result.push(if index.len() > 1 { [#(i + 1). #text-name] } else { text-name }) }
    }
    result.join(if en { [; ] } else { "；" })
  }
  let extra = ()
  if exists(get("received_date")) { extra.push([收稿日期：#get("received_date")]) }
  if not meta.is_blind {
    for (k, title) in (("funding", "基金项目："), ("funding_en", "Funding: "), ("author_bio", "第一作者："), ("corresponding_info", "通信作者："), ("contact_address", "通信地址：")) {
      if exists(get(k)) { extra.push([#title#get(k)]) }
    }
  }
  let with-notes = extra.len() > 0
  set footnote(numbering: n => str(calc.max(1, n - if with-notes { 1 } else { 0 })))
  set footnote.entry(indent: 0pt, gap: 3pt, clearance: 8pt, separator: line(length: 35%, stroke: .5pt))
  show footnote.entry: set text(font: zh-serif, size: 8pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
  let front() = {
    centered(meta.title, font: zh-serif, size: 20pt, weight: "bold", gap: 15pt, keep: true)
    if researchers.len() > 0 {
      centered(researchers.map(a => person(a)).join(", "), font: zh-fangsong, size: 14pt, gap: 8pt)
      let cn = unit-list()
      if exists(cn) { centered([（#cn）], font: zh-kai, size: 9pt, gap: 6pt) }
    }
    if exists(section("abstract")) { summary("摘要：", section("abstract")) }
    if meta.keywords_list.len() > 0 { summary("关键词：", meta.keywords_list.join("；")) }
    let ids = ()
    if exists(get("clc")) { ids.push([#text(font: zh-strong)[中图分类号：]#get("clc")]) }
    if exists(get("document_code")) { ids.push([#text(font: zh-strong)[文献标志码：]#get("document_code")]) }
    if ids.len() > 0 { summary("", ids.join(h(2em)), gap: 12pt) }
    if exists(get("title_en")) {
      centered(get("title_en"), font: latin-serif, size: 14pt, weight: "bold", gap: 10pt, keep: true)
      if researchers.len() > 0 {
        centered(researchers.map(a => person(a, en: true)).join(", "), font: latin-serif, size: 11pt, gap: 8pt)
        let en = unit-list(en: true)
        if exists(en) { centered([(#en)], font: latin-serif, size: 9pt, style: "italic", gap: 8pt) }
      }
    }
    if exists(section("abstract-en")) { summary("Abstract: ", section("abstract-en"), en: true) }
    if meta.keywords_en_list.len() > 0 { summary("Keywords: ", meta.keywords_en_list.join("; "), en: true, gap: 10pt) }
  }
  set heading(numbering: "1.1.1")
  show heading: set text(font: zh-strong, size: 10.5pt)
  show heading.where(level: 1): set text(size: 14pt, weight: "bold")
  show heading.where(level: 2): set text(weight: "bold")
  show heading.where(level: 3): set text(font: zh-kai, weight: "regular")
  show heading: set par(first-line-indent: 0pt, leading: 5.1pt, spacing: 5.1pt, justify: false)
  show heading.where(level: 1): set par(leading: 1.6pt)
  show heading: set block(above: 7pt, below: 7pt, sticky: true)
  set figure(numbering: "1")
  show figure: set block(above: 6pt, below: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(1em))
  show figure.caption: set text(font: zh-strong, size: 9pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  show figure.caption: set align(center)
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  set math.equation(numbering: "(1)", number-align: end)
  show math.equation.where(block: true): set block(above: 5.1pt, below: 5.1pt)
  // A tall bilingual abstract must remain breakable. A normal front stays
  // a full-width native float above the two columns. All page footnotes remain
  // outside that float so their text is not lost.
  context {
    let front-height = measure(block(width: 100%, front()), width: 170mm).height
    let note-height = if with-notes { measure(text(size: 8pt, extra.join(linebreak())), width: 82mm).height } else { 0pt }
    if front-height + note-height + 40pt > 220mm {
      set page(..paper-settings, columns: 1)
      if with-notes { footnote(numbering: _ => [], extra.join(linebreak())) }
      front()
      set page(..paper-settings, columns: 2)
    } else {
      place(top, scope: "parent", float: true, clearance: 9pt, block(width: 100%, front()))
      if with-notes { footnote(numbering: _ => [], extra.join(linebreak())) }
    }
    section("body")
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
    if exists(section("appendix")) { render-appendix(section("appendix")) }
    if not meta.is_blind and exists(section("acknowledgements")) {
      heading(numbering: none)[致谢]
      section("acknowledgements")
    }
    if exists(section("bibliography")) {
      heading(numbering: none)[参考文献：]
      set par(justify: false)
      render-bib(section("bibliography"), size: 9pt, leading: 5.1pt, entry-spacing: 5.1pt)
    }
  }
}
