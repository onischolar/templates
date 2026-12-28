#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let affiliations(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let all = authors.map(affiliations).flatten()
  let units = all.map(u => u.name).dedup()
  let final = named and get("final_named") == true
  let people(en: false) = {
    let key = if en { "name_en" } else { "name" }
    authors.filter(a => has(a.at(key, default: ""))).map(a => {
      let ids = affiliations(a).map(u => str(units.position(n => n == u.name) + 1)).dedup()
      let mark = if units.len() > 1 { ids.join(",") } else { "" }
      let item = [#a.at(key)#if has(mark) { super(mark) }]
      if a.at(key).len() <= 35 { box(item) } else { item }
    }).join(if en { [, ] } else { [，] })
  }
  let addresses(en: false) = units.enumerate().map(((i,n)) => {
    let rec = all.find(a => a.name == n and has(a.at("name_en", default: "")))
    let val = if en { if rec != none { rec.name_en } } else { n }
    if has(val) { [#if units.len() > 1 { [#(i+1). ] }#val] }
  }).filter(has).join(if en { [; ] } else { [；] })
  let lead = 7.5pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 90pt, y: 72pt), numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  let centered(c, size: 10.5pt, font: zh-serif, en: false, bold: false, gap: 7.5pt) = if has(c) {
    block(width: 100%, below: gap, sticky: true, {
      set text(font: font, size: size, lang: if en { "en" } else { "zh" }, weight: if bold { "bold" } else { "regular" })
      set par(first-line-indent: 0pt, leading: 0.5 * size, spacing: 0.5 * size, justify: false)
      align(center, c)
    })
  }
  let title-block = {
    centered(meta.title, size: 16pt, font: zh-strong, bold: true)
    if has(get("subtitle")) { centered([——#get("subtitle")], size: 14pt) }
  }
  let field(label, c, size: 10.5pt, family: zh-serif, en: false) = if has(c) {
    block(width: 100%, {
      set text(font: family, size: size, lang: if en { "en" } else { "zh" })
      set par(first-line-indent: 0pt, leading: 18pt - size, spacing: 18pt - size, justify: true)
      [#text(font: if en { latin-serif } else { zh-strong }, weight: "bold", label)#c]
    })
  }
  let chinese-abstract = {
    field([摘　要：], slot("abstract"), family: zh-fangsong)
    if meta.keywords_list.len() > 0 { field([关键词：], meta.keywords_list.join("；"), family: zh-fangsong) }
  }
  let has-metadata = authors.len() > 0 or ("author_bio", "funding", "contact", "received_date", "revised_date").any(k => has(get(k))) or has(slot("acknowledgements"))
  if named and has-metadata {
    title-block
    centered(people(), size: 12pt)
    let cn = addresses()
    if has(cn) { centered(cn) }
    chinese-abstract
    field([作者简介：], get("author_bio"), size: 9pt)
    field([基金项目：], get("funding"), size: 9pt)
    let emails = authors.filter(a => has(a.at("email", default: ""))).map(a => [#a.name（#a.email）]).join([；])
    field([通信作者联系方式：], if has(get("contact")) { get("contact") } else { emails }, size: 9pt)
    field([收稿日期：], get("received_date"), size: 9pt)
    field([收到修改稿日期：], get("revised_date"), size: 9pt)
    if not final {
      let en = addresses(en: true)
      field([英文作者：], people(en: true), family: latin-serif, en: true, size: 9pt)
      field([英文单位：], en, family: latin-serif, en: true, size: 9pt)
      field([致谢：], slot("acknowledgements"), size: 9pt)
    }
    pagebreak()
  }
  title-block
  chinese-abstract
  let codes = (
    if has(get("classification")) { [中图分类号：#get("classification")] },
    if has(get("document_code")) { [文献标识码：#get("document_code")] },
    if has(get("article_number")) { [文章编号：#get("article_number")] },
  ).filter(has)
  if codes.len() > 0 { field([], codes.join([　])) }
  let hnum(..ns) = {
    let n = ns.pos()
    if n.len() == 1 { numbering("一、", n.last()) }
    else if n.len() == 2 { numbering("（一）", n.last()) }
    else if n.len() == 3 { numbering("1.", n.last()) }
    else { numbering("（1）", n.last()) }
  }
  set heading(numbering: hnum, supplement: [节])
  show heading.where(level: 1): set text(font: zh-strong, size: 14pt, weight: "bold")
  show heading.where(level: 2): set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show heading.where(level: 3): set text(font: zh-kai, size: 10.5pt, weight: "bold")
  show heading.where(level: 1): set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading.where(level: 2): set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading.where(level: 3): set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading.where(level: 1): set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 2): set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 3): set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 4): h => text(font: zh-serif, size: 10.5pt, weight: "regular")[#counter(heading).display(hnum)#h.body。 ]
  show: oni-figures
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-strong, size: 9pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: center + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  set footnote(numbering: n => if n <= 20 { numbering("①", n) } else { str(n) })
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 6pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
  if has(slot("body")) { oni-run-in-headings(slot("body"), levels: (4,)) }
  if has(slot("appendix")) {
    let app-label = [附录]
    let app = slot("appendix")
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
    oni-run-in-headings(app, levels: (4,))
  }
  field([伦理声明：], get("ethics"))
  if final { field([致谢：], slot("acknowledgements")) }
  let end-heading(body) = {
    heading(level: 1, body)
  }
  show heading.where(body: [参考文献]): set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show heading.where(body: [英文部分]): set text(font: zh-strong, size: 10.5pt, weight: "bold")
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    end-heading[参考文献]
    render-bib(slot("bibliography"), size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt, hanging-indent: 18pt)
  }
  if has(get("title_en")) or has(slot("abstract-en")) or meta.keywords_en_list.len() > 0 {
    end-heading[英文部分]
    centered(get("title_en"), font: latin-serif, size: 14pt, en: true, bold: true)
    if has(get("subtitle_en")) { centered([-- #get("subtitle_en")], font: latin-serif, size: 12pt, en: true) }
    if final {
      centered(people(en: true), font: latin-serif, en: true)
      let en = addresses(en: true)
      if has(en) { centered(en, font: latin-serif, en: true) }
    }
    field([Abstract: ], slot("abstract-en"), family: latin-serif, en: true)
    if meta.keywords_en_list.len() > 0 { field([Key words: ], meta.keywords_en_list.join("; "), family: latin-serif, en: true) }
  }
}
