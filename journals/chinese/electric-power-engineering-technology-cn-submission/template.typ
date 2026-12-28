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
  let frame = (paper: "a4", margin: (top:32mm,bottom:20mm,x:20mm), numbering:none, header:context{
    set text(font:zh-serif,size:8pt)
    set par(first-line-indent:0pt,leading:1pt)
    if counter(page).get().first()==1{
      grid(columns:(1fr,2fr,1fr),align:(left,center,right),
        [#if has(g("volume")){[第#g("volume")卷]} #if has(g("issue")){[第#g("issue")期]} \ #g("pubdate")],
        [电 力 工 程 技 术 \ #text(font:latin-serif)[Electric Power Engineering Technology]],[])
    }
    line(length:100%,stroke:.5pt)
  },footer:context{
    set text(font:latin-serif,size:10pt)
    let n=counter(page).get().first()
    align(if calc.odd(n){right}else{left},[—#n—])
  })
  set page(..frame, columns: if has(s("body")) { 2 } else { 1 })
  set columns(gutter: 7mm)
  let lead = 5.5pt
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
    line-row([#strong(tag)#value], fs:9pt, font: if en { latin-serif } else { zh-serif }, en: en)
  }
  let notes = if named {
    (if has(g("received")) { [收稿日期：#g("received")] }, if has(g("revised")) { [修回日期：#g("revised")] }, if has(g("funding")) { [基金项目：#g("funding")] }).filter(has)
  } else { () }
  let note-block() = block(width: 100%, {
    set text(font: zh-serif, size: 8pt, top-edge: 8pt, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
    line(length: 50%, stroke: .5pt)
    for n in notes { n; parbreak() }
  })
  let chinese-front()={
    line-row(meta.title,fs:18pt,font:zh-strong,weight:"bold",edge:center,gap:10pt)
    line-row(byline(),fs:14pt,font:zh-kai,edge:center)
    if has(addresses()){line-row([（#addresses()）],fs:10.5pt,edge:center)}
    if has(s("abstract")){line-row([#text(font:zh-strong,weight:"bold")[摘　要：]#s("abstract")],fs:9pt,font:zh-kai)}
    if meta.keywords_list.len()>0{line-row([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],fs:9pt,font:zh-kai)}
    if has(g("classification")){line-row([#strong[中图分类号：]#g("classification")],fs:9pt)}
  }
  let english-byline = {
    line-row(g("title_en"), fs: 12pt, font: latin-serif, en: true, weight: "bold", edge: center, gap: 7pt)
    line-row(byline(en: true), font: latin-serif, en: true, edge: center)
    if has(addresses(en: true)) { line-row([(#addresses(en: true))], font: latin-serif, en: true, edge: center) }
  }
  let english-abstract = {
    field([Abstract: ], s("abstract-en"), en: true)
    if meta.keywords_en_list.len() > 0 { field([Keywords: ], meta.keywords_en_list.join("; "), en: true) }
  }
  let body = slots.body
  let first = body.at("children", default: (body,)).find(x => x.func() == heading and x.depth == 1)
  let intro = first != none and first.body in ([引言], [前言], [绪论], [Introduction])
  let section-number(..args) = {
    let n = args.pos()
    numbering("1.1.1.1", ..(if intro { (n.first() - 1,) + n.slice(1) } else { n }))
  }
  set heading(numbering: section-number, supplement: [节])
  show heading: h => context {
    {
      let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
      block(sticky: true, above: lead, below: lead, {
        set text(font: if h.depth <= 2 { zh-strong } else { zh-serif }, size: if h.depth == 1 { 12pt } else { 10.5pt })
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
    if p.note != none { block(width: 100%, above: 4pt, align(left, text(size: 7.5pt, p.note))) }
    p.footnotes
  })
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: 5pt, below: 5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-strong, size: 9pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  show table.cell: set text(font:zh-serif,size:7.5pt)
  context {
    if not has(body){
      chinese-front()
      if notes.len()>0 { note-block() }
    } else {
      let fh=measure(block(width:100%,chinese-front()),width:170mm).height
      let nh=if notes.len()>0{measure(note-block(),width:82mm).height}else{0pt}
      if fh+nh+55pt>235mm{
        set page(..frame,columns:1)
        chinese-front()
        if notes.len()>0{note-block()}
        set page(..frame,columns:2)
      }else{
        place(top,scope:"parent",float:true,clearance:6pt,block(width:100%,chinese-front()))
        if notes.len()>0{place(bottom,float:true,clearance:5pt,note-block())}
      }
      body
    }
  }
  if has(s("appendix")) { render-appendix(s("appendix")) }
  if named and has(s("acknowledgements")) { field([致谢：], s("acknowledgements")) }
  if named { field([利益冲突：], g("conflict")); field([作者贡献：], g("contributions")) }
  let bib = s("bibliography")
  if has(bib) {
    block(sticky: true, above: lead, below: lead, text(font: zh-strong, size: 12pt, weight: "bold")[参考文献])
    render-bib(bib, size: 9pt, leading: 5pt, entry-spacing: 4.5pt, hanging-indent: 18pt)
  }
  if named {
    let bio=(if has(g("author_bio")){g("author_bio")},if has(g("correspondence")){[通信作者：#g("correspondence")]}else if has(g("corresponding_name"))or has(g("correspondence_en")){[通信作者：#g("corresponding_name") #g("correspondence_en")]}).filter(has)
    let photo=s("author-photo-1")
    if has(photo) or bio.len()>0{
      block(width:100%,sticky:true,above:lead,below:lead,text(font:zh-strong,size:9pt)[作者简介：])
      if has(photo){
        let raw={show figure.where(kind:image):it=>it.body;photo}
        let fitted=context{
          let natural=measure(raw)
          let factor=calc.min(22mm/natural.width,28mm/natural.height)
          scale(x:factor*100%,y:factor*100%,reflow:true,raw)
        }
        grid(columns:(22mm,1fr),gutter:5pt,align:left+top,fitted,{set text(font:zh-serif,size:9pt);set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false);bio.join(parbreak())})
      }else{
        for item in bio{line-row(item,fs:9pt)}
      }
    }
  }
  if has(g("title_en"))or has(s("abstract-en"))or meta.keywords_en_list.len()>0{
    let end={english-byline;english-abstract}
    context {
      if not has(body){end}
      else if measure(block(width:100%,end),width:170mm).height+20pt<=245mm{
        place(bottom,scope:"parent",float:true,clearance:lead,block(width:100%,end))
      }else{
        set page(..frame,columns:1)
        end
      }
    }
  }
}
