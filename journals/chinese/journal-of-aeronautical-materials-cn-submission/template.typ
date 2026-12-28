#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(v) = v not in ("", none, [])
  let named = not meta.is_blind
  let people = if named { meta.authors } else { () }
  let records = people.map(a => a.affiliation_list).flatten()
  let orgs = records.map(u => u.name).filter(has).dedup()
  let org-en(n) = records.find(u => u.name == n and has(u.at("name_en", default: "")))
  let byline(en: false) = people.filter(a => not en or has(a.at("name_en", default: ""))).map(a => {
    let ids = a.affiliation_list.map(u => orgs.position(n=>n==u.name)).filter(j=>j!=none).map(j=>str(j+1)).dedup()
    [#if en {a.name_en}else{a.name}#if orgs.len()>1 and ids.len()>0 {super(ids.join(","))}#if a.at("corresponding",default:false) {super("*")}]
  }).join(if en {[, ]}else{[，]})
  let affiliation(en:false) = orgs.enumerate().filter(((j,n))=>not en or org-en(n)!=none).map(((j,n))=>[
    #if orgs.len()>1 { [#(j+1). ] }
    #if en {org-en(n).name_en}else{n}
  ]).join(if en {[; ]}else{[；]})
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(left:15mm,right:15mm,top:25mm,bottom:20mm),numbering:"1",number-align:bottom+center,header:{
    set text(size:8pt,font:zh-serif)
    set par(first-line-indent:0pt,leading:2pt)
    [JOURNAL OF AERONAUTICAL MATERIALS #h(1fr) 航空材料学报]
    line(length:100%,stroke:.5pt)
  })
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.05pt,spacing:5.05pt,justify:true)
  let front(c,size:10.5pt,font:zh-serif,weight:"regular",where:left,sticky:false,above:5pt,below:5pt)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:where==left)
    align(where,c)
  })
  front(meta.title,size:18pt,font:zh-strong,where:center,sticky:true,above:9pt,below:9pt)
  if has(m("title_en")) {front(m("title_en"),size:14pt,font:latin-serif,where:center,sticky:true)}
  if people.len()>0 {front(byline(),where:center,sticky:true)}
  if orgs.len()>0 {front([（#affiliation()）],where:left)}
  if people.any(a=>has(a.at("name_en",default:""))) {front(byline(en:true),font:latin-serif,size:9pt,where:center,sticky:true)}
  if orgs.any(n=>org-en(n)!=none) {front([(#affiliation(en:true))],font:latin-serif,size:9pt,where:left)}
  if has(s("abstract")) {front([#text(font:zh-strong)[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0 {front([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")])}
  if named and has(m("doi")) {front([doi：#m("doi")],size:9pt)}
  if has(m("classification")) or has(m("document_code")) or (named and has(m("article_number"))) {
    front([
      #if has(m("classification")) {[中图分类号：#m("classification")　]}
      #if has(m("document_code")) {[文献标识码：#m("document_code")　]}
      #if named and has(m("article_number")) {[文章编号：#m("article_number")]}
    ],size:9pt)
  }
  if has(s("abstract-en")) {front([#strong[Abstract:] #s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0 {front([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  let body=s("body")
  let hs=if body==none {()}else{body.fields().at("children",default:(body,)).filter(c=>c.func()==heading)}
  let first=hs.at(0,default:none)
  let intro=first!=none and first.body in ([引言],[前言])
  set heading(numbering:(..nums)=>{
    let n=nums.pos()
    if intro {n.at(0)-=1}
    numbering("1.1",..n)
  })
  show heading:set text(font:zh-strong,weight:"regular")
  show heading.where(level:1):set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false,leading:5.05pt)
  show heading:set block(above:5.05pt,below:5.05pt,sticky:true)
  show heading.where(level:1):it=>if intro and it.body in ([引言],[前言]) {[]}else{it}
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:5pt,below:5pt)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4.5pt,justify:false)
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
  if has(s("appendix")) { render-appendix(s("appendix")) }
  if named and has(s("acknowledgements")) {heading(numbering:none)[致谢];s("acknowledgements")}
  let refs=if has(s("bibliography")) {s("bibliography")}else{s("bib_manual")}
  if has(refs) {
    block(width:100%,sticky:true,above:6pt,below:5pt,align(center,text(font:zh-strong,size:9pt)[参考文献]))
    set par(justify:false)
    render-bib(refs,size:9pt,leading:5pt,entry-spacing:5pt)
  }
  if named {
    let contact=people.filter(a=>a.at("corresponding",default:false)).map(a=>[
      #a.name#if has(a.at("email",default:"")) { [，E-mail: #a.email] }
    ]).join([；])
    if has(m("funding")) {front([#text(font:zh-strong)[基金项目：]#m("funding")],size:7.5pt)}
    if has(m("received_date")) or has(m("accepted_date")) {
      front([
        #if has(m("received_date")) {[收稿日期：#m("received_date")；]}
        #if has(m("accepted_date")) {[录用日期：#m("accepted_date")]}
      ],size:7.5pt)
    }
    if people.any(a=>a.at("corresponding",default:false)) or has(m("corresponding_bio")) {
      front([#text(font:zh-strong)[通信作者：]#contact #m("corresponding_bio")],size:7.5pt)
    }
  }
}
