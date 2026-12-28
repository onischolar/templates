#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let has(v) = v not in (none,"",[],[ ])
  let field(k) = meta.at(k,default:"")
  let part(k) = slots.at(k,default:none)
  let people=if meta.is_blind {()} else {meta.authors}
  let affiliations=people.map(a=>a.at("affiliation_list",default:())).flatten()
  let orgs=affiliations.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  let geometry=(paper:"a4",margin:(left:23mm,right:23mm,top:25mm,bottom:25.4mm),numbering:"1",number-align:bottom+center)
  set page(..geometry,columns:2)
  set columns(gutter:7.48mm)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.1pt,spacing:5.1pt,justify:true)
  let centerline(contents,face:zh-serif,size:9pt,weight:"regular",after:5pt,sticky:true)=block(width:100%,above:0pt,below:after,sticky:sticky,{
    set text(font:face,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:size*.5,spacing:size*.5,justify:false)
    align(center,contents)
  })
  let author(a,en:false)={
    let n=a.at("name_en",default:"")
    if en and has(n) {n} else {a.name}
    let ids=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in orgs).dedup()
    if orgs.len()>1 and ids.len()>0 {super(ids.map(n=>str(orgs.position(x=>x==n)+1)).join(","))}
  }
  let units(en:false)={
    let out=()
    for (i,n) in orgs.enumerate(){
      let entry=affiliations.find(u=>u.name==n and has(u.at("name_en",default:"")))
      let v=if en {if entry!=none {entry.name_en}} else {n}
      if has(v) {out.push(if orgs.len()>1 {[#(i+1). #v]} else {v})}
    }
    out.join(if en {"; "} else {"；"})
  }
  let summary(label,contents,en:false)=block(width:100%,inset:(left:6mm,right:6mm),above:0pt,below:5pt,{
    set text(font:if en {latin-serif} else {zh-serif},size:if en {10.5pt} else {9pt})
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:true)
    text(font:if en {latin-serif} else {zh-strong},weight:"bold",label)
    contents
  })
  let front()={
    if has(field("doi")) {summary("DOI: ",field("doi"),en:true)}
    centerline(meta.title,face:zh-strong,size:16pt,weight:"regular",after:9pt)
    if people.len()>0 {
      centerline(people.map(a=>author(a)).join("，"),face:zh-kai,size:14pt,after:5pt)
      if orgs.len()>0 {centerline([（#units()）],size:9pt,sticky:false,after:8pt)}
    }
    if has(part("abstract")) {summary("摘要：",part("abstract"))}
    if meta.keywords_list.len()>0 {summary("关键词：",meta.keywords_list.join("；"))}
    let codes=()
    for (key,label) in (("clc","中图分类号："),("document_code","文献标志码："),("article_number","文章编号：")){
      if has(field(key)) {codes.push([#text(font:zh-strong,label)#field(key)])}
    }
    if codes.len()>0 {summary("",codes.join(h(2em)))}
    if has(field("title_en")){
      v(5pt)
      centerline(field("title_en"),face:latin-serif,size:14pt,weight:"bold",after:7pt)
      if people.len()>0{
        centerline(people.map(a=>author(a,en:true)).join(", "),face:latin-serif,size:10.5pt)
        let u=units(en:true)
        if has(u) {centerline([( #u )],face:latin-serif,size:10.5pt,sticky:false,after:8pt)}
      }
    }
    if has(part("abstract-en")) {summary("Abstract: ",part("abstract-en"),en:true)}
    if meta.keywords_en_list.len()>0 {summary("Key words: ",meta.keywords_en_list.join("; "),en:true)}
  }
  let notes=()
  if not meta.is_blind {
    for (k,label) in (("received_date","收稿日期："),("revised_date","修订日期："),("published_online","网络出版时间："),("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","通讯地址：")){
      if has(field(k)) {notes.push([#label#field(k)])}
    }
  }
  let note-block()=block(width:100%,{
    set text(font:zh-serif,size:9pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
    line(length:40%,stroke:.5pt)
    for n in notes {n;parbreak()}
  })
  let body=part("body")
  let first=if has(body){body.at("children",default:(body,)).find(x=>x.func()==heading and x.at("depth",default:1)==1)}else{none}
  let offset=if first!=none and first.body in ([引言],[前言],[绪论]) {1} else {0}
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()>0 {(n.first()-offset,..n.slice(1)).map(str).join(".")}
  })
  show heading:set text(font:zh-strong,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:false)
  show heading:set block(above:7.8pt,below:7.8pt,sticky:true)
  show heading.where(level:2):set block(above:5.1pt,below:5.1pt,sticky:true)
  show heading.where(level:3):set block(above:5.1pt,below:5.1pt,sticky:true)
  set figure(numbering:"1")
  show figure:set block(above:5.1pt,below:5.1pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  show: oni-caption-en-above
  set math.equation(numbering:"(1)",number-align:end)
  context {
    let front-h=measure(block(width:100%,front()),width:164mm).height
    let note-h=if notes.len()>0 {measure(note-block(),width:164mm).height} else {0pt}
    if front-h+note-h+40pt>246mm {
      set page(..geometry,columns:1)
      if notes.len()>0 {place(bottom,float:true,clearance:7pt,note-block())}
      front()
      set page(..geometry,columns:2)
    } else {
      place(top,scope:"parent",float:true,clearance:8pt,block(width:100%,front()))
      if notes.len()>0 {place(bottom,scope:"parent",float:true,clearance:7pt,note-block())}
    }
    if has(body){body}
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
    if has(part("appendix")) { render-appendix(part("appendix")) }
    if not meta.is_blind and has(part("acknowledgements")) {heading(numbering:none)[致谢];part("acknowledgements")}
    if has(part("bibliography")){
      block(width:100%,above:6pt,below:5pt,sticky:true,text(font:zh-strong,size:10.5pt)[参考文献：])
      set par(justify:false)
      render-bib(part("bibliography"),size:9pt,leading:4.5pt,entry-spacing:4.5pt)
    }
  }
}
