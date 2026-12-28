#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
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
      [#a.at(key)#if names.len() > 1 and ids.len() > 0 { super(ids.join(",")) }]
    }).join(if en { [, ] } else { [，] })
  }
  let addresses(en: false) = names.enumerate().map(((i, n)) => {
    let match = all-units.find(u => u.name == n and has(u.at("name_en", default: "")))
    let val = if en { if match != none { match.name_en } } else { n }
    if has(val) { [#if names.len() > 1 { [#(i + 1). ] }#val] }
  }).filter(has).join(if en { [; ] } else { [；] })
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25mm, numbering: "1", number-align: center + bottom)
  let lead = 6pt
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 7pt, gap: 4pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt)
  let line-row(value, fs: 10.5pt, font: zh-serif, en: false, weight: "regular", edge: left, gap: 5pt) = if has(value) {
    block(width: 100%, below: gap, {
      set text(font: font, size: fs, lang: if en { "en" } else { "zh" }, weight: weight)
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: edge == left)
      align(edge, value)
    })
  }
  let field(tag, value, en: false) = if has(value) {
    line-row([#strong(tag)#value], font: if en { latin-serif } else { zh-serif }, en: en)
  }
  let english-byline = {
    line-row(g("title_en"), fs: 14pt, font: latin-serif, en: true, weight: "bold", edge: center, gap: 7pt)
    line-row(byline(en: true), font: latin-serif, en: true, edge: center)
    if has(addresses(en: true)) { line-row([(#addresses(en: true))], font: latin-serif, en: true, edge: center) }
  }
  let cover = named and (authors.len() > 0 or has(g("funding")) or has(g("title_en")) or has(g("author_bio")) or has(g("correspondence")) or has(g("corresponding_name")))
  if cover {
    line-row(meta.title, fs: 16pt, font: zh-strong, weight: "bold", edge: center, gap: 12pt)
    line-row(byline(), edge: center)
    line-row(addresses(), edge: center)
    field([作者信息：], g("author_bio"))
    if has(g("correspondence")) { field([通信作者：], g("correspondence")) }
    else if has(g("corresponding_name")) or has(g("correspondence_en")) { field([通信作者：], [#g("corresponding_name") #g("correspondence_en")]) }
    field([通信地址：], g("contact_address"))
    field([联系电话：], g("telephone"))
    english-byline
    field([基金项目：], g("funding"))
    field([利益冲突：], g("conflict"))
    field([作者贡献：], g("contributions"))
    if has(s("acknowledgements")) { field([致谢：], s("acknowledgements")) }
    pagebreak(weak: true)
  }
  line-row(meta.title, fs: 16pt, font: zh-strong, weight: "bold", edge: center, gap: 8pt)
  let chinese-abstract = {
    field([摘要：], s("abstract"))
    if meta.keywords_list.len() > 0 { field([关键词：], meta.keywords_list.join("；")) }
  }
  let english-abstract = {
    field([Abstract: ], s("abstract-en"), en: true)
    if meta.keywords_en_list.len() > 0 { field([Keywords: ], meta.keywords_en_list.join("; "), en: true) }
  }
  chinese-abstract
  english-abstract
  field([JEL分类号：], g("jel"))
  let body = slots.body
  let hnum(..args) = {
    let n = args.pos()
    if n.len() == 1 { numbering("一、", n.last()) }
    else if n.len() == 2 { numbering("（一）", n.last()) }
    else if n.len() == 3 { numbering("1.", n.last()) }
    else if n.len() == 4 { numbering("（1）", n.last()) }
    else if n.len() == 5 { numbering("①", n.last()) }
    else { numbering("a.", n.last()) }
  }
  set heading(numbering: hnum, supplement: [节])
  show heading: h => context {
    let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
    let title = [#if n != [] { [#n　] }#h.body]
    if h.depth >= 4 {
      text(font: zh-strong, size: 10.5pt)[#title ]
    } else {
      block(width: 100%, sticky: true, above: lead, below: lead, {
        set text(font: zh-strong, size: if h.depth == 1 { 12pt } else { 10.5pt })
        set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
        align(if h.depth == 1 { center } else { left },title)
      })
    }
  }
  show: oni-figures.with(translated: (image: [Figure], table: [Table]), layout: p => {
    let caption = block(width: 100%, sticky: p.above, below: if p.above { 4pt } else { 0pt }, align(center, p.captions))
    if p.above { p.words; caption }
    p.body
    if not p.above { v(4pt); caption }
    if p.note != none { block(width: 100%, above: 4pt, align(left, text(size: 9pt, p.note))) }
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
  oni-run-in-headings(body, levels: (4,5,6,7,8,9,10))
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
    oni-run-in-headings(app, levels: (4,5,6,7,8,9,10))
  }
  let bib = s("bibliography")
  let manual = s("bib_manual")
  if has(bib) or has(manual) {
    block(sticky: true, above: lead, below: lead, text(font: zh-strong, size: 12pt, weight: "bold")[参考文献])
    if has(manual) { render-bib(manual, size: 10.5pt, leading: 6pt, entry-spacing: 6pt) }
    if slots.at("bib_entries",default:()).any(e=>e.label!=none){
      oni-bib-default(mode: "hanging",entries:slots.bib_entries, hanging-indent: 2em, leading: 6pt, entry-spacing: 6pt)
    }else{
      let entries = slots.at("bib_entries", default: ())
      let sorted = entries.sorted(key: e => e.at("order", default: e.index))
      let groups = sorted.filter(e => e.lang == "zh") + sorted.filter(e => e.lang != "zh")
      if groups.len() > 0 {
        let numbered = groups.enumerate().map(((i,e)) => e + (label: [\[#(i+1)\]],))
        oni-bib-default(mode: "hanging", entries: numbered, hanging-indent: 2em, leading: 6pt, entry-spacing: 6pt)
      } else if not has(manual) { render-bib(bib, size: 10.5pt, leading: 6pt, entry-spacing: 6pt) }
    }
  }
}
