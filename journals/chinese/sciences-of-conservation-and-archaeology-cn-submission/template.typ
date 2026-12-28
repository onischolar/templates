#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(continued: (page,last) => if page == 0 {none} else {
    block(width:100%,align(right,[（续表#counter(figure.where(kind:table)).display()）]))
  })
  let has(x) = x not in (none,"",[],[ ])
  let param(k) = meta.at(k,default:"")
  let part(k) = slots.at(k,default:none)
  let writers = if meta.is_blind {()} else {meta.authors}
  let units = writers.map(a=>a.at("affiliation_list",default:())).flatten()
  let orgs = units.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:writers.map(a=>a.name))
  set page(paper:"a4",margin:20mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let lineblock(body,face:zh-serif,size:10pt,weight:"regular",where:center,after:5pt,sticky:true) = block(width:100%,above:0pt,below:after,sticky:sticky,{
    set text(font:face,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:size*.5,spacing:size*.5,justify:false)
    align(where,body)
  })
  let author(a,en:false) = {
    let name=a.at("name_en",default:"")
    if en and has(name) {name} else {a.name}
    let ids=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in orgs).dedup()
    if orgs.len()>1 and ids.len()>0 {super(ids.map(n=>str(orgs.position(x=>x==n)+1)).join(","))}
  }
  let affiliations(en:false) = {
    let out=()
    for (i,n) in orgs.enumerate() {
      let entry=units.find(u=>u.name==n and has(u.at("name_en",default:"")))
      let value=if en {if entry!=none {entry.name_en}} else {n}
      if has(value) {out.push(if orgs.len()>1 {[#(i+1). #value]} else {value})}
    }
    out.join(if en {"; "} else {"；"})
  }
  let summary(label,contents,en:false) = block(width:100%,inset:(left:8mm,right:8mm),above:0pt,below:4pt,{
    set text(font:if en {latin-serif} else {zh-serif},size:9.5pt)
    set par(first-line-indent:0pt,leading:4.75pt,spacing:4.75pt,justify:true)
    text(font:if en {latin-serif} else {zh-strong},weight:"bold",label)
    contents
  })
  if has(param("article_type")) {lineblock([· #param("article_type") ·],face:zh-kai,where:left,after:8pt)}
  lineblock(meta.title,face:zh-strong,size:18pt,weight:"bold",after:10pt)
  if writers.len()>0 {
    lineblock(writers.map(a=>author(a)).join("，"),face:zh-kai,size:11pt)
    if orgs.len()>0 {lineblock([［#affiliations()］],size:9pt,sticky:false)}
  }
  if not meta.is_blind {
    let notes=()
    for (k,label) in (("received_date","收稿日期："),("revised_date","修回日期："),("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","通讯地址：")) {
      if has(param(k)) {notes.push([#label#param(k)])}
    }
    if notes.len()>0 {
      place(bottom,float:true,clearance:7pt,block(width:100%,{
        set text(font:zh-serif,size:8pt)
        set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
        line(length:35%,stroke:.45pt)
        for n in notes {n;parbreak()}
      }))
    }
  }
  if has(part("abstract")) {summary("摘要：",part("abstract"))}
  if meta.keywords_list.len()>0 {summary("关键词：",meta.keywords_list.join("；"))}
  if has(param("clc")) {summary("中图分类号：",param("clc"))}
  if has(param("document_code")) {summary("文献标识码：",param("document_code"))}
  if has(param("doi")) {summary("DOI: ",param("doi"))}
  let body=part("body")
  let first=if has(body) {body.at("children",default:(body,)).find(x=>x.func()==heading and x.at("depth",default:1)==1)} else {none}
  let off=if first!=none and first.body in ([引言],[前言],[绪论]) {1} else {0}
  set heading(numbering:(..n)=>{
    let seq=n.pos()
    if seq.len()>0 {(seq.first()-off,..seq.slice(1)).map(str).join(".")}
  })
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-serif,size:12pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show heading:set block(above:6pt,below:5.25pt,sticky:true)
  set figure(numbering:"1")
  show figure:set block(above:5.25pt,below:5.25pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  show: oni-caption-en-above
  set math.equation(numbering:"(1)",number-align:end)
  if has(body) {body}
  if has(part("appendix")) {
    let app-label = [附录]
    let app = part("appendix")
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
  if not meta.is_blind and has(part("acknowledgements")) {heading(numbering:none)[致谢];part("acknowledgements")}
  if has(part("bibliography")) {
    block(width:100%,above:6pt,below:5pt,sticky:true,text(font:zh-strong,size:10pt,weight:"bold")[参考文献：])
    set par(justify:false)
    render-bib(part("bibliography"),size:8.5pt,leading:4.5pt,entry-spacing:4.5pt)
  }
  if has(param("title_en")) or has(part("abstract-en")) or meta.keywords_en_list.len()>0 {
    pagebreak(weak:true)
    if has(param("title_en")) {
      lineblock(param("title_en"),face:latin-serif,size:14pt,weight:"bold",after:10pt)
      if writers.len()>0 {
        lineblock(writers.map(a=>author(a,en:true)).join(", "),face:latin-serif,size:11pt)
        let a=affiliations(en:true)
        if has(a) {lineblock(emph([［#a］]),face:latin-serif,size:9pt,sticky:false)}
      }
    }
    if has(part("abstract-en")) {summary("Abstract: ",part("abstract-en"),en:true)}
    if meta.keywords_en_list.len()>0 {summary("Key words: ",meta.keywords_en_list.join("; "),en:true)}
  }
}
