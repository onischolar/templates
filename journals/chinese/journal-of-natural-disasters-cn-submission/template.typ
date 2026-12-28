#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-caption-en-above
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let good(v)=v not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let records=authors.map(a=>a.affiliation_list).flatten()
  let units=records.map(u=>u.name).filter(good).dedup()
  let names(en:false)=authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let nums=a.affiliation_list.map(u=>u.name).filter(n=>n in units).dedup().map(n=>str(units.position(v=>v==n)+1))
    [#if en and good(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and nums.len()>0 {super(nums.join(","))}]
  }).join(if en {", "}else{[，]})
  let affiliations(en:false)=units.enumerate().map(((i,u))=>{
    let v=records.find(a=>a.name==u and good(a.at("name_en",default:"")))
    [#if units.len()>1 [#(i+1). ]#if en and v!=none {v.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:57pt,right:57pt,top:65pt,bottom:60pt),header:context{
    set text(font:zh-serif,size:8pt)
    let n=counter(page).get().first()
    if n==1 {
      align(center,[
        #text(size:10.5pt)[自 然 灾 害 学 报]
        #linebreak()
        #text(font:latin-serif,size:8pt)[JOURNAL OF NATURAL DISASTERS]
      ])
    }else {
      grid(columns:(1fr,2fr,1fr),align:(left,center,right),[#n],[自 然 灾 害 学 报],[])
    }
    line(length:100%,stroke:.4pt)
  })
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5pt,spacing:5pt,justify:true)
  let field(c,font:zh-serif,size:10.5pt,weight:"regular",pos:left,above:0pt,below:5pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:pos==left)
    align(pos,c)
  })
  if good(m("article_id")) or good(m("doi")) {
    field([#if good(m("article_id")) [文章编号：#m("article_id")]#h(1fr)#if good(m("doi")) [DOI：#m("doi")]],size:9pt,below:10pt)
  }
  field(meta.title,font:zh-strong,size:20pt,pos:center,sticky:true,below:12pt)
  if authors.len()>0 {field(names(),font:zh-kai,size:12pt,pos:center,sticky:true)}
  if units.len()>0 {field([（#affiliations()）],size:9pt,pos:center)}
  let notes=()
  if signed {
    for (k,tag) in (("received_date","收稿日期"),("funding","基金项目"),("author_bio","作者简介"),("corresponding_bio","通信作者简介")) {
      if good(m(k)) {notes.push([#tag：#m(k)])}
    }
    let contacts=authors.filter(a=>a.at("corresponding",default:false) and good(a.at("email",default:"")))
    if not good(m("corresponding_bio")) and contacts.len()>0 {notes.push([通信作者：#contacts.map(a=>[#a.name，#a.email]).join("；")])}
  }
  if notes.len()>0 {
    footnote(numbering:n=>[],{
      set text(font:zh-serif,size:8pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      notes.join(linebreak())
    })
    counter(footnote).update(0)
  }
  if good(s("abstract")) {field([#text(font:zh-strong)[摘　要：]#s("abstract")],size:9.5pt)}
  if meta.keywords_list.len()>0 {field([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],size:9.5pt)}
  let codes=()
  if good(m("classification")) {codes.push([中图分类号：#m("classification")])}
  if good(m("document_type")) {codes.push([文献标志码：#m("document_type")])}
  if codes.len()>0 {field(codes.join("　　"),size:9pt)}
  if good(m("title_en")) or good(s("abstract-en")) or meta.keywords_en_list.len()>0 or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {
    if good(m("title_en")) {field(m("title_en"),font:latin-serif,size:14pt,weight:"bold",pos:center,above:9pt,sticky:true)}
    if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {field(names(en:true),font:latin-serif,size:10.5pt,pos:center,sticky:true)}
    if units.len()>0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {field(affiliations(en:true),font:latin-serif,size:9pt,pos:center)}
    if good(s("abstract-en")) {field([*Abstract:* #s("abstract-en")],font:latin-serif,size:10.5pt)}
    if meta.keywords_en_list.len()>0 {field([*Key words:* #meta.keywords_en_list.join("; ")],font:latin-serif,size:10pt)}
  }
  let body=s("body")
  let first=if body==none {none}else{body.at("children",default:(body,)).find(v=>v.func()==heading and v.depth==1)}
  let intro=first!=none and first.body in ([引言],[绪论],[前言],[Introduction])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    numbering("1.1.1",..(if intro {(n.first() - 1,)+n.slice(1)}else{n}))
  },supplement:[节])
  show heading:set text(font:zh-strong,size:10.5pt)
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:10pt,below:5pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:8.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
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
  if good(s("appendix")) { render-appendix(s("appendix")) }
  if signed and good(s("acknowledgements")) {field([致谢：#s("acknowledgements")],size:9pt)}
  if good(s("bibliography")) {
    field([参考文献：],font:zh-strong,size:12pt,above:9pt,sticky:true)
    render-bib(s("bibliography"),size:8pt,leading:4pt,entry-spacing:4pt)
  }
}
