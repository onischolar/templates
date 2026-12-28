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
      let indices = units-of(a).map(u => str(units.position(x => x == u.name) + 1)).dedup()
      let n = if units.len() > 1 { indices.join(",") } else { "" }
      if has(g("corresponding_name")) and a.name == g("corresponding_name") { n += "*" }
      [#a.at(k)#if has(n) { super(n) }]
    }).join(if en { [, ] } else { [，] })
  }
  let addresses(en: false) = units.enumerate().map(((i,n)) => {
    let u = records.find(u => u.name == n and has(u.at("name_en", default: "")))
    let value = if en { if u != none { u.name_en } } else { n }
    if has(value) { [#if units.len() > 1 { [#(i + 1). ] }#value] }
  }).filter(has).join(if en { [; ] } else { [；] })
  let lead = 2.1pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 22mm, columns: 2, numbering: "1", number-align: bottom + center)
  set columns(gutter: 20pt)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  let centered(c, sz: 10.5pt, en: false, bold: false, gap: 5pt) = if has(c) {
    block(width: 100%, below: gap, {
      set text(font: if en { latin-serif } else { if bold { zh-strong } else { zh-serif } }, size: sz, lang: if en { "en" } else { "zh" }, weight: if bold { "bold" } else { "regular" })
      set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
      align(center, c)
    })
  }
  let field(k, c, en: false, sz: 9pt) = if has(c) {
    block(width: 100%, {
      set text(font: if en { latin-serif } else { zh-serif }, size: sz, lang: if en { "en" } else { "zh" })
      set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: true)
      [#strong(k)#c]
    })
  }
  let front = {
    centered(meta.title, sz: 20pt, bold: true, gap: 10pt)
    centered(names(), sz: 12pt)
    if has(addresses()) { centered([（#addresses()）], sz: 9pt) }
    field([摘　要：], s("abstract"))
    if meta.keywords_list.len() > 0 { field([关键词：], meta.keywords_list.join("；")) }
    let classes = (
      if has(g("classification")) { [中图分类号：#g("classification")] },
      if has(g("document_code")) { [文献标志码：#g("document_code")] },
    ).filter(has)
    if classes.len() > 0 { field([], classes.join([　])) }
    centered(g("title_en"), sz: 13pt, en: true, bold: true, gap: 7pt)
    centered(names(en: true), en: true)
    if has(addresses(en: true)) { centered([(#addresses(en: true))], sz: 9pt, en: true) }
    field([Abstract: ], s("abstract-en"), en: true)
    if meta.keywords_en_list.len() > 0 { field([Key words: ], meta.keywords_en_list.join("; "), en: true) }
  }
  let notes = (
    if named and has(g("funding")) { [基金项目：#g("funding")] },
    if named and has(g("corresponding_name")) { [通信作者：#g("corresponding_name")#if has(g("correspondence_en")) { [，E-mail: #g("correspondence_en")] }] },
  ).filter(has)
  let notes-block = if notes.len() > 0 {
    block(width: 100%, {
      line(length: 30%, stroke: 0.5pt)
      for n in notes { field([], n, sz: 9pt) }
    })
  } else { [] }
  context {
    if oni-exceeds-page(front + notes-block, share: 0.86) {
      set page(columns: 1)
      front
      notes-block
    } else {
      place(top, scope: "parent", float: true, clearance: 7pt, front)
      if notes.len() > 0 { place(bottom, scope: "parent", float: true, clearance: 5pt, notes-block) }
    }
  }
  set heading(numbering: "1.1.1", supplement: [节])
  show heading: set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show heading.where(level: 1): set text(size: 12pt)
  show heading: set align(left)
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(above: 5pt, below: 5pt, sticky: true)
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  set figure(numbering: "1", gap: 6pt)
  show figure: set block(above: 5pt, below: 5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-strong, size: 9pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: center + top, inset: (x: 3pt, y: 2pt))
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  set footnote(numbering: "1")
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  s("body")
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
  if has(s("bibliography")) or has(s("bib_manual")) {
    block(width: 100%, above: 5pt, below: 5pt, sticky: true, text(font: zh-strong, size: 10.5pt, weight: "bold")[参考文献(References)：])
    render-bib(s("bibliography"), size: 9pt, leading: 3pt, entry-spacing: 3pt, hanging-indent: 18pt)
  }
  if named { field([作者简介：], g("first_author_bio")) }
}
