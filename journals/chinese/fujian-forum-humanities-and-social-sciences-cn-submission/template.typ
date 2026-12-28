#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let has(x)=x not in (none,"",[],[ ])
  let data(k)=meta.at(k,default:"")
  let part(k)=slots.at(k,default:none)
  let authors=if meta.is_blind { () } else {meta.authors}
  let affiliations=authors.map(p=>p.at("affiliation_list",default:())).flatten()
  let units=affiliations.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(p=>p.name))
  // Current official guide specifies anonymous submission, page-local notes and an end bibliography.
  set page(paper:"a4",margin:(x:27mm,y:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,face:zh-serif,fs:10.5pt,w:"regular",al:left,after:6pt,sticky:false)=block(width:100%,below:after,sticky:sticky,{
    set text(font:face,size:fs,weight:w)
    set par(first-line-indent:0pt,leading:fs*.5,spacing:fs*.5,justify:al == left)
    align(al,c)
  })
  let name(a,en:false)={
    let tr=a.at("name_en",default:"")
    if en and has(tr) { tr } else {a.name}
    let refs=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in units).dedup()
    if units.len()>1 and refs.len()>0 { super(refs.map(n=>str(units.position(v=>v == n)+1)).join(",")) }
  }
  let organization(en:false)={
    let out=()
    for (i,n) in units.enumerate() {
      let a=affiliations.find(u=>u.name == n and has(u.at("name_en",default:"")))
      let v=if en { if a!=none {a.name_en} } else { n }
      if has(v) {out.push(if units.len()>1 { [#(i+1). #v] } else {v})}
    }
    out.join(if en {"; "} else {"；"})
  }
  let info=()
  if not meta.is_blind {
    for (k,label) in (("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","联系信息：")) {
      if has(data(k)) { info.push([#strong[#label]#data(k)]) }
    }
  }
  let infoblock()=block(width:100%,{
    line(length:40%,stroke:.5pt)
    for x in info { row(x,fs:9pt,after:3pt) }
  })
  context {
    if info.len()>0 and measure(infoblock(),width:156mm).height < 55mm {
      place(bottom,float:true,clearance:8pt,infoblock())
    }
  }
  row(meta.title,face:zh-strong,fs:21pt,w:"bold",al:center,after:12pt,sticky:true)
  if has(data("subtitle")) { row([——#data("subtitle")],face:zh-kai,fs:14pt,al:center,after:10pt,sticky:true) }
  if authors.len()>0 {
    row(authors.map(a=>name(a)).join("，"),face:zh-kai,fs:12pt,al:center,sticky:true)
    if units.len()>0 { row([（#organization()）],al:center,after:8pt) }
  }
  if has(part("abstract")) { row([#strong[摘　要：]#part("abstract")],face:zh-kai) }
  if meta.keywords_list.len()>0 { row([#strong[关键词：]#meta.keywords_list.join("；")],face:zh-kai) }
  if has(data("clc")) { row([中图分类号：#data("clc")],fs:9pt,after:9pt) }
  context {
    if info.len()>0 and measure(infoblock(),width:156mm).height >= 55mm {infoblock()}
  }
  set footnote.entry(separator:line(length:33%,stroke:.5pt),clearance:8pt,indent:0pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
  let num(..args)={
    let n=args.pos()
    if n.len()==1 { numbering("一、",n.last()) }
    else if n.len()==2 {numbering("（一）",n.last())}
    else if n.len()==3 {numbering("1.",n.last())}
    else {numbering("（1）",n.last())}
  }
  set heading(numbering:num)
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
    if p.kind==table {
      block(width:100%,sticky:true,below:5pt,align(center,p.captions))
      align(center,p.body)
    } else {
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note!=none {block(width:100%,above:3pt,align(left,text(size:.85em,p.note)))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  if has(part("body")) {part("body")}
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
  if has(part("appendix")) { render-appendix(part("appendix")) }
  if not meta.is_blind and has(part("acknowledgements")) {heading(numbering:none)[致谢];part("acknowledgements")}
  // The journal explicitly requests a numbered bibliography as well as complete footnotes.
  if has(part("bibliography")) {
    heading(numbering:none)[参考文献]
    render-bib(part("bibliography"),size:10.5pt,leading:4pt,entry-spacing:4pt)
  }
  if has(data("title_en")) or has(part("abstract-en")) or meta.keywords_en_list.len()>0 {
    if has(data("title_en")) {row(data("title_en"),face:latin-serif,fs:14pt,w:"bold",al:center,after:9pt,sticky:true)}
    if authors.len()>0 {
      row(authors.map(a=>name(a,en:true)).join(", "),face:latin-serif,fs:11pt,al:center,sticky:true)
      let org=organization(en:true)
      if has(org) {row([(#org)],face:latin-serif,al:center)}
    }
    if has(part("abstract-en")) {row([#strong[Abstract: ]#part("abstract-en")],face:latin-serif)}
    if meta.keywords_en_list.len()>0 {row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],face:latin-serif)}
  }
}
