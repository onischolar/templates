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
  let frame=(width:190mm,height:273mm,margin:(x:10mm,top:30mm,bottom:10mm),numbering:"1",number-align:center+bottom)
  set page(..frame, columns: if has(s("body")) { 2 } else { 1 })
  set columns(gutter:21.2pt)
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
  let brief=g("article_type")=="brief"
  let notes = if named {
    (if has(g("received")) { [收稿日期：#g("received")] }, if has(g("revised")) { [修订日期：#g("revised")] }, if has(g("funding")) { [基金项目：#g("funding")] }, if has(g("author_bio")) { [作者简介：#g("author_bio")] }, if has(g("correspondence")) { [通讯作者：#g("correspondence")] } else if has(g("corresponding_name")) or has(g("correspondence_en")) { [通讯作者：#g("corresponding_name") #g("correspondence_en")] }).filter(has)
  } else { () }
  let notes=notes+(if brief{(if has(g("classification")){[中图分类号：#g("classification")]},if has(g("document_code")){[文献标志码：#g("document_code")]},if has(g("article_number")){[文章编号：#g("article_number")]},if has(g("doi")){[DOI：#g("doi")]}).filter(has)}else{()})
  let note-block() = block(width: 100%, {
    set text(font: zh-serif, size: 8pt, top-edge: 8pt, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
    line(length: 50%, stroke: .5pt)
    for n in notes { n; parbreak() }
  })
  let cn-byline()={
    line-row(byline(),fs:14pt,font:zh-fangsong,edge:center)
    if has(addresses()){line-row([（#addresses()）],fs:10.5pt,font:zh-kai,edge:center)}
  }
  let en-title()={line-row(g("title_en"),fs:14pt,font:latin-serif,en:true,weight:"bold",edge:center)}
  let en-byline()={
    line-row(byline(en:true),fs:10.5pt,font:latin-serif,en:true,edge:center)
    if has(addresses(en:true)){line-row([(#addresses(en:true))],fs:7.5pt,font:latin-serif,en:true,edge:center)}
  }
  let codes()={
    line-row((if has(g("classification")){[中图分类号：#g("classification")]},if has(g("document_code")){[文献标识码：#g("document_code")]},if has(g("article_number")){[文章编号：#g("article_number")]},if has(g("doi")){[DOI：#g("doi")]}).filter(has).join([　]),fs:9pt)
  }
  let front()={
    line-row(meta.title,fs:22pt,font:zh-strong,weight:"bold",edge:center,gap:9pt)
    if brief{en-title();cn-byline();en-byline()}
    else{
      cn-byline()
      if has(s("abstract")){line-row([#strong[【摘 要】]#s("abstract")],fs:10.5pt,font:zh-kai,gap:5pt)}
      if meta.keywords_list.len()>0{line-row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],fs:9pt)}
      codes()
      en-title()
      en-byline()
      if has(s("abstract-en")){line-row([#strong[【Abstract】 ]#s("abstract-en")],fs:10.5pt,font:latin-serif,en:true,gap:5pt)}
      if meta.keywords_en_list.len()>0{line-row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],fs:9pt,font:latin-serif,en:true)}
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
    if not has(body) {
      front()
      if notes.len() > 0 { place(bottom, float: true, clearance: 5pt, note-block()) }
    } else {
      let fh = measure(block(width: 100%, front()), width:481.95pt).height
      let nh = if notes.len() > 0 { measure(note-block(), width:230.4pt).height } else { 0pt }
      if fh + nh + 55pt > 620pt {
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
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if has(s("appendix")) {render-appendix(s("appendix"), bare:{heading(numbering: none)[附录]})}
  if named and has(s("acknowledgements")) { field([致谢：], s("acknowledgements")) }
  if named { field([利益冲突：], g("conflict")); field([作者贡献：], g("contributions")) }
  if brief{
    if meta.keywords_list.len()>0{line-row([#strong[关键词：]#meta.keywords_list.join("；")],fs:9pt)}
    if meta.keywords_en_list.len()>0{line-row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],fs:9pt,font:latin-serif,en:true)}
  }
  field([伦理声明：],g("ethics"))
  let bib = s("bibliography")
  if has(bib){
    block(width:100%,sticky:true,above:lead,below:lead,align(center,text(font:zh-strong,size:10.5pt)[\[参 考 文 献\]]))
    render-bib(bib,size:9pt,leading:4.5pt,entry-spacing:4.5pt,hanging-indent:18pt)
  }
}
