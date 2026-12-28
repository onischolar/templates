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
      [#a.at(key)#if names.len() > 1 and ids.len() > 0 { super(ids.join(",")) }#if has(g("corresponding_name")) and a.name == g("corresponding_name") { super("*") }]
    }).join(if en { [, ] } else { [，] })
  }
  let addresses(en: false) = names.enumerate().map(((i, n)) => {
    let match = all-units.find(u => u.name == n and has(u.at("name_en", default: "")))
    let val = if en { if match != none { match.name_en } } else { n }
    if has(val) { [#if names.len() > 1 { [#(i + 1). ] }#val] }
  }).filter(has).join(if en { [; ] } else { [；] })
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper:"a4",margin:(x:20mm,top:30mm,bottom:24mm),numbering:none,header-ascent:15pt,header:context{
    set text(font:zh-serif,size:9pt)
    set par(first-line-indent:0pt)
    if here().page()==1 {
      align(center,[水动力学研究与进展（A 辑）\ CHINESE JOURNAL OF HYDRODYNAMICS])
    } else {
      let n=counter(page).get().first()
      grid(columns:(1fr,auto,1fr),align:(left,center,right),if calc.odd(n){[]}else{str(n)},[水动力学研究与进展（A 辑）],if calc.odd(n){str(n)}else{[]})
    }
    v(2pt)
    line(length:100%,stroke:.5pt)
  })
  let lead = 6.5pt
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
  let notes=if named{
    (if has(g("received")) or has(g("revised")){[#if has(g("received")){[收稿日期：#g("received")]} #if has(g("revised")) { [修改稿收到日期：#g("revised")] }]},if has(g("funding")){[基金项目：#g("funding")]},if has(g("author_bio")){[作者简介：#g("author_bio")]}).filter(has)
  }else{()}
  if has(g("doi")){line-row([DOI：#g("doi")],fs:9pt,edge:left,gap:10pt)}
  line-row([#meta.title#if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()))}],fs:22pt,font:zh-strong,edge:center,gap:10pt)
  if notes.len()>0{counter(footnote).update(0)}
  line-row(byline(),fs:14pt,font:zh-kai,edge:center,gap:3pt)
  if has(addresses()){
    line-row([（#addresses()#if named and has(g("correspondence_en")){[；E-mail: #g("correspondence_en")]}）],fs:9pt,edge:center,gap:9pt)
  }else if named and has(g("correspondence_en")){
    line-row([E-mail: #g("correspondence_en")],fs:9pt,edge:center,gap:9pt)
  }
  let english-byline={
    line-row(g("title_en"),fs:15pt,font:latin-serif,weight:"bold",en:true,edge:center,gap:8pt)
    line-row(byline(en:true),fs:12pt,font:latin-serif,en:true,edge:center,gap:4pt)
    if has(addresses(en:true)){line-row([(#addresses(en:true))],fs:9pt,font:latin-serif,en:true,edge:center,gap:8pt)}
  }
  let chinese-abstract={
    if has(s("abstract")){line-row([#text(font:zh-strong)[摘　要：]#s("abstract")],fs:9pt,font:zh-fangsong,gap:4pt)}
    if meta.keywords_list.len()>0{line-row([#text(font:zh-strong)[关　键　词：]#meta.keywords_list.join("；")],fs:9pt,font:zh-fangsong,gap:3pt)}
    if has(g("classification")) or has(g("document_code")){
      block(width:100%,below:5pt,{
        set text(font:zh-serif,size:9pt)
        set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
        grid(columns:(1fr,1fr),align:left,[#if has(g("classification")){[#strong[中图分类号：]#g("classification")]}],[#if has(g("document_code")){[#strong[文献标志码：]#g("document_code")]}])
      })
    }
  }
  let english-abstract={
    if has(s("abstract-en")){line-row([#text(font:latin-sans,weight:"bold")[Abstract: ]#s("abstract-en")],fs:9pt,font:latin-serif,en:true,gap:4pt)}
    if meta.keywords_en_list.len()>0{line-row([#text(font:latin-sans,weight:"bold")[Key words: ]#meta.keywords_en_list.join("; ")],fs:9pt,font:latin-serif,en:true,gap:4pt)}
  }
  chinese-abstract
  english-byline
  english-abstract
  if has(slots.body) or has(s("appendix")) or has(s("bibliography")) or has(s("bib_manual")){
    set page(columns:2)
    set columns(gutter:21pt)
  let body=slots.body
  let first=body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)
  let intro=first!=none and first.body in ([引言],[前言],[绪论],[Introduction])
  let section-number(..args)={
    let n=args.pos()
    numbering("1.1.1.1",..(if intro{(n.first()-1,)+n.slice(1)}else{n}))
  }
  set heading(numbering:section-number,supplement:[节])
  show heading:h=>context{
    let n=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
    block(sticky:true,width:100%,above:lead,below:lead,{
      set text(font:if h.depth==1{zh-serif}else{zh-sans},size:if h.depth==1{14pt}else{10.5pt})
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      [#n #h.body]
    })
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
  show figure.caption: set text(font: zh-serif, size: 9pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  show table.cell: set text(size:9pt)
  show table.cell: set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering: "(1)", number-align: right)
  body
  if has(s("appendix")) { render-appendix(s("appendix")) }
  if named and has(s("acknowledgements")) { field([致谢：], s("acknowledgements")) }
  if named { field([利益冲突：], g("conflict")); field([作者贡献：], g("contributions")) }
  let bib = s("bibliography")
  let manual = s("bib_manual")
  if has(bib) or has(manual) {
    block(sticky: true, above: lead, below: lead, text(font: zh-strong, size: 12pt, weight: "bold")[参考文献])
    render-bib(bib, size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt, hanging-indent: 18pt)
  }
  }
}
