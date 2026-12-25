#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let exists(x)=x not in (none,"",[],[ ])
  let data(k)=meta.at(k,default:"")
  let section(k)=slots.at(k,default:none)
  let authors=if meta.is_blind { () } else { meta.authors }
  let affiliations=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let units=affiliations.map(a=>a.name).filter(exists).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  // Manuscript instructions specify a separate identifying cover and anonymous text.
  set page(paper:"a4",margin:27mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,font:zh-serif,size:11pt,weight:"regular",alignment:left,after:7pt,sticky:false)=block(width:100%,below:after,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:size*.5,spacing:size*.5,justify:alignment == left)
    align(alignment,c)
  })
  let print-name(a,en:false)={
    let tr=a.at("name_en",default:"")
    if en and exists(tr) { tr } else { a.name }
    let ids=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in units).dedup()
    if units.len() > 1 and ids.len() > 0 { super(ids.map(n=>str(units.position(x=>x == n)+1)).join(",")) }
    if a.at("corresponding",default:false) { super("*") }
  }
  let print-units(en:false)={
    let found=()
    for (i,u) in units.enumerate() {
      let tr=affiliations.find(x=>x.name == u and exists(x.at("name_en",default:"")))
      let n=if en { if tr != none { tr.name_en } } else {u}
      if exists(n) { found.push(if units.len() > 1 { [#(i+1). #n] } else { n }) }
    }
    found.join(if en {"; "} else {"；"})
  }
  let details=()
  if not meta.is_blind {
    for (k,label) in (("author_bio","作者简介："),("funding","基金项目："),("corresponding_info","通信作者："),("contact_address","联系信息：")) {
      if exists(data(k)) { details.push([#strong[#label]#data(k)]) }
    }
  }
  let thanks=if meta.is_blind { none } else { section("acknowledgements") }
  if authors.len() > 0 or details.len() > 0 or exists(thanks) {
    {
      set page(numbering:none)
      row(meta.title,font:zh-strong,size:20pt,weight:"bold",alignment:center,after:14pt,sticky:true)
      if exists(data("title_en")) { row(data("title_en"),font:latin-serif,size:15pt,weight:"bold",alignment:center,after:16pt) }
      if authors.len() > 0 {
        row(authors.map(a=>print-name(a)).join("，"),font:zh-kai,size:13pt,alignment:center,sticky:true)
        if units.len() > 0 { row([（#print-units()）],alignment:center) }
        if exists(data("title_en")) {
          row(authors.map(a=>print-name(a,en:true)).join(", "),font:latin-serif,alignment:center,sticky:true)
          let tr=print-units(en:true)
          if exists(tr) { row([(#tr)],font:latin-serif,alignment:center) }
        }
      }
      for d in details { row(d) }
      if exists(thanks) { row([#strong[致谢：]#thanks]) }
    }
    pagebreak(weak:true)
    counter(page).update(1)
  }
  row(meta.title,font:zh-strong,size:18pt,weight:"bold",alignment:center,after:12pt,sticky:true)
  if exists(section("abstract")) { row([#strong[摘　要：]#section("abstract")]) }
  if meta.keywords_list.len() > 0 { row([#strong[关键词：]#meta.keywords_list.join("；")]) }
  if exists(data("clc")) { row([中图分类号：#data("clc")],size:10pt) }
  if exists(data("title_en")) or exists(section("abstract-en")) or meta.keywords_en_list.len() > 0 {
    if exists(data("title_en")) { row(data("title_en"),font:latin-serif,size:14pt,weight:"bold",alignment:center,sticky:true) }
    if exists(section("abstract-en")) { row([#strong[Abstract: ]#section("abstract-en")],font:latin-serif) }
    if meta.keywords_en_list.len() > 0 { row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,after:10pt) }
  }
  let local-number(n)=context {
    let notes=query(footnote)
    let note=notes.at(n - 1,default:none)
    let m=if note == none { n } else {notes.slice(0,n).filter(x=>x.location().page() == note.location().page()).len()}
    numbering("①",calc.max(m,1))
  }
  set footnote(numbering:local-number)
  set footnote.entry(separator:line(length:33%,stroke:.5pt),clearance:8pt,indent:0pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let heading-number(..a)={
    let n=a.pos()
    if n.len()==1 { numbering("一、",n.last()) }
    else if n.len()==2 { numbering("（一）",n.last()) }
    else if n.len()==3 { numbering("1.",n.last()) }
    else { numbering("（1）",n.last()) }
  }
  set heading(numbering:heading-number)
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(font:zh-strong,size:12pt)
  show heading.where(level:3):set text(font:zh-serif,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:9pt,below:8pt,sticky:true)
  show heading.where(level:1):set align(center)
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
    if p.kind==table {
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
  if exists(section("body")) { section("body") }
  if exists(section("appendix")) { heading(numbering:none)[附录];section("appendix") }
  // Citations are complete page footnotes; don't duplicate them as a generated end-list.
  if exists(section("bib_manual")) { heading(numbering:none)[参考文献];section("bib_manual") }
}
