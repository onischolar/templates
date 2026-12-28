#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let filled(x) = x not in (none,"",[],[ ])
  let setting(k) = meta.at(k,default:"")
  let section(k) = slots.at(k,default:none)
  let people = if meta.is_blind {()} else {meta.authors}
  let affs = people.map(a=>a.at("affiliation_list",default:())).flatten()
  let keys = affs.map(a=>a.name).filter(filled).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:.85em,bottom-edge:.15em)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let credit(a,en:false) = {
    let translated=a.at("name_en",default:"")
    if en and filled(translated){translated}else{a.name}
    let assoc=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in keys).dedup()
    if keys.len()>1 and assoc.len()>0{
      super(assoc.map(n=>str(keys.position(k=>k==n)+1)).join(","))
    }
    if a.at("corresponding",default:false){super([\*])}
  }
  let orgs(en:false) = {
    let arr=()
    for (i,k) in keys.enumerate(){
      let a=affs.find(u=>u.name==k and filled(u.at("name_en",default:"")))
      let val=if en{if a!=none{a.name_en}else{none}}else{k}
      if filled(val){arr.push(if keys.len()>1{[#(i+1). #val]}else{val})}
    }
    arr.join(linebreak())
  }
  let centerline(content,font:zh-serif,size:12pt,weight:"regular",after:6pt,sticky:true)=block(width:100%,above:0pt,below:after,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    align(center,content)
  })
  let abstract-line(title,content,en:false)=block(width:100%,above:0pt,below:6pt,{
    set text(font:if en{latin-serif}else{zh-kai},size:if en{12pt}else{12pt})
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:true)
    text(font:if en{latin-serif}else{zh-strong},weight:"bold",title)
    content
  })
  let first-note=()
  if not meta.is_blind{
    for (k,label) in (("received_date","收稿日期："),("revised_date","修回日期："),("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","通信地址：")){
      if filled(setting(k)){first-note.push([#label#setting(k)])}
    }
  }
  set footnote(numbering:n=>str(calc.max(1,n - (if first-note.len()>0{1}else{0}))))
  set footnote.entry(separator:line(length:35%,stroke:.5pt),indent:0pt,clearance:8pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  if filled(setting("doi")){abstract-line("DOI: ",setting("doi"),en:true)}
  centerline(meta.title,font:zh-strong,size:20pt,weight:"bold",after:9pt)
  if first-note.len()>0{footnote(numbering:_=>[],first-note.join(linebreak()))}
  if people.len()>0{
    centerline(people.map(a=>credit(a)).join("，"),font:zh-fangsong,size:14pt)
    if keys.len()>0{centerline([( #orgs() )],size:10.5pt,sticky:false)}
  }
  if filled(section("abstract")){abstract-line("摘　要：",section("abstract"))}
  if meta.keywords_list.len()>0{abstract-line("关键词：",meta.keywords_list.join("；"))}
  let codes=()
  for (k,label) in (("clc","中图分类号："),("document_code","文献标识码："),("article_number","文章编号：")){
    if filled(setting(k)){codes.push([#label#setting(k)])}
  }
  if codes.len()>0{abstract-line("",codes.join(h(1em)))}
  if filled(setting("title_en")){
    centerline(setting("title_en"),font:latin-sans,size:14pt,after:8pt)
    if people.len()>0{
      centerline(people.map(a=>credit(a,en:true)).join(", "),font:latin-serif,size:12pt)
      let en-units=orgs(en:true)
      if filled(en-units){centerline([( #en-units )],font:latin-serif,size:10.5pt,sticky:false)}
    }
  }
  if filled(section("abstract-en")){abstract-line("Abstract: ",section("abstract-en"),en:true)}
  if meta.keywords_en_list.len()>0{abstract-line("Keywords: ",meta.keywords_en_list.join("; "),en:true)}
  let manuscript=section("body")
  let first=if filled(manuscript){manuscript.at("children",default:(manuscript,)).find(h=>h.func()==heading and h.at("depth",default:1)==1)}else{none}
  let introductory=first!=none and first.body in ([引言],[前言],[绪论])
  let numbering-fn(..v)={
    let args=v.pos()
    if args.len()>0{
      if introductory and args.first()==1{none}else{(args.first() - (if introductory{1}else{0}),..args.slice(1)).map(str).join(".")}
    }
  }
  set heading(numbering:numbering-fn)
  show heading:set text(font:zh-strong,weight:"bold",size:12pt)
  show heading.where(level:1):set text(font:zh-serif,size:14pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:7pt,below:6pt,sticky:true)
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(font:zh-serif,size:10pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  set math.equation(numbering:"(1)",number-align:end)
  if filled(manuscript){manuscript}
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
  if filled(section("appendix")){ render-appendix(section("appendix")) }
  if not meta.is_blind and filled(section("acknowledgements")){heading(numbering:none)[致谢];section("acknowledgements")}
  if filled(section("bibliography")){
    heading(numbering:none)[参考文献（References）：]
    set par(justify:false)
    render-bib(section("bibliography"),size:10pt,leading:5pt,entry-spacing:5pt)
  }
}
