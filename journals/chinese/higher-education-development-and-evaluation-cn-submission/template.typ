#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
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
  let lead = 6.5pt
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 7pt, gap: 4pt)
  show footnote.entry: set text(font: zh-serif, size: 7.5pt)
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
  line-row([#meta.title#if notes.len() > 0 { footnote(numbering: _ => [], notes.join(linebreak())) }], fs: 22pt, font: zh-serif, weight: "regular", edge: center, gap: 17pt)
  if notes.len() > 0 { counter(footnote).update(0) }
  line-row(g("subtitle"),fs:14pt,font:zh-fangsong,edge:center,gap:8pt)
  line-row(byline(), fs:14pt,font:zh-kai, edge: center)
  if has(addresses()) { line-row([（#addresses()）], fs: 10.5pt, edge: center,gap:17pt) }
  let english-byline = {
    line-row(g("title_en"), fs: 12pt, font: latin-serif, en: true, weight: "bold", edge: left, gap: 7pt)
    line-row(byline(en: true), font: latin-serif, en: true, edge: left)
    if has(addresses(en: true)) { line-row([(#addresses(en: true))], font: latin-serif, en: true, edge: left) }
  }
  let chinese-abstract = {
    if has(s("abstract")){line-row([#text(font:zh-strong)[摘 要：]#s("abstract")],font:zh-kai)}
    if meta.keywords_list.len() > 0 { line-row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],font:zh-kai) }
  }
  let english-abstract = {
    field([Abstract: ], s("abstract-en"), en: true)
    if meta.keywords_en_list.len() > 0 { field([Keywords: ], meta.keywords_en_list.join("; "), en: true) }
  }
  chinese-abstract
  line-row((if has(g("classification")){[中图分类号：#g("classification")]},if has(g("doc_type")){[文献标志码：#g("doc_type")]},if has(g("article_number")){[文章编号：#g("article_number")]}).filter(has).join([　]),gap:4pt)
  if has(s("body")){v(10pt)}
  let body=slots.body
  let first=body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)
  let intro=first!=none and first.body in ([引言],[前言],[绪论],[Introduction])
  let section-number(..args)={
    let n=args.pos()
    if n.len()==1 { numbering("一、",n.last() - if intro{1}else{0}) }
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else{numbering("（1）",n.last())}
  }
  set heading(numbering:section-number,supplement:[节])
  show heading:h=>context {
    if not (intro and h.depth==1 and h.body==first.body){
      let unnumbered=h.depth==1 and h.body in ([结语],[结论],[结束语])
      let n=if h.numbering==none or unnumbered {[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
      block(width:100%,sticky:true,above:if h.depth<=2{17pt}else{lead},below:if h.depth<=2{17pt}else{lead},{
        set text(font:if h.depth==1{zh-fangsong}else{zh-kai},size:if h.depth<=2{14pt}else{10.5pt})
        set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
        align(if h.depth==1{center}else{left},[#n#h.body])
      })
    }
  }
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
  body
  if has(s("appendix")) { render-appendix(s("appendix")) }
  if named and has(s("acknowledgements")) { field([致谢：], s("acknowledgements")) }
  if named { field([利益冲突：], g("conflict")); field([作者贡献：], g("contributions")) }
  let bib = s("bibliography")
  if has(bib) {
    block(sticky: true, above: lead, below: lead, text(font: zh-strong, size: 10.5pt, weight: "bold")[参考文献])
    render-bib(bib, size: 10.5pt, leading: 6.5pt, entry-spacing: 6.5pt, hanging-indent: 18pt)
  }
  if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 {
    block(width:100%,sticky:true,above:17pt,below:10pt,align(center,text(font:latin-serif,lang:"en",size:16pt)[ABSTRACT]))
    english-byline
    english-abstract
  }
}
