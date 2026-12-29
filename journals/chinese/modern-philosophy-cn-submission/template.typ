#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E7%BB%BC%E5%90%88%E6%80%A7%E6%9C%9F%E5%88%8A%E6%96%87%E7%8C%AE%E5%BC%95%E8%AF%81%E6%8A%80%E6%9C%AF%E8%A7%84%E8%8C%83%EF%BC%88%E6%B3%A8%E9%87%8A%EF%BC%89/%E7%BB%BC%E5%90%88%E6%80%A7%E6%9C%9F%E5%88%8A%E6%96%87%E7%8C%AE%E5%BC%95%E8%AF%81%E6%8A%80%E6%9C%AF%E8%A7%84%E8%8C%83%EF%BC%88%E6%B3%A8%E9%87%8A%EF%BC%89.csl")
  let emit-auto = other-style and slots.bib_entries.len() > 0
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let field(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let lead = 5.25pt
  let targets = slots.at("bib_entries", default: ()).filter(e => e.at("target", default: none) != none).map(e => label(e.target))
  show link: l => if not other-style and l.dest in targets { l.body } else { l }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), justify: true, leading: lead, spacing: lead)
  set footnote(numbering: n => if n <= 20 { numbering("①", n) } else { str(n) })
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, justify: true, leading: 3pt, spacing: 3pt)
  let line-title(t, size: 12pt, en: false, weight: "regular", space: 6pt) = if has(t) {
    block(width: 100%, below: space, {
      set text(font: if en { latin-serif } else { zh-serif }, size: size, weight: weight, lang: if en { "en" } else { "zh" })
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
      align(center, t)
    })
  }
  let info-line(label, t) = if has(t) {
    block(width: 100%, below: lead, {
      set text(font: zh-serif, size: 10.5pt)
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
      [#strong(label)#t]
    })
  }
  line-title(meta.title, size: 18pt, space: 8pt)
  if has(field("subtitle")) { line-title([——#field("subtitle")], size: 14pt, space: 8pt) }
  info-line([【摘要】], s("abstract"))
  if meta.keywords_list.len() > 0 { info-line([【关键词】], meta.keywords_list.join("；")) }
  if has(field("classification")) { info-line([中图分类号：], field("classification")) }
  if has(field("translation_source")) { info-line([译稿说明：], field("translation_source")) }
  let levels(..ns) = {
    let v = ns.pos()
    let n = v.last()
    if v.len() == 1 { numbering("一、", n) }
    else if v.len() == 2 { numbering("（一）", n) }
    else if v.len() == 3 { numbering("1.", n) }
    else { numbering("（1）", n) }
  }
  set heading(numbering: levels, supplement: [节])
  show heading: set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show heading.where(level: 1): set text(size: 12pt)
  show heading: set par(first-line-indent: 0pt, justify: false, leading: lead, spacing: lead)
  show heading: set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 1): set align(center)
  show quote.where(block: true): q => block(width: 100%, inset: (x: 21pt), {
    set text(font: zh-kai, size: 10.5pt)
    set par(first-line-indent: 0pt, justify: true, leading: lead, spacing: lead)
    q.body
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
  show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: lead, spacing: lead)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  show table.cell: set par(first-line-indent: 0pt, justify: false, leading: lead, spacing: lead)
  set table(align: center + top, inset: (x: 3pt, y: 2pt))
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
  if emit-auto {
    parbreak()
    slots.at("bibliography", default: none)
  } else if has(s("bib_manual")) {
    footnote(s("bib_manual"))
  }
  if named and has(s("acknowledgements")) { info-line([致谢：], s("acknowledgements")) }
  if has(field("title_en")) {
    line-title(field("title_en"), size: 12pt, en: true, space: 6pt)
    if has(field("subtitle_en")) { line-title(field("subtitle_en"), size: 10.5pt, en: true) }
  }
  if has(s("abstract-en")) or meta.keywords_en_list.len() > 0 {
    block(width: 100%, below: lead, {
      set text(font: latin-serif, size: 10.5pt, lang: "en")
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
      if has(s("abstract-en")) { [#strong[Abstract: ]#s("abstract-en")]; parbreak() }
      if meta.keywords_en_list.len() > 0 { [#strong[Keywords: ]#meta.keywords_en_list.join("; ")] }
    })
  }
  if named {
    let rows = authors.map(a => {
      let u = a.at("affiliation_list", default: ()).map(x => x.at("name", default: "")).filter(has)
      let email = a.at("email", default: "")
      [#a.name#if u.len() > 0 { [，#u.join("；")] }#if has(email) { [，#email] }]
    })
    if rows.len() > 0 { info-line([作者及单位：], rows.join(linebreak())) }
    info-line([作者简介：], field("author_info"))
    info-line([联系方式：], field("contact"))
    let fund = (field("funding"), field("funding2")).filter(has)
    if fund.len() > 0 { info-line([基金项目：], fund.join("；")) }
  }
}
