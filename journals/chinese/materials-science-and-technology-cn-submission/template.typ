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
  let frame = (paper: "a4", margin: (x:20mm,top:25mm,bottom:22mm), numbering: "1", number-align: center + bottom)
  set page(..frame, columns: if has(s("body")) { 2 } else { 1 })
  set columns(gutter: 21.2pt)
  let lead = 5.05pt
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 17.85pt, all: true), leading: lead, spacing: lead, justify: true)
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
    (if has(g("received")) { [收稿日期：#g("received")] }, if has(g("funding")) { [基金项目：#g("funding")] }, if has(g("author_bio")) { [作者简介：#g("author_bio")] }, if has(g("correspondence")) { [通信作者：#g("correspondence")] } else if has(g("corresponding_name")) or has(g("correspondence_en")) { [通信作者：#g("corresponding_name") #g("correspondence_en")] }).filter(has)
  } else { () }
  let note-block() = block(width: 100%, {
    set text(font: zh-serif, size: 8pt, top-edge: 8pt, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
    line(length: 50%, stroke: .5pt)
    for n in notes { n; parbreak() }
  })
  let front()={
    align(center,{text(font:zh-serif,size:12pt)[材料科学与工艺];linebreak();text(font:latin-serif,size:8pt)[Materials Science and Technology]})
    if has(g("doi")){line-row([DOI：#g("doi")],fs:9pt,gap:8pt)}
    line-row(meta.title,fs:18pt,font:zh-strong,edge:center,gap:7.75pt)
    line-row(byline(),fs:12pt,font:zh-serif,edge:center)
    if has(addresses()){line-row([（#addresses()）],fs:9pt,font:zh-kai,edge:center,gap:6pt)}
    if has(s("abstract")){line-row([#strong[摘 要：]#s("abstract")],fs:9pt,gap:3pt)}
    if meta.keywords_list.len()>0{line-row([#strong[关键词：]#meta.keywords_list.join("；")],fs:9pt,gap:3pt)}
    line-row((if has(g("classification")){[中图分类号：#g("classification")]},if has(g("doc_type")){[文献标志码：#g("doc_type")]}).filter(has).join([　]),fs:9pt,gap:4pt)
    line-row(g("title_en"),fs:15pt,font:latin-serif,en:true,weight:"bold",edge:center)
    line-row(byline(en:true),fs:12pt,font:latin-serif,en:true,edge:center)
    if has(addresses(en:true)){line-row([(#addresses(en:true))],fs:9pt,font:latin-serif,en:true,edge:center)}
    if has(s("abstract-en")){line-row([#strong[Abstract: ]#s("abstract-en")],fs:9pt,font:latin-serif,en:true,gap:3pt)}
    if meta.keywords_en_list.len()>0{line-row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],fs:9pt,font:latin-serif,en:true)}
  }
  let body = slots.body
  let first = body.at("children", default: (body,)).find(x => x.func() == heading and x.depth == 1)
  let intro = first != none and first.body in ([引言], [前言], [绪论], [Introduction])
  let section-number(..args) = {
    let n = args.pos()
    if intro and n.first() == 1 and n.len() == 1 { [] }
    else if n.len()==3 { numbering("1)",n.last()) }
    else if n.len()>=4 { numbering("a)",n.last()) }
    else { numbering("1.1", ..(if intro { (n.first() - 1,) + n.slice(1) } else { n })) }
  }
  set heading(numbering: section-number, supplement: [节])
  show heading: h => context {
    if not (intro and h.depth == 1 and h.body == first.body) {
      let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
      block(sticky: true, above: lead, below: lead, {
        set text(font: if h.depth==1 {zh-fangsong} else if h.depth==3 {zh-kai} else {zh-strong}, size: if h.depth == 1 { 14pt } else { 10.5pt },weight:if h.depth==1{"bold"}else{"regular"})
        set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
        if n != [] { [#n　] }
        h.body
      })
    }
  }
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]), layout: p => {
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
  show figure.caption: set text(font: zh-strong, size: 9pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  context {
    if not has(body) {
      front()
      if notes.len() > 0 { place(bottom, float: true, clearance: 5pt, note-block()) }
    } else {
      let fh = measure(block(width: 100%, front()), width: 170mm).height
      let nh = if notes.len() > 0 { measure(note-block(), width: 81mm).height } else { 0pt }
      if fh + nh + 55pt > 250mm {
        set page(..frame, columns: 1)
        front()
        if notes.len() > 0 { note-block() }
        set page(..frame, columns: 2)
      } else {
        place(top, scope: "parent", float: true, clearance: 6pt, block(width: 100%, front()))
        if notes.len() > 0 { place(bottom, float: true, clearance: 5pt, note-block()) }
      }
      body
    }
  }
  if has(s("appendix")) { render-appendix(s("appendix")) }
  if named and has(s("acknowledgements")) { field([致谢：], s("acknowledgements")) }
  if named { field([利益冲突：], g("conflict")); field([作者贡献：], g("contributions")) }
  let bib = s("bibliography")
  if has(bib){
    block(width:100%,sticky:true,above:lead,below:lead,text(font:zh-strong,size:12pt,weight:"bold")[参考文献])
    render-bib(bib,size:9pt,leading:4.5pt,entry-spacing:4.5pt,hanging-indent:18pt)
  }
}
