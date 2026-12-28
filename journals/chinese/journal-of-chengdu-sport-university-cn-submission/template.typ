#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Figure],table:[Table]))
  let p(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let entries=authors.map(a=>a.affiliation_list).flatten()
  let units=entries.map(a=>a.name).filter(has).dedup()
  let en-unit(u)={
    let a=entries.find(a=>a.name==u and has(a.at("name_en",default:none)))
    if a==none {none}else{a.name_en}
  }
  let author(a,en:false)={
    let name=if en {a.name_en}else{a.name}
    let ns=a.affiliation_list.map(x=>x.name).filter(x=>x in units).dedup().map(x=>str(units.position(y=>y==x)+1))
    [#name#if units.len()>1 and ns.len()>0 {super(ns.join(","))}]
  }
  let unit-list(en:false)=units.enumerate().filter(((i,u))=>not en or has(en-unit(u))).map(((i,u))=>[#if units.len()>1 {str(i+1)+". "}#if en {en-unit(u)}else{u}]).join("；")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7.5pt,spacing:7.5pt,justify:true)
  set footnote.entry(gap:7.5pt)
  show footnote.entry:set text(font:zh-serif,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt,justify:false)
  let row(c,font:zh-serif,weight:"regular",where:left,above:0pt,below:7.5pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,weight:weight)
    set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt,justify:where==left)
    align(where,c)
  })
  let notes=()
  for (k,l) in (("funding","基金项目"),("author_bio","第一作者简介"),("correspondence","通信作者简介")) {
    if has(p(k)){notes.push([#l：#p(k)])}
  }
  if units.len()>0 {notes.push([作者单位：#unit-list()])}
  if has(p("received")){notes.push([收稿日期：#p("received")])}
  row([#meta.title#if named and notes.len()>0 {footnote(numbering:_=>[],notes.join(linebreak()))}],weight:"bold",below:7.5pt)
  if named and notes.len()>0 {counter(footnote).update(0)}
  if authors.len()>0 {row(authors.map(a=>author(a)).join("，"),below:7.5pt)}
  if has(s("abstract")){row([#strong[摘 要：]#s("abstract")])}
  if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(p("clc")) or has(p("document_code")) {row([#if has(p("clc")){[#strong[中图分类号：]#p("clc")]} #h(2em) #if has(p("document_code")){[#strong[文献标志码：]#p("document_code")]}],below:7.5pt)}
  set heading(numbering:"1.1.1",supplement:[节])
  show heading:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:7.5pt,below:7.5pt)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:7.5pt)
  show figure.caption:set align(center)
  show figure:set block(above:7.5pt,below:7.5pt)
  set table(align:left+top)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:7.5pt,justify:false)
  s("body")
  if named and has(s("acknowledgements")){row([致谢],weight:"bold",above:7.5pt,sticky:true);s("acknowledgements")}
  if has(s("appendix")){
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
  if named and has(p("contribution")){row([#strong[作者贡献声明：]#p("contribution")],above:7.5pt)}
  if has(s("bibliography")) or has(s("bib_manual")){
    row([参　考　文　献],weight:"bold",where:center,above:7.5pt,below:7.5pt,sticky:true)
    render-bib(s("bibliography"),size:10.5pt,leading:7.5pt,hanging-indent:2em)
  }
  if has(p("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 {
    set text(font:latin-serif,lang:"en")
    if has(p("title_en")){row(p("title_en"),font:latin-serif,weight:"bold",where:center,above:7.5pt,below:7.5pt)}
    let ea=authors.filter(a=>has(a.at("name_en",default:none)))
    if ea.len()>0 {row(ea.map(a=>author(a,en:true)).join(", "),font:latin-serif,where:center)}
    if units.any(u=>has(en-unit(u))){row([(#unit-list(en:true))],font:latin-serif,where:center,below:7.5pt)}
    if has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0 {row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
    if has(p("clc")) or has(p("document_code")){row([#if has(p("clc")){[#strong[CLC number:] #p("clc")]} #h(2em) #if has(p("document_code")){[#strong[Document code:] #p("document_code")]}],font:latin-serif)}
  }
}
