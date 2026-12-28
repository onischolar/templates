#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let ok(x)=x not in (none,[],[ ],"",())
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let units=authors.map(a=>a.affiliation_list).flatten().map(u=>u.name).filter(ok).dedup()
  let names=authors.map(a=>{
    let ns=a.affiliation_list.map(u=>u.name).filter(ok).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#a.name#if units.len()>1 and ns.len()>0{super(ns.join(","))}]
  }).join(h(1em))
  let addresses=units.enumerate().map(((i,u))=>if units.len()>1{[#(i+1).#u]}else{u}).join("；")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3.5pt,spacing:3.5pt,justify:true)
  let row(c,font:zh-serif,size:10.5pt,weight:"regular",pos:center,above:0pt,below:0pt,sticky:false)=if ok(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:pos==left)
      align(pos,c)
    })
  }
  row(meta.title,font:zh-strong,size:16pt,above:6pt,below:8pt,sticky:true)
  if not blind{
    row(names,sticky:true)
    if units.len()>0{row([（#addresses）],below:6pt)}
    if ok(g("funding")){row([#strong[基金项目：]#g("funding")],pos:left,below:5pt)}
  }
  if ok(s("abstract")){row([#strong[摘要：]#s("abstract")],pos:left,above:4pt)}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("　")],pos:left,below:5pt)}
  set heading(numbering:(..ns)=>{
    let nums=ns.pos()
    if nums.len()==1{numbering("一、",nums.last())}
    else if nums.len()==2{numbering("（一）",nums.last())}
    else if nums.len()==3{numbering("（1）",nums.last())}
    else{numbering("1.",nums.last())}
  })
  show heading:set text(font:zh-strong,size:10.5pt,weight:"regular")
  show heading.where(level:2):set text(font:zh-serif,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,weight:"regular")
  show heading:set par(first-line-indent:2em,leading:3.5pt,spacing:3.5pt,justify:false)
  show heading:set block(above:3.5pt,below:3.5pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:7pt,below:7pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.7em))
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
  show figure.caption:set align(center)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table:set text(font:zh-serif,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  if ok(s("body")){s("body")}
  if ok(s("appendix")){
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
  if not blind and ok(s("acknowledgements")){row([致谢：],font:zh-strong,pos:left,sticky:true);s("acknowledgements")}
  if ok(s("bibliography")){
    row([参考文献：],font:zh-strong,pos:left,above:7pt,sticky:true)
    render-bib(s("bibliography"),size:10.5pt,leading:3.5pt,hanging-indent:0pt)
  }
  if ok(g("title_en")){row(g("title_en"),font:latin-serif,size:12pt,weight:"bold",above:8pt,sticky:true)}
  if ok(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,pos:left)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif,pos:left)}
  if not blind{
    if ok(g("bio")){row([#strong[作者简介：]#g("bio")],pos:left,above:8pt)}
    let es=authors.map(a=>a.at("email",default:"")).filter(ok).dedup().join("；")
    let contact=if ok(g("contact")){g("contact")}else{es}
    if ok(contact){row([#strong[联系方式：]#contact],pos:left)}
  }
}
