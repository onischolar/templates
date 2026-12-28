#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let exists(x) = x not in (none, "", [], [ ])
  let param(k) = meta.at(k, default: "")
  let part(k) = slots.at(k, default: none)
  let writers = if meta.is_blind { () } else { meta.authors }
  let raw-units = writers.map(a => a.at("affiliation_list", default: ())).flatten()
  let units = raw-units.map(u => u.name).filter(exists).dedup()
  set document(title: meta.title, author: writers.map(a => a.name))
  set page(paper: "a4", margin: 20mm, numbering: "1", number-align: bottom + right)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: .85em, bottom-edge: .15em)
  set par(first-line-indent: (amount: 2em, all: true), leading: 5.25pt, spacing: 5.25pt, justify: true)
  let author(a, english: false) = {
    let eng = a.at("name_en", default: "")
    if english and exists(eng) { eng } else { a.name }
    let group = a.at("affiliation_list", default: ()).map(u => u.name).filter(n => n in units).dedup()
    if group.len() > 0 and units.len() > 1 { super(group.map(n => str(units.position(x=>x==n)+1)).join(",")) }
    if a.at("corresponding", default: false) { super([\*]) }
  }
  let affiliations(english: false) = {
    let entries = ()
    for (i,n) in units.enumerate() {
      let u = raw-units.find(x=>x.name==n and exists(x.at("name_en",default:"")))
      let body = if english { if u!=none {u.name_en} } else { n }
      if exists(body) { entries.push(if units.len()>1 { [#(i+1). #body] } else { body }) }
    }
    entries.join(if english { "; " } else { "；" })
  }
  let centerline(body, face: zh-serif, size: 10.5pt, weight: "regular", after: 6pt, keep: true) = block(width: 100%, above: 0pt, below: after, sticky: keep, {
    set text(font: face, size: size, weight: weight)
    set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt, justify: false)
    align(center, body)
  })
  let summary(label, body, english: false) = block(width:100%, above: 0pt, below: 5.25pt, {
    set text(font: if english {latin-serif} else {zh-serif}, size: 10.5pt)
    set par(first-line-indent: 0pt, leading:5.25pt, spacing:5.25pt, justify:true)
    text(font: if english {latin-serif} else {zh-strong}, weight: "bold", label)
    body
  })
  let notes = ()
  if not meta.is_blind {
    let dates = ()
    for (key,label) in (("received_date","收稿日期："),("revised_date","修回日期：")) {
      if exists(param(key)) { dates.push([#label#param(key)]) }
    }
    if dates.len()>0 {notes.push(dates.join("；"))}
    if exists(param("funding")) {notes.push([基金项目：#param("funding")])}
  }
  set footnote(numbering:n=>str(calc.max(1,n - if notes.len()>0 {1}else{0})))
  set footnote.entry(separator:line(length:35%,stroke:.5pt),indent:0pt,clearance:8pt,gap:3pt)
  show footnote.entry: set text(font:zh-serif,size:9pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  centerline(meta.title,face:zh-strong,size:18pt,weight:"bold",after:9pt)
  if notes.len()>0 {footnote(numbering:_=>[],notes.join(linebreak()))}
  if writers.len()>0 {
    centerline(writers.map(a=>author(a)).join("，"),face:zh-kai,size:12pt)
    if units.len()>0 {centerline([( #affiliations() )],size:10pt,keep:false)}
  }
  if exists(param("title_en")) {
    centerline(param("title_en"),face:latin-serif,size:14pt,weight:"bold",after:7pt)
    if writers.len()>0 {
      centerline(writers.map(a=>author(a,english:true)).join(", "),face:latin-serif,size:10.5pt)
      let eng=affiliations(english:true)
      if exists(eng){centerline([( #eng )],face:latin-serif,size:10pt,keep:false)}
    }
  }
  if exists(part("abstract")) {summary("摘　要：",part("abstract"))}
  if meta.keywords_list.len()>0 {summary("关键词：",meta.keywords_list.join("；"))}
  if exists(param("clc")) {summary("中图分类号：",param("clc"))}
  if exists(part("abstract-en")) {summary("Abstract: ",part("abstract-en"),english:true)}
  if not meta.is_blind and exists(param("funding_en")) {summary("Funding: ",param("funding_en"),english:true)}
  if meta.keywords_en_list.len()>0 {summary("Keywords: ",meta.keywords_en_list.join("; "),english:true)}
  if exists(param("doi")) {summary("DOI: ",param("doi"),english:true)}
  let manuscript = part("body")
  let first = if exists(manuscript) {manuscript.at("children", default:(manuscript,)).find(x=>x.func()==heading and x.at("depth",default:1)==1)}else{none}
  let offset = if first!=none and first.body in ([引言],[前言],[绪论]) {1}else{0}
  set heading(numbering:(..n)=>{
    let seq=n.pos()
    if seq.len()>0 {(seq.first()-offset,..seq.slice(1)).map(str).join(".")}
  })
  show heading: set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:12pt)
  show heading: set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show heading: set block(above:6pt,below:5.25pt,sticky:true)
  set figure(numbering:"1")
  show figure: set block(above:5.25pt,below:5.25pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  set math.equation(numbering:"(1)",number-align:end)
  if exists(manuscript){manuscript}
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
  if exists(part("appendix")){ render-appendix(part("appendix")) }
  if not meta.is_blind and exists(part("acknowledgements")){heading(numbering:none)[致谢];part("acknowledgements")}
  if exists(part("bibliography")){
    heading(numbering:none)[参考文献]
    set par(justify:false)
    render-bib(part("bibliography"),size:9pt,leading:4.5pt,entry-spacing:4.5pt)
  }
  if not meta.is_blind{
    for (key,label) in (("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","通讯地址：")){
      if exists(param(key)){
        block(width:100%,above:5.25pt,{
          set text(font:zh-kai,size:10pt)
          set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
          text(font:zh-strong,weight:"bold",label)
          param(key)
        })
      }
    }
  }
}
