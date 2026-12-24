#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let present(x) = x not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let section(k) = slots.at(k, default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let all-units = authors.map(a => a.at("affiliation_list", default: ())).flatten()
  let units = all-units.map(u => u.name).filter(present).dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  let settings = (paper: "a4", margin: (x: 19mm, y: 23mm), numbering: "1", number-align: bottom + center)
  set page(..settings, columns: 2)
  set columns(gutter: 6mm)
  set text(font: zh-serif, size: 10.5pt, top-edge: 1em, bottom-edge: 0pt, lang: "zh")
  set par(first-line-indent: (amount: 2em, all: true), leading: 5.5pt, spacing: 5.5pt, justify: true)
  let aligned(body, font: zh-serif, size: 10.5pt, weight: "regular", align-at: center, gap: 6pt, sticky: false) = block(width: 100%, above: 0pt, below: gap, sticky: sticky, {
    set text(font: font, size: size, weight: weight)
    set par(first-line-indent: 0pt, leading: 5.5pt, spacing: 5.5pt, justify: false)
    align(align-at, body)
  })
  let label-line(label, data, en: false) = block(width: 100%, inset: (x: 4mm), above: 0pt, below: 3pt, {
    set text(font: if en { latin-serif } else { zh-serif }, size: 9pt)
    set par(first-line-indent: 1em, leading: 4.5pt, spacing: 4.5pt, justify: true)
    [#text(font: if en { latin-serif } else { zh-strong }, weight: "bold")[【#label】]#h(.7em)#data]
  })
  let author(a, en: false) = {
    let translation = a.at("name_en", default: "")
    if en and present(translation) { translation } else { a.name }
    let own = a.at("affiliation_list", default: ()).map(u => u.name).filter(u => u in units).dedup()
    if units.len() > 1 and own.len() > 0 { super(own.map(u => str(units.position(x => x == u) + 1)).join(",")) }
    if a.at("corresponding", default: false) { super[△] }
  }
  let en-units = ()
  for (i, u) in units.enumerate() {
    let translation = all-units.find(x => x.name == u and present(x.at("name_en", default: "")))
    if translation != none { en-units.push(if units.len() > 1 { [#(i + 1). #translation.name_en] } else { translation.name_en }) }
  }
  // Recent one-unit articles print the unit before the authors;
  // multiple units use superscript keys and an ordinary first-page footnote.
  let notes = ()
  if not meta.is_blind {
    if present(get("funding")) { notes.push([#text("*") 基金项目：#get("funding")]) }
    if units.len() > 1 {
      for (i, name) in units.enumerate() { notes.push([#(i + 1). #name]) }
    }
    if present(get("corresponding_info")) { notes.push([△ 通信作者：#get("corresponding_info")]) }
    if present(get("author_bio")) { notes.push([作者简介：#get("author_bio")]) }
  }
  let with-note = notes.len() > 0
  set footnote(numbering: n => str(calc.max(1, n - if with-note { 1 } else { 0 })))
  set footnote.entry(indent: 0pt, gap: 3pt, clearance: 8pt, separator: line(length: 50%, stroke: .5pt))
  show footnote.entry: set text(font: zh-serif, size: 8pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
  let front() = {
    aligned(if not meta.is_blind and present(get("funding")) { [#meta.title#super("*")] } else { meta.title }, size: 18pt, gap: 11pt, sticky: true)
    if authors.len() > 0 {
      let names = authors.map(a => author(a)).join(h(1em))
      aligned(if units.len() == 1 { [#text(size: 9pt, units.first())#h(1em)#text(font: zh-kai, names)] } else { text(font: zh-kai, names) }, size: 11pt, gap: 8pt)
    }
    if present(section("abstract")) { label-line("提　要", section("abstract")) }
    if meta.keywords_list.len() > 0 { label-line("关键词", meta.keywords_list.join(h(1em))) }
    let codes = ()
    if present(get("clc")) { codes.push([#text(font: zh-strong)[【中图分类号】]#h(.6em)#get("clc")]) }
    if present(get("document_code")) { codes.push([#text(font: zh-strong)[【文献标志码】]#h(.6em)#get("document_code")]) }
    if codes.len() > 0 {
      aligned(codes.join(h(1.5em)), size: 9pt, align-at: left, gap: 7pt)
    }
    if present(get("title_en")) {
      aligned(get("title_en"), font: latin-serif, size: 14pt, weight: "bold", align-at: left, sticky: true, gap: 4pt)
      if authors.len() > 0 {
        let english = authors.map(a => author(a, en: true)).join(", ")
        aligned(if en-units.len() > 0 { [#english (#text(style: "italic", en-units.join("; ")))] } else { english }, font: latin-serif, size: 9pt, align-at: left, gap: 5pt)
      }
    }
    if present(section("abstract-en")) { label-line("Abstract", section("abstract-en"), en: true) }
    if meta.keywords_en_list.len() > 0 { label-line("Key words", meta.keywords_en_list.join("; "), en: true) }
  }
  // The printed main sections are unnumbered and centered; subordinate
  // divisions use 1. and (1), retaining real heading elements and anchors.
  set heading(numbering: (..numbers) => {
    let n = numbers.pos()
    if n.len() == 1 { [] }
    else if n.len() == 2 { [#n.last().] }
    else if n.len() == 3 { [(#n.last())] }
    else { numbering("1.1.1", ..n) }
  })
  show ref: it => {
    if it.element != none and it.element.func() == heading and it.element.level == 1 {
      link(it.target, it.element.body)
    } else { it }
  }
  show heading: set text(font: zh-serif, size: 10.5pt)
  show heading.where(level: 1): set text(font: zh-strong, weight: "bold", size: 11pt)
  show heading.where(level: 1): set align(center)
  show heading: set par(first-line-indent: 0pt, leading: 5.5pt, spacing: 5.5pt, justify: false)
  show heading: set block(above: 6pt, below: 6pt, sticky: true)
  set figure(numbering: "1")
  show figure: set block(above: 6pt, below: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.5em))
  show figure.caption: set text(font: zh-serif, size: 8.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  show figure.caption: set align(center)
  show table.cell: set text(font: zh-serif, size: 8.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  show: oni-figures
  set math.equation(numbering: "(1)", number-align: end)
  show math.equation.where(block: true): set block(above: 5.5pt, below: 5.5pt)
  context {
    let height = measure(block(width: 100%, front()), width: 172mm).height
    let note-height = if with-note { measure(text(size: 8pt, notes.join(linebreak())), width: 83mm).height } else { 0pt }
    if height + note-height + 35pt > 222mm {
      set page(..settings, columns: 1)
      if with-note { footnote(numbering: _ => [], notes.join(linebreak())) }
      front()
      set page(..settings, columns: 2)
    } else {
      place(top, scope: "parent", float: true, clearance: 7pt, block(width: 100%, front()))
      if with-note { footnote(numbering: _ => [], notes.join(linebreak())) }
    }
    section("body")
    if present(section("appendix")) {
      heading(numbering: none)[附录]
      section("appendix")
    }
    for (key, label) in (("ethics", "伦理审批"), ("conflict_zh", "利益冲突")) {
      if present(get(key)) { label-line(label, get(key)) }
    }
    if not meta.is_blind and present(section("acknowledgements")) {
      heading(numbering: none)[致谢]
      section("acknowledgements")
    }
    if present(section("bibliography")) {
      heading(numbering: none)[参考文献]
      set par(justify: false)
      render-bib(section("bibliography"), size: 8.5pt, leading: 4.5pt, entry-spacing: 4.5pt)
    }
  }
}
