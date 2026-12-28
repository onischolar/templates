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
  let value(k) = meta.at(k, default: "")
  let content(k) = slots.at(k, default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let affiliations = authors.map(a => a.at("affiliation_list", default: ())).flatten()
  let names = affiliations.map(a => a.name).filter(present).dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  // A4 manuscript, omitting the publisher's volume and pagination marks.
  let settings = (paper: "a4", margin: (x: 24mm, y: 24mm), numbering: "1", number-align: bottom + center)
  set page(..settings, columns: 2)
  set columns(gutter: 6mm)
  set text(font: zh-serif, size: 10pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 4.5pt, spacing: 4.5pt, justify: true)
  let centered(body, font: zh-serif, size: 10pt, weight: "regular", style: "normal", gap: 5pt, sticky: false) = block(width: 100%, above: 0pt, below: gap, sticky: sticky, {
    set text(font: font, size: size, weight: weight, style: style)
    set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
    align(center, body)
  })
  let abstract-line(label, body, en: false, gap: 4pt) = block(width: 100%, inset: (x: 7mm), above: 0pt, below: gap, {
    set text(font: if en { latin-serif } else { zh-kai }, size: 9pt)
    set par(first-line-indent: 0pt, leading: 5.5pt, spacing: 5.5pt, justify: true)
    [#text(font: if en { latin-serif } else { zh-strong }, weight: "bold", label)#body]
  })
  let name(a, en: false) = {
    let translation = a.at("name_en", default: "")
    if en and present(translation) { translation } else { a.name }
    let linked = a.at("affiliation_list", default: ()).map(x => x.name).filter(x => x in names).dedup()
    if names.len() > 1 and linked.len() > 0 { super(linked.map(x => str(names.position(y => y == x) + 1)).join(",")) }
  }
  let units(en: false) = {
    let rows = ()
    for (i, n) in names.enumerate() {
      let translated = affiliations.find(a => a.name == n and present(a.at("name_en", default: "")))
      let label = if en { if translated != none { translated.name_en } else { none } } else { n }
      if present(label) { rows.push(if names.len() > 1 { [#(i + 1). #label] } else { label }) }
    }
    rows.join(if en { [; ] } else { "；" })
  }
  let notes = ()
  for (k, label) in (("received_date", "收稿日期："), ("revised_date", "修订日期：")) {
    if present(value(k)) { notes.push([#label#value(k)]) }
  }
  if not meta.is_blind {
    for (k, label) in (("funding", "基金项目："), ("funding_en", "Funding: "), ("author_bio", "第一作者："), ("corresponding_info", "通信作者："), ("contact_address", "通信地址：")) {
      if present(value(k)) { notes.push([#label#value(k)]) }
    }
  }
  let has-notes = notes.len() > 0
  set footnote(numbering: n => str(calc.max(1, n - if has-notes { 1 } else { 0 })))
  set footnote.entry(indent: 0pt, gap: 3pt, clearance: 8pt, separator: line(length: 35%, stroke: .5pt))
  show footnote.entry: set text(font: zh-serif, size: 8.5pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
  let front() = {
    centered(meta.title, font: zh-strong, size: 18pt, weight: "bold", gap: 12pt, sticky: true)
    if authors.len() > 0 {
      centered(authors.map(a => name(a)).join("，"), font: zh-fangsong, size: 13pt, gap: 6pt)
      let cn = units()
      if present(cn) { centered([（#cn）], size: 9pt, gap: 7pt) }
    }
    if present(content("abstract")) { abstract-line("摘要：", content("abstract")) }
    if meta.keywords_list.len() > 0 { abstract-line("关键词：", meta.keywords_list.join("；")) }
    let ids = ()
    for (k, label) in (("clc", "中图分类号："), ("document_code", "文献标志码："), ("article_number", "文章编号：")) {
      if present(value(k)) { ids.push([#text(font: zh-strong)[#label]#value(k)]) }
    }
    if ids.len() > 0 { abstract-line("", ids.join(h(1em)), gap: 10pt) }
    if present(value("title_en")) {
      centered(value("title_en"), font: latin-serif, size: 13pt, weight: "bold", gap: 7pt, sticky: true)
      if authors.len() > 0 {
        centered(authors.map(a => name(a, en: true)).join(", "), font: latin-serif, size: 10pt, style: "italic", gap: 4pt)
        let en = units(en: true)
        if present(en) { centered([(#en)], font: latin-serif, size: 9pt, gap: 7pt) }
      }
    }
    if present(content("abstract-en")) { abstract-line("Abstract: ", content("abstract-en"), en: true) }
    if meta.keywords_en_list.len() > 0 { abstract-line("Key words: ", meta.keywords_en_list.join("; "), en: true, gap: 8pt) }
  }
  set heading(numbering: "1.1.1")
  show heading: set text(font: zh-strong, size: 10pt)
  show heading.where(level: 1): set text(size: 13pt, weight: "bold")
  show heading.where(level: 2): set text(weight: "bold")
  show heading.where(level: 3): set text(font: zh-kai, weight: "regular")
  show heading: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  show heading: set block(above: 6pt, below: 6pt, sticky: true)
  set figure(numbering: "1")
  show figure: set block(above: 6pt, below: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(1em))
  show figure.caption: set text(font: zh-serif, size: 9pt)
  show figure.where(kind: table): it => {
    show figure.caption: set text(font: zh-strong, weight: "bold")
    it
  }
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  show figure.caption: set align(center)
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  set math.equation(numbering: "(1)", number-align: end)
  show math.equation.where(block: true): set block(above: 5pt, below: 5pt)
  context {
    let front-height = measure(block(width: 100%, front()), width: 162mm).height
    let note-height = if has-notes { measure(text(size: 8.5pt, notes.join(linebreak())), width: 78mm).height } else { 0pt }
    if front-height + note-height + 40pt > 214mm {
      set page(..settings, columns: 1)
      if has-notes { footnote(numbering: _ => [], notes.join(linebreak())) }
      front()
      set page(..settings, columns: 2)
    } else {
      place(top, scope: "parent", float: true, clearance: 8pt, block(width: 100%, front()))
      if has-notes { footnote(numbering: _ => [], notes.join(linebreak())) }
    }
    content("body")
    if present(content("appendix")) {
      render-appendix(content("appendix"))
    }
    if not meta.is_blind and present(content("acknowledgements")) {
      heading(numbering: none)[致谢]
      content("acknowledgements")
    }
    if present(content("bibliography")) {
      heading(numbering: none)[参考文献：]
      set par(justify: false)
      render-bib(content("bibliography"), size: 9pt, leading: 5.5pt, entry-spacing: 5.5pt)
    }
  }
}
