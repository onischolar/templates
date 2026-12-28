#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let affiliations(a) = a.at("affiliation_list", default: ()).filter(x => has(x.name))
  let records = authors.map(affiliations).flatten()
  let names = records.map(u => u.name).dedup()
  let author-line(en: false) = authors.filter(a => has(a.at(if en { "name_en" } else { "name" }, default: ""))).map(a => {
    let k = if en { "name_en" } else { "name" }
    let ids = affiliations(a).map(u => str(names.position(x => x == u.name) + 1)).dedup()
    let suffix = if names.len() > 1 { ids.join(",") } else { "" }
    if has(g("corresponding_name")) and a.name == g("corresponding_name") { suffix += "*" }
    [#a.at(k)#if has(suffix) { super(suffix) }]
  }).join(if en { [, ] } else { [，] })
  let units(en: false) = names.enumerate().map(((i,n)) => {
    let u = records.find(x => x.name == n and has(x.at("name_en", default: "")))
    let value = if en { if u != none { u.name_en } } else { n }
    if has(value) { [#if names.len() > 1 { [#(i + 1). ] }#value] }
  }).filter(has).join(if en { [; ] } else { [；] })
  let lead = 5.1pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (left: 19.5mm, right: 19.5mm, top: 30mm, bottom: 22mm), columns: 2,
    header: context {
      set text(font: zh-serif, size: 9pt)
      set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
      let n = counter(page).get().first()
      grid(columns: (1fr, 2fr, 1fr), align: (left, center, right),
        if calc.even(n) { [#n] } else { [] }, [中国兽医科学], if calc.odd(n) and n != 1 { [#n] } else { [] })
    }, header-ascent: 40%)
  set columns(gutter: 20pt)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 8pt, gap: 4pt)
  show footnote.entry: set text(font: zh-serif, size: 8.2pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  let center-line(value, size: 10.5pt, font: zh-serif, en: false, bold: false, gap: 5pt) = if has(value) {
    block(width: 100%, below: gap, {
      set text(font: font, size: size, lang: if en { "en" } else { "zh" }, weight: if bold { "bold" } else { "regular" })
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
      align(center, value)
    })
  }
  let field(label, value, en: false, size: 9pt) = if has(value) {
    block(width: 100%, below: 3pt, {
      set text(font: if en { latin-serif } else { zh-serif }, size: size, lang: if en { "en" } else { "zh" })
      set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
      [#strong(label)#value]
    })
  }
  let front = {
    if has(g("doi")) { field([DOI: ], g("doi"), en: true) }
    let codes = (if has(g("classification")) { [中图分类号：#g("classification")] }, if has(g("document_code")) { [文献标志码：#g("document_code")] }).filter(has)
    if codes.len() > 0 { field([], codes.join([　])) }
    v(10pt)
    center-line(meta.title, size: 21pt, font: zh-strong, bold: true, gap: 12pt)
    center-line(author-line(), size: 13.2pt, font: zh-kai, gap: 6pt)
    if has(units()) { center-line([（#units()）], size: 10pt, font: zh-serif, gap: 10pt) }
    field([摘要：], s("abstract"), size: 10pt)
    if meta.keywords_list.len() > 0 { field([关键词：], meta.keywords_list.join("；"), size: 10pt) }
    center-line(g("title_en"), size: 15.7pt, font: latin-serif, en: true, bold: true, gap: 10pt)
    center-line(author-line(en: true), size: 10.5pt, font: latin-serif, en: true)
    if has(units(en: true)) { center-line([(#units(en: true))], font: latin-serif, en: true, size: 8.5pt) }
    field([Abstract: ], s("abstract-en"), en: true, size: 10pt)
    if meta.keywords_en_list.len() > 0 { field([Key words: ], meta.keywords_en_list.join("; "), en: true, size: 10pt) }
  }
  let notes = (
    if has(g("received")) { [收稿日期：#g("received")] },
    if named and has(g("funding")) { [基金项目：#g("funding")] },
    if named and has(g("author_bio")) { [作者简介：#g("author_bio")] },
    if named and has(g("corresponding_name")) and has(g("correspondence_en")) { [通信作者：#g("corresponding_name")，#g("correspondence_en")] },
  ).filter(has)
  let notebox = if notes.len() > 0 {
    block(width: 100%, {
      line(length: 33%, stroke: 0.5pt)
      for n in notes { field([], n, size: 8.2pt) }
    })
  } else { [] }
  context {
    if oni-exceeds-page(front + notebox, share: 0.86) {
      set page(columns: 1)
      if notes.len() > 0 { place(bottom, float: true, clearance: 7pt, notebox) }
      front
    } else {
      place(top, scope: "parent", float: true, clearance: 7pt, front)
      if notes.len() > 0 { place(bottom, scope: "parent", float: true, clearance: 7pt, notebox) }
    }
  }
  set heading(numbering: "1.1.1.1", supplement: [节])
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(above: lead, below: lead, sticky: true)
  show heading: set text(font: zh-serif, size: 10.5pt)
  show heading.where(level: 1): set text(font: zh-strong, size: 12pt)
  show heading.where(level: 2): set text(font: zh-strong, size: 10.5pt)
  show: oni-figures.with(translated: (image: [Figure], table: [Table]), layout: p => {
    let captions = block(width: 100%, sticky: p.above, below: if p.above { 4pt } else { 0pt }, align(left, p.captions))
    if p.above { p.words; captions }
    p.body
    if not p.above { v(6pt); captions }
    if p.note != none { block(width: 100%, above: 4pt, align(left, text(size: 8.2pt, p.note))) }
    p.footnotes
  })
  set figure(numbering: "1", gap: 6pt)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-strong, size: 8.5pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  show figure.caption: set align(left)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(inset: (x: 3pt, y: 3pt))
  show table.cell: set text(font: zh-serif, size: 8.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5.5pt, spacing: 5.5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  {
    show heading.where(level: 1, numbering: "1.1.1.1"): h => context {
      let later = query(selector(heading).after(h.location(), inclusive: false))
      let sub = later.len() > 0 and later.first().level > 1
      if h.body == [引言] and not sub { counter(heading).update(0) } else { h }
    }
    s("body")
  }
  let render-appendix(doc) = {
    counter(heading).update(0)
    set heading(supplement: [附录], numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      content
    }
    if cuts.len() == 0 {
      heading(numbering: none)[附录 A]
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        let stop = cuts.at(i + 1, default: nodes.len())
        nodes.at(start)
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
      }
    }
  }
  if has(s("appendix")) { render-appendix(s("appendix")) }
  if named { field([致谢：], s("acknowledgements")) }
  if has(s("bib_manual")) or has(s("bibliography")) {
    heading(numbering: none)[参考文献（References）]
    render-bib(s("bibliography"), size: 9pt, leading: 4.7pt, entry-spacing: 4.7pt, hanging-indent: 18pt)
  }
}
