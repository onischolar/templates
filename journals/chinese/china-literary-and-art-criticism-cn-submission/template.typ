#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let meta = if meta.is_blind { meta + (ai_statement: meta.at("ai_statement_blind", default: "")) } else { meta }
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
  set page(paper: "a4", margin: (x:19.05mm,y:25.4mm), numbering: "1", number-align: center + bottom)
  let lead = 10pt
  set text(font: zh-serif, size: 14pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 28pt, all: true), leading: lead, spacing: lead, justify: true)
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 7pt, gap: 4pt)
  show footnote.entry: set text(font: zh-serif, size: 10.5pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt)
  let line-row(value, fs: 12pt, font: zh-serif, en: false, weight: "regular", edge: left, gap: 5pt) = if has(value) {
    block(width: 100%, below: gap, {
      set text(font: font, size: fs, lang: if en { "en" } else { "zh" }, weight: weight)
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: edge == left)
      align(edge, value)
    })
  }
  let field(tag, value, en: false) = if has(value) {
    line-row([#strong(tag)#value], font: if en { latin-serif } else { zh-serif }, en: en)
  }
  line-row(meta.title,fs:20pt,font:zh-strong,weight:"bold",edge:center,gap:12pt)
  if named{line-row(byline(),fs:14pt,font:zh-serif,edge:center)}
  let english-byline = {
    line-row(g("title_en"), fs: 14pt, font: latin-serif, en: true, weight: "bold", edge: center, gap: 7pt)
    line-row(byline(en: true), font: latin-serif, en: true, edge: center)
    if has(addresses(en: true)) { line-row([(#addresses(en: true))], font: latin-serif, en: true, edge: center) }
  }
  let chinese-abstract = {
    field([内容摘要：], s("abstract"))
    if meta.keywords_list.len() > 0 { field([关键词：], meta.keywords_list.join("　")) }
  }
  let english-abstract = {
    field([Abstract: ], s("abstract-en"), en: true)
    if meta.keywords_en_list.len() > 0 { field([Keywords: ], meta.keywords_en_list.join("; "), en: true) }
  }
  chinese-abstract
  let bibliography-targets=slots.bib_entries.filter(e=>e.target!=none).map(e=>label(e.target))
  show link:it=>if it.dest in bibliography-targets{it.body}else{it}
  set heading(numbering:(..args)=>{
    let n=args.pos()
    let ns=("一、","（一）","1.","（1）")
    numbering(ns.at(calc.min(n.len()-1,3)),n.last())
  },supplement:[节])
  show heading:set text(font:zh-strong,size:14pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:lead,below:lead)
  show: oni-figures.with(translated: (image: [Figure], table: [Table]), layout: p => {
    let caption = block(width: 100%, sticky: p.above, below: if p.above { 5pt } else { 0pt }, align(center, p.captions))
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
  if named{
    field([基金项目：],g("funding"))
    field([作者：],byline())
    field([单位：],addresses())
    field([作者简介：],g("author_bio"))
    field([通讯地址：],g("contact_address"))
    field([联系电话：],g("telephone"))
    field([通信作者：],g("correspondence"))
    field([电子邮箱：],g("correspondence_en"))
  }
  if has(g("ai_statement")){field([人工智能工具使用说明：],g("ai_statement"))}
  let manual=s("bib_manual")
  if has(manual){
    line-row([参考资料],fs:14pt,font:zh-strong,weight:"bold")
    render-bib(manual,size:10.5pt,leading:6pt,entry-spacing:6pt,hanging-indent:21pt)
  }
  english-byline
  english-abstract
}
