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
  let frame = (paper: "a4", margin: (x:19mm,y:25mm), numbering: "1", number-align: center + bottom)
  set page(..frame, columns: if has(s("body")) { 2 } else { 1 })
  set columns(gutter: 6mm)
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
  let front()={
    line-row(meta.title,fs:16pt,font:zh-serif,weight:"bold",edge:left,gap:9pt)
    line-row(byline(),fs:9pt,font:zh-fangsong,edge:left)
    line-row(addresses(),fs:9pt,font:zh-fangsong,edge:left)
    if named{
      if has(g("correspondence")){line-row([通信作者：#g("correspondence")],fs:9pt,font:zh-fangsong)}
      else if has(g("corresponding_name")) or has(g("correspondence_en")){line-row([通信作者：#g("corresponding_name") #g("correspondence_en")],fs:9pt,font:zh-fangsong)}
      if has(g("funding")){line-row([基金项目：#g("funding")],fs:9pt,font:zh-fangsong)}
      if has(g("author_bio")){line-row([作者简介：#g("author_bio")],fs:9pt,font:zh-fangsong)}
    }
    {
      if has(s("abstract")){line-row([#strong[【摘要】]#s("abstract")],fs:9pt)}
      if meta.keywords_list.len()>0{line-row([#strong[【关键词】]#meta.keywords_list.join("；")],fs:9pt)}
    }
    line-row((if has(g("classification")){[中图分类号：#g("classification")]},if has(g("doc_type")){[文献标志码：#g("doc_type")]},if has(g("doi")){[DOI：#g("doi")]}).filter(has).join([　]),fs:9pt)
    if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
      line(length:100%,stroke:.5pt)
      line-row(g("title_en"),fs:14pt,font:latin-serif,en:true,weight:"bold",edge:left)
      line-row(byline(en:true),fs:9pt,font:latin-serif,en:true,edge:left)
      line-row(addresses(en:true),fs:9pt,font:latin-serif,en:true,edge:left)
      {
        if has(s("abstract-en")){line-row([#strong[Abstract: ]#s("abstract-en")],fs:9pt,font:latin-serif,en:true)}
        if meta.keywords_en_list.len()>0{line-row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],fs:9pt,font:latin-serif,en:true)}
      }
      line(length:100%,stroke:.5pt)
    }
  }
  let body = slots.body
  let first = body.at("children", default: (body,)).find(x => x.func() == heading and x.depth == 1)
  let intro = first != none and first.body in ([引言], [前言], [绪论], [Introduction])
  let section-number(..args) = {
    let n = args.pos()
    if intro and n.first() == 1 and n.len() == 1 { [] }
    else { numbering("1.1.1.1", ..(if intro { (n.first() - 1,) + n.slice(1) } else { n })) }
  }
  set heading(numbering: section-number, supplement: [节])
  show heading: h => context {
    if not (intro and h.depth == 1 and h.body == first.body) {
      let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
      block(sticky: true, above: lead, below: lead, {
        set text(font: zh-strong, size: if h.depth == 1 { 12pt } else { 10.5pt })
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
  show figure.caption: set text(font: zh-serif, size: 9pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  context {
    if not has(body){front()}
    else{
      let fh=measure(block(width:100%,front()),width:172mm).height
      if fh+55pt>247mm{
        set page(..frame,columns:1)
        front()
        set page(..frame,columns:2)
      }else{
        place(top,scope:"parent",float:true,clearance:6pt,block(width:100%,front()))
      }
      body
    }
  }
  let render-appendix(doc) = {
    counter(heading).update(0)
    set heading(supplement: [附录], numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      content
    }
    if cuts.len() == 0 {
      heading(numbering: none)[附录 A]
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        let stop = cuts.at(i + 1, default: nodes.len())
        nodes.at(start)
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
      }
    }
  }
  if has(s("appendix")) { render-appendix(s("appendix")) }
  field([伦理声明：],g("ethics"))
  field([AI使用声明：],g("ai_statement"))
  if named and has(s("acknowledgements")) { field([致谢：], s("acknowledgements")) }
  if named { field([利益冲突：], g("conflict")); field([作者贡献：], g("contributions")) }
  let bib = s("bibliography")
  if has(bib){
    block(sticky:true,above:lead,below:lead,text(font:zh-strong,size:10.5pt,weight:"bold")[参考文献])
    render-bib(bib,size:9pt,leading:4.5pt,entry-spacing:4.5pt,hanging-indent:18pt)
  }
}
