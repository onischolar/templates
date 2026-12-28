#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let present(v)=v not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let affiliations=authors.map(a=>a.affiliation_list).flatten()
  let units=affiliations.map(u=>u.name).filter(present).dedup()
  let byline(en:false)=authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(v=>v==u)+1))
    [#if en and present(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and ids.len()>0 {super(ids.join(", "))}#if not en and a.at("corresponding",default:false) {super("**")}]
  }).join(if en {", "}else{[　]})
  let addresses(en:false)=units.enumerate().map(((i,u))=>{
    let a=affiliations.find(v=>v.name==u and present(v.at("name_en",default:"")))
    [#if units.len()>1 {[#(i+1). ]}#if en and a!=none {a.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:20mm,numbering:none)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let line(c,size:10.5pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:5.25pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:size*.5,spacing:size*.5,justify:pos==left)
    align(pos,c)
  })
  line([#meta.title#if signed and present(field("funding")) {super("*")}],font:zh-serif,size:16pt,weight:"bold",pos:center,below:8pt,sticky:true)
  if authors.len()>0 {line(byline(),font:zh-kai,size:12pt,pos:center,sticky:true)}
  if units.len()>0 {line([（#addresses()）],size:9pt,pos:center)}
  if signed and ("received","revised","funding","author_bio","corresponding_bio").any(k=>present(field(k))) {
    footnote(numbering:n=>[],{
      set text(font:zh-serif,size:9pt)
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
      if present(field("received")) or present(field("revised")) {
        block([#if present(field("received")) [收稿日期：#field("received")]#if present(field("revised")) [#if present(field("received")) [，]修订日期：#field("revised")]])
      }
      for (k,l) in (("funding","基金项目"),("author_bio","作者简介"),("corresponding_bio","通信作者")) {
        if present(field(k)) {block([#l：#field(k)])}
      }
    })
    counter(footnote).update(0)
  }
  if present(slot("abstract")) {line([*摘　要：*#slot("abstract")])}
  if meta.keywords_list.len()>0 {line([*关键词：*#meta.keywords_list.join("；")])}
  if present(field("classification")) or present(field("document_code")) or present(field("article_number")) {
    line([#if present(field("classification")) [中图分类号：#field("classification")]#if present(field("document_code")) [　文献标识码：#field("document_code")]#if present(field("article_number")) [　文章编号：#field("article_number")]],size:9pt)
  }
  if present(field("title_en")) or present(slot("abstract-en")) or meta.keywords_en_list.len()>0 or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {
    if present(field("title_en")) {line(field("title_en"),font:latin-serif,size:16pt,weight:"bold",pos:center,above:8pt,sticky:true)}
    if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {line(byline(en:true),font:latin-serif,size:12pt,pos:center,sticky:true)}
    if units.len()>0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {line([( #addresses(en:true) )],font:latin-serif,size:9pt,pos:center)}
    if present(slot("abstract-en")) {line([*Abstract:* #slot("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0 {line([*Key words:* #meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt)}
  }
  let body=slot("body")
  let first=if body==none {none}else{body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)}
  let intro=first!=none and first.body in ([引言],[前言],[绪论],[Introduction])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if intro and n.first()==1 and n.len()==1 {[]}
    else {numbering("1.1.1.1",..(if intro {(n.first()-1,)+n.slice(1)}else{n}))}
  },supplement:[节])
  show heading:set text(font:zh-strong,weight:"bold",size:10.5pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:5.25pt,below:5.25pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:1):it=>if intro and it.body==first.body {[]}else{it}
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:5pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:5.25pt,below:5.25pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set math.equation(supplement:[式],numbering:"(1)")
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
  if signed and present(slot("acknowledgements")) {line([致谢：#slot("acknowledgements")])}
  let refs=slot("bibliography")
  if present(refs) {
    line([参考文献：],font:zh-strong,size:10.5pt,weight:"bold",above:8pt,sticky:true)
    render-bib(refs,size:9pt,leading:4.5pt,entry-spacing:4.5pt)
  }
}
