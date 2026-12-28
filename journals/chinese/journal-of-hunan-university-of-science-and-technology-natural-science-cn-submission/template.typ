#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let filled(x) = x not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let sect(k) = slots.at(k, default: none)
  let persons = if meta.is_blind { () } else { meta.authors }
  let all-units = persons.map(p => p.at("affiliation_list", default: ())).flatten()
  let distinct = all-units.map(a => a.name).filter(filled).dedup()
  set document(title: meta.title, author: persons.map(a=>a.name))
  set page(paper: "a4", margin: 25mm, numbering: "1", number-align: bottom+center)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 5pt, spacing: 5pt, justify: true)
  show footnote.entry: set text(size: 8.5pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3.5pt, spacing: 3.5pt, justify: false)
  let band(data, font: zh-serif, fs: 10.5pt, w: "regular", align-to: left, after: 5pt, keep: false) = block(width: 100%, below: after, sticky: keep,{
    set text(font: font, size: fs, weight: w)
    set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: align-to == left)
    align(align-to, data)
  })
  let author-line(en: false) = persons.map(a=>{
    let name = a.at("name_en",default:"")
    if en and filled(name) { name } else { a.name }
    let ids = a.at("affiliation_list",default:()).map(o=>o.name).filter(n=>n in distinct).dedup()
    if distinct.len()>1 and ids.len()>0 { super(ids.map(n=>str(distinct.position(x=>x==n)+1)).join(",")) }
    if a.at("corresponding",default:false) { super("*") }
  }).join(if en { ", " } else { "，" })
  let unit-line(en:false) = {
    let list = ()
    for (i,n) in distinct.enumerate() {
      let u = all-units.find(x=>x.name==n and filled(x.at("name_en",default:"")))
      let name = if en { if u!=none { u.name_en } } else { n }
      if filled(name) { list.push(if distinct.len()>1 { [#(i+1). #name] } else { name }) }
    }
    if list.len()>0 { [(#list.join(if en { "; " } else { "；" }))] }
  }
  let front(en:false) = {
    let font = if en { latin-serif.slice(0,3)+zh-serif } else { zh-serif }
    let title = if en { get("title_en") } else { meta.title }
    let subtitle = get(if en { "subtitle_en" } else { "subtitle" })
    let abstract = sect(if en { "abstract-en" } else { "abstract" })
    let keywords = if en { meta.keywords_en_list } else { meta.keywords_list }
    if filled(title) { band(title,font:if en { font }else{ zh-strong },fs:if en{14pt}else{18pt},w:"bold",align-to:center,after:7pt,keep:filled(subtitle) or persons.len()>0) }
    if filled(subtitle) { band([——#subtitle],font:font,fs:12pt,align-to:center,keep:persons.len()>0) }
    if persons.len()>0 {
      band(author-line(en:en),font:font,fs:11pt,align-to:center,keep:filled(unit-line(en:en)))
      if filled(unit-line(en:en)) { band(unit-line(en:en),font:font,fs:9.5pt,align-to:center,after:8pt) }
    }
    if filled(abstract) { band([#strong[#if en{[Abstract: ]}else{[摘　要：]}]#abstract],font:font) }
    if keywords.len()>0 { band([#strong[#if en{[Key words: ]}else{[关键词：]}]#keywords.join(if en{"; "}else{"；"})],font:font) }
  }
  let details = if meta.is_blind { () } else {
    (("funding","基金项目："),("corresponding_info","通信作者："),("author_bio","作者简介："),("contact_address","联系方式：")).filter(pair=>filled(get(pair.first())))
  }
  let first-footer = block(width:100%,{
    set text(size:8.5pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    line(length:30%,stroke:.5pt)
    for (k,l) in details { [#strong[#l]#get(k)];parbreak() }
  })
  if details.len()>0 { context { if measure(first-footer,width:160mm).height < 50mm { place(bottom,float:true,clearance:7pt,first-footer) } } }
  front()
  if filled(get("clc")) { band([#strong[中图分类号：]#get("clc")],fs:9.5pt,after:8pt) }
  if filled(get("title_en")) or filled(sect("abstract-en")) or meta.keywords_en_list.len()>0 { front(en:true) }
  if details.len()>0 { context { if measure(first-footer,width:160mm).height >= 50mm { first-footer } } }
  set heading(numbering:"1.1")
  show heading: set text(font:zh-strong,size:10.5pt)
  show heading.where(level:1):set text(size:12pt)
  show heading: set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show heading: set block(above:7pt,below:5pt,sticky:true)
  show heading: set align(left)
  show ref: it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:9.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
  show:oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:p=>{
    p.words
    if p.kind==table {
      block(width:100%,sticky:true,below:7pt,align(center,p.captions))
      align(center,p.body)
    }else{
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note!=none { block(width:100%,above:3pt,align(left,text(size:9pt,p.note))) }
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  if filled(sect("body")) { sect("body") }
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
  if filled(sect("appendix")) { render-appendix(sect("appendix")) }
  if not meta.is_blind and filled(sect("acknowledgements")) { heading(numbering:none)[致谢];sect("acknowledgements") }
  if filled(sect("bibliography")) {
    band([参考文献：],font:zh-strong,keep:true)
    { set par(justify:false);render-bib(sect("bibliography"),size:9.5pt,leading:4pt,entry-spacing:4pt) }
  }
}
