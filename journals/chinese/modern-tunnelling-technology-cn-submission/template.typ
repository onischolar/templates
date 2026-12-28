#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:), slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let p(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let entries=authors.map(a=>a.affiliation_list).flatten()
  let units=entries.map(a=>a.name).filter(has).dedup()
  let translated-unit(u)={
    let a=entries.find(a=>a.name==u and has(a.at("name_en",default:none)))
    if a==none {none}else{a.name_en}
  }
  let author-name(a,en:false)={
    let name=if en {a.name_en}else{a.name}
    let numbers=a.affiliation_list.map(x=>x.name).filter(x=>x in units).dedup().map(x=>str(units.position(y=>y==x)+1))
    [#name#if units.len()>1 and numbers.len()>0 {super(numbers.join(","))}]
  }
  let affiliation-list(en:false)=units.enumerate().filter(((i,u))=>not en or has(translated-unit(u))).map(((i,u))=>[
    #if units.len()>1 {str(i+1)+". "}
    #if en {translated-unit(u)}else{u}
  ]).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:11pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
  let row(c,size:11pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:5.5pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:pos==left)
    align(pos,c)
  })
  let notes=()
  for (k,l) in (("funding","基金项目"),("author_bio","作者简介"),("contact","联系方式")) {
    if has(p(k)){notes.push([#l：#p(k)])}
  }
  set footnote.entry(gap:5.5pt)
  show footnote.entry:set text(font:zh-serif,size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  row([#meta.title#if named and notes.len()>0 {footnote(numbering:_=>[],notes.join(linebreak()))}],size:17pt,weight:"bold",pos:center,below:11pt)
  if named and notes.len()>0 {counter(footnote).update(0)}
  if authors.len()>0 {row(authors.map(a=>author-name(a)).join("，"),size:12pt,pos:center)}
  if units.len()>0 {row([（#affiliation-list()）],size:10.5pt,pos:center,below:11pt)}
  if has(s("abstract")){row([#strong[摘　要：]#s("abstract")])}
  if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(p("clc")) or has(p("document_code")) {
    row([#if has(p("clc")){[#strong[中图分类号：]#p("clc")]} #h(2em) #if has(p("document_code")){[#strong[文献标识码：]#p("document_code")]}])
  }
  set heading(numbering:(..ns)=>{
    let levels=ns.pos()
    if levels.len()>3 {numbering("(1)",levels.last())}
    else {numbering("1.1.1",..levels)}
  },supplement:[节])
  show heading:set text(font:zh-sans,size:11pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:5.5pt,below:5.5pt)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.5pt)
  show figure.caption:set align(center)
  show figure:set block(above:5.5pt,below:5.5pt)
  set table(align:left+top)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:5.5pt,justify:false)
  s("body")
  if named and has(s("acknowledgements")) {
    row([致谢],weight:"bold",above:5.5pt,sticky:true)
    s("acknowledgements")
  }
  if has(s("appendix")) {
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
  if has(s("bibliography")) or has(s("bib_manual")) {
    row([参考文献],weight:"bold",above:5.5pt,sticky:true)
    render-bib(s("bibliography"),size:10.5pt,leading:5.5pt,hanging-indent:2em)
  }
  if has(p("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 {
    set text(font:latin-serif,lang:"en")
    if has(p("title_en")) {
      row(p("title_en"),size:13pt,font:latin-serif,weight:"bold",pos:center,above:11pt,below:5.5pt)
    }
    let ea=authors.filter(a=>has(a.at("name_en",default:none)))
    if ea.len()>0 {row(ea.map(a=>author-name(a,en:true)).join(", "),font:latin-serif,pos:center)}
    if units.any(u=>has(translated-unit(u))) {
      row([(#affiliation-list(en:true))],size:10.5pt,font:latin-serif,pos:center)
    }
    if has(s("abstract-en")) {row([#strong[Abstract:] #s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0 {row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
}
