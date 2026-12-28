#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let get(k)={let v=meta.at(k,default:"");if v==none{""}else{v}}
  let sl(k)=slots.at(k,default:[])
  let ok(x)=x not in (none,[], "",[ ])
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(ok).dedup()
  let idx(u)=str(units.position(x=>x==u)+1)
  let translated(u)=all.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ns=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(idx)
    if ok(n){[#n#if units.len()>1 and ns.len()>0{super(ns.join(","))}#if a.name==get("corresponding_name") and ok(get("corresponding_name")){super("*")}]}
  }).filter(ok).join(if en{", "}else{[ #h(.6em)]})
  let addresses(en:false)={
    let items=units.filter(u=>not en or translated(u)!=none).map(u=>[
      #if units.len()>1{[#idx(u). ]}#if en{translated(u).name_en}else{u}
    ])
    if items.len()>0{[(#items.join(if en{[; ]}else{[；]}))]}
  }
  let row(c,fs:10.5pt,pitch:16pt,font:zh-serif,weight:"regular",at:left,above:0pt,below:0pt)=if ok(c){
    block(width:100%,breakable:true,above:above,below:below,{
      set text(font:font,size:fs,weight:weight,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:at==left)
      align(at,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:72pt,top:72pt,bottom:72pt),numbering:"1",number-align:center)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:6.5pt,spacing:6.5pt,justify:true)
  show link:set text(fill:black)
  show strong:set text(weight:"bold")
  let body=sl("body")
  let heads=body.fields().at("children",default:(body,)).filter(h=>h.func()==heading)
  let first=heads.at(0,default:none)
  let intro=first!=none and first.depth==1 and first.body in ([引言],[前言],[绪论],[Introduction]) and (heads.len()==1 or heads.at(1).depth==1)
  set heading(numbering:if intro{(..ns)=>{
    let p=ns.pos()
    if p.len()==1 and p.first()==1{[]}
    else{p.enumerate().map(((i,n))=>str(if i==0{n - 1}else{n})).join(".")}
  }}else{"1.1"})
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false,leading:6.5pt,spacing:6.5pt)
  show heading:set block(sticky:true,above:6.5pt,below:6.5pt)
  set math.equation(numbering:"(1)")
  set figure.caption(separator:h(.5em))
  show figure:set block(above:6.5pt,below:6.5pt)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show footnote.entry:set text(font:zh-serif,size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  row(meta.title,fs:18pt,pitch:25pt,font:zh-strong,weight:"bold",at:center,below:12pt)
  row(names(),fs:12pt,pitch:20pt,font:zh-serif,at:center)
  row(addresses(),fs:9pt,pitch:14pt,at:center,below:10pt)
  if named and ok(get("email")){row([E-mail: #get("email")],fs:9pt,pitch:14pt,at:center)}
  if named and (get("funding"),get("author_bio")).any(ok){
    place(bottom,float:true,clearance:12pt,{
      line(length:25%,stroke:.4pt)
      if ok(get("funding")){row([基金项目：#get("funding")],fs:9pt,pitch:13pt)}
      if ok(get("author_bio")){row([作者简介：#get("author_bio")],fs:9pt,pitch:13pt)}
    })
  }
  if ok(sl("abstract")){row([#text(font:zh-strong)[摘要：]#sl("abstract")],fs:10.5pt,pitch:16pt,font:zh-serif)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],fs:10.5pt,pitch:16pt,font:zh-serif)}
  if ok(get("clc")){row([#strong[中图分类号：]#get("clc")],fs:10pt,pitch:15pt)}
  if ok(get("title_en")){block(sticky:true,row(get("title_en"),fs:12pt,pitch:18pt,font:latin-serif,weight:"bold",at:center,above:12pt))}
  if ok(names(en:true)){row(names(en:true),fs:10.5pt,pitch:16pt,font:latin-serif,at:center)}
  if ok(addresses(en:true)){row(addresses(en:true),fs:9pt,pitch:14pt,font:latin-serif,at:center)}
  if ok(sl("abstract-en")){row([#strong[Abstract: ]#sl("abstract-en")],fs:10.5pt,pitch:16pt,font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],fs:10.5pt,pitch:16pt,font:latin-serif)}

  v(10pt)
  sl("body")
  if ok(sl("appendix")){
    let app-label = [附录]
    let app = sl("appendix")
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
  if named and ok(sl("acknowledgements")){row([#strong[致谢：]#sl("acknowledgements")])}
  if ok(sl("bibliography")){
    block(sticky:true,row([参考文献],fs:12pt,pitch:17pt,font:zh-strong,at:center,above:10pt,below:6pt))
    render-bib(sl("bibliography"),size:9pt,leading:5pt)
  }
}
