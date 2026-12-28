#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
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
      a.at(key)
    }).join(if en { [, ] } else { [，] })
  }
  let addresses(en: false) = names.enumerate().map(((i, n)) => {
    let match = all-units.find(u => u.name == n and has(u.at("name_en", default: "")))
    let val = if en { if match != none { match.name_en } } else { n }
    if has(val) { [#if names.len() > 1 { [#(i + 1). ] }#val] }
  }).filter(has).join(if en { [; ] } else { [；] })
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x:31.8mm,y:25.4mm), numbering: "1", number-align: center + bottom)
  let lead = 2.1pt
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  set footnote.entry(separator: line(length:33%,stroke:.5pt),gap:3pt,clearance:5pt)
  show footnote.entry: set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:2.1pt,spacing:2.1pt)
  show footnote.entry: it => {show super: x=>x.body;it}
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
  line-row(meta.title,fs:18pt,font:zh-strong,weight:"bold",edge:center,gap:6pt)
  if has(g("subtitle")){line-row([——#g("subtitle")],fs:14pt,edge:center,gap:12.6pt)}
  if has(byline()){line-row(byline(),fs:12pt,font:zh-strong,edge:right,gap:12.6pt)}
  if has(s("abstract")){block(width:100%,below:lead,{
    set text(font:zh-kai,size:10.5pt)
    s("abstract")
  })}
  if meta.keywords_list.len()>0{field([[关键词]],meta.keywords_list.join("；"))}
  if has(s("abstract-en")) { block(width:100%,above:lead,below:lead,[官方投稿模板未列英文摘要，本稿未排入该项。]) }
  line-row((if has(g("classification")){[[中图分类号]#g("classification")]},if has(g("document_code")){[[文献标识码]#g("document_code")]}).filter(has).join([　　]))
  field([DOI：],g("doi"))
  if named{
    field([基金项目：],g("funding"))
    if has(addresses()){line-row(addresses(),font:zh-kai)}
    line-row(g("author_bio"),font:zh-kai)
    field([通信地址：],g("contact_address"))
    if has(g("correspondence")){field([通信作者：],g("correspondence"))}else if has(g("corresponding_name"))or has(g("correspondence_en")){field([通信作者：],[#g("corresponding_name") #g("correspondence_en")])}
  }
  let body = slots.body
  let section-number(..args) = {
    let n=args.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else{numbering("（1）",n.last())}
  }
  set heading(numbering:section-number,supplement:[节])
  show heading: h=>context{
    let n=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
    let title=[#n#h.body]
    if h.depth>=4{title + [ ]}
    else{
      block(width:100%,sticky:true,above:lead,below:lead,{
        set text(font:if h.depth==1{zh-strong}else if h.depth==2{zh-kai}else{zh-serif},size:if h.depth==1{14pt}else{10.5pt},weight:if h.depth==1{"bold"}else{"regular"})
        set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
        pad(left:21pt,title)
      })
    }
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
  show figure.caption: set text(font: zh-serif, size: 9pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering:"（1）",number-align:right)
  set table(align:center+top,stroke:(x,y)=>(left:if x==0{none}else{.45pt},right:none,top:if y==0{.9pt}else{.45pt},bottom:.45pt))
  oni-run-in-headings(body,levels:(4,5,6,7,8,9,10))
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
        oni-run-in-headings(appendix-content,levels:(4,5,6,7,8,9,10))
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
  let manual = s("bib_manual")
  if has(bib) or has(manual){
    block(width:100%,sticky:true,above:12.6pt,below:lead,align(center,text(font:zh-strong,size:10.5pt)[\[参考文献\]]))
    if has(manual){render-bib(manual,size:9pt,leading:2pt,entry-spacing:2pt)}
    if slots.at("bib_entries",default:()).any(e=>e.label!=none){
      oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:18pt,leading:2pt,entry-spacing:2pt)
    }else{
      let entries=slots.at("bib_entries",default:())
      let sorted=entries.sorted(key:e=>e.at("order",default:e.index))
      let grouped=sorted.filter(e=>e.lang=="zh")+sorted.filter(e=>e.lang!="zh")
      if grouped.len()>0{
        set text(size:9pt)
        oni-bib-default(mode:"hanging",entries:grouped.enumerate().map(((i,e))=>e+(label:[\[#(i+1)\]],)),hanging-indent:18pt,leading:2pt,entry-spacing:2pt)
      }else if not has(manual){render-bib(bib,size:9pt,leading:2pt,entry-spacing:2pt)}
    }
  }
}
