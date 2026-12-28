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
    }).join(if en { [, ] } else { [　] })
  }
  let addresses(en: false) = names.enumerate().map(((i, n)) => {
    let match = all-units.find(u => u.name == n and has(u.at("name_en", default: "")))
    let val = if en { if match != none { match.name_en } } else { n }
    if has(val) { [#if names.len() > 1 { [#(i + 1). ] }#val] }
  }).filter(has).join(if en { [; ] } else { [；] })
  set document(title: meta.title, author: authors.map(a => a.name))
  show footnote.entry: e => context {
    let f = query(<bisu-funding>).at(0, default: none)
    if f != none and e.note.location() == f.location() { e }
  }
  set page(paper: "a4", margin: (x:31.75mm, y:25.4mm), numbering: "1", number-align: center + bottom)
  let lead = 3.6pt
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 24pt, all: true), leading: lead, spacing: lead, justify: true)
  set footnote.entry(separator: [], clearance: 0pt, gap: 0pt)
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
  let funded = named and has(g("funding"))
  let fund-note() = if funded { [#footnote(numbering: _ => [], { v(7pt); line(length: 33%, stroke: 0.4pt); v(3pt); [［基金项目］ #g("funding")] }) <bisu-funding>] }
  line-row([#meta.title#fund-note()], fs: 18pt, font: zh-strong, weight: "bold", edge: center, gap: 8pt)
  if has(g("subtitle")) { line-row([——#g("subtitle")], fs: 14pt, edge: center) }
  if funded { counter(footnote).update(0) }
  line-row(byline(), fs: 12pt, font: zh-serif, edge: center)
  if has(addresses()) { line-row([（#addresses()）], fs: 10.5pt, edge: center) }
  let english-byline = {
    line-row(g("title_en"), fs: 14pt, font: latin-serif, en: true, weight: "bold", edge: center, gap: 7pt)
    line-row(byline(en: true), font: latin-serif, en: true, edge: center)
    if has(addresses(en: true)) { line-row([(#addresses(en: true))], font: latin-serif, en: true, edge: center) }
  }
  let chinese-abstract = {
    field([摘要：], s("abstract"))
    if meta.keywords_list.len() > 0 { field([关键词：], meta.keywords_list.join("；")) }
  }
  let english-abstract = {
    field([Abstract: ], s("abstract-en"), en: true)
    if meta.keywords_en_list.len() > 0 { field([Keywords: ], meta.keywords_en_list.join("; "), en: true) }
  }
  chinese-abstract
  if has(g("classification")) or has(g("doi")) {
    line-row([#if has(g("classification")) [［中图分类号］#g("classification")] #if has(g("doi")) [DOI：#g("doi")]], fs: 10.5pt)
  }
  if has(g("document_code")) or has(g("article_number")) {
    line-row([#if has(g("document_code")) [［文献标识码］#g("document_code")] #if has(g("article_number")) [［文章编号］#g("article_number")]], fs: 10.5pt)
  }
  let target(n) = label("bisu-note-" + str(n))
  set footnote(numbering: "①")
  show footnote: f => context {
    let n = counter(footnote).at(f.location()).first()
    super(link(target(n), numbering("①", n)))
  }
  let body = slots.body
  let first = body.at("children", default: (body,)).find(x => x.func() == heading and x.depth == 1)
  let intro = first != none and first.body in ([引言], [前言], [绪论], [Introduction])
  let h-num(..args) = {
    let n = args.pos()
    let top = n.first() - if intro { 1 } else { 0 }
    if n.len() == 1 { if top > 0 { numbering("一、", top) } }
    else if n.len() == 2 { numbering("1.", n.last()) }
    else if n.len() == 3 { numbering("（1）", n.last()) }
    else if n.len() == 4 { numbering("①", n.last()) }
    else if n.len() == 5 { numbering("a.", n.last()) }
    else { numbering("（a）", n.last()) }
  }
  set heading(numbering: h-num, supplement: [节])
  show heading: h => context {
    block(sticky: true, above: 12pt, below: 8pt, {
      set text(font: zh-strong, size: 12pt)
      set par(first-line-indent: 2em, leading: lead, spacing: lead)
      if h.numbering != none and h.body not in ([引言], [前言], [绪论], [结语], [结论]) {
        let n = numbering(h.numbering, ..counter(heading).at(h.location()))
        if has(n) { [#n　] }
      }
      h.body
    })
  }
  show: oni-figures.with(layout: p => {
    let caption = block(width: 100%, sticky: p.above, below: if p.above { 4pt } else { 0pt }, align(center, p.caption))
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
  if has(s("appendix")) { {
      let ap-content=s("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    } }
  if named and has(s("acknowledgements")) { field([致谢：], s("acknowledgements")) }
  if named { field([利益冲突：], g("conflict")); field([作者贡献：], g("contributions")) }
  context {
    let fund = query(<bisu-funding>).at(0, default: none)
    let items = query(footnote).filter(f => fund == none or f.location() != fund.location())
    if items.len() > 0 or has(s("notes")) {
      block(sticky: true, above: 8pt, below: 5pt, text(font: zh-strong)[注释：])
      for f in items {
        let n = counter(footnote).at(f.location()).first()
        block(width: 100%, {
          set text(size: 10.5pt)
          set par(first-line-indent: 0pt, hanging-indent: 2em, leading: 4.5pt, spacing: 4.5pt)
          [#numbering("①", n)#target(n) #f.body]
        })
      }
      if has(s("notes")) { s("notes") }
    }
  }
  let manual = s("bib_manual")
  let entries = slots.at("bib_entries", default: ())
  let sorted = entries.sorted(key: e => (if e.lang == "zh" { 1 } else { 0 }, e.at("order", default: e.index)))
  if sorted.len() > 0 or has(manual) {
    block(sticky: true, above: 10pt, below: 6pt, text(font: zh-strong)[参考文献：])
    if has(manual) { render-bib(manual, size: 10.5pt, leading: 4.5pt, hanging-indent: 2em) }
    if slots.at("bib_entries",default:()).any(e=>e.label!=none){
      render-bib(oni-bib-default(mode: "hanging",entries:slots.bib_entries), size: 10.5pt, leading: 4.5pt, hanging-indent: 2em)
    }else{
      if sorted.len() > 0 {
        let numbered = sorted.enumerate().map(((i,e)) => e + (label: [［#(i+1)］],))
        render-bib(oni-bib-default(mode: "hanging", entries: numbered), size: 10.5pt, leading: 4.5pt, hanging-indent: 2em)
      }
    }
  }
  if named {
    field([作者信息：], g("author_bio"))
    field([通信作者：], g("correspondence"))
    field([通信地址：], g("contact_address"))
    field([联系手机：], g("telephone"))
    field([微信号：], g("wechat"))
  }
  english-byline
  english-abstract
}
