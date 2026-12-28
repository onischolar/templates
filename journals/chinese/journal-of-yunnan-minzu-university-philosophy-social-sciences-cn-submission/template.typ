#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],[ ])
  let value(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let authors=if meta.is_blind { () } else { meta.authors }
  let units=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let names=units.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  // The June 2026 contribution guide defines manuscript components and note formatting.
  set page(paper:"a4",margin:(x:27mm,y:26mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let frontrow(c,font:zh-serif,size:10.5pt,weight:"regular",alignment:left,after:6pt,sticky:false)=block(width:100%,below:after,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:size/2,spacing:size/2,justify:alignment == left)
    align(alignment,c)
  })
  let print-author(a,en:false)={
    let tr=a.at("name_en",default:"")
    if en and has(tr) { tr } else { a.name }
    let ids=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in names).dedup()
    if names.len() > 1 and ids.len() > 0 {
      super(ids.map(n=>str(names.position(v=>v == n)+1)).join(","))
    }
  }
  let print-units(en:false)={
    let list=()
    for (i,unit) in names.enumerate() {
      let tr=units.find(u=>u.name == unit and has(u.at("name_en",default:"")))
      let name=if en { if tr != none { tr.name_en } } else { unit }
      if has(name) { list.push(if names.len() > 1 { [#(i+1). #name] } else { name }) }
    }
    list.join(if en {"; "} else {"；"})
  }
  let info=()
  if not meta.is_blind {
    for (key,label) in (("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","联系信息："),("mail_address","样刊接收地址：")) {
      if has(value(key)) { info.push([#strong[#label]#value(key)]) }
    }
  }
  let author-notes()=block(width:100%,{
    line(length:33%,stroke:.5pt)
    for n in info { frontrow(n,size:9pt,font:zh-serif,after:3pt) }
  })
  context {
    if info.len() > 0 and measure(author-notes(),width:156mm).height < 55mm {
      place(bottom,float:true,clearance:8pt,author-notes())
    }
  }
  frontrow(meta.title,font:zh-strong,size:20pt,weight:"bold",alignment:center,after:12pt,sticky:true)
  if authors.len() > 0 {
    frontrow(authors.map(a=>print-author(a)).join("，"),font:zh-kai,size:12pt,alignment:center,after:8pt,sticky:true)
    if names.len() > 0 { frontrow([（#print-units()）],alignment:center,after:10pt) }
  }
  if has(slot("abstract")) { frontrow([#strong[摘　要：]#slot("abstract")],font:zh-kai) }
  if meta.keywords_list.len() > 0 { frontrow([#strong[关键词：]#meta.keywords_list.join("；")],font:zh-kai) }
  if has(value("clc")) { frontrow([中图分类号：#value("clc")],size:9pt,after:9pt) }
  context {
    if info.len() > 0 and measure(author-notes(),width:156mm).height >= 55mm { author-notes() }
  }
  // The current guidance specifies sequential circled footnote numbers, not a reset per page.
  set footnote(numbering:"①")
  set footnote.entry(separator:line(length:33%,stroke:.5pt),clearance:8pt,indent:0pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  let number(..a)={
    let l=a.pos()
    if l.len()==1 { numbering("一、",l.last()) }
    else if l.len()==2 { numbering("（一）",l.last()) }
    else if l.len()==3 { numbering("1.",l.last()) }
    else { numbering("（1）",l.last()) }
  }
  set heading(numbering:number)
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(font:zh-kai,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:9pt,below:8pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set block(inset:(left:2em))
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show: oni-figures.with(layout:p=>{
    p.words
    if p.kind == table {
      block(width:100%,sticky:true,below:5pt,align(center,p.captions))
      align(center,p.body)
    } else {
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note != none { block(width:100%,above:3pt,align(left,text(size:.85em,p.note))) }
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  if has(slot("body")) { slot("body") }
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
  if has(slot("appendix")) { render-appendix(slot("appendix")) }
  if not meta.is_blind and has(slot("acknowledgements")) { heading(numbering:none)[致谢];slot("acknowledgements") }
  // The required citation entries belong to page footnotes. Preserve separately provided manual material.
  if has(slot("bib_manual")) { heading(numbering:none)[参考文献];slot("bib_manual") }
  if has(value("title_en")) or has(slot("abstract-en")) or meta.keywords_en_list.len() > 0 {
    if has(value("title_en")) { frontrow(value("title_en"),font:latin-serif,size:14pt,weight:"bold",alignment:center,after:9pt,sticky:true) }
    if authors.len() > 0 {
      frontrow(authors.map(a=>print-author(a,en:true)).join(", "),font:latin-serif,size:11pt,alignment:center,sticky:true)
      let tr=print-units(en:true)
      if has(tr) { frontrow([(#tr)],font:latin-serif,alignment:center,after:8pt) }
    }
    if has(slot("abstract-en")) { frontrow([#strong[Abstract: ]#slot("abstract-en")],font:latin-serif) }
    if meta.keywords_en_list.len() > 0 { frontrow([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif) }
  }
}
