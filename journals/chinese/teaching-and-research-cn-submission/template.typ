#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(v) = v not in (none, "", [], [ ])
  let named = g("submission_part") == "info" and not meta.is_blind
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
  set document(title: meta.title, author: if named {authors.map(a=>a.name)} else {()})
  set page(paper: "a4", margin: (x:26mm,y:25mm), numbering: "1", number-align: center + bottom)
  let lead = 5.95pt
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  set footnote.entry(separator:line(length:33%,stroke:.5pt),gap:3pt,clearance:8pt)
  show footnote.entry: set text(font:zh-serif,size:9pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  show footnote.entry:it=>{show super:x=>x.body;it}
  let targets=slots.bib_entries.filter(e=>e.target!=none).map(e=>label(e.target))
  show link:it=>if it.dest in targets{it.body}else{it}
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
  if not named {
  line-row(meta.title,fs:26pt,font:zh-serif,weight:"bold",edge:center,gap:12pt)
  let abstract-row(tag,value,en:false)=if has(value){
    block(width:100%,inset:(x:12pt),below:lead,line-row([#strong(tag)#value],fs:10.5pt,font:if en{latin-serif}else{zh-fangsong},en:en))
  }
  if has(s("abstract")) or meta.keywords_list.len()>0{
    block(width:100%,inset:(x:12pt),{
      line(length:100%,stroke:1pt)
      if meta.keywords_list.len()>0{line-row([#strong[［关键词］] #meta.keywords_list.join("；")],fs:10.5pt,font:zh-fangsong,gap:3pt)}
      if has(s("abstract")){line-row([#strong[［摘 要］] #s("abstract")],fs:10.5pt,font:zh-fangsong,gap:3pt)}
      line(length:100%,stroke:1pt)
    })
  }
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
    block(sticky:true,width:100%,above:if h.depth==1{12pt}else{lead},below:if h.depth==1{12pt}else{lead},{
      set text(font:zh-strong,size:if h.depth==1{12pt}else{10.5pt},weight:"bold")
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
  let manual=s("bib_manual")
  if has(manual){footnote(manual)}
  if has(g("title_en")){block(width:100%,sticky:true,line-row(g("title_en"),fs:14pt,font:latin-serif,en:true,weight:"bold",edge:center))}
  if meta.keywords_en_list.len()>0{abstract-row([\[Key words\] ],meta.keywords_en_list.join("; "),en:true)}
  abstract-row([\[Abstract\] ],s("abstract-en"),en:true)
  }
  if named {
    line-row([作者资料（编辑部附页）],fs:16pt,font:zh-strong,weight:"bold",edge:center,gap:14pt)
    field([论文题名：],meta.title)
    field([作者姓名：],authors.map(a=>a.name).join("，"))
    field([工作单位：],addresses())
    field([作者简介：],g("author_bio"))
    field([职务职称：],g("position"))
    field([科研基金：],g("funding"))
    field([通信地址：],g("contact_address"))
    field([联系电话：],g("telephone"))
    field([电子邮箱：],g("correspondence_en"))
    if has(s("acknowledgements")){field([致谢：],s("acknowledgements"))}
  }
}
