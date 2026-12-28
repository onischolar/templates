#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let render-appendix(doc) = context {
    let saved-headings = counter(heading).get()
    let saved-images = counter(figure.where(kind: image)).get().first()
    let saved-tables = counter(figure.where(kind: table)).get().first()
    let saved-equations = counter(math.equation).get().first()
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
      show math.equation.where(block: true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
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
    counter(figure.where(kind: image)).update(saved-images)
    counter(figure.where(kind: table)).update(saved-tables)
    counter(math.equation).update(saved-equations)
    counter(heading).update(saved-headings)
  }
  show: oni-academic-defaults
  let present(v) = v not in (none, "", [], [ ])
  let field(key) = meta.at(key, default: "")
  let part(key) = slots.at(key, default: none)
  let people = if meta.is_blind { () } else { meta.authors }
  let records = people.map(p => p.at("affiliation_list", default: ())).flatten()
  let institution-names = records.map(r => r.name).filter(present).dedup()
  set document(title: meta.title, author: people.map(p => p.name))
  // Author manuscript: figures and their captions are placed in the terminal
  // figure slot; no print issue metadata, page headers or imposed columns.
  set page(paper: "a4", margin: (x: 25mm, y: 25mm), numbering: "1", number-align: center + bottom)
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 6pt, spacing: 6pt, first-line-indent: (amount: 2em, all: true), justify: true)
  let front(body, font: zh-serif, size: 12pt, alignment: left, weight: "regular", gap: 6pt, sticky: false) = block(width: 100%, above: 0pt, below: gap, sticky: sticky, {
    set text(font: font, size: size, weight: weight)
    set par(first-line-indent: 0pt, leading: size * .5, spacing: size * .5, justify: alignment == left)
    align(alignment, body)
  })
  let author-list(english: false) = people.map(p => {
    let en = p.at("name_en", default: "")
    let name = if english and present(en) { en } else { p.name }
    let affiliations = p.at("affiliation_list", default: ()).map(a => a.name).filter(a => a in institution-names).dedup()
    let indices = affiliations.map(a => str(institution-names.position(n => n == a) + 1))
    [#name#if institution-names.len() > 1 and indices.len() > 0 { super(indices.join(",")) }]
  }).join(if english { ", " } else { "，" })
  let institution-row(english: false) = {
    let entries = ()
    for (index, name) in institution-names.enumerate() {
      let translated = records.find(r => r.name == name and present(r.at("name_en", default: "")))
      let label = if english { if translated != none { translated.name_en } else { none } } else { name }
      if present(label) { entries.push(if institution-names.len() > 1 { [#(index + 1). #label] } else { label }) }
    }
    entries.join(if english { "; " } else { "；" })
  }
  front(meta.title, font: zh-strong, size: 18pt, alignment: center, weight: "bold", gap: 10pt, sticky: true)
  if people.len() > 0 { front(author-list(), alignment: center, gap: 3pt) }
  let names = institution-row()
  if present(names) { front([（#names）], size: 10.5pt, alignment: center, gap: 9pt) }
  if present(part("abstract")) { front([#strong[摘要：]#part("abstract")], size: 11pt) }
  if meta.keywords_list.len() > 0 { front([#strong[关键词：]#meta.keywords_list.join("；")], size: 11pt) }
  if present(field("clc")) { front([#strong[中图分类号：]#field("clc")], size: 10.5pt) }
  if present(field("title_en")) {
    front(field("title_en"), font: latin-serif, size: 14pt, alignment: center, weight: "bold", gap: 9pt, sticky: true)
    if people.len() > 0 { front(author-list(english: true), font: latin-serif, size: 11pt, alignment: center, gap: 3pt) }
    let eng = institution-row(english: true)
    if present(eng) { front([(#eng)], font: latin-serif, size: 10.5pt, alignment: center, gap: 9pt) }
  }
  if present(part("abstract-en")) { front([#strong[Abstract: ]#part("abstract-en")], font: latin-serif, size: 11pt) }
  if meta.keywords_en_list.len() > 0 { front([#strong[Key words: ]#meta.keywords_en_list.join("; ")], font: latin-serif, size: 11pt, gap: 9pt) }
  set heading(numbering: "1.1.1")
  show heading: set text(font: zh-strong, size: 12pt)
  show heading.where(level: 1): set text(size: 14pt)
  show heading: set par(first-line-indent: 0pt, spacing: 6pt, leading: 6pt, justify: false)
  show heading.where(level: 1): set par(leading: 4pt)
  show heading: set block(above: 6pt, below: 6pt, sticky: true)
  set figure(numbering: "1")
  show figure: set block(above: 8pt, below: 8pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(1em))
  show figure.caption: set text(font: zh-serif, size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt, justify: false)
  show figure.caption: set align(center)
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt, justify: false)
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  set math.equation(numbering: "(1)", number-align: end)
  show math.equation.where(block: true): set block(above: 6pt, below: 6pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
  part("body")
  if present(part("appendix")) {
    render-appendix(part("appendix"))
  }
  if not meta.is_blind and present(part("acknowledgements")) {
    heading(numbering: none)[致谢]
    part("acknowledgements")
  }
  if present(field("ethics")) { front([#strong[伦理审批：]#field("ethics")], size: 10.5pt) }
  if present(part("bibliography")) {
    heading(numbering: none)[参考文献]
    render-bib(part("bibliography"), size: 10.5pt, leading: 5.25pt, entry-spacing: 5.25pt)
  }
  if not meta.is_blind and ("author_bio", "corresponding_info", "contact_address", "funding").any(key => present(field(key))) {
    v(6pt)
    for (key, label) in (("author_bio", "作者简介"), ("corresponding_info", "通信作者"), ("contact_address", "通信地址"), ("funding", "基金项目")) {
      if present(field(key)) { front([#strong[#label：]#field(key)], size: 10.5pt) }
    }
  }
  part("figures")
}
