#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let param(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let filled(x)=x not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let affiliations=authors.map(a=>a.affiliation_list).flatten()
  let institutes=affiliations.map(a=>a.name).filter(filled).dedup()
  let english-authors = authors.filter(a => filled(a.at("name_en", default: "")))
  let names(en:false)=(if en { english-authors } else { authors }).map(a=>{
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in institutes).dedup().map(u=>str(institutes.position(n=>n==u)+1))
    [#if en and filled(a.at("name_en",default:"")) {a.name_en}else{a.name}#if institutes.len()>1 and ids.len()>0 {super(ids.join(","))}#if a.at("corresponding",default:false) {super("*")}]
  }).join(if en {", "}else{"，"})
  let addresses(en:false)=institutes.enumerate().map(((i,u))=>{
    let x=affiliations.find(a=>a.name==u and filled(a.at("name_en",default:"")))
    [#if institutes.len()>1 {[#(i+1). ]}#if en and x!=none {x.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let line(c,size:12pt,font:zh-serif,weight:"regular",pos:left,sticky:false,above:0pt,below:6pt)=block(width:100%,sticky:sticky,above:above,below:below,{
    set text(size:size,font:font,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:pos==left)
    align(pos,c)
  })
  line(meta.title,size:18pt,font:zh-strong,weight:"bold",pos:center,sticky:true)
  if authors.len()>0 {line(names(),pos:center,sticky:true)}
  if institutes.len()>0 {line([（#addresses()）],size:10.5pt,pos:center)}
  if filled(slot("abstract")) {line([*摘要：*#slot("abstract")])}
  if meta.keywords_list.len()>0 {line([*关键词：*#meta.keywords_list.join("；")],size:10.5pt)}
  if filled(param("classification")) {line([中图分类号：#param("classification")],size:10.5pt)}
  if filled(param("title_en")) or filled(slot("abstract-en")) or meta.keywords_en_list.len()>0 or english-authors.len() > 0 {
    if filled(param("title_en")) {line(param("title_en"),font:latin-serif,size:16pt,weight:"bold",pos:center,sticky:true,above:6pt)}
    if english-authors.len() > 0 {line(names(en:true),font:latin-serif,pos:center,sticky:true)}
    if institutes.len()>0 and (english-authors.len() > 0 or affiliations.any(a => filled(a.at("name_en", default: "")))) {line([(#addresses(en:true))],font:latin-serif,size:10.5pt,pos:center)}
    if filled(slot("abstract-en")) {line([*Abstract:* #slot("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0 {line([*Keywords:* #meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt)}
  }
  if signed and ("funding","author_bio","corresponding_bio").any(k=>filled(param(k))) {
    footnote(numbering:n=>[],{
      set text(size:9pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
      for (k,name) in (("funding","基金项目"),("author_bio","作者简介"),("corresponding_bio","通信作者")) {
        if filled(param(k)) {block([#name：#param(k)])}
      }
    })
    counter(footnote).update(0)
  }
  set heading(numbering:"1.1",supplement:[节])
  show heading:set text(font:zh-strong,weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  slot("body")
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
  if filled(slot("appendix")) { render-appendix(slot("appendix")) }
  if signed and filled(slot("acknowledgements")) {line([*致谢：*#slot("acknowledgements")])}
  if signed and filled(param("ethics_statement")) {line([*伦理声明：*#param("ethics_statement")])}
  if signed and filled(param("author_contributions")) {line([*作者贡献：*#param("author_contributions")])}
  if filled(param("conflict_statement")) {line([*利益冲突：*#param("conflict_statement")])}
  let manual=slot("bib_manual")
  let refs=slot("bibliography")
  if filled(refs) {
    line([参考文献],font:zh-strong,weight:"bold",sticky:true,above:6pt)
    render-bib(refs,size:10.5pt,leading:4.5pt,entry-spacing:4.5pt)
  }
}
