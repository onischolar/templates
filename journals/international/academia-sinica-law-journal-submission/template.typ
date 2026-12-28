#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(v) = v not in (none, "", [], [ ])
  let named = not meta.is_blind and g("submission_part") == "author"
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
  set page(paper: "a4", margin: (x:31.7mm,y:25.4mm), numbering: "1", number-align: center + bottom)
  let lead = 6pt
  set text(font: zh-serif, size: 12pt, lang: "zh", region: "TW", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 24pt, all: true), leading: lead, spacing: lead, justify: true)
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 7pt, gap: 4pt)
  show footnote.entry: set text(font: zh-serif, size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt)
  let bibliography-targets=slots.bib_entries.filter(e=>e.target!=none).map(e=>label(e.target))
  show link:it=>if it.dest in bibliography-targets{it.body}else{it}
  let line-row(value, fs: 10.5pt, font: zh-serif, en: false, weight: "regular", edge: left, gap: 5pt) = if has(value) {
    block(width: 100%, below: gap, {
      set text(font: font, size: fs, lang: if en { "en" } else { "zh" }, region: if en { none } else { "TW" }, weight: weight)
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: edge == left)
      align(edge, value)
    })
  }
  let field(tag, value, en: false) = if has(value) {
    line-row([#strong(tag)#value], font: if en { latin-serif } else { zh-serif }, en: en)
  }
  if named {
    line-row([作者資料],fs:16pt,font:zh-strong,weight:"bold",edge:center,gap:12pt)
    field([論文題目：],meta.title)
    field([姓名：],authors.map(a=>a.name).join("，"))
    field([服務機關：],addresses())
    field([職稱：],g("author_bio"))
    field([聯絡資料：],g("contact"))
    field([資助項目：],g("funding"))
    field([相關說明：],s("acknowledgements"))
  }else{
  if g("article_type")!="none"{line-row(g("article_type"),fs:12pt,edge:left)}
  line-row(meta.title,fs:16pt,font:zh-strong,weight:"bold",edge:center,gap:10pt)
  field([摘要：],s("abstract"))
  if meta.keywords_list.len()>0{field([關鍵字：],meta.keywords_list.join("、"))}
  line-row(g("title_en"),fs:14pt,font:latin-serif,en:true,weight:"bold",edge:center,gap:8pt)
  field([Abstract: ],s("abstract-en"),en:true)
  if meta.keywords_en_list.len()>0{field([Keywords: ],meta.keywords_en_list.join(", "),en:true)}
  let finance-numeral(n)=str(numbering("壹",n)).replace("贰","貳").replace("叁","參").replace("陆","陸").replace("万","萬").replace("亿","億")
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if n.len()==1{[#finance-numeral(n.first())、]}
    else{numbering(("一、","（一）","1.","（1）","A.","a.").at(calc.min(n.len()-2,5)),n.last())}
  },supplement:[節])
  show heading:set text(font:zh-serif,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:9pt,below:6pt)
  show quote.where(block:true):it=>block(width:100%,above:6pt,below:6pt,{
    set text(font:zh-kai)
    set par(first-line-indent:0pt)
    pad(left:2em,it.body)
  })
  let top-headings=slots.body.at("children",default:(slots.body,)).filter(x=>x.func()==heading)
  if top-headings.len()>0{
    block(width:100%,above:6pt,below:6pt,{
      set text(font:zh-serif,size:11pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
      outline(title:[目次],depth:4,indent:auto)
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
  show figure.where(kind: image): set figure(supplement: [圖])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 9pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  slots.body
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附錄 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[節])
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
      if bare==none{heading(numbering:none)[附錄]}else{bare}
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
  if has(s("appendix")) {render-appendix(s("appendix"), bare:{heading(numbering: none)[附錄]})}
  let manual=s("bib_manual")
  if g("submission_part")=="notes-only"{
    if has(manual){pagebreak(weak:true);line-row([文獻資料頁],fs:14pt,font:zh-strong,weight:"bold",edge:center);render-bib(manual,size:11pt,leading:6pt,entry-spacing:6pt,hanging-indent:2em)}
  }else{
    let entries=slots.bib_entries.map(e=>{let c=e;c.insert("label",none);c})
    if has(manual) or entries.len()>0{
      heading(numbering:none,outlined:false)[參考文獻]
      if has(manual){render-bib(manual,size:11pt,leading:6pt,entry-spacing:6pt,hanging-indent:2em)}
      if entries.len()>0{oni-bib-default(mode:"hanging",entries:entries,leading:6pt,entry-spacing:6pt,hanging-indent:2em)}
    }
  }
  }
}
