#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-caption-en-above
  show: oni-figures.with(translated:(image:[Figure],table:[Table]))
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let valid(v)=v not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let contributors=if signed {meta.authors}else{()}
  let all-units=contributors.map(a=>a.affiliation_list).flatten()
  let units=all-units.map(u=>u.name).filter(valid).dedup()
  let authors(en:false)=contributors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let idx=a.affiliation_list.map(u=>u.name).filter(n=>n in units).dedup().map(n=>str(units.position(x=>x==n)+1))
    [#if en and valid(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and idx.len()>0 {super(idx.join(","))}]
  }).join(if en {", "}else{[，]})
  let addresses(en:false)=units.enumerate().map(((i,u))=>{
    let info=all-units.find(a=>a.name==u and valid(a.at("name_en",default:"")))
    [#if units.len()>1 [#(i+1). ]#if en and info!=none {info.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:contributors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  let row(c,font:zh-serif,size:12pt,weight:"regular",pos:left,above:0pt,below:7pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:pos==left)
    align(pos,c)
  })
  row(meta.title,font:zh-strong,size:20pt,pos:center,below:12pt,sticky:true)
  if contributors.len()>0 {row(authors(),font:zh-kai,size:12pt,pos:center,sticky:true)}
  if units.len()>0 {row([（#addresses()）],size:11pt,pos:center,below:10pt)}
  let notes=()
  if signed {
    for (k,l) in (("funding","基金项目"),("author_bio","作者简介"),("corresponding_bio","通信作者"),("received_date","收稿日期"),("revised_date","修回日期")) {
      if valid(m(k)) {notes.push([*#l：*#m(k)])}
    }
    let emails=contributors.filter(a=>valid(a.at("email",default:""))).map(a=>[#a.name：#a.email])
    if emails.len()>0 {notes.push([*E-mail：*#emails.join("；")])}
  }
  if notes.len()>0 {
    footnote(numbering:n=>[],{
      set text(font:zh-serif,size:9pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      for c in notes {block(c)}
    })
    counter(footnote).update(0)
  }
  if valid(s("abstract")) {row([#text(font:zh-strong)[摘要：]#s("abstract")],size:11pt)}
  if meta.keywords_list.len()>0 {row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],size:11pt)}
  if valid(m("classification")) {row([#text(font:zh-strong)[中图分类号：]#m("classification")],size:10.5pt)}
  if valid(m("title_en")) or valid(s("abstract-en")) or meta.keywords_en_list.len()>0 or contributors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {
    if valid(m("title_en")) {row(m("title_en"),font:latin-serif,size:16pt,weight:"bold",pos:center,above:8pt,sticky:true)}
    if contributors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {row(authors(en:true),font:latin-serif,pos:center,sticky:true)}
    if units.len()>0 and (contributors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or contributors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {row([( #addresses(en:true) )],font:latin-serif,size:11pt,pos:center)}
    if valid(s("abstract-en")) {row([*Abstract:* #s("abstract-en")],font:latin-serif,size:11pt)}
    if meta.keywords_en_list.len()>0 {row([*Keywords:* #meta.keywords_en_list.join("; ")],font:latin-serif,size:11pt)}
  }
  let body=s("body")
  let first=if body==none {none}else{body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)}
  let intro=first!=none and first.body in ([引言],[前言],[绪论],[Introduction])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if intro and n.first()==1 and n.len()==1 {[]}
    else {numbering("1.1.1",..(if intro {(n.first()-1,)+n.slice(1)}else{n}))}
  },supplement:[节])
  show heading:set text(font:zh-strong,size:12pt)
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:9pt,below:7pt,sticky:true)
  show heading.where(level:1):it=>if intro and it.body==first.body {[]}else{it}
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:10.5pt)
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
  if valid(s("appendix")) { render-appendix(s("appendix")) }
  if signed and valid(s("acknowledgements")) {row([致谢：#s("acknowledgements")],size:11pt)}
  for (k,l) in (("ethics","伦理声明"),("conflict","利益冲突"),("contributions","作者贡献")) {
    if valid(m(k)) and (signed or k!="contributions") {row([*#l：*#m(k)],size:11pt)}
  }
  let refs=s("bibliography")
  if valid(refs) {
    row([参考文献],font:zh-strong,size:12pt,above:10pt,sticky:true)
    render-bib(refs,size:10.5pt,leading:5pt,entry-spacing:5pt)
  }
}
