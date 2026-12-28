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
  show: oni-academic-defaults.with(table-align: left)
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]), layout: p => {
    p.words
    if p.above {
      p.captions
      p.body
      if p.note != none { p.note }
    } else {
      p.body
      if p.note != none { p.note }
      p.captions
    }
    p.footnotes
  })
  let value(k) = meta.at(k, default: "")
  let part(k) = slots.at(k, default: none)
  let has(k) = part(k) not in (none, [])
  let authors = if meta.is_blind { () } else { meta.authors }
  let units = authors.map(a => a.affiliation_list).flatten()
  let org-names = units.map(u => u.name).dedup()
  let en-unit(n) = units.find(u => u.name == n and u.at("name_en", default: "") != "")
  let correspondents = authors.filter(a => a.at("corresponding", default: false))
  let emails = correspondents.map(a => a.at("email", default: "")).filter(e => e not in ("", none)).join("; ")
  let lead = 5.5pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 25mm, y: 25mm), numbering: "1")
  set text(font: zh-serif, size: 11pt, lang: "zh", top-edge: 11pt, bottom-edge: 0pt)
  set par(justify: true, first-line-indent: (amount: 2em, all: true), leading: lead, spacing: lead)
  let front(c, size: 10.5pt, weight: "regular", font: zh-serif, position: left, gap: 4pt) = block(width: 100%, above: gap, below: gap, align(position, {
    set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(justify: position == left, first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
    c
  }))
  let byline(en: false) = authors.filter(a => not en or a.at("name_en", default: "") != "").map(a => [
    #if en { a.name_en } else { a.name }
    #if org-names.len() > 1 and a.affiliation_list.len() > 0 {
      super(a.affiliation_list.map(u => str(org-names.position(n => n == u.name) + 1)).dedup().join(","))
    }
    #if a.at("corresponding", default: false) { super[①] }
  ]).join(if en { [, ] } else { [，] })
  let orgs(en: false) = org-names.enumerate().filter(((i,n)) => not en or en-unit(n) != none).map(((i,n)) => [
    #if org-names.len() > 1 { [#(i+1). ] }
    #if en { en-unit(n).name_en } else { n }
  ]).join(if en { [; ] } else { [；] })
  let note = {
    for (k,l) in (("received_date", "收稿日期："), ("funding", "基金项目："), ("author_bio", "作者简介：")) {
      if value(k) != "" {
        [#text(font: zh-sans, weight: "bold")[#l]#value(k)]
        parbreak()
      }
    }
    if value("corresponding_bio") != "" or emails not in ("", none) {
      [① 通信作者 #value("corresponding_bio")]
      if emails not in ("", none) { [ E-mail: #emails] }
      parbreak()
    }
    for (k,l) in (("contact_phone", "联系电话："), ("contact_qq", "QQ："), ("contact_address", "通信地址：")) {
      if value(k) != "" { [#l#value(k)]; parbreak() }
    }
  }
  let has-note = not meta.is_blind and (("received_date", "funding", "author_bio", "corresponding_bio", "contact_phone", "contact_qq", "contact_address").any(k => value(k) != "") or emails not in ("", none))
  set footnote.entry(separator: line(length: 30%, stroke: .4pt), indent: 0pt, gap: 2.5pt, clearance: 8pt)
  show footnote.entry: set text(font: zh-serif, size: 8pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  front([#meta.title#if has-note { footnote(numbering: _ => "", note) }], size: 20pt, weight: "bold", position: center, gap: 10pt)
  if has-note { counter(footnote).update(0) }
  if authors.len() > 0 { front(byline(), size: 13pt, font: zh-fangsong, position: center) }
  if org-names.len() > 0 { front([(#orgs())], size: 9pt, position: center) }
  if has("abstract") { front([#text(font: zh-sans, weight: "bold")[摘要：]#part("abstract")]) }
  if meta.keywords_list.len() > 0 { front([#text(font: zh-sans, weight: "bold")[关键词：]#meta.keywords_list.join("；")]) }
  if value("classification") != "" or value("document_code") != "" {
    front([
      #if value("classification") != "" { [中图分类号：#value("classification")　] }
      #if value("document_code") != "" { [文献标志码：#value("document_code")] }
    ], size: 9pt)
  }
  if value("title_en") != "" or authors.any(a => a.at("name_en", default: "") != "") or org-names.any(n => en-unit(n) != none) {
    front([
      #if value("title_en") != "" { text(weight: "bold", value("title_en")); [ ] }
      #if authors.any(a => a.at("name_en", default: "") != "") { byline(en: true); [ ] }
      #if org-names.any(n => en-unit(n) != none) { [(#orgs(en: true))] }
    ], size: 10.5pt, font: latin-serif, gap: 7pt)
  }
  if has("abstract-en") { front([#strong[Abstract: ]#part("abstract-en")], font: latin-serif) }
  if meta.keywords_en_list.len() > 0 { front([#strong[Key words: ]#meta.keywords_en_list.join("; ")], font: latin-serif) }
  let body = part("body")
  let elements = if body == none { () } else { body.fields().at("children", default: (body,)) }
  let headings = elements.filter(c => c.func() == heading)
  let first = headings.at(0, default: none)
  let second = headings.at(1, default: none)
  let intro = first != none and first.body in ([引言], [前言]) and (second == none or second.at("depth", default: 1) == 1)
  set heading(numbering: (..args) => {
    let n = args.pos()
    if intro {
      if n.len() == 1 and n.first() == 1 { return [] }
      n.at(0) -= 1
    }
    numbering("1.1", ..n)
  })
  show heading: set text(font: zh-serif, size: 11pt, weight: "bold")
  show heading.where(level: 1): set text(size: 13pt)
  show heading.where(level: 1): set align(center)
  show heading.where(numbering: none): set align(left)
  show heading: set block(above: 8pt, below: lead, sticky: true)
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 1): it => if intro and it.body in ([引言], [前言]) { [] } else { it }
  set figure(numbering: "1", gap: 5pt)
  show figure.caption: set text(font: zh-strong, size: 9pt, weight: "bold")
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, justify: false)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set align(left)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show table: set text(size: 8.5pt)
  set table(align: left + top)
  show table.cell: set par(first-line-indent: 0pt, justify: false, leading: 4.5pt)
  set math.equation(numbering: "(1)", supplement: [式])
  body
  if not meta.is_blind and has("acknowledgements") {
    heading(numbering: none)[致谢]
    part("acknowledgements")
  }
  if has("bibliography") or has("bib_manual") {
    heading(numbering: none)[参考文献]
    if has("bibliography") {
      render-bib(part("bibliography"), size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt)
    } else {
      render-bib(part("bib_manual"), size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt)
    }
  }
  if has("appendix") {
    render-appendix(part("appendix"))
  }
  if has("plate-notes") {
    heading(numbering: none)[图版说明]
    part("plate-notes")
  }
}
