#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-caption-en-above
  show: oni-figures.with(translated:(image:[Figure],table:[Table]))
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let good(v)=v not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(a=>a.name).filter(good).dedup()
  let english-authors = authors.filter(a => good(a.at("name_en", default: "")))
  let names(en:false)=(if en { english-authors } else { authors }).map(a=>{
    let ns=a.affiliation_list.map(u=>u.name).filter(n=>n in units).dedup().map(n=>str(units.position(v=>v==n)+1))
    [#if en and good(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and ns.len()>0 {super(ns.join(","))}]
  }).join(if en {", "}else{[，]})
  let addr(en:false)=units.enumerate().map(((i,u))=>{
    let alt=all.find(a=>a.name==u and good(a.at("name_en",default:"")))
    [#if units.len()>1 [#(i+1). ]#if en and alt!=none {alt.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:203mm,height:291mm,margin:(left:37pt,right:37pt,top:45pt,bottom:45pt),columns:2,header:context{
    set text(font:zh-serif,size:8pt)
    let p=counter(page).get().first()
    grid(columns:(1fr,auto),align:(left,right),[中国学校卫生　Chin J Sch Health],[· #p ·])
    line(length:100%,stroke:.4pt)
  })
  set columns(gutter:15pt)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:4.5pt,spacing:4.5pt,justify:true)
  let row(c,font:zh-serif,size:10.5pt,weight:"regular",pos:left,above:0pt,below:4pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:pos==left)
    align(pos,c)
  })
  let front={
    if good(m("doi")) or good(m("article_kind")) {
      row([#if good(m("doi")) [DOI　#m("doi")]#h(1fr)#if good(m("article_kind")) [· #m("article_kind") ·]],size:9pt,below:8pt)
    }
    row(meta.title,size:17pt,font:zh-strong,pos:center,sticky:true,below:10pt)
    if authors.len()>0 {row(names(),font:zh-kai,size:10.5pt,pos:center,sticky:true)}
    if units.len()>0 {row(addr(),size:9pt,pos:center,below:9pt)}
    if good(s("abstract")) {row([#text(font:zh-strong)[【摘要】]　#s("abstract")],size:9pt)}
    if meta.keywords_list.len()>0 {row([#text(font:zh-strong)[【关键词】]　#meta.keywords_list.join("；")],size:9pt)}
    let codes=()
    if good(m("classification")) {codes.push([【中图分类号】　#m("classification")])}
    if good(m("document_type")) {codes.push([【文献标识码】　#m("document_type")])}
    if good(m("article_id")) {codes.push([【文章编号】　#m("article_id")])}
    if codes.len()>0 {row(codes.join("　"),size:9pt)}
    if good(m("title_en")) or good(s("abstract-en")) or meta.keywords_en_list.len()>0 or english-authors.len() > 0 {
      if good(m("title_en")) {row(m("title_en"),size:12pt,font:latin-serif,weight:"bold",pos:center,above:6pt,sticky:true)}
      if english-authors.len() > 0 {row(names(en:true),size:9pt,font:latin-serif,pos:center,sticky:true)}
      if units.len()>0 and (english-authors.len() > 0 or all.any(a => good(a.at("name_en", default: "")))) {row(addr(en:true),size:8.5pt,font:latin-serif,weight:"regular",pos:center)}
      if good(s("abstract-en")) {row([*【Abstract】*　#s("abstract-en")],size:9pt,font:latin-serif)}
      if meta.keywords_en_list.len()>0 {row([*【Keywords】*　#meta.keywords_en_list.join("; ")],size:9pt,font:latin-serif)}
    }
  }
  let notes=()
  if signed {
    if good(m("funding")) {notes.push([【基金项目】　#m("funding")])}
    if good(m("author_bio")) {notes.push([【作者简介】　#m("author_bio")])}
    if good(m("correspondence")) {notes.push([【通信作者】　#m("correspondence")])}
    else {
      let cs=authors.filter(a=>a.at("corresponding",default:false) and good(a.at("email",default:"")))
      if cs.len()>0 {notes.push([【通信作者】　#cs.map(a=>[#a.name，E-mail：#a.email]).join("；")])}
    }
  }
  let nt={
    set text(font:zh-serif,size:8pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    notes.join(linebreak())
  }
  context {
    let tall=measure(front,width:501pt).height + measure(nt,width:501pt).height > 650pt
    if tall or not good(s("body")) {
      set page(columns:1)
      if notes.len()>0 {
        footnote(numbering:n=>[],nt)
        counter(footnote).update(0)
      }
      front
    }else{
      place(top,scope:"parent",float:true,front)
      if notes.len()>0 {
        footnote(numbering:n=>[],nt)
        counter(footnote).update(0)
      }
    }
  }
  let body=s("body")
  let first=if body==none {none}else{body.at("children",default:(body,)).find(v=>v.func()==heading and v.depth==1)}
  let intro=first!=none and first.body in ([引言],[绪论],[前言],[Introduction])
  set heading(numbering:(..a)=>{
    let n=a.pos()
    if intro and n.len()==1 and n.first()==1 {[]}
    else {numbering("1.1.1",..(if intro {(n.first() - 1,)+n.slice(1)}else{n}))}
  },supplement:[节])
  show heading:set text(font:zh-strong,size:10.5pt)
  show heading.where(level:1):set text(size:11pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:6pt,below:4.5pt,sticky:true)
  show heading.where(level:1):it=>if intro and it.body==first.body {[]}else{it}
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:5pt,below:5pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  body
  if good(s("appendix")) {
    let app-label = [附录]
    let app = s("appendix")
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
  if good(m("ethics")) {row([*伦理声明*　#m("ethics")],size:9pt)}
  if good(m("conflict")) {row([*利益冲突声明*　#m("conflict")],size:9pt)}
  if signed and good(m("contributions")) {row([*作者贡献声明*　#m("contributions")],size:9pt)}
  if signed and good(s("acknowledgements")) {row([*致谢*　#s("acknowledgements")],size:9pt)}
  if good(s("bibliography")) {
    row([参考文献],size:11pt,font:zh-strong,above:7pt,sticky:true)
    render-bib(s("bibliography"),size:8pt,leading:4.5pt,entry-spacing:4.5pt)
  }
}
