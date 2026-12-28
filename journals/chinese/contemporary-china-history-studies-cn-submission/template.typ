#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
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
  set document(title: meta.title, author: ())
  set page(paper: "a4", margin: (x:27mm,y:25mm), numbering: "1", number-align: center + bottom)
  let lead = 7pt
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 24pt, all: true), leading: lead, spacing: lead, justify: true)
  set footnote.entry(separator:line(length:33%,stroke:.5pt),gap:3pt,clearance:8pt)
  show footnote.entry: set text(font:zh-serif,size:10.5pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  show footnote.entry:it=>{show super:x=>x.body;it}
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
  line-row(meta.title,fs:20pt,font:zh-serif,weight:"bold",edge:center,gap:16pt)
  let abstract-row(tag,value,en:false)=if has(value){
    block(width:100%,inset:(x:12pt),below:lead,line-row([#strong(tag)#value],fs:10.5pt,font:if en{latin-serif}else{zh-fangsong},en:en))
  }
  abstract-row([［摘　要］],s("abstract"))
  if meta.keywords_list.len()>0{abstract-row([［关键词］],meta.keywords_list.join("；"))}
  let hnum(..args)={
    let n=args.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else{numbering("（1）",n.last())}
  }
  set heading(numbering:hnum,supplement:[节])
  show heading:h=>context{
    let n=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
    block(sticky:true,width:100%,above:if h.depth==1{19pt}else{lead},below:if h.depth==1{19pt}else{lead},{
      set text(font:if h.depth==1{zh-serif}else{zh-strong},size:if h.depth==1{14pt}else{12pt},weight:"bold")
      set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
      align(if h.depth==1{center}else{left},[#n#if n!=[]{[ ]}#h.body])
    })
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
  show figure.caption: set text(font: zh-serif, size: 10.5pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  slots.body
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
  let manual=s("bib_manual")
  if has(manual){footnote(manual)}
  if has(g("title_en")){line-row(g("title_en"),fs:14pt,font:latin-serif,en:true,weight:"bold",edge:center)}
  abstract-row([Abstract: ],s("abstract-en"),en:true)
  if meta.keywords_en_list.len()>0{abstract-row([Keywords: ],meta.keywords_en_list.join("; "),en:true)}
  if named and (authors.len()>0 or has(g("funding"))or has(g("author_bio"))or has(g("contact_address"))or has(g("telephone"))or has(g("correspondence"))or has(g("correspondence_en"))or has(s("acknowledgements"))){
    pagebreak(weak:true)
    line-row([作者信息],fs:14pt,font:zh-strong,weight:"bold",edge:center,gap:10pt)
    line-row(meta.title,fs:14pt,font:zh-serif,edge:center)
    line-row(byline())
    line-row(addresses())
    line-row(byline(en:true),font:latin-serif,en:true)
    line-row(addresses(en:true),font:latin-serif,en:true)
    field([职称：],g("academic_rank"))
    field([学历：],g("education"))
    field([作者简介：],g("author_bio"))
    field([基金项目：],g("funding"))
    field([通信作者：],g("correspondence"))
    field([通信地址：],g("contact_address"))
    field([联系电话：],g("telephone"))
    field([电子信箱：],g("correspondence_en"))
    field([利益冲突：],g("conflict"))
    field([作者贡献：],g("contributions"))
    field([致谢：],s("acknowledgements"))
  }
}
