#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let present(x) = x not in (none, "", [], [ ])
  let field(k) = meta.at(k, default: "")
  let part(k) = slots.at(k, default: none)
  let writers = if meta.is_blind { () } else { meta.authors }
  let places = writers.map(a => a.at("affiliation_list", default: ())).flatten()
  let names = places.map(u => u.name).filter(present).dedup()
  set document(title: meta.title, author: writers.map(a => a.name))
  // Submission text is deliberately editable-looking; the available instructions
  // do not prescribe the publisher's imposed trim size or journal header.
  set page(paper: "a4", margin: (x: 25mm, y: 24mm), numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, lang: "zh", size: 11pt, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 7pt, spacing: 7pt, first-line-indent: (amount: 2em, all: true), justify: true)
  let centerline(x, size, family: zh-serif, weight: "regular", gap: 6pt) = block(width: 100%, above: 0pt, below: gap, {
    set text(size: size, font: family, weight: weight)
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
    align(center, x)
  })
  let one-author(author, english: false) = {
    let en = author.at("name_en", default: "")
    if english and present(en) {
      if author.name.match(regex("[一-龥]")) != none {
        let words = en.split(" ").filter(x => x != "")
        if words.len() > 0 { (upper(words.first()), ..words.slice(1)).join(" ") } else { en }
      } else { en }
    } else { author.name }
    let units = author.at("affiliation_list", default: ()).map(u => u.name).filter(n => n in names).dedup()
    if names.len() > 1 and units.len() > 0 {
      super(units.map(n => str(names.position(x => x == n) + 1)).join(","))
    }
  }
  let unit-block(english: false) = {
    let rows = ()
    for (i, n) in names.enumerate() {
      let en = places.find(v => v.name == n and present(v.at("name_en", default: "")))
      let u = if english { if en != none { en.name_en } else { none } } else { n }
      if present(u) { rows.push(if names.len() > 1 { [#(i + 1). #u] } else { u }) }
    }
    rows.join(if english { [; ] } else { "；" })
  }
  let lead(label, x, english: false) = block(width: 100%, above: 0pt, below: 5pt, {
    set text(font: if english { latin-serif } else { zh-serif }, size: 10.5pt)
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt)
    text(font: if english { latin-serif } else { zh-strong }, weight: "bold", label)
    x
  })
  centerline(meta.title, 18pt, family: zh-strong, weight: "bold", gap: 10pt)
  if writers.len() > 0 {
    centerline(writers.map(a => one-author(a)).join("，"), 13pt)
    if names.len() > 0 { centerline([（#unit-block()）], 10.5pt) }
  }
  if present(part("abstract")) { lead("摘要：", part("abstract")) }
  if meta.keywords_list.len() > 0 { lead("关键词：", meta.keywords_list.join("；")) }
  if present(field("clc")) { lead("中图分类号：", field("clc")) }
  if not meta.is_blind and present(field("funding")) { lead("基金项目：", field("funding")) }
  v(4pt)
  show heading: set text(font: zh-strong, weight: "bold", size: 11pt)
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 2): set text(size: 12pt)
  show heading: set par(first-line-indent: 0pt, leading: 7pt, spacing: 7pt, justify: false)
  show heading: set block(above: 7pt, below: 7pt, sticky: true)
  set heading(numbering: "1.1.1")
  show figure: set block(above: 7pt, below: 7pt)
  set figure(numbering: "1")
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(1em))
  show figure.caption: set text(font: zh-serif, size: 10pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  show figure.caption: set align(center)
  show table.cell: set text(font: zh-serif, size: 10pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  set math.equation(numbering: "(1)", number-align: end)
  show math.equation.where(block: true): set block(above: 7pt, below: 7pt)
  set footnote.entry(indent: 0pt, gap: 4pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: true)
  part("body")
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
  if present(part("appendix")) { render-appendix(part("appendix")) }
  if not meta.is_blind and present(part("acknowledgements")) {
    heading(numbering: none)[致谢]
    part("acknowledgements")
  }
  if present(part("notes")) {
    heading(numbering: none)[注释]
    part("notes")
  }
  if present(part("bibliography")) {
    heading(numbering: none)[参考文献]
    set par(justify: false)
    render-bib(part("bibliography"), size: 10pt, leading: 5pt, entry-spacing: 5pt)
  }
  if present(field("received_date")) { lead("投稿日期：", field("received_date")) }
  if not meta.is_blind {
    for (k, label) in (("author_bio", "第一作者简介："), ("corresponding_info", "通信作者："), ("contact_address", "通信地址：")) {
      if present(field(k)) { lead(label, field(k)) }
    }
  }
  if present(field("title_en")) {
    centerline(field("title_en"), 14pt, family: latin-serif, weight: "bold", gap: 6pt)
    if writers.len() > 0 {
      centerline(writers.map(a => one-author(a, english: true)).join(", "), 11pt, family: latin-serif)
      let u = unit-block(english: true)
      if present(u) { centerline([(#u)], 10pt, family: latin-serif) }
    }
  }
  if present(part("abstract-en")) { lead("Abstract: ", part("abstract-en"), english: true) }
  if meta.keywords_en_list.len() > 0 { lead("Keywords: ", meta.keywords_en_list.join("; "), english: true) }
  if not meta.is_blind and present(field("funding_en")) { lead("Funding: ", field("funding_en"), english: true) }
}
