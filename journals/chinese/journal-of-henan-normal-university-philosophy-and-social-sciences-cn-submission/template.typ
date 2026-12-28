#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let has(x)=x not in (none,"",[],[ ])
  let val(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let people=if meta.is_blind {()}else{meta.authors}
  let affiliations=people.map(a=>a.at("affiliation_list",default:())).flatten()
  let units=affiliations.map(a=>a.name).filter(has).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3.5pt,spacing:3.5pt,justify:true)
  let row(c,fs:11pt,face:zh-serif,w:"regular",al:left,after:5pt,sticky:false)=block(width:100%,below:after,sticky:sticky,{
    set text(font:face,size:fs,weight:w)
    set par(first-line-indent:0pt,leading:fs*.4,spacing:fs*.4,justify:al==left)
    align(al,c)
  })
  let author(a,en:false)={
    let tr=a.at("name_en",default:"")
    if en and has(tr) {tr}else{a.name}
    let ids=a.at("affiliation_list",default:()).map(x=>x.name).filter(n=>n in units).dedup()
    if units.len()>1 and ids.len()>0 {super(ids.map(n=>str(units.position(x=>x==n)+1)).join(","))}
  }
  let unit-list(en:false)={
    let out=()
    for (i,n) in units.enumerate(){
      let tr=affiliations.find(x=>x.name==n and has(x.at("name_en",default:"")))
      let u=if en {if tr!=none {tr.name_en}}else{n}
      if has(u) {out.push(if units.len()>1 {[#(i+1). #u]}else{u})}
    }
    out.join(if en {"; "}else{"；"})
  }
  // The April 2026 instructions place funding and author biography below keywords.
  let front-meta(label,c,face:zh-fangsong)=block(width:100%,inset:(left:18pt),below:3pt,{
    set text(font:face,size:9pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:true)
    let lab=text(font:zh-strong,weight:"bold",label)
    grid(columns:(auto,1fr),column-gutter:0pt,align:(left+top,left+top),lab,c)
  })
  let abstract-row(label,c,sticky:false)=block(width:100%,inset:(x:18pt),below:4pt,sticky:sticky,{
    set text(font:zh-kai,size:9pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:true)
    [#h(2em)#text(font:zh-strong,weight:"bold",label)#c]
  })
  row(meta.title,fs:22pt,face:zh-strong,w:"bold",al:center,after:12pt,sticky:true)
  if has(val("subtitle")) {row([——#val("subtitle")],fs:13pt,face:zh-kai,al:center,after:9pt,sticky:true)}
  if people.len()>0 {
    row(people.map(a=>author(a)).join("，"),fs:14pt,face:zh-kai,al:center,after:6pt,sticky:true)
    if units.len()>0 {row([（#unit-list()）],fs:9pt,al:center,after:8pt,sticky:has(s("abstract")))}
  }
  if has(s("abstract")) {abstract-row([摘　要：],s("abstract"),sticky:meta.keywords_list.len()>0)}
  if meta.keywords_list.len()>0 {abstract-row([关键词：],meta.keywords_list.join("；"))}
  if not meta.is_blind {
    if has(val("funding")) {front-meta([基金项目：],val("funding"))}
    if has(val("author_bio")) {front-meta([作者简介：],val("author_bio"))}
    if has(val("corresponding_info")) {front-meta([通信作者：],val("corresponding_info"))}
    if has(val("contact_address")) {front-meta([联系方式：],val("contact_address"))}
  }
  for (k,label) in (("clc",[中图分类号：]),("document_code",[文献标识码：]),("article_number",[文章编号：]),("received_date",[收稿日期：])) {
    if has(val(k)) {
      block(width:100%,inset:(x:18pt),below:3pt,{
        set text(font:zh-serif,size:9pt)
        set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
        [#h(2em)#text(font:zh-strong,weight:"bold",label)#val(k)]
      })
    }
  }

  set footnote.entry(separator:line(length:33%,stroke:.45pt),clearance:7pt,indent:0pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  let num(..args)={
    let n=args.pos()
    if n.len()==1 {numbering("一、",n.last())}
    else if n.len()==2 {numbering("（一）",n.last())}
    else if n.len()==3 {numbering("1.",n.last())}
    else {numbering("（1）",n.last())}
  }
  set heading(numbering:num)
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:10.5pt)
  show heading.where(level:2):set text(font:zh-kai,weight:"regular")
  show heading.where(level:3):set text(font:zh-serif,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show heading:it=>context {
    block(width:100%,inset:(left:2em),above:7pt,below:6pt,sticky:true,{
      if it.numbering!=none {[#numbering(it.numbering,..counter(heading).at(it.location()))#it.body]}else{it.body}
    })
  }
  show ref:it=>{
    if it.element!=none and it.element.func()==heading and it.element.numbering==none {link(it.target,it.element.body)}else{it}
  }
  set figure(numbering:"1")
  show figure:set block(above:5pt,below:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell.where(y:0):set text(font:zh-strong,weight:"bold")
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show: oni-figures.with(layout:p=>{
    p.words
    if p.kind==table {
      block(width:100%,sticky:true,below:7pt,align(center,p.captions))
      align(center,p.body)
    } else {
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note!=none {block(width:100%,above:3pt,align(left,text(size:.85em,p.note)))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  if has(s("body")) {s("body")}
  if has(s("appendix")) {
    let app-label = [附录]
    let app = s("appendix")
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }
    let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(numbering: app-item-number)
    show figure.where(kind: table): set figure(numbering: app-item-number)
    show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    app
  }
  if not meta.is_blind and has(s("acknowledgements")) {heading(numbering:none)[致谢];s("acknowledgements")}
  // Scholarly sources and explanatory notes are combined at page feet, not a duplicate automatic list.
  if has(s("bib_manual")) {heading(numbering:none)[参考文献];s("bib_manual")}
  if has(val("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 {
    if has(val("title_en")) {row(val("title_en"),fs:16pt,face:latin-serif,w:"regular",al:center,after:9pt,sticky:true)}
    if people.len()>0 {
      row(people.map(a=>author(a,en:true)).join(", "),fs:10.5pt,face:latin-serif,al:center,sticky:true)
      let org=unit-list(en:true)
      if has(org) {row([(#org)],fs:7.5pt,face:latin-serif,al:center,sticky:has(s("abstract-en")))}
    }
    if has(s("abstract-en")) {row([#strong[Abstract: ]#s("abstract-en")],fs:10.5pt,face:latin-serif,sticky:meta.keywords_en_list.len()>0)}
    if meta.keywords_en_list.len()>0 {row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],fs:10.5pt,face:latin-serif)}
  }
}
