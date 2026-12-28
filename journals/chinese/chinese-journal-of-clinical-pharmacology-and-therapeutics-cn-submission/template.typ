#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show: oni-academic-defaults
  let present(x) = x not in (none, "", [], [ ])
  let field(key) = meta.at(key, default: "")
  let section(key) = slots.at(key, default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let units = authors.map(a => a.at("affiliation_list", default: ())).flatten()
  let unique-units = units.map(u => u.name).filter(present).dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  // Submission layout uses readable manuscript columns rather than imposing
  // the production compositor's unverified printed page dimensions.
  set page(paper: "a4", margin: 25mm, numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6pt, spacing: 6pt, justify: true)
  let center-line(body, font: zh-serif, size: 12pt, weight: "regular", gap: 6pt, sticky: false) = block(width: 100%, above: 0pt, below: gap, sticky: sticky, {
    set text(font: font, size: size, weight: weight)
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
    align(center, body)
  })
  let author-name(a, en: false) = {
    let translated = a.at("name_en", default: "")
    if en and present(translated) { translated } else { a.name }
    let affiliations = a.at("affiliation_list", default: ()).map(u => u.name).filter(u => u in unique-units).dedup()
    if unique-units.len() > 1 and affiliations.len() > 0 {
      super(affiliations.map(u => str(unique-units.position(x => x == u) + 1)).join(","))
    }
    if a.at("corresponding", default: false) { super("*") }
  }
  let unit-line(en: false) = {
    let values = ()
    for (i, name) in unique-units.enumerate() {
      let match = units.find(u => u.name == name and present(u.at("name_en", default: "")))
      let value = if en { if match != none { match.name_en } else { none } } else { name }
      if present(value) { values.push(if unique-units.len() > 1 { [#(i + 1). #value] } else { value }) }
    }
    values.join(if en { [; ] } else { "；" })
  }
  let labeled(label, value, en: false) = block(width: 100%, above: 0pt, below: 6pt, {
    set text(font: if en { latin-serif } else { zh-serif }, size: 11pt)
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: true)
    [#text(font: if en { latin-serif } else { zh-strong }, weight: "bold", label)#value]
  })
  let notes = ()
  for (key, label) in (("received_date", "收稿日期："), ("revised_date", "修回日期：")) {
    if present(field(key)) { notes.push([#label#field(key)]) }
  }
  if not meta.is_blind {
    for (key, label) in (("funding", "基金项目："), ("author_bio", "作者简介："), ("corresponding_info", "通信作者：")) {
      if present(field(key)) { notes.push([#label#field(key)]) }
    }
  }
  let has-notes = notes.len() > 0
  set footnote(numbering: n => str(calc.max(1, n - if has-notes { 1 } else { 0 })))
  set footnote.entry(indent: 0pt, gap: 4pt, clearance: 10pt, separator: line(length: 35%, stroke: .5pt))
  show footnote.entry: set text(font: zh-serif, size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: true)
  center-line(meta.title, font: zh-strong, size: 18pt, weight: "bold", gap: 12pt, sticky: true)
  if has-notes { footnote(numbering: _ => [], notes.join(linebreak())) }
  if authors.len() > 0 {
    center-line(authors.map(a => author-name(a)).join("，"), size: 14pt)
    let cn = unit-line()
    if present(cn) { center-line(cn, size: 10.5pt) }
  }
  if present(section("abstract")) { labeled("摘要：", section("abstract")) }
  if meta.keywords_list.len() > 0 { labeled("关键词：", meta.keywords_list.join("；")) }
  if present(field("clc")) { labeled("中图分类号：", field("clc")) }
  if present(field("title_en")) {
    center-line(field("title_en"), font: latin-serif, size: 15pt, weight: "bold", gap: 8pt, sticky: true)
    if authors.len() > 0 {
      center-line(authors.map(a => author-name(a, en: true)).join(", "), font: latin-serif, size: 12pt)
      let en = unit-line(en: true)
      if present(en) { center-line(en, font: latin-serif, size: 10.5pt) }
    }
  }
  if present(section("abstract-en")) { labeled("Abstract: ", section("abstract-en"), en: true) }
  if meta.keywords_en_list.len() > 0 { labeled("Key words: ", meta.keywords_en_list.join("; "), en: true) }
  set heading(numbering: "1.1.1")
  show heading: set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 3): set text(font: zh-kai, weight: "regular")
  show heading: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
  show heading: set block(above: 8pt, below: 8pt, sticky: true)
  set figure(numbering: "1")
  show figure: set block(above: 8pt, below: 8pt)
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.where(kind: table): set figure(supplement: [Table])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(0.5em))
  show figure.caption: set text(font: latin-serif, size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  show figure.caption: set align(center)
  show table.cell: set text(font: latin-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  // Author-entered caption text may include a translation; never discard it.
  show: oni-figures
  show ref: it => {
    if it.element != none and it.element.func() == figure and it.element.kind in (image, table) {
      let label = if it.element.kind == image { [图] } else { [表] }
      let numbers = it.element.counter.at(it.element.location())
      if it.element.numbering != none { link(it.target, [#label #numbering(it.element.numbering, ..numbers)]) } else { it }
    } else { it }
  }
  set math.equation(numbering: "(1)", number-align: end)
  show math.equation.where(block: true): set block(above: 6pt, below: 6pt)
  section("body")
  if present(section("appendix")) {
    render-appendix(section("appendix"))
  }
  for (key, label) in (("ethics", "伦理审批"), ("consent", "知情同意"), ("conflict_zh", "利益冲突"), ("contributions", "作者贡献")) {
    if present(field(key)) { labeled(label + "：", field(key)) }
  }
  if not meta.is_blind and present(section("acknowledgements")) {
    heading(numbering: none)[志谢]
    section("acknowledgements")
  }
  if present(section("bibliography")) {
    heading(numbering: none)[参考文献]
    set par(justify: false)
    render-bib(section("bibliography"), size: 10.5pt, leading: 5.5pt, entry-spacing: 5.5pt)
  }
}
