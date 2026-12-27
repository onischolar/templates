#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Tab.]))
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let affiliations=authors.map(a=>a.affiliation_list).flatten()
  let units=affiliations.map(u=>u.name).filter(has).dedup()
  let en-unit(n)={
    let u=affiliations.find(u=>u.name==n and has(u.at("name_en",default:"")))
    if u==none {n}else{u.name_en}
  }
  let people(en:false)=authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let ids=a.affiliation_list.map(u=>u.name).filter(n=>n in units).dedup().map(n=>str(units.position(v=>v==n)+1))
    [#if en and has(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and ids.len()>0 {super(ids.join(","))}]
  }).join(if en {", "}else{"，"})
  let orgs(en:false)=units.enumerate().map(((i,u))=>[
    #if units.len()>1 {[#(i+1). ]}#if en {en-unit(u)}else{u}
  ]).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  set footnote.entry(separator:line(length:35%,stroke:.45pt),clearance:6pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:0pt,sticky:false)=block(width:100%,sticky:sticky,above:above,below:below,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:where==left)
    align(where,c)
  })
  let notes=if signed {
    (
      if has(m("received_date")) {[\[收稿日期\]　#m("received_date")]},
      if has(m("accepted_date")) {[\[录用日期\]　#m("accepted_date")]},
      if has(m("funding")) {[\[基金项目\]　#m("funding")]},
      if has(m("author_bio")) {[\[作者简介\]　#m("author_bio")]},
      if has(m("corresponding_bio")) {[\[通信作者\]　#m("corresponding_bio")]},
    ).filter(has)
  }else{()}
  let codes=()
  if has(m("article_number")) {codes.push([\[文章编号\]　#m("article_number")])}
  if has(m("doi")) {codes.push([DOI：#m("doi")])}
  if codes.len()>0 {row(codes.join([　　]),size:9pt,below:6pt)}
  row([#meta.title#if notes.len()>0 {footnote(numbering:_=>[],notes.join(linebreak()))}],size:16pt,font:zh-strong,weight:"bold",where:center,sticky:true,below:8pt)
  if notes.len()>0 {counter(footnote).update(0)}
  if authors.len()>0 {row(people(),size:12pt,where:center,sticky:true,below:4pt)}
  if units.len()>0 {row([（#orgs()）],where:center,below:6pt)}
  if has(s("abstract")) {row([#strong[\[摘　要\]]　#s("abstract")])}
  if meta.keywords_list.len()>0 {row([#strong[\[关键词\]]　#meta.keywords_list.join("；")])}
  let clc=()
  if has(m("classification")) {clc.push([\[中图分类号\]　#m("classification")])}
  if has(m("document_code")) {clc.push([\[文献标志码\]　#m("document_code")])}
  if clc.len()>0 {row(clc.join([　　]),below:6pt)}
  {
    set text(font:latin-serif,lang:"en")
    if has(m("title_en")) {row(m("title_en"),size:16pt,font:latin-serif,weight:"bold",where:center,sticky:true,above:8pt,below:6pt)}
    if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {row(people(en:true),font:latin-serif,where:center,sticky:true,below:4pt)}
    if units.len()>0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {row([(#orgs(en:true))],font:latin-serif,where:center,below:6pt)}
    if has(s("abstract-en")) {row([#strong[ABSTRACT]　#s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0 {row([#strong[KEYWORDS]　#meta.keywords_en_list.join("; ")],font:latin-serif,below:6pt)}
  }
  let body=s("body")
  let heads=if body==none {()}else{body.fields().at("children",default:(body,)).filter(c=>c.func()==heading)}
  let first=heads.at(0,default:none)
  let intro=first!=none and first.body in ([引言],[前言],[绪论])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if intro {
      if n.first()==1 {return []}
      n.at(0)-=1
    }
    numbering("1.1",..n)
  },supplement:[节])
  show heading.where(level:1):it=>if intro and it.body in ([引言],[前言],[绪论]) {[]}else{it}
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set block(above:5.25pt,below:5.25pt,sticky:true)
  let run-head(it)=context {
    let n=if it.numbering!=none {numbering(it.numbering,..counter(heading).at(it.location()))}else{[]}
    text(font:zh-strong,weight:"bold")[#n　#it.body　]
  }
  show heading.where(level:2):run-head
  show heading.where(level:3):run-head
  show heading.where(level:4):run-head
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:5.25pt,below:5.25pt)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  if has(body) {oni-run-in-headings(body,levels:(2,3,4))}
  if has(s("appendix")) {heading(numbering:none)[附录];oni-run-in-headings(s("appendix"),levels:(2,3,4))}
  if has(m("ethics")) {row([#strong[伦理审批：]#m("ethics")],above:6pt)}
  if signed and has(s("acknowledgements")) {row([#strong[致谢：]#s("acknowledgements")],above:6pt)}
  if has(m("conflict")) {row([#strong[利益冲突声明：]#m("conflict")],above:6pt)}
  if signed and has(m("contributions")) {row([#strong[作者贡献声明：]#m("contributions")])}
  let manual=s("bib_manual")
  let refs=s("bibliography")
  if has(refs) {
    row([\[参考文献\]],font:zh-strong,weight:"bold",sticky:true,above:6pt,below:5pt)
    set par(justify:false)
    render-bib(refs,size:9pt,leading:4.5pt,entry-spacing:4.5pt)
  }
}
