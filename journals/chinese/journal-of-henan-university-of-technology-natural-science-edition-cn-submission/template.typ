#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-caption-en-above
  let filled(x) = x not in (none, "", [], [ ])
  let field(key) = meta.at(key, default: "")
  let section(key) = slots.at(key, default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let units = authors.map(a => a.at("affiliation_list", default: ())).flatten()
  let unit-names = units.map(u => u.name).filter(filled).dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  let paper = (paper: "a4", margin: (x: 24mm, top: 21mm, bottom: 24mm), numbering: "1", number-align: bottom + center)
  set page(..paper, columns: 2)
  set columns(gutter: 7.4mm)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 5.2pt, spacing: 5.2pt, justify: true)
  let sign(a, en: false) = {
    let translated = a.at("name_en", default: "")
    if en and filled(translated) {
      let words = translated.split(" ").filter(w => w != "")
      if a.name.match(regex("[一-龥]")) != none and words.len() > 0 {
        (upper(words.first()), ..words.slice(1)).join(" ")
      } else { translated }
    } else { a.name }
    let related = a.at("affiliation_list", default: ()).map(u => u.name).filter(n => n in unit-names).dedup()
    if unit-names.len() > 1 and related.len() > 0 {
      super(related.map(n => str(unit-names.position(v => v == n) + 1)).join(","))
    }
    if a.at("corresponding", default: false) { super([\*]) }
  }
  let addresses(en: false) = {
    let rows = ()
    for (i, n) in unit-names.enumerate() {
      let unit = units.find(u => u.name == n and filled(u.at("name_en", default: "")))
      let value = if en { if unit != none { unit.name_en } else { none } } else { n }
      if filled(value) {
        rows.push(if unit-names.len() > 1 { [#(i+1). #value] } else { value })
      }
    }
    rows.join(linebreak())
  }
  let line-row(body, font: zh-serif, size: 10.5pt, weight: "regular", gap: 4pt, sticky: false) = block(width: 100%, above: 0pt, below: gap, sticky: sticky, {
    set text(font: font, size: size, weight: weight)
    set par(first-line-indent: 0pt, leading: 5.2pt, spacing: 5.2pt, justify: false)
    align(left, body)
  })
  let brief(label, body, en: false) = block(width: 100%, above: 0pt, below: 3pt, {
    set text(font: if en { latin-serif } else { zh-serif }, size: 10pt)
    set par(first-line-indent: 0pt, leading: 5.2pt, spacing: 5.2pt, justify: true)
    text(font: if en { latin-serif } else { zh-strong }, weight: "bold", label)
    body
  })
  let note-lines = ()
  if filled(field("received_date")) { note-lines.push([收稿日期：#field("received_date")]) }
  if not meta.is_blind {
    if filled(field("funding")) { note-lines.push([基金项目：#field("funding")]) }
    if filled(field("author_bio")) { note-lines.push([作者简介：#field("author_bio")]) }
    if filled(field("corresponding_info")) { note-lines.push([\*通信作者：#field("corresponding_info")]) }
  }
  let has-note = note-lines.len() > 0
  set footnote(numbering: n => str(calc.max(1, n - if has-note { 1 } else { 0 })))
  set footnote.entry(separator: line(length: 35%, stroke: .5pt), indent: 0pt, clearance: 8pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 8pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  let front() = {
    line-row(meta.title, font: zh-strong, size: 20pt, gap: 9pt, sticky: true)
    if authors.len() > 0 {
      line-row(authors.map(a => sign(a)).join("，"), font: zh-kai, size: 12pt, gap: 3pt, sticky: true)
      if unit-names.len() > 0 { line-row(addresses(), font: zh-kai, size: 9pt, gap: 12pt) }
    }
    if filled(section("abstract")) { brief("摘要：", section("abstract")) }
    if meta.keywords_list.len() > 0 { brief("关键词：", meta.keywords_list.join("；")) }
    let codes = ()
    if filled(field("clc")) { codes.push([#strong[中图分类号：]#field("clc")]) }
    if filled(field("document_code")) { codes.push([#strong[文献标志码：]#field("document_code")]) }
    if codes.len() > 0 { line-row(codes.join(h(2em)), size: 9pt, gap: 10pt) }
    if filled(field("title_en")) {
      line-row(field("title_en"), font: latin-serif, size: 14pt, weight: "bold", gap: 10pt, sticky: true)
      if authors.len() > 0 {
        line-row(authors.map(a => sign(a, en: true)).join(", "), font: latin-serif, size: 10pt, gap: 4pt, sticky: true)
        let ea = addresses(en: true)
        if filled(ea) { line-row(ea, font: latin-serif, size: 9pt, gap: 9pt) }
      }
    }
    if filled(section("abstract-en")) { brief("Abstract: ", section("abstract-en"), en: true) }
    if meta.keywords_en_list.len() > 0 { brief("Keywords: ", meta.keywords_en_list.join("; "), en: true) }
  }
  set heading(numbering: "1.1.1")
  show heading: set text(font: zh-serif, size: 10.5pt, weight: "regular")
  show heading.where(level: 1): set text(font: zh-fangsong, size: 14pt)
  show heading.where(level: 2): set text(font: zh-strong, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: 5.2pt, spacing: 5.2pt, justify: false)
  show heading: set block(sticky: true, above: 6pt, below: 6pt)
  set figure(numbering: "1")
  show figure: set block(above: 6pt, below: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.75em))
  show figure.caption: set text(font: zh-serif, size: 8.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  show figure.caption: set align(center)
  show table.cell: set text(font: zh-serif, size: 8.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  set math.equation(numbering: "(1)", number-align: end)
  show math.equation.where(block: true): set block(above: 5.2pt, below: 5.2pt)
  context {
    let front-height = measure(block(width:100%, front()), width: 162mm).height
    let note-height = if has-note { measure(text(size: 8pt, note-lines.join(linebreak())), width: 77mm).height } else { 0pt }
    if front-height + note-height + 38pt > 220mm {
      set page(..paper, columns: 1)
      if has-note { footnote(numbering: _ => [], note-lines.join(linebreak())) }
      front()
      set page(..paper, columns: 2)
    } else {
      place(top, scope: "parent", float: true, clearance: 8pt, block(width: 100%, front()))
      if has-note { footnote(numbering: _ => [], note-lines.join(linebreak())) }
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
    if filled(section("appendix")) { render-appendix(section("appendix")) }
    if not meta.is_blind and filled(section("acknowledgements")) {
      heading(numbering: none)[致谢]
      section("acknowledgements")
    }
    if filled(section("bibliography")) {
      heading(numbering: none)[参考文献：]
      set par(justify: false)
      render-bib(section("bibliography"), size: 9pt, leading: 4.8pt, entry-spacing: 4.8pt)
    }
  }
}
