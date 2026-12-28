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
  let frame = (paper: "a4", margin: (x: 25mm, y: 25mm), numbering: "1", number-align: center + bottom)
  set page(..frame, columns: if has(s("body")) { 2 } else { 1 })
  set columns(gutter: 6mm)
  let lead = 5.5pt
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
  let field(tag, value, en: false, sticky: false) = if has(value) {
    line-row([#strong(tag)#value],fs:9pt,font:if en{latin-serif}else{zh-serif},en:en,sticky:sticky)
  }
  let notes=if named{
    (if has(g("received")){[收稿日期：#g("received")]},if has(g("funding")){[基金项目：#g("funding")]},if has(g("author_bio")){[作者简介：#g("author_bio")]},if has(g("correspondence")){[通信作者：#g("correspondence")]}else if has(g("corresponding_name"))or has(g("correspondence_en")){[通信作者：#g("corresponding_name") #g("correspondence_en")]},if has(g("received")){[Received: #g("received")]},if has(g("funding_en")){[Foundation items: #g("funding_en")]},if has(g("author_bio_en")){[Author brief: #g("author_bio_en")]},if has(g("correspondence_info_en")){[Corresponding author: #g("correspondence_info_en")]}).filter(has)
  }else{()}
  let note-block() = block(width: 100%, {
    set text(font: zh-serif, size: 8pt, top-edge: 8pt, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
    line(length: 50%, stroke: .5pt)
    for n in notes { n; parbreak() }
  })
  let english-byline = {
    line-row(g("title_en"), fs: 14pt, font: latin-serif, en: true, weight: "bold", edge: center, gap: 7pt)
    line-row(byline(en:true),fs:10.5pt,font:latin-serif, en: true, edge: center)
    if has(addresses(en: true)) { line-row([(#addresses(en:true))],fs:8pt,font:latin-serif, en: true, edge: center) }
  }
  let chinese-abstract = {
    field([摘要：], s("abstract"))
    if meta.keywords_list.len() > 0 { field([关键词：], meta.keywords_list.join("；")) }
  }
  let english-abstract={
    if has(s("abstract-en")) or meta.keywords_en_list.len()>0{
      line-row([
        #if has(s("abstract-en")){[#strong[Abstract: ]#s("abstract-en")]}
        #if meta.keywords_en_list.len()>0{
          if has(s("abstract-en")){linebreak()}
          [#strong[Keywords: ]#meta.keywords_en_list.join("; ")]
        }
      ],fs:9pt,font:latin-serif,en:true)
    }
  }
  let chinese-front()={
    if has(g("doi")){line-row([DOI：#g("doi")],font:latin-serif,fs:9pt)}
    line-row(meta.title,fs:18pt,font:zh-strong,weight:"bold",edge:center,gap:10pt)
    line-row(byline(),fs:11pt,font:zh-kai,edge:center)
    if has(addresses()){line-row([（#addresses()）],fs:8pt,edge:center)}
    if has(s("abstract")){line-row([#strong[摘要：]#s("abstract")],fs:10pt)}
    if meta.keywords_list.len()>0{line-row([#strong[关键词：]#meta.keywords_list.join("；")],fs:10pt)}
    let codes=(if has(g("classification")){[中图分类号：#g("classification")]},if has(g("doc_type")){[文献标志码：#g("doc_type")]},if has(g("article_no")){[文章编号：#g("article_no")]}).filter(has)
    if codes.len()>0{line-row(codes.join([　]),fs:8pt)}
    english-byline
    english-abstract
  }
  let body = slots.body
  let first = body.at("children", default: (body,)).find(x => x.func() == heading and x.depth == 1)
  let intro = first != none and first.body in ([引言], [前言], [绪论], [Introduction])
  let section-number(..args) = {
    let n = args.pos()
    if intro and n.first()==1 and n.len()==1 { [] } else { numbering("1.1.1.1",..(if intro{(n.first() - 1,)+n.slice(1)}else{n})) }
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
  context{
    if not has(body){
      chinese-front()
      if notes.len()>0{place(bottom,float:true,note-block())}
    }else{
      let fh=measure(block(width:100%,chinese-front()),width:160mm).height
      let nh=if notes.len()>0{measure(note-block(),width:77mm).height}else{0pt}
      if fh+nh+65pt>240mm{
        set page(..frame,columns:1)
        if notes.len()>0{place(bottom,float:true,clearance:5pt,note-block())}
        chinese-front()
        set page(..frame,columns:2)
      }else{
        place(top,scope:"parent",float:true,clearance:6pt,block(width:100%,chinese-front()))
        if notes.len()>0{place(bottom,float:true,clearance:5pt,note-block())}
      }
      body
    }
  }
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
  if has(bib) {
    block(sticky: true, above: lead, below: lead, text(font: zh-strong, size: 12pt, weight: "bold")[参考文献])
    render-bib(bib,size:8pt,leading:4.5pt,entry-spacing:4.5pt,hanging-indent:16pt)
  }
}
