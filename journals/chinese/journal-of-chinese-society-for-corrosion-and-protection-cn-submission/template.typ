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
  }
  show: oni-academic-defaults
  let present(x) = x not in (none, "", [], [ ])
  let field(k) = meta.at(k, default: "")
  let passage(k) = slots.at(k, default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let units = authors.map(a => a.at("affiliation_list", default: ())).flatten()
  let units-cn = units.map(u => u.name).filter(present).dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  let paper-settings = (paper: "a4", margin: (x: 23mm, y: 24mm), numbering: "1", number-align: bottom + center)
  set page(..paper-settings, columns: 2)
  set columns(gutter: 7mm)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 5pt, spacing: 5pt, justify: true)
  let centered(body, font: zh-serif, size: 11pt, weight: "regular", gap: 6pt, sticky: false) = block(width: 100%, above: 0pt, below: gap, sticky: sticky, {
    set text(font: font, size: size, weight: weight)
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
    align(center, body)
  })
  let meta-line(label, body, en: false, gap: 5pt) = block(width: 100%, inset: (x: 5mm), above: 0pt, below: gap, {
    set text(font: if en { latin-serif } else { zh-serif }, size: 10pt)
    set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: true)
    [#text(font: if en { latin-serif } else { zh-strong }, weight: "bold", label)#h(.7em)#body]
  })
  let author(a, en: false) = {
    let translated = a.at("name_en", default: "")
    if en and present(translated) { translated } else { a.name }
    let own-units = a.at("affiliation_list", default: ()).map(u => u.name).filter(u => u in units-cn).dedup()
    if units-cn.len() > 1 and own-units.len() > 0 { super(own-units.map(u => str(units-cn.position(x => x == u) + 1)).join(",")) }
  }
  let unit-list(en: false) = block(width: 100%, inset: (x: 5mm), above: 0pt, below: 6pt, {
    set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
    set text(font: if en { latin-serif } else { zh-serif }, size: 9pt)
    let rows = ()
    for (i, name) in units-cn.enumerate() {
      let translated = units.find(u => u.name == name and present(u.at("name_en", default: "")))
      let content = if en { if translated != none { translated.name_en } else { none } } else { name }
      if present(content) {
        rows.push(if units-cn.len() > 1 { [#(i + 1) #content] } else { content })
      }
    }
    align(center, rows.join(linebreak()))
  })
  let notes = ()
  if present(field("received_date")) { notes.push([收稿日期：#field("received_date")]) }
  if not meta.is_blind {
    for (key, label) in (("author_bio", "作者简介："), ("corresponding_info", "通讯作者："), ("funding", "基金资助："), ("corresponding_en", "Correspondent: "), ("funding_en", "Supported by: ")) {
      if present(field(key)) { notes.push([#label#field(key)]) }
    }
  }
  let have-note = notes.len() > 0
  set footnote(numbering: n => str(calc.max(1, n - if have-note { 1 } else { 0 })))
  set footnote.entry(indent: 0pt, gap: 3pt, clearance: 8pt, separator: line(length: 35%, stroke: .5pt))
  show footnote.entry: set text(font: zh-serif, size: 8.5pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
  let front() = {
    centered(meta.title, font: zh-strong, size: 20pt, weight: "bold", gap: 10pt, sticky: true)
    if authors.len() > 0 {
      centered(authors.map(a => author(a)).join(h(1em)), size: 13pt, gap: 5pt)
      if units-cn.len() > 0 { unit-list() }
    }
    if present(passage("abstract")) { meta-line("摘要", passage("abstract")) }
    if meta.keywords_list.len() > 0 { meta-line("关键词", meta.keywords_list.join("，")) }
    let codes = ()
    if present(field("clc")) { codes.push([#text(font: zh-strong, weight: "bold")[中图分类号]#h(.6em)#field("clc")]) }
    if present(field("article_number")) { codes.push([#text(font: zh-strong, weight: "bold")[文章编号]#h(.6em)#field("article_number")]) }
    if codes.len() > 0 { meta-line("", codes.join(h(2em)), gap: 10pt) }
    if present(field("title_en")) {
      centered(field("title_en"), font: latin-serif, size: 15pt, weight: "bold", gap: 8pt, sticky: true)
      if authors.len() > 0 {
        centered(authors.map(a => author(a, en: true)).join(", "), font: latin-serif, size: 11pt, gap: 6pt)
        if units-cn.len() > 0 { unit-list(en: true) }
      }
    }
    if present(passage("abstract-en")) { meta-line("ABSTRACT", passage("abstract-en"), en: true) }
    if meta.keywords_en_list.len() > 0 { meta-line("KEY WORDS", meta.keywords_en_list.join(", "), en: true, gap: 8pt) }
  }
  set heading(numbering: "1.1.1")
  show heading: set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show heading.where(level: 1): set text(size: 13pt)
  show heading.where(level: 2): set text(size: 11pt)
  show heading.where(level: 3): set text(font: zh-serif, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  show heading: set block(above: 7pt, below: 7pt, sticky: true)
  set figure(numbering: "1")
  show figure: set block(above: 6pt, below: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.6em))
  show figure.caption: set text(font: zh-serif, size: 9.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  show figure.caption: set align(center)
  show table.cell: set text(font: latin-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  set math.equation(numbering: "(1)", number-align: end)
  show math.equation.where(block: true): set block(above: 5pt, below: 5pt)
  context {
    let titling = measure(block(width: 100%, front()), width: 164mm).height
    let note-height = if have-note { measure(text(size: 8.5pt, notes.join(linebreak())), width: 78mm).height } else { 0pt }
    if titling + note-height + 36pt > 215mm {
      set page(..paper-settings, columns: 1)
      if have-note { footnote(numbering: _ => [], notes.join(linebreak())) }
      front()
      set page(..paper-settings, columns: 2)
    } else {
      place(top, scope: "parent", float: true, clearance: 9pt, block(width: 100%, front()))
      if have-note { footnote(numbering: _ => [], notes.join(linebreak())) }
    }
    passage("body")
    if present(passage("appendix")) {
      render-appendix(passage("appendix"))
    }
    if present(field("conflict_zh")) { meta-line("利益冲突", field("conflict_zh")) }
    if not meta.is_blind and present(passage("acknowledgements")) {
      heading(numbering: none)[致谢]
      passage("acknowledgements")
    }
    if present(passage("bibliography")) {
      heading(numbering: none)[参考文献]
      set par(justify: false)
      render-bib(passage("bibliography"), size: 9pt, leading: 5pt, entry-spacing: 5pt)
    }
  }
}
