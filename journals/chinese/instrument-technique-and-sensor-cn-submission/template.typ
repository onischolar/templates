#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let good(v) = v not in (none, "", [], [ ])
  let signed = not meta.is_blind
  let authors = if signed { meta.authors } else { () }
  let affs = authors.map(a => a.affiliation_list).flatten()
  let units = affs.map(u => u.name).filter(good).dedup()
  let names(en: false) = authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a => {
    let ids = a.affiliation_list.map(u => u.name).filter(n => n in units).dedup().map(n => str(units.position(x => x == n) + 1))
    let name = if en and good(a.at("name_en", default: "")) { a.name_en } else { a.name }
    [#name#if units.len() > 1 and ids.len() > 0 { super(ids.join(",")) }]
  }).join(if en { ", " } else { [　] })
  let addresses(en: false) = units.enumerate().map(((i,u)) => {
    let tr = affs.find(a => a.name == u and good(a.at("name_en", default: "")))
    [#if units.len() > 1 [#(i + 1). ]#if en and tr != none { tr.name_en } else { u }]
  }).join(if en { "; " } else { "；" })
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 25mm, y: 25mm), numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, lang: "zh", size: 12pt, top-edge: 12pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 7pt, spacing: 7pt, justify: true)
  let row(c, size: 10.5pt, font: zh-serif, pos: left, weight: "regular", above: 0pt, below: 6pt, sticky: false) = block(width: 100%, above: above, below: below, sticky: sticky, {
    set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: pos == left)
    align(pos, c)
  })
  row(meta.title, size: 20pt, font: zh-strong, pos: center, below: 10pt, sticky: true)
  if authors.len() > 0 { row(names(), size: 12pt, pos: center, below: 6pt, sticky: true) }
  if units.len() > 0 { row([（#addresses()）], pos: center, below: 9pt) }
  if good(s("abstract")) { row([*摘 要：*#s("abstract")]) }
  if meta.keywords_list.len() > 0 { row([*关键词：*#meta.keywords_list.join("；")]) }
  let codes = ()
  for (k,label) in (("classification", "中图分类号"), ("document_type", "文献标识码"), ("article_id", "文章编号")) {
    if good(m(k)) { codes.push([*#label：*#m(k)]) }
  }
  if codes.len() > 0 { row(codes.join(h(2em)), size: 10pt) }
  if good(m("doi")) { row([DOI：#m("doi")], size: 9pt) }
  if good(m("title_en")) or good(s("abstract-en")) or meta.keywords_en_list.len() > 0 or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {
    if good(m("title_en")) { row(m("title_en"), size: 16pt, font: latin-serif, weight: "bold", pos: center, above: 8pt, below: 9pt, sticky: true) }
    if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) { row(names(en: true), font: latin-serif, size: 11pt, pos: center, below: 6pt, sticky: true) }
    if units.len() > 0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) { row([(#addresses(en: true))], font: latin-serif, size: 10pt, pos: center) }
    if good(s("abstract-en")) { row([*Abstract:* #s("abstract-en")], font: latin-serif) }
    if meta.keywords_en_list.len() > 0 { row([*Key words:* #meta.keywords_en_list.join("; ")], font: latin-serif, below: 10pt) }
  }
  let notes = ()
  if signed {
    if good(m("received_date")) { notes.push([收稿日期：#m("received_date")]) }
    if good(m("funding")) { notes.push([基金项目：#m("funding")]) }
  }
  if notes.len() > 0 {
    footnote(numbering: n => [], {
      set text(font: zh-serif, size: 9pt, top-edge: 9pt, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
      notes.join(linebreak())
    })
    counter(footnote).update(0)
  }
  set heading(numbering: "1.1.1", supplement: [节])
  show heading: set text(font: zh-strong, size: 12pt)
  show heading.where(level: 1): set text(size: 14pt)
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 8pt, below: 7pt, sticky: true)
  set figure(numbering: "1", gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表], gap: 6pt)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.5em))
  show figure.caption: set text(font: zh-serif, size: 10.5pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  show figure.caption: set align(center)
  show figure: set block(above: 7pt, below: 7pt)
  set table(align: left + top)
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  s("body")
  if good(s("appendix")) {
    let app-label = [附录]
    let app = s("appendix")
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
  if signed and good(s("acknowledgements")) { row([致谢：#s("acknowledgements")]) }
  if good(s("bibliography")) {
    row([参考文献：], size: 12pt, font: zh-strong, above: 8pt, sticky: true)
    render-bib(s("bibliography"), size: 10.5pt, leading: 5pt, entry-spacing: 5pt)
  }
  if good(m("innovation")) { row([创新点或技术突破点：#m("innovation")], above: 6pt) }
  if signed {
    for (k,label) in (("author_bio", "作者简介"), ("postal_contact", "通信地址"), ("contact_phone", "固定电话"), ("mobile_phone", "手机"), ("corresponding_bio", "通信作者")) {
      if good(m(k)) { row([#label：#m(k)]) }
    }
    let contacts = authors.filter(a => good(a.at("email", default: "")))
    if contacts.len() > 0 { row([电子邮箱：#contacts.map(a => [#a.name，#a.email]).join("；")]) }
  }
}
