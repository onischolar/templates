#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Tab.]))
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let all-units=authors.map(a=>a.affiliation_list).flatten()
  let unit-names=all-units.map(u=>u.name).filter(has).dedup()
  let byline(en:false)=authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in unit-names).dedup().map(u=>str(unit-names.position(x=>x==u)+1))
    [#if en and has(a.at("name_en",default:"")) {a.name_en}else{a.name}#if unit-names.len()>1 and ids.len()>0 {super(ids.join(","))}]
  }).join(if en {[　　]}else{[　　]})
  let addresses(en:false)=unit-names.enumerate().map(((i,u))=>{
    let a=all-units.find(v=>v.name==u and has(v.at("name_en",default:"")))
    [#if unit-names.len()>1 [#(i+1). ]#if en and a!=none {a.name_en}else{u}]
  }).join(if en {"; "}else{[　]})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:90pt,y:72pt),numbering:none)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:13.5pt,spacing:13.5pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:13.5pt,leading:13.5pt,indent:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:indent,leading:leading,spacing:leading,justify:pos==left)
    align(pos,c)
  })
  row([#meta.title#if signed and has(m("funding")) {super("*")}],size:22pt,font:zh-strong,pos:center,leading:12pt,below:24pt,sticky:true)
  if authors.len()>0 {row(byline(),size:14pt,font:zh-fangsong,pos:center,sticky:true)}
  if unit-names.len()>0 {row([（#addresses()）],font:zh-kai,pos:center,leading:13.5pt,below:24pt)}
  if signed and has(m("funding")) {
    footnote(numbering:n=>[],{
      set text(font:zh-serif,size:9pt)
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
      [#text("*") 基金项目：#m("funding")]
    })
    counter(footnote).update(0)
  }
  if has(s("abstract")) {row([#text(font:zh-strong)[摘要：]#s("abstract")],indent:2em)}
  if meta.keywords_list.len()>0 {row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],indent:2em)}
  let descriptors=(("classification","中图分类号"),("document_code","文献标识码"),("doi","DOI")).filter(((k,l))=>has(m(k)))
  if descriptors.len()>0 {row(descriptors.map(((k,l))=>[#text(font:zh-strong)[#l：]#m(k)]).join([　　]))}
  if has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {
    if has(m("title_en")) {row(m("title_en"),font:latin-serif,size:14pt,weight:"bold",pos:center,above:12pt,below:24pt,sticky:true)}
    if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {row(byline(en:true),font:latin-serif,pos:center,sticky:true)}
    if unit-names.len()>0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {row([( #addresses(en:true) )],font:latin-serif,pos:center)}
    if has(s("abstract-en")) {row([*Abstract:* #s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0 {row([*Keywords:* #meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  let body=s("body")
  let first=if body==none {none}else{body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)}
  let intro=first!=none and first.body in ([引言],[前言],[绪论],[Introduction])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    numbering("1.1.1",..(if intro {(n.first()-1,)+n.slice(1)}else{n}))
  },supplement:[节])
  show heading:set text(font:zh-strong,size:10.5pt)
  show heading.where(level:1):set text(font:zh-fangsong,size:14pt)
  show heading.where(level:3):set text(font:zh-kai,size:10.5pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:13.5pt,below:13.5pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:0pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:11pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:13.5pt,below:13.5pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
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
  if has(s("appendix")) { render-appendix(s("appendix")) }
  if signed and has(s("acknowledgements")) {row([致谢：#s("acknowledgements")])}
  let refs=s("bibliography")
  if has(refs) {
    row([参考文献],size:9pt,font:zh-strong,pos:center,above:20pt,sticky:true)
    render-bib(refs,size:9pt,leading:10.5pt,entry-spacing:10.5pt)
  }
  if signed {
    if has(m("author_bio")) {row([第一作者简介：#m("author_bio")],size:9pt,leading:10.5pt)}
    if has(m("corresponding_bio")) {row([通信作者：#m("corresponding_bio")],size:9pt,leading:10.5pt)}
    if has(m("confidentiality")) {row([涉密声明：#m("confidentiality")],size:9pt,leading:10.5pt)}
  }
}
