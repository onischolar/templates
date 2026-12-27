#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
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
      [#a.at(key)#if ids.len() > 0 { super(ids.join(",")) }]
    }).join(if en { [, ] } else { [　] })
  }
  let addresses(en: false) = names.enumerate().map(((i, n)) => {
    let match = all-units.find(u => u.name == n and has(u.at("name_en", default: "")))
    let val = if en { if match != none { match.name_en } } else { n }
    if has(val) { [#[#(i + 1). ]#val] }
  }).filter(has).join(linebreak())
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 20mm, numbering: "1", number-align: center + bottom)
  let lead = 12.9pt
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
  line-row(meta.title, fs: 16pt, font: zh-strong, weight: "bold", edge: left, gap: 8pt)
  line-row(byline(), font: zh-serif, edge: left)
  line-row(addresses(), edge: left)
  if named {
    if has(g("correspondence")) { field([通信作者：], g("correspondence")) }
    else if has(g("corresponding_name")) or has(g("correspondence_en")) { field([通信作者：], [#g("corresponding_name") #g("correspondence_en")]) }
  }
  let english-byline = {
    line-row(g("title_en"), fs: 16pt, font: latin-serif, en: true, weight: "bold", edge: left, gap: 7pt)
    line-row(byline(en: true), font: latin-serif, en: true, edge: left)
    if has(addresses(en: true)) { line-row(addresses(en: true), font: latin-serif, en: true, edge: left) }
    if named and has(g("correspondence_en")) { field([Corresponding author: ], g("correspondence_en"), en: true) }
  }
  let chinese-abstract = {
    let parts = ("objective","methods","results","conclusions").zip(("目的","方法","结果","结论")).map(((k, label)) => {
      let v = s("abstract-zh-" + k)
      if has(v) { [#strong(label) #v] }
    }).filter(has)
    field([【摘要】 ], if parts.len() > 0 { parts.join([　]) } else { s("abstract") })
    if meta.keywords_list.len() > 0 { field([关键词：], meta.keywords_list.join("；")) }
  }
  let english-abstract = {
    let parts = ("objective","methods","results","conclusions").zip(("Objective","Methods","Results","Conclusions")).map(((k, label)) => {
      let v = s("abstract-en-" + k)
      if has(v) { [#strong(label) #v] }
    }).filter(has)
    field([【Abstract】 ], if parts.len() > 0 { parts.join([ ]) } else { s("abstract-en") }, en: true)
    if meta.keywords_en_list.len() > 0 { field([【Key words】 ], meta.keywords_en_list.join("; "), en: true) }
  }
  chinese-abstract
  if named { field([基金项目：], g("funding")); field([临床试验注册：], g("registration")) }
  english-byline
  english-abstract
  if named { field([Fund program: ], g("funding_en"), en: true); field([Trial registration: ], g("registration_en"), en: true) }
  let body = slots.body
  let first = body.at("children", default: (body,)).find(x => x.func() == heading and x.depth == 1)
  let intro = first != none and first.body in ([引言], [前言], [绪论], [Introduction])
  let section-number(..args) = {
    let n = args.pos()
    if n.len() == 1 { [] }
    else if n.len() == 2 { numbering("1.", n.last()) }
    else if n.len() == 3 { numbering("（1）", n.last()) }
    else { numbering("①", n.last()) }
  }
  set heading(numbering: section-number, supplement: [节])
  show heading: h => context {
    if not (intro and h.depth == 1 and h.body == first.body) {
      let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
      block(sticky: true, width: 100%, above: lead, below: lead, {
        set text(font: zh-strong, size: if h.depth == 1 { 12pt } else { 10.5pt })
        set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
        align(if h.depth == 1 { center } else { left }, [#n #h.body])
      })
    }
  }
  show: oni-figures.with(translated: (image: [Figure], table: [Table]))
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
  let move(f) = f.kind in (image, table)
  let tag = <cjns-deferred>
  let dest = <cjns-figure-destination>
  let title-of(f) = if f.kind == table { [表] } else { [图] }
  show ref: r => context {
    if r.element != none and r.element.func() == figure and move(r.element) {
      let found = query(dest).find(v => v.value == r.element.location())
      if found != none {
        let n = counter(figure.where(kind: r.element.kind)).at(r.element.location()).first()
        link(found.location(), [#title-of(r.element) #n])
      } else { r }
    } else { r }
  }
  if named {
    field([伦理审批：], g("ethics"))
    field([知情同意：], g("consent"))
  }
  {
    show figure: f => context {
      if not move(f) { return f }
      let parts = oni-parts(f)
      if parts == none { return f }
      let n = counter(figure.where(kind: f.kind)).at(f.location()).first()
      pdf.artifact([#metadata((kind: f.kind, number: n, location: f.location(), body: parts.body, title: parts.title, translated: parts.translated, note: parts.note, footnotes: parts.footnotes))#tag])
    }
    show table: t => pdf.artifact([#metadata((kind: table, number: none, location: none, body: t, title: none, translated: none, note: none, footnotes: []))#tag])
    body
    if has(s("appendix")) { heading(numbering: none)[附录]; s("appendix") }
    if has(s("tables")) { s("tables") }
    if has(s("figures")) { s("figures") }
  }
  if named and has(s("acknowledgements")) { field([致谢：], s("acknowledgements")) }
  if named { field([利益冲突：], g("conflict")); field([作者贡献：], g("contributions")); field([数据可用性声明：], g("data_availability")) }
  let bib = s("bibliography")
  let manual = s("bib_manual")
  if has(bib) or has(manual) {
    block(sticky: true, above: lead, below: lead, text(font: zh-strong, size: 12pt, weight: "bold")[参考文献])
    render-bib(bib, size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt, hanging-indent: 18pt)
  }
  context {
    let deferred = query(tag)
    for e in deferred {
      let item = e.value
      if item.number == none {
        item.body
        v(8pt)
        continue
      }
      [#metadata(item.location)#dest]
      let localized = [#if item.kind == table { [表] } else { [图] } #item.number#if has(item.title) { h(0.6em); item.title }]
      let captions = block(width: 100%, sticky: item.kind == table, below: if item.kind == table { 6pt } else { 0pt }, {
        line-row(localized, fs: 9pt, edge: left, gap: 0pt)
        if item.translated != none {
          line-row([#if item.kind == table { [Table] } else { [Figure] } #item.number #item.translated], fs: 9pt, font: latin-serif, en: true, gap: 0pt)
        }
      })
      if item.kind == table { captions; item.body } else { align(center, item.body); captions }
      if item.note != none { line-row(item.note, fs: 9pt, edge: left, gap: 4pt) }
      item.footnotes
      v(8pt)
    }
  }
}
