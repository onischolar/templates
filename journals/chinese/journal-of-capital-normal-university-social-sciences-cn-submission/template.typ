#import "/__oni__/prelude.typ": *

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
  set footnote(numbering: page-footnotes("①"))
  let present(x) = x not in (none, "", [], [ ])
  let field(k) = meta.at(k, default: "")
  let part(k) = slots.at(k, default: none)
  let people = if meta.is_blind { () } else { meta.authors }
  let institutions = people.map(a => a.at("affiliation_list", default: ())).flatten()
  let names = institutions.map(u => u.name).filter(present).dedup()
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: 25mm, numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6pt, spacing: 6pt, justify: true)
  set footnote.entry(indent: 0pt, clearance: 8pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 9.5pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  let row(c, size: 11pt, font: zh-serif, weight: "regular", pos: left, gap: 5pt, sticky: false) = block(width: 100%, below: gap, sticky: sticky, {
    set text(font: font, size: size, weight: weight)
    set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: pos == left)
    align(pos, c)
  })
  let authors(en: false) = people.map(a => {
    let e = a.at("name_en", default: "")
    if en and present(e) { e } else { a.name }
    let ids = a.at("affiliation_list", default: ()).map(u => u.name).filter(x => x in names).dedup()
    if names.len() > 1 and ids.len() > 0 { super(ids.map(x => str(names.position(n => n == x) + 1)).join(",")) }
  }).join(if en { ", " } else { "　" })
  let units(en: false) = {
    let out = ()
    for (i, n) in names.enumerate() {
      let x = institutions.find(u => u.name == n and present(u.at("name_en", default: "")))
      let u = if en { if x != none { x.name_en } } else { n }
      if present(u) { out.push(if names.len() > 1 { [#(i + 1). #u] } else { u }) }
    }
    out.join(if en { "; " } else { "；" })
  }
  let title() = {
    if present(meta.title) { row(meta.title, font: zh-strong, size: 20pt, pos: center, gap: 8pt, sticky: present(field("subtitle")) or people.len() > 0) }
    if present(field("subtitle")) { row([——#field("subtitle")], size: 14pt, pos: center, gap: 8pt, sticky: people.len() > 0) }
  }
  let information() = {
    if people.len() > 0 {
      row(authors(), size: 12pt, pos: center, sticky: present(units()))
      if present(units()) { row(units(), size: 10pt, pos: center) }
    }
    for (k, label) in (("author_bio", "作者简介："), ("funding", "基金项目："), ("corresponding_info", "通信作者："), ("contact_address", "联系方式：")) {
      if not meta.is_blind and present(field(k)) { row([#strong[#label]#field(k)]) }
    }
    if not meta.is_blind and people.any(a => present(a.at("name_en", default: ""))) { row(authors(en: true), font: latin-serif, size: 11pt, pos: center, sticky: present(units(en: true))) }
    if present(units(en: true)) { row(units(en: true), font: latin-serif, size: 10pt, pos: center) }
  }
  if field("output_type") == "author-page" {
    row([作者信息], font: zh-strong, size: 16pt, pos: center, gap: 12pt)
    title()
    if present(field("title_en")) { row(field("title_en"), font: latin-serif, size: 14pt, pos: center, gap: 10pt) }
    information()
  } else {
    title()
    if people.len() > 0 {
      row(authors(), size: 12pt, pos: center, sticky: present(units()))
      if present(units()) { row(units(), size: 10pt, pos: center) }
    }
    if present(part("abstract")) { row([#strong[摘　要：]#part("abstract")]) }
    if meta.keywords_list.len() > 0 { row([#strong[关键词：]#meta.keywords_list.join("；")], gap: 8pt) }
    let codes = ()
    for (k, title) in (("clc", "中图分类号："), ("document_code", "文献标识码：")) {
      if present(field(k)) { codes.push([#strong[#title]#field(k)]) }
    }
    if codes.len() > 0 { row(codes.join(h(1.5em)), size: 9.5pt) }
    set heading(numbering: (..ns) => {
      let n = ns.pos()
      if n.len() == 1 { numbering("一、", n.last()) }
      else if n.len() == 2 { [（#numbering("一", n.last())）] }
      else if n.len() == 3 { numbering("1.", n.last()) }
      else if n.len() == 4 { [（#n.last()）] }
      else { numbering("①", n.last()) }
    })
    show heading: set text(font: zh-strong, size: 12pt)
    show heading.where(level: 1): set text(size: 14pt)
    show heading: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
    show heading: set block(above: 8pt, below: 6pt, sticky: true)
    show heading: set align(left)
    show ref: it => if it.element != none and it.element.func() == heading and it.element.numbering == none { link(it.target, it.element.body) } else { it }
    set figure(numbering: "1")
    show figure: set block(above: 6pt, below: 6pt)
    show figure.where(kind: image): set figure(supplement: [图])
    show figure.where(kind: table): set figure(supplement: [表], gap: 4pt)
    set figure.caption(separator: h(.5em))
    show figure.caption: set text(size: 10pt)
    show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
    show table.cell: set text(size: 9.5pt)
    show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
    show: oni-figures.with(layout: p => {
      p.words
      if p.kind == table {
        block(width: 100%, sticky: true, below: 7pt, align(center, p.captions))
        align(center, p.body)
      } else {
        align(center, p.body)
        align(center, p.captions)
      }
      if p.note != none { block(width: 100%, above: 4pt, align(left, text(size: 9.5pt, p.note))) }
      p.footnotes
    })
    set math.equation(numbering: "(1)", number-align: end)
    if present(part("body")) { part("body") }
    if present(part("appendix")) { render-appendix(part("appendix")) }
    if not meta.is_blind and present(part("acknowledgements")) { heading(numbering: none)[致谢]; part("acknowledgements") }
    // All normal citations are actual page footnotes, not a generated bibliography.
    if present(part("bib_manual")) { heading(numbering: none)[补充文献]; part("bib_manual") }
    if not meta.is_blind {
      for (k, label) in (("author_bio", "作者简介："), ("funding", "基金项目："), ("corresponding_info", "通信作者："), ("contact_address", "联系方式：")) {
        if present(field(k)) { row([#strong[#label]#field(k)], size: 10pt) }
      }
    }
    if present(field("title_en")) or present(part("abstract-en")) or meta.keywords_en_list.len() > 0 {
      if present(field("title_en")) { row(field("title_en"), font: latin-serif, size: 14pt, weight: "bold", pos: center, sticky: people.len() > 0) }
      if people.len() > 0 {
        row(authors(en: true), font: latin-serif, size: 11pt, pos: center, sticky: present(units(en: true)))
        if present(units(en: true)) { row(units(en: true), font: latin-serif, size: 10pt, pos: center) }
      }
      if present(part("abstract-en")) { row([#strong[Abstract: ]#part("abstract-en")], font: latin-serif) }
      if meta.keywords_en_list.len() > 0 { row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")], font: latin-serif) }
    }
  }
}
