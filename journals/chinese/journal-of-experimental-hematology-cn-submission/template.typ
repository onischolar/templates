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
  set page(paper: "a4", margin: 25mm, numbering: "1", number-align: center + bottom)
  let lead = 5.25pt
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
  line-row([#meta.title#if notes.len() > 0 { footnote(numbering: _ => [], notes.join(linebreak())) }], fs: 18pt, font: zh-strong, weight: "bold", edge: center, gap: 8pt)
  if notes.len() > 0 { counter(footnote).update(0) }
  line-row(byline(), font: zh-serif, edge: center)
  if has(addresses()) { line-row([（#addresses()）], fs: 10.5pt, edge: center) }
  let english-byline = {
    line-row(g("title_en"), fs: 14pt, font: latin-serif, en: true, weight: "bold", edge: center, gap: 7pt)
    line-row(byline(en: true), font: latin-serif, en: true, edge: center)
    if has(addresses(en: true)) { line-row([(#addresses(en: true))], font: latin-serif, en: true, edge: center) }
  }
  let abstract-content(en: false) = {
    let labels = if en { ("Objective", "Methods", "Results", "Conclusion") } else { ("目的", "方法", "结果", "结论") }
    let keys = ("objective", "methods", "results", "conclusions")
    let prefix = if en { "abstract-en-" } else { "abstract-" }
    let raw = s(if en { "abstract-en" } else { "abstract" })
    let sections = keys.zip(labels).map(((k,l)) => {
      if has(s(prefix + k)) { [#strong(l) #s(prefix + k)] }
    }).filter(has)
    if has(raw) { raw }
    if sections.len() > 0 { if has(raw) { parbreak() }; sections.join(parbreak()) }
  }
  let chinese-abstract = {
    field([摘要：], abstract-content())
    if meta.keywords_list.len() > 0 { field([关键词：], meta.keywords_list.join("；")) }
  }
  let english-abstract = {
    field([Abstract: ], abstract-content(en:true), en: true)
    if meta.keywords_en_list.len() > 0 { field([Key words: ], meta.keywords_en_list.join("; "), en: true) }
  }
  chinese-abstract
  field([中图分类号：],g("classification"))
  field([文献标志码：],g("doc_type"))
  field([DOI：],g("doi"))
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
  show heading: h => context {
    {
      let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
      block(sticky: true, above: lead, below: lead, {
        set text(font: zh-strong, size: if h.depth == 1 { 12pt } else { 10.5pt })
        set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
        if n != [] { [#n　] }
        h.body
      })
    }
  }
  let complete=g("document_part")!="submission"
  show: oni-figures.with(layout:p=>{
    let en-title=if has(p.translated){p.translated}else{p.title}
    let en-number={
      show regex("图"): _=>[Fig.]
      show regex("表"): _=>[Table]
      p.number
    }
    let cap=block(width:100%,sticky:p.above,below:if p.above{5pt}else{0pt},{
      if complete and has(p.translated) and has(p.title){
        block(width:100%,sticky:true,align(center,text(font:zh-serif,size:9pt)[#p.number　#p.title]))
      }
      if has(en-title){
        block(width:100%,sticky:p.above,align(center,text(font:latin-serif,lang:"en",size:9pt)[#en-number　#en-title]))
      }else if p.caption!=none{p.caption}
    })
    if p.above {p.words;cap}
    p.body
    if not p.above {v(4pt);p.words;cap}
    if p.note!=none{block(width:100%,above:4pt,align(left,text(font:latin-serif,lang:"en",size:9pt,p.note)))}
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
  field([伦理声明：],g("ethics"))
  if named and has(s("acknowledgements")) { field([致谢：], s("acknowledgements")) }
  if named { field([利益冲突：], g("conflict")); field([作者贡献：], g("contributions")) }
  let bib = s("bibliography")
  if has(bib) {
    block(sticky: true, above: lead, below: lead, text(font: zh-strong, size: 12pt, weight: "bold")[参考文献])
    render-bib(bib, size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt, hanging-indent: 18pt)
  }
  if named{field([通信地址：],g("contact_address"));field([联系电话：],g("telephone"))}
}
