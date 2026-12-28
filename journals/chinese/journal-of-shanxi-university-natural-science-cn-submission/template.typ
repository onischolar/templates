#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let value(k) = meta.at(k, default: "")
  let section(k) = slots.at(k, default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let institutions = authors.map(a => a.at("affiliation_list", default: ())).flatten()
  let names = institutions.map(o => o.name).filter(has).dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (left: 18mm, right: 18mm, top: 35mm, bottom: 18mm), numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 3.5pt, spacing: 3.5pt, justify: true)
  show footnote.entry: set text(size: 8.5pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  let line-text(c, size: 10.5pt, font: zh-serif, weight: "regular", position: left, after: 4pt, keep: false) = block(width: 100%, below: after, sticky: keep, {
    set text(font: font, size: size, weight: weight)
    set par(first-line-indent: 0pt, leading: 3.5pt, spacing: 3.5pt, justify: position == left)
    align(position, c)
  })
  let byline(en: false) = authors.map(a => {
    let e = a.at("name_en", default: "")
    if en and has(e) { e } else { a.name }
    let ids = a.at("affiliation_list", default: ()).map(o => o.name).filter(n => n in names).dedup()
    if names.len() > 1 and ids.len() > 0 {
      super(ids.map(n => str(names.position(x => x == n) + 1)).join(","))
    }
    if a.at("corresponding", default: false) { super("*") }
  }).join(if en { ", " } else { "，" })
  let affiliations(en: false) = {
    let lines = ()
    for (i, n) in names.enumerate() {
      let o = institutions.find(a => a.name == n and has(a.at("name_en", default: "")))
      let text = if en { if o != none { o.name_en } } else { n }
      if has(text) {
        lines.push(if names.len() > 1 { [#(i+1). #text] } else { text })
      }
    }
    if lines.len() > 0 { [(#lines.join(if en { "; " } else { "；" }))] }
  }
  let header(en: false) = {
    let title = if en { value("title_en") } else { meta.title }
    let subtitle = value(if en { "subtitle_en" } else { "subtitle" })
    let abstract = section(if en { "abstract-en" } else { "abstract" })
    let keywords = if en { meta.keywords_en_list } else { meta.keywords_list }
    let font = if en { latin-serif.slice(0,3) + zh-serif } else { zh-serif }
    if has(title) {
      line-text(title, font: font, size: if en { 14pt } else { 18pt }, weight: "bold", position: center, keep: has(subtitle) or authors.len() > 0)
    }
    if has(subtitle) {
      line-text([——#subtitle], font: font, size: if en { 11pt } else { 13pt }, position: center, keep: authors.len() > 0)
    }
    if authors.len() > 0 {
      line-text(byline(en: en), font: if en { font } else { zh-kai }, size: 11pt, position: center, keep: has(affiliations(en: en)))
      if has(affiliations(en: en)) { line-text(affiliations(en: en), font: font, size: 9.5pt, position: center, after: 7pt) }
    }
    if has(abstract) { line-text([#strong[#if en { [Abstract: ] } else { [摘　要：] }]#abstract], font: font) }
    if keywords.len() > 0 {
      line-text([#strong[#if en { [Key words: ] } else { [关键词：] }]#keywords.join(if en { "; " } else { "；" })], font: font)
    }
  }
  let metadata = if meta.is_blind { () } else {
    (("funding", "基金项目："), ("author_bio", "作者简介："), ("corresponding_info", "通信作者："), ("contact_address", "联系方式：")).filter(a => has(value(a.first())))
  }
  let notes = block(width: 100%, {
    set text(size: 8.5pt)
    set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
    line(length: 30%, stroke: .5pt)
    for (key, label) in metadata { [#strong[#label]#value(key)]; parbreak() }
  })
  if metadata.len() > 0 { context { if measure(notes, width: 174mm).height < 50mm { place(bottom, float: true, clearance: 6pt, notes) } } }
  header()
  let tags = ()
  for (k,l) in (("clc", "中图分类号："), ("document_code", "文献标志码：")) {
    if has(value(k)) { tags.push([#strong[#l]#value(k)]) }
  }
  if tags.len() > 0 { line-text(tags.join(h(1.5em)), size: 9.5pt, after: 8pt) }
  let translated = has(value("title_en")) or has(section("abstract-en")) or meta.keywords_en_list.len() > 0
  if translated and value("english_position") != "end" { header(en: true) }
  if metadata.len() > 0 { context { if measure(notes, width: 174mm).height >= 50mm { notes } } }
  set heading(numbering: "1.1")
  show heading: set text(font: zh-strong, size: 10.5pt)
  show heading.where(level: 1): set text(size: 12pt)
  show heading: set par(first-line-indent: 0pt, leading: 3.5pt, spacing: 3.5pt, justify: false)
  show heading: set align(left)
  show heading: set block(above: 6pt, below: 4pt, sticky: true)
  show heading.where(body: [引言]): set heading(numbering: none)
  show ref: it => if it.element != none and it.element.func() == heading and it.element.numbering == none { link(it.target, it.element.body) } else { it }
  set figure(numbering: "1")
  show figure: set block(above: 5pt, below: 5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表], gap: 4pt)
  set figure.caption(separator: h(.5em))
  show figure.caption: set text(size: 9.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  show table.cell: set text(size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]), layout: p => {
    p.words
    if p.kind == table {
      block(width: 100%, sticky: true, below: 7pt, align(center, p.captions))
      align(center, p.body)
    } else {
      align(center, p.body)
      align(center, p.captions)
    }
    if p.note != none { block(width: 100%, above: 3pt, align(left, text(size: 9pt, p.note))) }
    p.footnotes
  })
  set math.equation(numbering: "(1)", number-align: end)
  if has(section("body")) { section("body") }
  if has(section("appendix")) {
    let app-label = [附录]
    let app = section("appendix")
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
    app
  }
  if not meta.is_blind and has(section("acknowledgements")) { heading(numbering: none)[致谢]; section("acknowledgements") }
  if has(section("bibliography")) {
    line-text([参考文献：], font: zh-strong, keep: true)
    { set par(justify: false); render-bib(section("bibliography"), size: 9.5pt, leading: 3.5pt, entry-spacing: 3.5pt) }
  }
  if translated and value("english_position") == "end" { header(en: true) }
}
