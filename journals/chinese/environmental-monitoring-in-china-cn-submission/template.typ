#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show: oni-academic-defaults
  let filled(v)=v not in (none,"",[],[ ])
  let val(k)=meta.at(k,default:"")
  let part(k)=slots.at(k,default:none)
  let authors=if meta.is_blind{()}else{meta.authors}
  let organizations=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let names=organizations.map(u=>u.name).filter(filled).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let member(a,en:false)={
    let english=a.at("name_en",default:"")
    if en and filled(english){english}else{a.name}
    let belongs=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in names).dedup()
    if belongs.len()>0 and names.len()>1{super(belongs.map(n=>str(names.position(v=>v==n)+1)).join(","))}
    if a.at("corresponding",default:false){super([\*])}
  }
  let affiliations(en:false)={
    let lines=()
    for (i,n) in names.enumerate(){
      let u=organizations.find(x=>x.name==n and filled(x.at("name_en",default:"")))
      let value=if en{if u!=none{u.name_en}else{none}}else{n}
      if filled(value){lines.push(if names.len()>1{[#(i+1). #value]}else{value})}
    }
    lines.join(linebreak())
  }
  let centerline(body,font:zh-serif,size:10.5pt,weight:"regular",after:5.25pt,sticky:true)=block(width:100%,above:0pt,below:after,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
    align(center,body)
  })
  let summary(label,body,en:false)=block(width:100%,above:0pt,below:5.25pt,{
    set text(font:if en{latin-serif}else{zh-kai},size:10pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:true)
    text(font:if en{latin-serif}else{zh-strong},weight:"bold",label)
    body
  })
  let notes=()
  if not meta.is_blind{
    for (k,label) in (("received_date","收稿日期："),("revised_date","修订日期："),("funding","基金项目："),("author_bio","第一作者简介："),("corresponding_info","通信作者："),("contact_address","通讯地址：")){
      if filled(val(k)){notes.push([#label#val(k)])}
    }
  }
  set footnote(numbering:n=>str(calc.max(1,n - (if notes.len()>0{1}else{0}))))
  set footnote.entry(separator:line(length:35%,stroke:.5pt),indent:0pt,clearance:8pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  centerline(meta.title,font:zh-strong,size:18pt,weight:"bold",after:8pt)
  if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()))}
  if authors.len()>0{
    centerline(authors.map(a=>member(a)).join("，"),font:zh-kai,size:12pt)
    if names.len()>0{centerline(affiliations(),size:9.5pt,sticky:false)}
  }
  if filled(part("abstract")){summary("摘　要：",part("abstract"))}
  if meta.keywords_list.len()>0{summary("关键词：",meta.keywords_list.join("；"))}
  let codes=()
  for (k,n) in (("clc","中图分类号："),("document_code","文献标志码："),("article_number","文章编号：")){
    if filled(val(k)){codes.push([#n#val(k)])}
  }
  if codes.len()>0{summary("",codes.join(h(1.5em)))}
  if filled(val("doi")){summary("DOI: ",val("doi"),en:true)}
  if filled(val("title_en")){
    centerline(val("title_en"),font:latin-serif,size:12pt,weight:"bold",after:6pt)
    if authors.len()>0{
      centerline(authors.map(a=>member(a,en:true)).join(", "),font:latin-serif,size:10.5pt)
      let en=affiliations(en:true)
      if filled(en){centerline(en,font:latin-serif,size:9.5pt,sticky:false)}
    }
  }
  if filled(part("abstract-en")){summary("Abstract: ",part("abstract-en"),en:true)}
  if meta.keywords_en_list.len()>0{summary("Keywords: ",meta.keywords_en_list.join("; "),en:true)}
  let manuscript=part("body")
  let headings=if filled(manuscript){manuscript.at("children",default:(manuscript,)).filter(x=>x.func()==heading)}else{()}
  let first=headings.first(default:none)
  let intro=first!=none and first.body in ([引言],[前言],[绪论]) and first.at("depth",default:1)==1
  let next=headings.at(1,default:none)
  let hidden-intro=intro and (next==none or next.at("depth",default:1)==1)
  let offset=if intro{1}else{0}
  let count(..ns)={
    let n=ns.pos()
    if n.len()>0{
      if intro and n.first()==1 and n.len()==1{none}else{(n.first() - offset,..n.slice(1)).map(str).join(".")}
    }
  }
  set heading(numbering:count)
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-serif,size:12pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show heading:set block(above:6pt,below:5.25pt,sticky:true)
  show heading.where(level:1):it=>{
    if hidden-intro and it.body==first.body{[]}
    else{it}
  }
  show ref:it=>{
    if intro and it.element!=none and it.element.func()==heading and it.element.body==first.body{
      link(it.target,it.element.body)
    }else{it}
  }
  set figure(numbering:"1")
  show figure:set block(above:5.25pt,below:5.25pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(font:zh-serif,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  set math.equation(numbering:"(1)",number-align:end)
  if filled(manuscript){manuscript}
  if filled(part("appendix")){render-appendix(part("appendix"))}
  if not meta.is_blind and filled(part("acknowledgements")){heading(numbering:none)[致谢];part("acknowledgements")}
  if filled(part("bibliography")){
    heading(numbering:none)[参考文献（References）：]
    set par(justify:false)
    render-bib(part("bibliography"),size:9pt,leading:4.5pt,entry-spacing:4.5pt)
  }
}
