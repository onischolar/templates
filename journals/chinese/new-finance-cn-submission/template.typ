#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let has(v)=v not in (none,"",[],[ ])
  let field(k)=meta.at(k,default:"")
  let part(k)=slots.at(k,default:none)
  let authors=if meta.is_blind {()} else {meta.authors}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(contents,face:zh-serif,size:12pt,weight:"regular",where:left,above:0pt,below:6pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:face,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:size*.5,spacing:size*.5,justify:where==left)
    align(where,contents)
  })
  let identity=not meta.is_blind and (authors.len()>0 or has(field("author_bio")) or has(field("funding")) or has(field("contact_address")) or has(field("corresponding_info")))
  if identity {
    row([作者信息],face:zh-strong,size:16pt,weight:"bold",where:center,below:12pt,sticky:true)
    row(meta.title,face:zh-strong,size:16pt,weight:"bold",where:center,below:12pt,sticky:true)
    for a in authors {
      let en=a.at("name_en",default:"")
      let orgs=a.at("affiliation_list",default:())
      let zh=orgs.map(u=>u.name).filter(has).dedup()
      let english=orgs.map(u=>u.at("name_en",default:"")).filter(has).dedup()
      row([#strong(a.name)#if has(en){[（#en）]}],sticky:true,below:4pt)
      if zh.len()>0 {row([单位：#zh.join("；")],below:4pt)}
      if english.len()>0 {row(english.join("; "),face:latin-serif,size:11pt,below:4pt)}
      if has(a.at("email",default:"")) {row([E-mail: #a.email],face:latin-serif,size:11pt,below:4pt)}
    }
    for (k,label) in (("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","联系方式："),("funding","基金项目：")){
      if has(field(k)) {row([#text(font:zh-strong,weight:"bold",label)#field(k)],below:6pt)}
    }
    pagebreak()
  }
  row(meta.title,face:zh-strong,size:18pt,weight:"bold",where:center,below:12pt,sticky:true)
  if has(part("abstract")) {row([#text(font:zh-strong,weight:"bold")[摘要：]#part("abstract")],size:11pt)}
  if meta.keywords_list.len()>0 {row([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],size:11pt)}
  if has(field("clc")) or has(field("document_code")) {
    row(size:11pt,{
      if has(field("clc")) {text(font:zh-strong,weight:"bold")[中图分类号：];field("clc")}
      if has(field("document_code")) {h(2em);text(font:zh-strong,weight:"bold")[文献标志码：];field("document_code")}
    })
  }
  let heading-number(..ns)={
    let n=ns.pos()
    if n.len()==1 {numbering("一、",n.last())}
    else if n.len()==2 {numbering("（一）",n.last())}
    else if n.len()==3 {numbering("1.",n.last())}
    else {numbering("（1）",n.last())}
  }
  set heading(numbering:heading-number)
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:7pt,below:6pt,sticky:true)
  set footnote(numbering:"①")
  set footnote.entry(separator:line(length:35%,stroke:.5pt),indent:0pt,clearance:8pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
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
  if not meta.is_blind and has(field("aigc_statement")) {row([#strong[人工智能使用声明：]#field("aigc_statement")],size:10.5pt)}
  if has(part("bibliography")){
    row([参考文献],face:zh-strong,size:12pt,weight:"bold",above:8pt,below:6pt,sticky:true)
    set par(justify:false)
    render-bib(part("bibliography"),size:10pt,leading:5pt,entry-spacing:5pt)
  }
  if has(field("title_en")) {row(field("title_en"),face:latin-serif,size:14pt,weight:"bold",where:center,above:10pt,below:8pt,sticky:true)}
  if has(part("abstract-en")) {row([#strong[Abstract:] #part("abstract-en")],face:latin-serif,size:11pt)}
  if meta.keywords_en_list.len()>0 {row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],face:latin-serif,size:11pt)}
  if has(field("jel")) {row([#strong[JEL Classification:] #field("jel")],face:latin-serif,size:11pt)}
}
