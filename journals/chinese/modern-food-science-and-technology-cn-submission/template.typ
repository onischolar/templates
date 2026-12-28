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
      [#a.at(key)#if names.len() > 1 and ids.len() > 0 { super(ids.join(",")) }]
    }).join(if en { [, ] } else { [，] })
  }
  let addresses(en: false) = names.enumerate().map(((i, n)) => {
    let match = all-units.find(u => u.name == n and has(u.at("name_en", default: "")))
    let val = if en { if match != none { match.name_en } } else { n }
    if has(val) { [#if names.len() > 1 { [#(i + 1). ] }#val] }
  }).filter(has).join(if en { [; ] } else { [；] })
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 17.5mm, top: 30mm, bottom: 24mm), numbering: "1", number-align: center + bottom)
  let lead = 4.1pt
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
    line-row([#strong(tag)#value], font: if en { latin-serif } else { zh-serif }, en: en)
  }
  let notes = if named {
    (if has(g("funding")) { [基金项目：#g("funding")] }, if has(g("author_bio")) { [作者简介：#g("author_bio")] }, if has(g("correspondence")) { [通讯作者：#g("correspondence")] } else if has(g("corresponding_name")) or has(g("correspondence_en")) { [通讯作者：#g("corresponding_name") #g("correspondence_en")] }).filter(has)
  } else { () }
  if named {
    for n in notes { line-row(n, fs: 9pt, font: latin-serif.slice(0, 3) + zh-strong, gap: 1pt) }
  }
  line-row(meta.title, fs: 22pt, font: zh-strong, weight: "bold", edge: center, gap: 10pt, sticky: has(byline()))
  line-row(byline(), font: zh-strong, edge: center, sticky: has(addresses()))
  if has(addresses()) { line-row([（#addresses()）], fs: 10.5pt, font: zh-kai, edge: center) }
  let english-byline = {
    line-row(g("title_en"), fs: 16pt, font: latin-serif, en: true, weight: "bold", edge: center, gap: 7pt, sticky: has(byline(en: true)) or has(s("abstract-en")))
    line-row(byline(en: true), font: latin-serif, en: true, weight: "bold", edge: center)
    if has(addresses(en: true)) { line-row([(#addresses(en: true))], font: latin-serif, en: true, edge: center) }
  }
  let chinese-abstract = {
    if has(s("abstract")) { line-row([#text(font: zh-strong)[摘要：]#s("abstract")], fs: 9pt, font: latin-serif.slice(0, 3) + zh-kai) }
    if meta.keywords_list.len() > 0 { line-row([#text(font: zh-strong)[关键词：]#meta.keywords_list.join("；")], fs: 9pt, font: latin-serif.slice(0, 3) + zh-kai) }
  }
  let english-abstract = {
    if has(s("abstract-en")) { line-row([#strong[Abstract: ]#s("abstract-en")], fs: 9pt, font: latin-serif, en: true) }
    if meta.keywords_en_list.len() > 0 { line-row([#strong[Key words: ]#meta.keywords_en_list.join("; ")], fs: 9pt, font: latin-serif, en: true) }
  }
  chinese-abstract
  english-byline
  english-abstract
  let body = slots.body
  let heads = body.at("children", default: (body,)).filter(x => x.func() == heading)
  let first = heads.find(x => x.depth == 1)
  let first-pos = heads.position(x => x.depth == 1)
  let next-head = if first-pos != none { heads.at(first-pos + 1, default: none) } else { none }
  let intro = first != none and first.body in ([引言], [前言], [绪论], [Introduction]) and (next-head == none or next-head.depth == 1)
  let section-number(..args) = {
    let n = args.pos()
    if intro and n.first() == 1 { [] }
    else { numbering("1.1.1.1", ..(if intro { (n.first() - 1,) + n.slice(1) } else { n })) }
  }
  set heading(numbering: section-number, supplement: [节])
  show heading: h => context {
    if not (intro and h.depth == 1 and h.body == first.body) {
      let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
      block(sticky: true, above: if h.depth == 1 { 12pt } else { lead }, below: if h.depth == 1 { 12pt } else { lead }, {
        set text(font: if h.depth == 1 { zh-strong } else if h.depth == 2 { zh-serif } else if h.depth == 3 { zh-kai } else { zh-serif }, size: if h.depth <= 3 { 12pt } else { 10.5pt })
        set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
        if n != [] { [#n　] }
        h.body
      })
    }
  }
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]), layout: p => {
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
  show figure.caption: set text(font: latin-serif.slice(0, 3) + zh-strong, size: 9pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  body
  if has(s("appendix")) {
    let appendix-content = s("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if named and has(s("acknowledgements")) { field([致谢：], s("acknowledgements")) }
  if named { field([利益冲突：], g("conflict")); field([作者贡献：], g("contributions")) }
  let bib = s("bibliography")
  let manual = s("bib_manual")
  if has(bib) or has(manual) {
    block(sticky: true, above: lead, below: lead, text(font: zh-kai, size: 12pt)[参考文献])
    render-bib(bib, size: 9pt, leading: 2.5pt, entry-spacing: 2.5pt, hanging-indent: 18pt)
  }
  if named and has(g("submission_statement")) { field([], g("submission_statement")) }
}
