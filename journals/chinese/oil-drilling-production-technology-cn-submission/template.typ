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
  }).filter(has).join(linebreak())
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(width:592.5pt,height:793.7pt,margin:56.7pt,header:context {
    if counter(page).get().first()>1 {
      set text(font:zh-serif,size:9pt)
      align(right,[石油钻采工艺])
      line(length:100%,stroke:0.4pt)
    }
  },footer:context align(center,text(font:latin-serif,size:10.5pt)[#counter(page).display("1") / #counter(page).final().first()]))
  let lead = 6pt
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 24pt, all: true), leading: lead, spacing: lead, justify: true)
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 7pt, gap: 4pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt)
  set par.line(numbering:n=>if calc.rem(n,5)==0{text(font:latin-serif,size:8pt,str(n))},numbering-scope:"document",number-margin:left,number-align:right,number-clearance:8pt)
  show figure: set par.line(numbering:none)
  show table: set par.line(numbering:none)
  show figure.caption: set par.line(numbering:none)
  show footnote.entry: set par.line(numbering:none)
  let line-row(value, fs: 12pt, font: zh-serif, en: false, weight: "regular", edge: left, gap: 5pt) = if has(value) {
    block(width: 100%, below: gap, {
      set text(font: font, size: fs, lang: if en { "en" } else { "zh" }, weight: weight)
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: edge == left)
      align(edge, value)
    })
  }
  let field(tag, value, en: false) = if has(value) {
    line-row([#strong(tag)#value], fs:if en{9pt}else{10.5pt},font: if en { latin-serif } else { zh-serif }, en: en)
  }
  if has(g("innovation")) {
    line-row([#text(fill:red,weight:"bold")[创新点：]#g("innovation")],fs:15pt,gap:12pt)
  }
  line-row(meta.title,fs:22pt,font:zh-strong,weight:"bold",edge:center,gap:12pt)
  line-row(byline(),font:zh-kai,fs:12pt,edge:center,gap:6pt)
  if has(addresses()) {line-row(addresses(),fs:9pt,edge:center)}
  if named {
    if has(g("funding")){line-row([#strong[基金项目：]#g("funding")],fs:10.5pt)}
    if has(g("author_bio")){line-row([#strong[第一作者：]#g("author_bio")],fs:9pt)}
    if has(g("correspondence")){line-row([#strong[通信作者：]#g("correspondence")],fs:9pt)}
    else if has(g("corresponding_name")) or has(g("correspondence_en")){line-row([#strong[通信作者：]#g("corresponding_name") #g("correspondence_en")],fs:9pt)}
  }
  let english-byline = {
    line-row(g("title_en"), fs: 14pt, font: latin-serif, en: true, weight: "regular", edge: center, gap: 7pt)
    line-row(byline(en: true), font: latin-serif, en: true, edge: center, fs:10.5pt)
    if has(addresses(en: true)) { line-row(addresses(en: true), font: latin-serif, en: true, edge: center, fs:9pt) }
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
  if has(g("classification")) or has(g("document_code")){
    line-row([#if has(g("classification")){[#strong[中图分类号：]#g("classification")]}#if has(g("document_code")){[　　#strong[文献标志码：]#g("document_code")]}],fs:9pt)
  }
  english-byline
  english-abstract
  let body = slots.body
  let first = body.at("children", default: (body,)).find(x => x.func() == heading and x.depth == 1)
  let intro = first != none and (first.body in ([引言], [前言], [绪论], [Introduction], [引言 / Introduction], [引言 Introduction]) or first.body.at("text",default:"").starts-with("引言"))
  let section-number(..args) = {
    let n = args.pos()
    if intro and n.first() == 1 and n.len() == 1 { [0] }
    else { numbering("1.1.1.1", ..(if intro { (n.first() - 1,) + n.slice(1) } else { n })) }
  }
  set heading(numbering: section-number, supplement: [节])
  show heading: h => context {
    {
      let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
      block(sticky: true, above: lead, below: lead, {
        set text(font: zh-strong, size: if h.depth == 1 { 14pt } else { 12pt })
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
  let bib = s("bibliography")
  if has(bib) {
    block(sticky: true, above: lead, below: lead, text(font: zh-strong, size: 14pt, weight: "bold")[参考文献])
    render-bib(bib, size: 10.5pt, leading: 5.25pt, entry-spacing: 5.25pt, hanging-indent: 18pt)
  }
}
