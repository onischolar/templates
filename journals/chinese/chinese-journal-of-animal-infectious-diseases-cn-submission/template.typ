#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let present(x) = x not in (none, "", [], [ ])
  let field(k) = meta.at(k, default: "")
  let part(k) = slots.at(k, default: none)
  let people = if meta.is_blind { () } else { meta.authors }
  let all-affiliations = people.map(a=>a.at("affiliation_list", default:())).flatten()
  let groups = all-affiliations.map(a=>a.name).filter(present).dedup()
  set document(title:meta.title, author:people.map(a=>a.name))
  set page(paper:"a4", margin:25.4mm, numbering:"1", number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:.85em,bottom-edge:.15em)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let byline(a, english:false) = {
    let english-name = a.at("name_en",default:"")
    if english and present(english-name) { english-name } else { a.name }
    let affiliations = a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in groups).dedup()
    if affiliations.len()>0 and groups.len()>1 { super(affiliations.map(n=>str(groups.position(x=>x==n)+1)).join(",")) }
    if a.at("corresponding",default:false) { super([\*]) }
  }
  let unit-text(english:false) = {
    let lines = ()
    for (i,n) in groups.enumerate() {
      let a = all-affiliations.find(x=>x.name==n and present(x.at("name_en",default:"")))
      let line = if english { if a!=none {a.name_en} } else {n}
      if present(line) {lines.push(if groups.len()>1{[#(i+1). #line]}else{line})}
    }
    lines.join(if english {"; "}else{"；"})
  }
  let centerline(body,face:zh-serif,size:10.5pt,weight:"regular",ital:false,after:5.25pt,keep:true) = block(width:100%,sticky:keep,above:0pt,below:after,{
    set text(font:face,size:size,weight:weight,style:if ital{"italic"}else{"normal"})
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    align(center,body)
  })
  let summary(label,body,english:false) = block(width:100%,above:0pt,below:4.5pt,{
    set text(font:if english {latin-serif}else{zh-kai},size:9pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:true)
    text(font:if english {latin-serif}else{zh-strong},weight:"bold",label)
    body
  })
  let notes=()
  if not meta.is_blind {
    for (key,label) in (("received_date","收稿日期："),("revised_date","修回日期："),("author_bio","作者简介："),("funding","基金项目："),("corresponding_info","通信作者："),("contact_address","通讯地址：")) {
      if present(field(key)) {
        notes.push([#text(font:zh-strong,weight:"bold",label)#field(key)])
      }
    }
  }
  set footnote(numbering:n=>str(calc.max(1,n - (if notes.len()>0 {1}else{0}))))
  set footnote.entry(separator:line(length:35%,stroke:.5pt),indent:0pt,clearance:8pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  centerline(meta.title,face:zh-strong,size:22pt,weight:"regular",after:9pt)
  if notes.len()>0 { footnote(numbering:_=>[],notes.join(linebreak())) }
  if people.len()>0 {
    centerline(people.map(a=>byline(a)).join("，"),face:zh-fangsong,size:12pt)
    if groups.len()>0 { centerline([( #unit-text() )],face:latin-serif.slice(0,3)+zh-sans,size:10.5pt,keep:false) }
  }
  if present(part("abstract")){summary("摘要：",part("abstract"))}
  if meta.keywords_list.len()>0{summary("关键词：",meta.keywords_list.join("；"))}
  let codes=()
  for (key,label) in (("clc","中图分类号："),("document_code","文献标识码："),("article_number","文章编号：")){
    if present(field(key)){codes.push([#text(font:zh-strong,weight:"bold",label)#field(key)])}
  }
  if codes.len()>0 {summary("",codes.join(h(1.5em)))}
  if present(field("doi")) {summary("DOI: ",field("doi"),english:true)}
  if present(field("title_en")){
    centerline(upper(field("title_en")),face:latin-serif,size:14pt,after:6pt)
    if people.len()>0{
      centerline(people.map(a=>byline(a,english:true)).join("，"),face:latin-serif,size:10.5pt)
      let english-units=unit-text(english:true)
      if present(english-units){centerline([( #english-units )],face:latin-serif,size:9pt,ital:true,keep:false)}
    }
  }
  if present(part("abstract-en")){summary("Abstract: ",part("abstract-en"),english:true)}
  if meta.keywords_en_list.len()>0{summary("Key words: ",meta.keywords_en_list.join("; "),english:true)}
  let manuscript=part("body")
  let first=if present(manuscript){manuscript.at("children",default:(manuscript,)).find(x=>x.func()==heading and x.at("depth",default:1)==1)}else{none}
  let introduction=first!=none and first.body in ([引言],[前言],[绪论])
  set heading(numbering:(..n)=>{
    let v=n.pos()
    if v.len()>0{
      if introduction and v.first()==1 and v.len()==1 {none}
      else {(v.first() - (if introduction{1}else{0}),..v.slice(1)).map(str).join(".")}
    }
  })
  show heading.where(level:1):set text(font:zh-strong,size:14pt,weight:"regular")
  show heading.where(level:1):set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show heading.where(level:1):set block(above:6pt,below:5.25pt,sticky:true)
  let inline-heading(it,font) = context {
    let number=if it.numbering!=none {numbering(it.numbering,..counter(heading).at(it.location()))}else{[]}
    [#h(-21pt)#text(font:font,size:10.5pt,weight:"regular")[#number#h(1em)#it.body#h(2em)]]
  }
  show heading.where(level:2):it=>inline-heading(it,zh-strong)
  show heading.where(level:3):it=>inline-heading(it,zh-kai)
  show heading.where(level:4):it=>inline-heading(it,zh-serif)
  show heading.where(level:5):it=>inline-heading(it,zh-serif)
  show ref:it=>{
    if introduction and it.element!=none and it.element.func()==heading and it.element.body==first.body {link(it.target,it.element.body)}
    else{it}
  }
  set figure(numbering:"1")
  show figure:set block(above:5.25pt,below:5.25pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-strong,size:9pt,weight:"bold",top-edge:1em,bottom-edge:0pt)
  show figure.caption:set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:p=>{
    p.words
    if p.kind==table{
      block(width:100%,sticky:true,below:4pt,align(center,p.captions))
      align(center,p.body)
    }else{
      align(center,p.body)
      block(width:100%,above:4pt,align(center,p.captions))
    }
    if p.note!=none {block(width:100%,above:3pt,align(left,text(font:zh-kai,size:9pt,p.note)))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  if present(manuscript) {oni-run-in-headings(manuscript,levels:(2,3,4,5))}
  if present(part("appendix")){heading(numbering:none)[附录];oni-run-in-headings(part("appendix"),levels:(2,3,4,5))}
  if not meta.is_blind and present(part("acknowledgements")){heading(numbering:none)[致谢];part("acknowledgements")}
  if present(part("bibliography")){
    block(width:100%,above:6pt,below:4.5pt,sticky:true,text(font:zh-strong,size:9pt)[参考文献])
    set par(justify:false)
    render-bib(part("bibliography"),size:9pt,leading:4.5pt,entry-spacing:4.5pt)
  }
}
