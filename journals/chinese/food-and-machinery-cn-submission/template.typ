#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures.with(translated:(image:[Figure],table:[Table]))
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(v)=v not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(has).dedup()
  let id(u)=str(units.position(v=>v==u)+1)
  let eng(u)=all.find(v=>v.name==u and has(v.at("name_en",default:"")))
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(v=>v in units and (not en or eng(v)!=none)).dedup().map(id)
    if has(n){[#if not en and n.len()==2{n.first();h(2em);n.last()}else{n}#if units.len()>1 and ids.len()>0{super(ids.join(","))}]}
  }).filter(has).join(h(3em))
  let aff(en:false)={
    let rows=units.filter(u=>not en or eng(u)!=none).map(u=>[#if units.len()>1{[#id(u). ]}#if en{eng(u).name_en}else{u}])
    if rows.len()>0{if en{[(#rows.join("; "))]}else{[（#rows.join("；")）]}}
  }
  let emails=authors.map(a=>a.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let row(c,size:9pt,font:zh-serif,bold:false,a:left,sticky:false)=if has(c){
    block(width:100%,above:4.5pt,below:4.5pt,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:size*.5,spacing:size*.5,justify:a==left)
      if a==left{c}else{align(a,c)}
    })
  }
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  row(meta.title,size:18pt,font:zh-strong,bold:true,a:center,sticky:true)
  row(p("title_en"),size:16pt,font:latin-serif,bold:true,a:center,sticky:true)
  row(names(),size:10.5pt,font:zh-kai,a:center,sticky:true)
  row(names(en:true),size:10.5pt,font:latin-serif,a:center,sticky:true)
  row(aff(),size:9pt,font:zh-kai,a:center,sticky:true)
  row(aff(en:true),size:9pt,font:latin-serif,a:center,sticky:true)
  if not meta.is_blind and (has(p("author_bio")) or has(p("correspondence")) or has(p("funding")) or has(p("received")) or emails.len()>0){
    footnote(numbering:_=>[],{
      if has(p("funding")){[基金项目：#p("funding")];parbreak()}
      if has(p("author_bio")){[作者简介：#p("author_bio")];parbreak()}
      if has(p("correspondence")){[通信作者：#p("correspondence")];parbreak()}
      if emails.len()>0{[电子邮箱：#emails.join("；")];parbreak()}
      if has(p("received")){[收稿日期：#p("received")]}
    })
    counter(footnote).update(0)
  }
  if has(s("abstract")){row([#text(font:zh-strong,weight:"bold")[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")])}
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  set heading(numbering:(..ns)=>{
    let v=ns.pos()
    if v.len()>3{numbering("（1）",v.last())}
    else{numbering("1.1",..v)}
  })
  show heading:set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-strong,size:14pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show heading:set align(left)
  show heading:it=>{
    let intro=it.level==1 and it.body in ([引言],[前言],[序言],[概述])
    if intro{counter(heading).update(0)}
    else{block(width:100%,above:5.25pt,below:5.25pt,sticky:true,[
      #if it.numbering!=none{counter(heading).display(it.numbering);h(2em)}
      #it.body
    ])}
  }
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(size:9pt,font:zh-serif)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  if has(s("body")){s("body")}
  if not meta.is_blind and has(s("acknowledgements")){row([致谢：#s("acknowledgements")])}
  if has(s("bibliography")) or has(s("bib_manual")){
    row([参考文献],size:10.5pt,font:zh-strong,bold:true,sticky:true)
    if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:4.5pt,hanging-indent:1.5em)}
    else{render-bib(s("bib_manual"),size:9pt,leading:4.5pt,hanging-indent:1.5em)}
  }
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
}
