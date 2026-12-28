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
      [#a.at(k)#if ns.len() > 0 { super(ns.join(",")) }]
    }).join(if en { [, ] } else { [，] })
  }
  let addrs(en: false) = units.enumerate().map(((i,n)) => {
    let rec = records.find(u => u.name == n and has(u.at("name_en", default: "")))
    let value = if en { if rec != none { rec.name_en } } else { n }
    if has(value) { [#(i + 1). #value] }
  }).filter(has).join(linebreak())
  let lead = 4.5pt
  let star(_) = text("*")
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (left: 31.75mm, right: 31.75mm, top: 25.4mm, bottom: 25.4mm), numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 12pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 24pt, all: true), leading: lead, spacing: lead, justify: true)
  set footnote(numbering: "1")
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 8pt, gap: 4pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
  let centered(c, sz: 10.5pt, ft: zh-serif, en: false, bold: false, gap: 8pt) = if has(c) {
    block(width: 100%, below: gap, {
      set text(font: ft, size: sz, lang: if en { "en" } else { "zh" }, weight: if bold { "bold" } else { "regular" })
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
      align(center, c)
    })
  }
  let field(k, c, en: false) = if has(c) {
    block(width: 100%, below: 4pt, {
      set text(font: if en { latin-serif } else { zh-serif }, size: 10.5pt, lang: if en { "en" } else { "zh" })
      set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
      [#strong(k)#c]
    })
  }
  let notes = (
    if named and has(g("funding")) { [基金项目：#g("funding")] },
    if named and has(g("first_author_bio")) { [第一作者简介：#g("first_author_bio")] },
    if named and has(g("corresponding_name")) { [通信联系人：#g("corresponding_name")#if has(g("correspondence")) { [，#g("correspondence")] }] },
    if named and not has(g("corresponding_name")) and has(g("correspondence")) { [通信信息：#g("correspondence")] },
  ).filter(has)
  centered([#meta.title#if notes.len() > 0 { footnote(numbering: star, notes.join(linebreak())) }], sz: 16pt, ft: zh-strong, bold: true, gap: 10pt)
  if notes.len() > 0 { counter(footnote).update(0) }
  centered(names(), sz: 14pt, ft: zh-fangsong)
  centered(addrs())
  field([摘要：], s("abstract"))
  if meta.keywords_list.len() > 0 { field([关键词：], meta.keywords_list.join("；")) }
  field([中图分类号：], g("clc"))
  set heading(numbering: "1.1.1", supplement: [节])
  show heading: set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading.where(level: 1): set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading.where(level: 1): set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 2): set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading.where(level: 2): set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 3): it => context [#h(-24pt)#if it.numbering != none { [#numbering(it.numbering, ..counter(heading).get())　] }#it.body　]
  show heading.where(level: 4): set block(above: lead, below: lead, sticky: true)
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  set figure(numbering: "1", gap: 6pt)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [：])
  show figure.caption: set text(font: zh-strong, size: 9pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: center + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  oni-run-in-headings(s("body"), levels: (3,))
  let render-appendix(doc, lab: "附录", formula-label: [式], flow: x => x, heading-style: none) = {
    counter(heading).update(0)
    set heading(supplement: lab, numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { lab + " " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    show heading.where(level: 1): h => if heading-style == none { h } else { context {
      let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
      heading-style(if n == [] { h.body } else { [#n #h.body] })
    }}
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      show math.equation.where(block: true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: formula-label)
      flow(content)
    }
    if cuts.len() == 0 {
      heading(numbering: none)[#lab A]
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
  if has(s("appendix")) {
    render-appendix(s("appendix"),flow:x=>oni-run-in-headings(x,levels:(3,)))
  }
  if named { field([致谢：], s("acknowledgements")) }
  if has(s("bibliography")) or has(s("bib_manual")) {
    block(width: 100%, above: lead, below: lead, sticky: true, text(font: zh-strong, weight: "bold", size: 10.5pt)[参考文献：])
    render-bib(s("bibliography"), size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt, hanging-indent: 18pt)
  }
  if has(g("title_en")) or has(s("abstract-en")) {
    pagebreak(weak: true)
    centered(g("title_en"), sz: 16pt, ft: latin-serif, en: true, bold: true, gap: 10pt)
    centered(names(en: true), sz: 14pt, ft: latin-serif, en: true)
    centered(addrs(en: true), ft: latin-serif, en: true)
    field([Abstract: ], s("abstract-en"), en: true)
    if meta.keywords_en_list.len() > 0 { field([Keywords: ], meta.keywords_en_list.join("; "), en: true) }
  }
}
