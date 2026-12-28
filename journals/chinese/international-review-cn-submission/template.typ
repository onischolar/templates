#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E7%BB%BC%E5%90%88%E6%80%A7%E6%9C%9F%E5%88%8A%E6%96%87%E7%8C%AE%E5%BC%95%E8%AF%81%E6%8A%80%E6%9C%AF%E8%A7%84%E8%8C%83%EF%BC%88%E6%B3%A8%E9%87%8A%EF%BC%89/%E7%BB%BC%E5%90%88%E6%80%A7%E6%9C%9F%E5%88%8A%E6%96%87%E7%8C%AE%E5%BC%95%E8%AF%81%E6%8A%80%E6%9C%AF%E8%A7%84%E8%8C%83%EF%BC%88%E6%B3%A8%E9%87%8A%EF%BC%89.csl")
  show: oni-academic-defaults
  let has(v) = v not in (none, "", [], [ ])
  let f(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let lead = 5.25pt
  let targets = slots.at("bib_entries", default: ()).filter(e => e.at("target", default: none) != none).map(e => label(e.target))
  show link: l => if not other-style and l.dest in targets { l.body } else { l }
  let contact-units = authors.map(a => a.at("affiliation_list", default: ()).map(u => u.at("name", default: "")).filter(has)).flatten().dedup()
  let emails = authors.filter(a => has(a.at("email", default: ""))).map(a => [#a.name：#a.email]).join([；])
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  set footnote(numbering: n => if n <= 20 { numbering("①", n) } else { str(n) })
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: true)
  let centered(t, size: 10.5pt, font: zh-serif, en: false, bold: false, gap: 5.25pt) = if has(t) {
    block(width: 100%, below: gap, {
      set text(font: font, size: size, weight: if bold { "bold" } else { "regular" }, lang: if en { "en" } else { "zh" })
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
      align(center, t)
    })
  }
  let row(label, t, en: false) = if has(t) {
    block(width: 100%, below: lead, {
      set text(font: if en { latin-serif } else { zh-serif }, lang: if en { "en" } else { "zh" })
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
      [#strong(label)#t]
    })
  }
  let funded = named and has(f("funding"))
  if funded {
    place(bottom, float: true, clearance: 6pt, block(width: 100%, {
      set text(font: zh-serif, size: 9pt)
      set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
      line(length: 30%, stroke: 0.5pt)
      [\* #f("funding")]
    }))
  }
  centered([#meta.title#if funded { super([\*]) }], size: 18pt, font: zh-strong, bold: true, gap: 9pt)
  if has(f("subtitle")) { centered([——#f("subtitle")], size: 14pt) }
  if authors.len() > 0 { centered(authors.map(a => a.name).join([　]), size: 14pt, gap: 8pt) }
  row([摘　要：], s("abstract"))
  if meta.keywords_list.len() > 0 { row([关键词：], meta.keywords_list.join("　")) }
  if has(f("classification")) { row([中图分类号：], f("classification")) }
  if named and has(f("author_info")) {
    row([作者简介：], f("author_info"))
  }
  if named and contact-units.len() > 0 and (not has(f("author_info")) or contact-units.any(u => not f("author_info").contains(u))) {
    row([作者单位：], contact-units.join("；"))
  }
  let number(..ns) = {
    let n = ns.pos().last()
    let level = ns.pos().len()
    if level == 1 { numbering("一、", n) }
    else if level == 2 { numbering("（一）", n) }
    else if level == 3 { numbering("1.", n) }
    else { numbering("（1）", n) }
  }
  set heading(numbering: number, supplement: [节])
  show heading: set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show heading.where(level: 1): set text(size: 12pt)
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 1): set align(center)
  show quote.where(block: true): it => block(width: 100%, inset: (x: 21pt), {
    set text(font: zh-serif, size: 10.5pt)
    set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
    it.body
  })
  show: oni-figures
  set figure(numbering: "1", gap: lead)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 10.5pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: center + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  s("body")
  if has(s("appendix")) {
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
  if not other-style and has(s("bib_manual")) { footnote(s("bib_manual")) }
  if other-style and (slots.bib_entries.len()>0 or slots.at("bib_manual",default:none) not in (none,[],[ ])) {
    parbreak()
    slots.at("bibliography", default: none)
  }
  if named and has(s("acknowledgements")) { row([致谢：], s("acknowledgements")) }
  if has(f("title_en")) or has(s("abstract-en")) {
    pagebreak(weak: true)
    centered(f("title_en"), size: 14pt, font: latin-serif, en: true, bold: true)
    if has(f("subtitle_en")) { centered(f("subtitle_en"), size: 12pt, font: latin-serif, en: true) }
    let ns = authors.map(a => a.at("name_en", default: "")).filter(has)
    if ns.len() > 0 { centered(ns.join(", "), font: latin-serif, en: true) }
    let us = authors.map(a => a.at("affiliation_list", default: ()).map(u => u.at("name_en", default: "")).filter(has)).flatten().dedup()
    if us.len() > 0 { centered(us.join("; "), font: latin-serif, en: true) }
    row([Abstract: ], s("abstract-en"), en: true)
    if meta.keywords_en_list.len() > 0 { row([Key Words: ], meta.keywords_en_list.join("; "), en: true) }
  }
  if named {
    row([联系方式：], f("contact"))
    if not has(f("contact")) { row([E-mail：], emails) }
  }
}
