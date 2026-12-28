#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let visible(x) = x not in (none, "", [], [ ])
  let field(k) = meta.at(k, default: "")
  let item(k) = slots.at(k, default: none)
  let people = if meta.is_blind { () } else { meta.authors }
  let records = people.map(a => a.at("affiliation_list", default: ())).flatten()
  let units = records.map(r => r.name).filter(visible).dedup()
  let joint = people.filter(a => a.at("equal_contribution", default: false))
  set document(title: meta.title, author: people.map(a => a.name))
  // The editorial instructions explicitly accept either column count. Use
  // the simpler single-column manuscript; do not reproduce issue folios.
  set page(paper: "a4", margin: 25mm, numbering: "1", number-align: center + bottom)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: 5.1pt, spacing: 5.1pt, justify: true)
  let centered(body, font: zh-serif, size: 10.5pt, weight: "regular", after: 5pt, keep: false) = block(width: 100%, above: 0pt, below: after, sticky: keep, {
    set text(font: font, size: size, weight: weight)
    set par(leading: size * .48, spacing: size * .48, first-line-indent: 0pt, justify: false)
    align(center, body)
  })
  let person(a, english: false) = {
    let en = a.at("name_en", default: "")
    let name = if english and visible(en) { en } else { a.name }
    let ids = a.at("affiliation_list", default: ()).map(r => r.name).filter(k => k in units).dedup()
    name
    if units.len() > 1 and ids.len() > 0 { super(ids.map(k => str(units.position(x => x == k) + 1)).join(",")) }
    if a.at("corresponding", default: false) { super("*") }
    if a.at("equal_contribution", default: false) { super("#") }
  }
  let affiliations(english: false) = {
    let result = ()
    for (i, k) in units.enumerate() {
      let translated = records.find(r => r.name == k and visible(r.at("name_en", default: "")))
      let name = if english { if translated != none { translated.name_en } else { none } } else { k }
      if visible(name) { result.push(if units.len() > 1 { [#(i + 1).#name] } else { name }) }
    }
    result.join(if english { "; " } else { "；" })
  }
  let paragraph(label, body, english: false, gap: 5pt) = block(width: 100%, above: 0pt, below: gap, {
    set text(font: if english { latin-serif } else { zh-serif }, size: 10.5pt)
    set par(first-line-indent: 0pt, leading: 5.1pt, spacing: 5.1pt, justify: true)
    [#text(font: if english { latin-serif } else { zh-strong }, weight: "bold", label)#body]
  })
  let notes = ()
  if not meta.is_blind {
    for (key, prompt) in (("funding", "基金项目："), ("funding_en", "Funding: "), ("author_bio", "作者简介："), ("corresponding_info", "* 通讯作者："), ("contact_address", "通信地址：")) {
      if visible(field(key)) { notes.push([#prompt#field(key)]) }
    }
    if visible(field("equal_contribution_note")) { notes.push([#text("#") #field("equal_contribution_note")]) }
    else if joint.len() > 0 { notes.push([#text("#") #joint.map(a => a.name).join("、")为共同第一作者。]) }
  }
  let has-note = notes.len() > 0
  set footnote(numbering: n => str(calc.max(1, n - if has-note { 1 } else { 0 })))
  set footnote.entry(indent: 0pt, gap: 3pt, clearance: 8pt, separator: line(length: 35%, stroke: .5pt))
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
  centered(meta.title, font: zh-strong, size: 18pt, weight: "bold", after: 11pt, keep: true)
  if has-note { footnote(numbering: _ => [], notes.join(linebreak())) }
  if people.len() > 0 {
    centered(people.map(a => person(a)).join(", "), size: 12pt, weight: "bold")
    let cn = affiliations()
    if visible(cn) { centered([（#cn）], size: 9pt, after: 8pt) }
  }
  if visible(item("abstract")) { paragraph("[摘要] ", item("abstract")) }
  if meta.keywords_list.len() > 0 { paragraph("[关键词] ", meta.keywords_list.join("；")) }
  let index = ()
  if visible(field("clc")) { index.push([#text(font: zh-strong)[\[中图分类号\]] #field("clc")]) }
  if visible(field("document_code")) { index.push([#text(font: zh-strong)[\[文献标识码\]] #field("document_code")]) }
  if index.len() > 0 { paragraph("", index.join(h(2em)), gap: 10pt) }
  set heading(numbering: "1.1.1")
  show heading.where(level: 1): set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading.where(level: 2): set text(font: zh-kai, size: 10.5pt, weight: "regular")
  show heading.where(level: 1): set par(first-line-indent: 0pt, leading: 3.6pt, spacing: 3.6pt)
  show heading.where(level: 2): set par(first-line-indent: 0pt, leading: 5.1pt, spacing: 5.1pt)
  show heading.where(level: 1): set block(above: 5.1pt, below: 5.1pt, sticky: true)
  show heading.where(level: 2): set block(above: 5.1pt, below: 5.1pt, sticky: true)
  let run-head(it) = context {
    let n = if it.numbering != none { numbering(it.numbering, ..counter(heading).at(it.location())) } else { [] }
    [#h(-21pt)#text(font: zh-serif, size: 10.5pt, weight: "regular")[#n #it.body#h(4em)]]
  }
  show heading.where(level: 3): run-head
  show heading.where(level: 4): run-head
  show heading.where(level: 5): run-head
  set figure(numbering: "1")
  show figure: set block(above: 6pt, below: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(1em))
  show figure.caption: set text(font: zh-strong, size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5.1pt, spacing: 5.1pt, justify: false)
  show figure.caption: set align(center)
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  // An English caption is not required; an author's optional supplied
  // translation is preserved rather than silently deleted.
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  set math.equation(numbering: "(1)", number-align: end)
  show math.equation.where(block: true): set block(above: 6pt, below: 6pt)
  oni-run-in-headings(item("body"), levels: (3, 4, 5))
  if visible(item("appendix")) {
    let app-label = [附录]
    let app = item("appendix")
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
    oni-run-in-headings(app, levels: (3, 4, 5))
  }
  if not meta.is_blind and visible(item("acknowledgements")) {
    heading(numbering: none)[致谢]
    item("acknowledgements")
  }
  let manual = item("bib_manual")
  let entries = slots.at("bib_entries", default: ())
  if visible(manual) or entries.len() > 0 {
    centered([参考文献], font: zh-strong, size: 10.5pt, weight: "bold", after: 5pt, keep: true)
    set par(justify: false)
    if visible(manual) { render-bib(manual, size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt) }
    if slots.at("bib_entries",default:()).any(e=>e.label!=none){
      render-bib(oni-bib-default(mode: "hanging",entries:slots.bib_entries), size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt)
    }else{
      let sorted = entries.sorted(key: e => (if e.at("lang", default: "en") == "zh" { 0 } else { 1 }, e.at("order", default: e.index)))
      let numbered = sorted.enumerate().map(pair => pair.last() + (label: [\[#(pair.first() + 1)\]]))
      if numbered.len() > 0 { render-bib(oni-bib-default(mode: "hanging", entries: numbered), size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt) }
    }
  }
  // The official annotated sample places the complete English section after references.
  if visible(field("title_en")) {
    centered(field("title_en"), font: latin-serif, size: 14pt, weight: "bold", after: 8pt, keep: true)
    if people.len() > 0 {
      centered(people.map(a => person(a, english: true)).join(", "), font: latin-serif, size: 10.5pt)
      let en = affiliations(english: true)
      if visible(en) { centered([(#en)], font: latin-serif, size: 9pt, after: 8pt) }
    }
  }
  if visible(item("abstract-en")) { paragraph("[Abstract] ", item("abstract-en"), english: true) }
  if meta.keywords_en_list.len() > 0 { paragraph("[Key words] ", meta.keywords_en_list.join("; "), english: true) }
}
