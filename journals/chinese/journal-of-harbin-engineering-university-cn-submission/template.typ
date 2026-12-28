#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let named=not meta.is_blind
  let people=if named {meta.authors}else{()}
  let aff=people.map(a=>a.affiliation_list).flatten()
  let units=aff.map(a=>a.name).filter(has).dedup()
  let names(en:false)=people.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let idx=a.affiliation_list.map(u=>u.name).filter(x=>x in units).dedup().map(x=>str(units.position(y=>y==x)+1))
    let cor=a.at("corresponding",default:false)
    [#if en and has(a.at("name_en",default:"")) {a.name_en}else{a.name}#if idx.len()>0 or cor {super([#idx.join(",")#if cor {text("*")}])}]
  }).join(if en {", "}else{"，"})
  let addresses(en:false)=units.enumerate().map(((i,u))=>{
    let a=aff.find(x=>x.name==u and has(x.at("name_en",default:"")))
    [#(i+1). #if en and a!=none {a.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,size:11pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:6pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:pos==left)
    align(pos,c)
  })
  row(meta.title,font:zh-strong,size:18pt,weight:"bold",pos:center,below:10pt,sticky:true)
  if people.len()>0 {row(names(),size:12pt,pos:center,sticky:true)}
  if units.len()>0 {row([（#addresses()）],size:10.5pt,pos:center)}
  if has(slot("abstract")) {row([#strong[摘要：]#slot("abstract")])}
  if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("；")])}
  let codes=()
  if has(field("classification")) {codes.push([中图分类号：#field("classification")])}
  if has(field("document_code")) {codes.push([文献标志码：#field("document_code")])}
  if codes.len()>0 {row(codes.join("　"),size:10pt)}
  let english=has(field("title_en")) or has(slot("abstract-en")) or meta.keywords_en_list.len()>0 or people.any(oni-a => oni-a.at("name_en", default: "") not in (none, ""))
  if english {
    if has(field("title_en")) {row(field("title_en"),font:latin-serif,size:14pt,weight:"bold",pos:center,above:7pt,sticky:true)}
    if people.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {row(names(en:true),font:latin-serif,pos:center,sticky:true)}
    if units.len()>0 and (people.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or people.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {row([(#addresses(en:true))],font:latin-serif,size:10.5pt,pos:center)}
    if has(slot("abstract-en")) {row([#strong[Abstract: ]#slot("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0 {row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  let data=("funding","author_bio","corresponding_bio","contact_email","contact_phone")
  if named and data.any(k=>has(field(k))) {
    let notes=block(width:100%,{
      line(length:30%,stroke:.4pt)
      for (k,label) in (("funding","基金项目"),("author_bio","作者简介"),("corresponding_bio","通信作者"),("contact_email","电子邮箱"),("contact_phone","联系电话")) {
        if has(field(k)) {row([#label：#field(k)],size:9pt,below:4pt)}
      }
    })
    context {
      if measure(notes,width:160mm).height<=120pt {place(bottom,float:true,clearance:7pt,notes)}
      else {notes}
    }
  }
  set heading(numbering:"1.1.1.1",supplement:[节])
  show heading:set block(above:8pt,below:6pt,sticky:true)
  show heading:set text(font:zh-strong,weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set text(size:14pt)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:7pt,below:7pt)
  set table(align:left+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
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
  if has(slot("appendix")) { render-appendix(slot("appendix")) }
  if named and has(slot("acknowledgements")) {row([致谢：#slot("acknowledgements")],above:7pt)}
  let manual=slot("bib_manual")
  let refs=slot("bibliography")
  if has(refs) {
    row([参考文献],font:zh-strong,size:12pt,weight:"bold",above:8pt,sticky:true)
    render-bib(refs,size:10.5pt,leading:5pt,entry-spacing:5pt)
  }
}
