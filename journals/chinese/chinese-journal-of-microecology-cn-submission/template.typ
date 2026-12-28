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
  set page(paper: "a4", margin: (x:15mm,y:20mm), numbering: "1", number-align: center + bottom)
  let lead = 5.1pt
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
  let notes = if named {
    (if has(g("funding")) { [基金项目：#g("funding")] }, if has(g("author_bio")) { [作者简介：#g("author_bio")] }, if has(g("correspondence")) { [通信作者：#g("correspondence")] } else if has(g("corresponding_name")) or has(g("correspondence_en")) { [通信作者：#g("corresponding_name") #g("correspondence_en")] }).filter(has)
  } else { () }
  line-row([#meta.title#if notes.len() > 0 { footnote(numbering: _ => [], notes.join(linebreak())) }], fs: 18pt, font: zh-serif, weight: "regular", edge: center, gap: 8pt)
  if notes.len() > 0 { counter(footnote).update(0) }
  line-row(byline(), fs:10.5pt,font: zh-kai, edge: center)
  if has(addresses()) { line-row(addresses(),fs:10.5pt,edge:center) }
  let english-byline = {
    line-row(g("title_en"),fs:14pt,font:latin-serif,en:true,edge:center,gap:5pt)
    line-row(byline(en:true),fs:9pt,font:latin-serif,en:true,edge:center)
    let first-en=if authors.len()>0{units(authors.first()).find(u=>has(u.at("name_en",default:"")))}else{none}
    if first-en!=none{line-row(emph(first-en.name_en),fs:9pt,font:latin-serif,en:true,edge:center)}
    if named and (has(g("corresponding_name")) or has(g("correspondence_en"))){line-row(emph([Corresponding author: #g("corresponding_name") #if has(g("correspondence_en")){[E-mail: #g("correspondence_en")]}]),fs:9pt,font:latin-serif,en:true)}
  }
  let abs-row(tag,val,en:false)=if has(val){
    block(width:100%,inset:(x:27pt),{
      line-row([#strong(tag)#val],fs:9pt,font:if en{latin-serif}else{zh-serif},en:en,gap:0pt)
    })
  }
  let chinese-abstract={
    abs-row([摘要：],s("abstract"))
    if meta.keywords_list.len()>0{abs-row([关键词：],meta.keywords_list.join("；"))}
  }
  let english-abstract={
    abs-row([Abstract: ],s("abstract-en"),en:true)
    if meta.keywords_en_list.len()>0{abs-row([Keywords: ],meta.keywords_en_list.join("; "),en:true)}
  }
  chinese-abstract
  if has(g("classification")) or has(g("doc_type")) or has(g("article_no")){line-row([#if has(g("classification")){[中图分类号：#g("classification")　]}#if has(g("doc_type")){[文献标志码：#g("doc_type")　]}#if has(g("article_no")){[文章编号：#g("article_no")]}],fs:9pt)}
  if has(g("doi")){line-row([DOI编码：#g("doi")],fs:9pt)}
  english-byline
  english-abstract
  let body = slots.body
  let first = body.at("children", default: (body,)).find(x => x.func() == heading and x.depth == 1)
  let intro = first != none and first.body in ([引言], [前言], [绪论], [Introduction])
  let section-number(..args) = {
    let n = args.pos()
    if intro and n.first() == 1 and n.len() == 1 { [] }
    else { numbering("1.1.1.1", ..(if intro { (n.first() - 1,) + n.slice(1) } else { n })) }
  }
  set heading(numbering: section-number, supplement: [节])
  show heading.where(level:1): h => context {
    let n=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
    block(sticky:true,above:lead,below:lead,{
      set text(font:zh-serif,size:10.5pt,weight:"bold")
      set par(first-line-indent:0pt,justify:false)
      if n!=[]{[#n　]}
      h.body
    })
  }
  show heading.where(level:2):it=>context{
    set text(font:zh-kai,size:10.5pt,weight:"regular")
    [#if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()))}#h(1em)#it.body#h(2em)]
  }
  show heading.where(level:3):it=>context{
    set text(font:zh-serif,size:10.5pt,weight:"regular")
    [#if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()))}#h(1em)#it.body#h(2em)]
  }
  show heading.where(level:4):it=>context{
    set text(font:zh-serif,size:10.5pt,weight:"regular")
    [#if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()))}#h(1em)#it.body#h(2em)]
  }
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]), layout: p => {
    let caption = block(width: 100%, sticky: p.above, below: if p.above { 5pt } else { 0pt }, align(center, p.captions))
    if p.above { p.words; caption }
    p.body
    if not p.above {
      if p.note!=none{block(width:100%,above:4pt,align(left,text(size:9pt,p.note)))}
      v(4pt); caption
    }
    if p.above and p.note!=none {block(width:100%,above:4pt,align(left,text(size:9pt,p.note)))}
    p.footnotes
  })
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: 5pt, below: 5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 10.5pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  oni-run-in-headings(body,levels:(2,3,4))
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
    oni-run-in-headings(app,levels:(2,3,4))
  }
  if named and has(s("acknowledgements")) { field([致谢：], s("acknowledgements")) }
  if named { field([利益冲突：], g("conflict")); field([作者贡献：], g("contributions")) }
  let bib = s("bibliography")
  if has(bib) {
    block(sticky: true, above: lead, below: lead, text(font: zh-strong, size: 12pt, weight: "bold")[参考文献])
    render-bib(bib, size: 10.5pt, leading: 5.1pt, entry-spacing: 5.1pt, hanging-indent: 18pt)
  }
}
