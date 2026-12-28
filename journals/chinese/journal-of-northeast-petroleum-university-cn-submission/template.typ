#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-caption-en-above
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let good(v)=v not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let all-units=authors.map(a=>a.affiliation_list).flatten()
  let units=all-units.map(a=>a.name).filter(good).dedup()
  let names(en:false)=authors.map(a=>{
    let ids=a.affiliation_list.map(u=>u.name).filter(x=>x in units).dedup().map(x=>str(units.position(y=>y==x)+1))
    [#if en and good(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and ids.len()>0 {super(ids.join(","))}]
  }).join(if en {", "}else{[，]})
  let addresses(en:false)=units.enumerate().map(((i,u))=>{
    let a=all-units.find(v=>v.name==u and good(v.at("name_en",default:"")))
    [#if units.len()>1 [#(i+1). ]#if en and a!=none {a.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:216mm,height:303mm,margin:(left:70pt,right:70pt,top:100pt,bottom:75pt),numbering:"1",footer:context {
    set text(font:latin-serif,size:8.5pt)
    align(if calc.odd(counter(page).get().first()) {right}else{left},counter(page).display("1"))
  },header:context{
    let p=counter(page).get().first()
    set text(font:zh-serif,size:8pt)
    if p==1 {
      grid(columns:(1fr,1fr),align:(left,right),
        [#text(font:zh-serif,size:9pt)[东 北 石 油 大 学 学 报]#linebreak()#text(font:latin-serif,size:7.5pt)[JOURNAL OF NORTHEAST PETROLEUM UNIVERSITY]],
        [#if good(m("volume")) [第 #m("volume") 卷　]#if good(m("issue")) [第 #m("issue") 期　]#if good(m("publication_date")) {m("publication_date")}])
    }else{
      grid(columns:(1fr,2fr,1fr),align:(left,center,right),
        [#if good(m("issue")) [第 #m("issue") 期]],
        [东 北 石 油 大 学 学 报],
        [#if good(m("volume")) [第 #m("volume") 卷]])
    }
    line(length:100%,stroke:.4pt)
  })
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5pt,spacing:5pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:5pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:pos==left)
    align(pos,c)
  })
  if good(m("doi")) {row([DOI: #m("doi")],size:8pt,below:7pt)}
  row(meta.title,size:20pt,font:zh-strong,pos:center,below:12pt,sticky:true)
  if authors.len()>0 {row(names(),size:12pt,font:zh-fangsong,pos:center,sticky:true)}
  if units.len()>0 {row([（#addresses()）],size:9pt,pos:center,below:9pt)}
  if good(s("abstract")) {row([#text(font:zh-strong)[摘　要：]#s("abstract")],size:9pt)}
  if meta.keywords_list.len()>0 {row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],size:9pt)}
  let metadata=()
  for (k,tag) in (("classification","中图分类号"),("document_code","文献标识码"),("article_number","文章编号")) {
    if good(m(k)) {metadata.push([#text(font:zh-strong)[#tag：]#m(k)])}
  }
  if metadata.len()>0 {row(metadata.join([　　]),size:8.5pt,below:10pt)}
  let notes=()
  if named {
    if good(m("received_date")) {notes.push([收稿日期：#m("received_date")])}
    if good(m("editor")) {notes.push([编辑：#m("editor")])}
    if good(m("funding")) {notes.push([基金项目：#m("funding")])}
    if good(m("author_bio")) {notes.push([作者简介：#m("author_bio")])}
    if good(m("corresponding_bio")) {notes.push([通信作者：#m("corresponding_bio")])}
    if good(m("postal_contact")) {notes.push([通信地址：#m("postal_contact")])}
    let emails=authors.filter(a=>good(a.at("email",default:""))).map(a=>[#a.name：#a.email])
    if emails.len()>0 {notes.push([E-mail：#emails.join("；")])}
  }
  if notes.len()>0 {
    footnote(numbering:n=>[],{
      set text(font:zh-serif,size:7.5pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      for value in notes {block(value)}
    })
    counter(footnote).update(0)
  }
  let b=s("body")
  let first=if b==none {none}else{b.at("children",default:(b,)).find(v=>v.func()==heading and v.depth==1)}
  let intro=first!=none and first.body in ([引言],[绪论],[前言],[Introduction])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    numbering("1.1.1",..(if intro {(n.first() - 1,)+n.slice(1)}else{n}))
  },supplement:[节])
  show heading:set text(font:zh-strong,size:10.5pt)
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:8pt,below:5pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  b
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
  if named and good(s("acknowledgements")) {row([致谢：#s("acknowledgements")],size:10pt)}
  let refs=s("bibliography")
  if good(refs) {
    row([参考文献 (References):],size:13pt,font:zh-strong,above:8pt,sticky:true)
    render-bib(refs,size:8pt,leading:4.5pt,entry-spacing:4.5pt)
  }
  if good(m("title_en")) or good(s("abstract-en")) or meta.keywords_en_list.len()>0 {
    pagebreak(weak:true)
    row([Abstracts],size:14pt,font:latin-serif,weight:"bold",pos:center,below:12pt,sticky:true)
    if good(m("title_en")) {row(m("title_en"),size:13pt,font:latin-serif,weight:"bold",sticky:true,below:8pt)}
    if authors.len()>0 {row(names(en:true),font:latin-serif,size:11pt)}
    if units.len()>0 {row([( #addresses(en:true) )],font:latin-serif,size:10pt)}
    if good(s("abstract-en")) {row([*Abstract:* #s("abstract-en")],font:latin-serif,size:10.5pt)}
    if meta.keywords_en_list.len()>0 {row([*Key words:* #meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt)}
  }
}
