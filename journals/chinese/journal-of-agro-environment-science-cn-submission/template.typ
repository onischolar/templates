#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units-of(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let records = authors.map(units-of).flatten()
  let units = records.map(u => u.name).dedup()
  let names(en: false) = {
    let k = if en { "name_en" } else { "name" }
    authors.filter(a => has(a.at(k, default: ""))).map(a => {
      let ns = units-of(a).map(u => str(units.position(n => n == u.name) + 1)).dedup()
      let ix = if units.len() > 1 { ns.join(",") } else { "" }
      if has(g("corresponding_name")) and a.name == g("corresponding_name") { ix += "*" }
      [#a.at(k)#if has(ix) { super(ix) }]
    }).join(if en { [, ] } else { [，] })
  }
  let addresses(en: false) = units.enumerate().map(((i,n)) => {
    let u = records.find(u => u.name == n and has(u.at("name_en", default: "")))
    let value = if en { if u != none { u.name_en } } else { n }
    if has(value) { [#if units.len() > 1 { [#(i + 1). ] }#value] }
  }).filter(has).join(if en { [; ] } else { [；] })
  let lead = 5.25pt
  let star(_) = text("*")
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  set footnote(numbering: "1")
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 8pt, gap: 4pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
  let left-row(c, sz: 9pt, ft: zh-serif, en: false, bold: false) = if has(c) {
    block(width: 100%, below: lead, {
      set text(font: ft, size: sz, lang: if en { "en" } else { "zh" }, weight: if bold { "bold" } else { "regular" })
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
      align(left, c)
    })
  }
  let field(k, c, en: false) = if has(c) {
    block(width: 100%, {
      set text(font: if en { latin-serif } else { zh-serif }, size: 9pt, lang: if en { "en" } else { "zh" })
      set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
      [#strong(k)#c]
    })
  }
  let notes = (
    if named and has(g("received")) { [收稿日期：#g("received")] },
    if named and has(g("first_author_bio")) { [作者简介：#g("first_author_bio")] },
    if named and has(g("corresponding_name")) { [#text("*")通信作者：#g("corresponding_name")#if has(g("correspondence_en")) { [　E-mail: #g("correspondence_en")] }] },
    if named and has(g("funding")) { [基金项目：#g("funding")] },
    if named and has(g("funding_en")) { [Project supported: #g("funding_en")] },
  ).filter(has)
  left-row([#meta.title#if notes.len() > 0 { footnote(numbering: star, notes.join(linebreak())) }], sz: 22pt, ft: zh-strong, bold: true)
  if notes.len() > 0 { counter(footnote).update(0) }
  left-row(names(), sz: 14pt, ft: zh-kai)
  if has(addresses()) { left-row([（#addresses()）]) }
  field([摘 要：], s("abstract"))
  if meta.keywords_list.len() > 0 { field([关键词：], meta.keywords_list.join("；")) }
  left-row(g("title_en"), sz: 10.5pt, ft: latin-serif, en: true, bold: true)
  left-row(names(en: true), ft: latin-serif, en: true)
  if has(addresses(en: true)) { left-row([(#addresses(en: true))], ft: latin-serif, en: true) }
  field([Abstract: ], s("abstract-en"), en: true)
  if meta.keywords_en_list.len() > 0 { field([Key words: ], meta.keywords_en_list.join("; "), en: true) }
  set heading(numbering: "1.1.1.1", supplement: [节])
  show heading: set text(font: zh-serif, size: 10.5pt, weight: "regular")
  show heading.where(level: 1): set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading.where(level: 2): set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(above: lead, below: lead, sticky: true)
  show: oni-figures.with(translated: (image: [Figure], table: [Table]), layout: p => {
    let note-content = if p.note != none {
      block(width: 100%, above: 3pt, below: 3pt, {
        set text(font: zh-serif, size: 9pt)
        set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
        align(if p.kind == image { center } else { left }, p.note)
      })
    } else { [] }
    if p.above { p.captions }
    p.body
    if p.kind == image { note-content }
    if not p.above { p.captions }
    if p.kind != image { note-content }
    p.footnotes
  })
  set figure(numbering: "1", gap: 6pt)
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
  show table.cell: set text(font: zh-serif, size: 7.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3.5pt, spacing: 3.5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  {
    show heading.where(level: 1, numbering: "1.1.1.1"): it => context {
      let later = query(selector(heading).after(it.location(), inclusive: false))
      let sub = later.len() > 0 and later.first().level > 1
      if it.body in ([引言], [前言]) and not sub {
        counter(heading).update(0)
      } else { it }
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
  if named { field([AI使用声明：], g("ai_statement")) }
  if has(s("bibliography")) or has(s("bib_manual")) {
    block(width: 100%, above: lead, below: lead, sticky: true, text(font: zh-strong, weight: "bold", size: 10.5pt)[参考文献：])
    render-bib(s("bibliography"), size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt, hanging-indent: 18pt)
  }
}
