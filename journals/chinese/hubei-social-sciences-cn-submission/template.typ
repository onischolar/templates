#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:))={
  show:oni-academic-defaults
  let exists(x)=x not in (none,"",[],[ ])
  let val(k)=meta.at(k,default:"")
  let section(k)=slots.at(k,default:none)
  let authors=if meta.is_blind{()}else{meta.authors}
  let institutes=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let units=institutes.map(u=>u.name).filter(exists).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set footnote(numbering:"①")
  set footnote.entry(indent:0pt,gap:3pt,clearance:9pt)
  show footnote.entry:set text(font:zh-serif,size:9.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let display(c,size:11pt,font:zh-serif,weight:"regular",position:left,after:5pt,sticky:false)=block(width:100%,sticky:sticky,below:after,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:position==left)
    align(position,c)
  })
  let author-names(en:false)=authors.map(a=>{
    let e=a.at("name_en",default:"")
    if en and exists(e){e}else{a.name}
    let ids=a.at("affiliation_list",default:()).map(u=>u.name).filter(u=>u in units).dedup()
    if units.len() > 1 and ids.len() > 0{super(ids.map(u=>str(units.position(x=>x==u)+1)).join(","))}
  }).join(if en{", "}else{"　"})
  let author-units(en:false)={
    let rows=()
    for (i,u) in units.enumerate(){
      let a=institutes.find(x=>x.name==u and exists(x.at("name_en",default:"")))
      let value=if en{if a!=none{a.name_en}}else{u}
      if exists(value){rows.push(if units.len() > 1{[#(i+1). #value]}else{value})}
    }
    rows.join(if en{"; "}else{"；"})
  }
  if exists(val("column_name")){display(val("column_name"),font:zh-kai)}
  display(meta.title,size:20pt,font:zh-strong,position:center,after:9pt,sticky:true)
  if authors.len() > 0{
    display(author-names(),size:13pt,position:center,sticky:true)
    if exists(author-units()){display([（#author-units()）],size:10.5pt,position:center)}
  }
  if exists(section("abstract")){display([#strong[摘　要：]#section("abstract")],font:zh-kai,sticky:meta.keywords_list.len() > 0)}
  if meta.keywords_list.len() > 0{display([#strong[关键词：]#meta.keywords_list.join("；")])}
  let codes=()
  for (k,label) in (("clc","中图分类号："),("document_code","文献标识码："),("article_number","文章编号：")){
    if exists(val(k)){codes.push([#strong[#label]#val(k)])}
  }
  if codes.len() > 0{display(codes.join(h(1.5em)),size:9.5pt)}
  if exists(val("doi")){display([DOI：#val("doi")],size:9.5pt)}
  let author-info=if meta.is_blind{()}else{
    (("author_bio","作者简介："),("funding","基金项目："),("corresponding_info","通信作者："),("contact_address","联系方式：")).filter(x=>exists(val(x.first())))
  }
  if author-info.len() > 0{
    let footer=block(width:100%,{
      set text(size:9.5pt,font:zh-serif)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      line(length:30%,stroke:.5pt)
      for (key,label) in author-info{[#strong[#label]#val(key)];parbreak()}
    })
    context{if measure(footer,width:160mm).height < 50mm{place(bottom,float:true,clearance:8pt,footer)}else{footer}}
  }
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{[（#numbering("一",n.last())）]}
    else if n.len()==3{numbering("1.",n.last())}
    else{[（#n.last()）]}
  })
  show heading:set text(font:zh-strong,size:12pt,weight:"regular")
  show heading.where(level:1):set text(size:13pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:7pt,below:6pt,sticky:true)
  show heading:set align(left)
  show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
  show:oni-figures.with(layout:p=>{
    p.words
    if p.kind==table{
      block(width:100%,sticky:true,below:7pt,align(center,p.captions))
      align(center,p.body)
    }else{
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note!=none{block(width:100%,above:3pt,align(left,text(size:9pt,p.note)))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  if exists(section("body")){section("body")}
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
  if exists(section("appendix")){ render-appendix(section("appendix")) }
  if not meta.is_blind and exists(section("acknowledgements")){heading(numbering:none)[致谢];section("acknowledgements")}
  if exists(section("bibliography")){
    display([参考文献：],font:zh-strong,sticky:true)
    {set par(justify:false);render-bib(section("bibliography"),size:10.5pt,leading:4pt,entry-spacing:4pt)}
  }
  if exists(val("title_en")) or exists(section("abstract-en")) or meta.keywords_en_list.len() > 0{
    v(8pt)
    if exists(val("title_en")){display(val("title_en"),font:latin-serif,size:13pt,weight:"bold",position:center,sticky:true)}
    if authors.len() > 0{
      display(author-names(en:true),font:latin-serif,position:center)
      if exists(author-units(en:true)){display([( #author-units(en:true) )],font:latin-serif,size:10pt,position:center)}
    }
    if exists(section("abstract-en")){display([#strong[Abstract: ]#section("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len() > 0{display([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
}
