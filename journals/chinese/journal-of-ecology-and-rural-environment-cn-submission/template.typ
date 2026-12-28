#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align: left)
  let has(v) = v not in (none, "", [], [ ])
  let data(k) = meta.at(k, default: "")
  let content(k) = slots.at(k, default: none)
  let people = if meta.is_blind { () } else { meta.authors }
  let institutions = people.map(p => p.at("affiliation_list", default: ())).flatten()
  let keys = institutions.map(r => r.name).filter(has).dedup()
  set document(title: meta.title, author: people.map(p => p.name))
  // The official author instructions explicitly use a one-column draft,
  // not the published journal's two-column grid.
  set page(paper: "a4", margin: (top: 25.4mm, bottom: 25.4mm, left: 31.75mm, right: 31.75mm), numbering: "1", number-align: center + bottom)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 20.7pt, spacing: 20.7pt, justify: true)
  let person(p, english: false) = {
    let en = p.at("name_en", default: "")
    let name = if english and has(en) { en } else { p.name }
    let ids = p.at("affiliation_list", default: ()).map(r => r.name).filter(n => n in keys).dedup()
    let nums = ids.map(n => str(keys.position(r => r == n) + 1))
    [#name#if keys.len() > 1 and nums.len() > 0 { super(nums.join(",")) }#if p.at("corresponding", default: false) { super[①] }]
  }
  let affiliations(english: false) = {
    let result = ()
    for (i, n) in keys.enumerate() {
      let row = institutions.find(r => r.name == n and has(r.at("name_en", default: "")))
      let name = if english { if row != none { row.name_en } else { none } } else { n }
      if has(name) { result.push(if keys.len() > 1 { [#(i + 1). #name] } else { name }) }
    }
    result.join(if english { "; " } else { "；" })
  }
  let summary(body, english: false, gap: 6pt, weight: "regular", size: 9pt) = block(width: 100%, above: 0pt, below: gap, {
    set text(font: if english { latin-serif } else { zh-serif }, size: size, weight: weight)
    set par(first-line-indent: 0pt, leading: 31.2pt - size, spacing: 31.2pt - size, justify: true)
    pad(left: 36pt, right: 10.5pt, body)
  })
  let footer = ()
  if not meta.is_blind {
    if has(data("funding")) { footer.push([#strong[基金项目：]#data("funding")]) }
    if has(data("corresponding_info")) { footer.push([① #strong[通信作者 E-mail：]#data("corresponding_info")]) }
    if has(data("contact_address")) { footer.push([#strong[通信地址：]#data("contact_address")]) }
  }
  let identities = footer.len() > 0
  set footnote(numbering: n => str(calc.max(1, n - if identities { 1 } else { 0 })))
  set footnote.entry(indent: 0pt, gap: 3pt, clearance: 9pt, separator: line(length: 30%, stroke: .5pt))
  show footnote.entry: set text(font: zh-serif, size: 7.5pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 8.1pt, spacing: 8.1pt, justify: true)
  block(width: 100%, sticky: true, above: 0pt, below: 18pt, {
    set text(font: zh-strong, size: 18pt, weight: "bold")
    set par(first-line-indent: 0pt, leading: 18pt, spacing: 18pt, justify: false)
    align(left, meta.title)
  })
  if identities { footnote(numbering: _ => [], footer.join(linebreak())) }
  if people.len() > 0 {
    block(width: 100%, above: 0pt, below: 10.5pt, {
      set par(first-line-indent: 0pt, leading: 20.7pt, spacing: 20.7pt, justify: false)
      text(font: zh-fangsong, size: 10.5pt, people.map(p => person(p)).join("，"))
      let cn = affiliations()
      if has(cn) { [ #text(font: zh-serif, size: 9pt)[（#cn）]] }
    })
  }
  if has(content("abstract")) { summary([#strong[摘要：]#content("abstract")]) }
  if meta.keywords_list.len() > 0 { summary([#strong[关键词：]#meta.keywords_list.join("；")]) }
  if has(data("clc")) { summary([中图分类号：#data("clc")]) }
  if has(data("title_en")) {
    summary(text(weight: "bold", data("title_en")), english: true, gap: 10.5pt)
    if people.len() > 0 {
      let en = affiliations(english: true)
      summary([#people.map(p => person(p, english: true)).join(", ")#if has(en) { [ (#en)] }], english: true, gap: 9pt)
    }
  }
  if has(content("abstract-en")) { summary([#strong[Abstract: ]#content("abstract-en")], english: true) }
  if meta.keywords_en_list.len() > 0 { summary([#strong[Key words: ]#meta.keywords_en_list.join("; ")], english: true, gap: 20.7pt) }
  set heading(numbering: "1.1.1")
  show heading: set text(font: zh-strong, size: 10.5pt)
  show heading.where(level: 1): set text(size: 12pt)
  show heading.where(level: 3): set text(font: zh-serif, weight: "regular")
  show heading.where(level: 3): it => {
    let n = if it.numbering != none { counter(heading).display(it.numbering) } else { none }
    if n != none { text(font: zh-strong, weight: "bold", n); h(0.75em) }
    it.body
  }
  show heading: set par(first-line-indent: 0pt, leading: 20.7pt, spacing: 20.7pt, justify: false)
  show heading.where(level: 1): set par(leading: 19.2pt)
  show heading: set block(above: 19.2pt, below: 19.2pt, sticky: true)
  set figure(numbering: "1")
  show figure: set block(above: 20.7pt, below: 20.7pt)
  show figure: set par(first-line-indent: 0pt, leading: 6.6pt, spacing: 6.6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(1em))
  show figure.caption: set text(font: zh-strong, size: 9pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 6.6pt, spacing: 6.6pt, justify: false)
  show table.cell: set text(font: zh-serif, size: 7.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 8.1pt, spacing: 8.1pt, justify: false)
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]), layout: parts => {
    set block(spacing: 6.6pt)
    parts.words
    if parts.kind == table {
      block(width: 100%, sticky: true, above: 0pt, below: 6.6pt, {
        set par(first-line-indent: 0pt, leading: 6.6pt, spacing: 6.6pt, justify: false)
        show figure.caption: set align(left)
        align(left, parts.captions)
      })
      align(left, parts.body)
    } else {
      align(center, parts.body)
      block(width: 100%, above: 6.6pt, below: 0pt, {
        set par(first-line-indent: 0pt, leading: 6.6pt, spacing: 6.6pt, justify: false)
        show figure.caption: set align(center)
        align(center, parts.captions)
      })
    }
    if parts.note != none {
      block(width: 100%, above: 3pt, {
        set text(font: zh-serif, size: 7.5pt)
        set par(first-line-indent: 0pt, leading: 8.1pt, spacing: 8.1pt, justify: false)
        align(left, parts.note)
      })
    }
    parts.footnotes
  })
  set math.equation(numbering: "(1)", number-align: end)
  show math.equation.where(block: true): set block(above: 10.5pt, below: 10.5pt)
  content("body")
  if not meta.is_blind and has(content("acknowledgements")) {
    heading(numbering: none)[致谢]
    content("acknowledgements")
  }
  if has(content("bibliography")) {
    heading(numbering: none)[参考文献]
    set par(justify: false)
    render-bib(content("bibliography"), size: 9pt, leading: 6.6pt, entry-spacing: 6.6pt)
  }
  if not meta.is_blind and has(data("author_bio")) {
    block(width: 100%, above: 8pt, {
      set text(font: zh-serif, size: 9pt)
      set par(first-line-indent: 0pt, leading: 6.6pt, spacing: 6.6pt, justify: true)
      [#text(font: zh-strong, weight: "bold")[作者简介：]#data("author_bio")]
    })
  }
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
  if has(content("appendix")) { render-appendix(content("appendix")) }
}
