#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(v)=v not in (none,"",[],[ ])
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let authors=if meta.is_blind{()}else{meta.authors}
  let all-units=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let units=all-units.map(a=>a.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let author-line(a,english:false)={
    let translated=a.at("name_en",default:"")
    if english and has(translated){translated}else{a.name}
    let belongs=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in units).dedup()
    if belongs.len()>0 and units.len()>1{super(belongs.map(n=>str(units.position(x=>x==n)+1)).join(","))}
    if a.at("corresponding",default:false){super([\*])}
  }
  let org-line(english:false)={
    let out=()
    for (i,n) in units.enumerate(){
      let u=all-units.find(a=>a.name==n and has(a.at("name_en",default:"")))
      let s=if english{if u!=none{u.name_en}}else{n}
      if has(s){out.push(if units.len()>1{[#(i+1). #s]}else{s})}
    }
    out.join(if english{"; "}else{"；"})
  }
  let centerline(body,font:zh-serif,size:10.5pt,weight:"regular",after:5.25pt,keep:true)=block(width:100%,above:0pt,below:after,sticky:keep,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:size*.5,spacing:size*.5,justify:false)
    align(center,body)
  })
  let summary(label,body,english:false)=block(width:100%,above:0pt,below:5.25pt,{
    let s=if english{10.5pt}else{9pt}
    set text(font:if english{latin-serif}else{zh-serif},size:s)
    set par(first-line-indent:(amount:2em,all:true),leading:s*.5,spacing:s*.5,justify:true)
    text(font:if english{latin-serif}else{zh-strong},weight:"bold",label)
    body
  })
  centerline(meta.title,font:zh-strong,size:16pt,after:8pt)
  if authors.len()>0{
    centerline(authors.map(a=>author-line(a)).join("，"),font:zh-fangsong,size:12pt)
    if units.len()>0{centerline([( #org-line() )],size:9pt,keep:false)}
  }
  if has(slot("abstract")){summary("摘　要：",slot("abstract"))}
  if meta.keywords_list.len()>0{summary("关键词：",meta.keywords_list.join("；"))}
  let codes=()
  for (key,label) in (("clc","中图分类号："),("document_code","文献标识码："),("article_number","文章编号：")){
    if has(field(key)){codes.push([#label#field(key)])}
  }
  if codes.len()>0{summary("",codes.join(h(1.5em)))}
  if has(field("doi")){summary("DOI: ",field("doi"),english:true)}
  if has(field("title_en")){
    centerline(field("title_en"),font:latin-serif,size:14pt,weight:"bold",after:8pt)
    if authors.len()>0{
      centerline(authors.map(a=>author-line(a,english:true)).join(", "),font:latin-serif,size:10.5pt,weight:"bold")
      let eng=org-line(english:true)
      if has(eng){centerline([( #eng )],font:latin-serif,size:10.5pt,keep:false)}
    }
  }
  if has(slot("abstract-en")){summary("Abstract: ",slot("abstract-en"),english:true)}
  if meta.keywords_en_list.len()>0{summary("Key words: ",meta.keywords_en_list.join("; "),english:true)}
  let manuscript=slot("body")
  let heads=if has(manuscript){manuscript.at("children",default:(manuscript,)).filter(h=>h.func()==heading)}else{()}
  let first=heads.first(default:none)
  let next=heads.at(1,default:none)
  let intro=first!=none and first.body in ([引言],[前言],[绪论]) and first.at("depth",default:1)==1
  let hidden=intro and (next==none or next.at("depth",default:1)==1)
  set heading(numbering:(..n)=>{
    let seq=n.pos()
    if seq.len()>0{
      if intro and seq.first()==1 and seq.len()==1{none}
      else{(seq.first() - (if intro{1}else{0}),..seq.slice(1)).map(str).join(".")}
    }
  })
  show heading:set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-serif,size:14pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:10.5pt)
  show heading.where(level:3):set text(font:zh-kai,size:10.5pt)
  show heading:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show heading:set block(above:6pt,below:5.25pt,sticky:true)
  show heading.where(level:1):it=>if hidden and it.body==first.body{[]}else{it}
  show ref:it=>if intro and it.element!=none and it.element.func()==heading and it.element.body==first.body{link(it.target,it.element.body)}else{it}
  set figure(numbering:"1")
  show figure:set block(above:5.25pt,below:5.25pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-strong,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  set math.equation(numbering:"(1)",number-align:end)
  if has(manuscript){manuscript}
  if has(slot("appendix")){
    let app-label = [附录]
    let app = slot("appendix")
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }
    let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(numbering: app-item-number)
    show figure.where(kind: table): set figure(numbering: app-item-number)
    show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    app
  }
  if not meta.is_blind and has(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
  if has(slot("bibliography")){
    block(width:100%,above:6pt,below:4.5pt,sticky:true,align(center,[
      #text(font:zh-strong,size:10.5pt)[参 考 文 献]
      #linebreak()
      #text(font:latin-serif,size:10.5pt,weight:"bold")[References]
    ]))
    set par(justify:false)
    render-bib(slot("bibliography"),size:9pt,leading:4.5pt,entry-spacing:4.5pt)
  }
  if not meta.is_blind{
    for (key,label) in (("author_bio","作者简介："),("funding","基金项目："),("corresponding_info","通信作者："),("contact_address","通讯地址："),("received_date","收稿日期："),("revised_date","修回日期：")){
      if has(field(key)){
        block(width:100%,above:5.25pt,{
          set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
          text(font:zh-strong,weight:"bold",label)
          field(key)
        })
      }
    }
  }
}
