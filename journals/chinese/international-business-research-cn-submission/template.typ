#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(v) = v not in (none, "", [], [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let all-units = authors.map(units).flatten()
  let names = all-units.map(u => u.name).dedup()
  let byline(en: false) = {
    let key = if en { "name_en" } else { "name" }
    authors.filter(a => has(a.at(key, default: ""))).map(a => {
      let ids = units(a).map(u => str(names.position(v => v == u.name) + 1)).dedup()
      [#a.at(key)#if not en and names.len() > 1 and ids.len() > 0 { super(ids.join(",")) }]
    }).join(if en { [, ] } else { [，] })
  }
  let addresses(en: false) = names.enumerate().map(((i, n)) => {
    let match = all-units.find(u => u.name == n and has(u.at("name_en", default: "")))
    let val = if en { if match != none { match.name_en } } else { n }
    if has(val) { [#if names.len() > 1 { [#(i + 1). ] }#val] }
  }).filter(has).join(if en { [; ] } else { [；] })
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 31.75mm, y: 25.4mm), numbering: "1", number-align: center + bottom)
  let lead = 5.25pt
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 7pt, gap: 4pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt)
  let line-row(value, fs: 10.5pt, font: zh-serif, en: false, weight: "regular", edge: left, gap: 5pt, sticky: false) = if has(value) {
    block(width: 100%, below: gap, sticky: sticky, {
      set text(font: font, size: fs, lang: if en { "en" } else { "zh" }, weight: weight)
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: edge == left)
      align(edge, value)
    })
  }
  let field(tag, value, en: false) = if has(value) {
    line-row([#strong(tag)#value], fs: 9pt, font: if en { latin-serif } else { zh-serif }, en: en)
  }
  line-row(meta.title, fs: 16pt, font: zh-serif, weight: "bold", edge: center, gap: 8pt)
  line-row(byline(), edge: center)
  if has(addresses()) { line-row([（#addresses()）], edge: center) }
  let english-byline = {
    line-row(g("title_en"), fs: 12pt, font: latin-serif, en: true, weight: "bold", edge: center, gap: 7pt, sticky: true)
    line-row(byline(en: true), font: latin-serif, en: true, edge: center, sticky: true)

  }
  let chinese-abstract = {
    field([摘要：], s("abstract"))
    if meta.keywords_list.len() > 0 { field([关键词：], meta.keywords_list.join("；")) }
  }
  let english-abstract = {
    if has(s("abstract-en")) { line-row([#strong[Abstract: ]#s("abstract-en")], fs: 9pt, font: latin-serif, en: true, sticky: meta.keywords_en_list.len() > 0) }
    if meta.keywords_en_list.len() > 0 { field([Keywords: ], meta.keywords_en_list.join("; "), en: true) }
  }
  chinese-abstract
  if has(g("classification")) { field([中图分类号：], g("classification")) }
  set heading(numbering: (..args) => {
    let n = args.pos()
    if n.len() == 1 { numbering("一、", n.last()) }
    else if n.len() == 2 { numbering("（一）", n.last()) }
    else if n.len() == 3 { numbering("1.", n.last()) }
    else { numbering("（1）", n.last()) }
  }, supplement: [节])
  show heading: h => context {
    let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
    block(width: 100%, sticky: true, above: lead, below: lead, {
      set text(font: zh-serif, size: 10.5pt, weight: "bold")
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
      if h.depth == 1 { align(center, [#n#h.body]) }
      else { pad(left: 21pt, [#n#h.body]) }
    })
  }
  show: oni-figures.with(layout: p => {
    let caption = block(width: 100%, sticky: p.above, below: if p.above { 4pt } else { 0pt }, align(center, p.captions))
    if p.above { p.words; caption }
    p.body
    if p.note != none and not p.above { block(width: 100%, above: 4pt, align(left, text(size: 9pt, p.note))) }
    if not p.above { v(4pt); caption }
    if p.note != none and p.above { block(width: 100%, above: 4pt, pad(left: 18pt, align(left, text(size: 9pt, p.note)))) }
    p.footnotes
  })
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: 5pt, below: 5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 9pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  slots.body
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
  if named and has(s("acknowledgements")) { field([致谢：], s("acknowledgements")) }
  if named { field([利益冲突：], g("conflict")); field([作者贡献：], g("contributions")) }
  if named {
    field([作者信息：], g("author_bio"))
    field([基金项目：], g("funding"))
  }
  let manual = s("bib_manual")
  let numbered = meta.at("style",default:none) not in (none,"","https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E4%B8%8A%E6%B5%B7%E5%AF%B9%E5%A4%96%E7%BB%8F%E8%B4%B8%E5%A4%A7%E5%AD%A6%E5%AD%A6%E6%8A%A5/%E4%B8%8A%E6%B5%B7%E5%AF%B9%E5%A4%96%E7%BB%8F%E8%B4%B8%E5%A4%A7%E5%AD%A6%E5%AD%A6%E6%8A%A5.csl") and slots.bib_entries.any(e=>e.label!=none)
  let entries = if numbered {slots.bib_entries}else{slots.bib_entries.sorted(key: e => (if e.lang == "zh" { 0 } else { 1 }, e.order))}
  if has(manual) or entries.len() > 0 {
    block(sticky: true, above: lead, below: lead, text(font: zh-serif, size: 10.5pt, weight: "bold")[参考文献])
    set text(size: 9pt)
    if has(manual) { render-bib(manual, leading: 4.5pt, entry-spacing: 4.5pt) }
    oni-bib-default(mode: "hanging", entries: entries.enumerate().map(((i,e)) => {
      if not numbered {e.insert("label", [\[#(i + 1)\]])}
      e
    }), leading: 4.5pt, entry-spacing: 4.5pt)
  }
  english-byline
  english-abstract
}
