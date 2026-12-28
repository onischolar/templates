#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let present(v)=v not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let aff=authors.map(a=>a.affiliation_list).flatten()
  let units=aff.map(a=>a.name).filter(present).dedup()
  let english-authors = authors.filter(a => present(a.at("name_en", default: "")))
  let names(en:false)=(if en { english-authors } else { authors }).map(a=>{
    let nums=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(n=>str(units.position(x=>x==n)+1))
    [#if en and present(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and nums.len()>0 {super(nums.join(","))}]
  }).join(if en {", "}else{[，]})
  let addresses(en:false)=units.enumerate().map(((i,u))=>{
    let a=aff.find(a=>a.name==u and present(a.at("name_en",default:"")))
    [#if units.len()>1 [#(i+1). ]#if en and a!=none {a.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:30mm,y:25mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:35%,stroke:.4pt),clearance:6pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:10pt,top-edge:10pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:true)
  let line(c,size:12pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:7pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:pos==left)
    align(pos,c)
  })
  line(meta.title,size:20pt,font:zh-strong,pos:center,sticky:true,below:10pt)
  if present(field("subtitle")) {line(field("subtitle"),size:15pt,font:zh-serif,pos:center,sticky:true)}
  if authors.len()>0 {line(names(),size:13pt,pos:center,sticky:true)}
  if units.len()>0 {line([（#addresses()）],size:11pt,pos:center)}
  if signed {
    for (key,tag) in (("author_bio","作者简介"),("funding","基金项目"),("postal_contact","通信地址")) {
      if present(field(key)) {line([#tag：#field(key)],size:10.5pt)}
    }
    let emails=authors.filter(a=>present(a.at("email",default:""))).map(a=>[#a.name：#a.email])
    if emails.len()>0 {line([电子邮箱：#emails.join("；")],size:10.5pt)}
  }
  if present(slot("abstract")) {line([*摘要：*#slot("abstract")],size:11pt,font:zh-kai)}
  if meta.keywords_list.len()>0 {line([*关键词：*#meta.keywords_list.join("；")],size:11pt,font:zh-kai)}
  if present(field("classification")) {line([*中图分类号：*#field("classification")],size:10.5pt)}
  if present(field("title_en")) or present(slot("abstract-en")) or meta.keywords_en_list.len()>0 or english-authors.len() > 0 {
    if present(field("title_en")) {line(field("title_en"),size:16pt,font:latin-serif,weight:"bold",pos:center,above:8pt,sticky:true)}
    if english-authors.len() > 0 {line(names(en:true),font:latin-serif,pos:center,sticky:true)}
    if units.len()>0 and (english-authors.len() > 0 or aff.any(a => present(a.at("name_en", default: "")))) {line([( #addresses(en:true) )],size:11pt,font:latin-serif,pos:center)}
    if present(slot("abstract-en")) {line([*Abstract:* #slot("abstract-en")],font:latin-serif,size:11pt)}
    if meta.keywords_en_list.len()>0 {line([*Keywords:* #meta.keywords_en_list.join("; ")],font:latin-serif,size:11pt)}
  }
  let body=slot("body")
  let first=if body==none {none}else{body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)}
  let intro=first!=none and first.body in ([引言],[前言],[绪论],[Introduction])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    let k=n.last()
    if n.len()==1 {
      if intro and k==1 {[]}else{numbering("一、",if intro {k - 1}else{k})}
    }else if n.len()==2 {numbering("（一）",k)}
    else if n.len()==3 {numbering("1、",k)}
    else if n.len()==4 {numbering("（1）",k)}
    else {numbering("<1>",k)}
  },supplement:[节])
  show heading:set text(font:zh-strong,size:12pt)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set align(center)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:9pt,below:7pt,sticky:true)
  show heading.where(level:1):it=>if intro and it.body==first.body {[]}else{it}
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:7pt,below:7pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  body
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
  if present(slot("appendix")) { render-appendix(slot("appendix")) }
  if signed and present(slot("acknowledgements")) {line([致谢：#slot("acknowledgements")],size:11pt)}
  if present(slot("bib_manual")) {
    line([参考文献：],size:11pt,font:zh-strong,above:8pt,sticky:true)
    render-bib(slot("bib_manual"),size:10.5pt,leading:5pt,entry-spacing:5pt)
  }
}
