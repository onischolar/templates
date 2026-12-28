#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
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
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let g(k)={let x=meta.at(k,default:"");if x==none{""}else{x}}
  let sl(k)=slots.at(k,default:[])
  let ok(x)=x not in (none,[],"",[ ])
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(ok).dedup()
  let translated(u)=all.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let num(u)=str(units.position(x=>x==u)+1)
  let names(en:false)=authors.map(a=>{
    let name=a.at(if en{"name_en"}else{"name"},default:"")
    let idx=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or translated(u)!=none)).dedup().map(num)
    if ok(name){[#name#if units.len()>1 and idx.len()>0{super(idx.join(","))}#if a.name==g("corresponding_name") and ok(g("corresponding_name")){super("*")}]}
  }).filter(ok).join(", ")
  let addresses(en:false)={
    let items=units.filter(u=>not en or translated(u)!=none).map(u=>[
      #if units.len()>1{[#num(u). ]}#if en{translated(u).name_en}else{u}
    ])
    if items.len()>0{[(#items.join(if en{[; ]}else{[；]}))]}
  }
  let blue=rgb("#4472C4")
  let red=rgb("#C00000")
  let pink=rgb("#CC3399")
  let brown=rgb("#996633")
  let violet=rgb("#7030A0")
  let row(c,fs:10.5pt,pitch:15pt,font:zh-serif,weight:"regular",fill:black,at:left,style:"normal",above:0pt,below:0pt)=if ok(c){
    block(width:100%,breakable:true,above:above,below:below+pitch - fs,{
      set text(font:font,size:fs,weight:weight,fill:fill,style:style,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:at==left)
      align(at,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  show:oni-academic-defaults
  show:oni-caption-en-above
  set page(paper:"a4",margin:(x:56.7pt,top:65.2pt,bottom:42.5pt),footer:context{
    align(if calc.odd(here().page()){right}else{left},text(font:zh-serif,size:26pt,fill:brown,[#text(size:12pt)[•] #counter(page).display() #text(size:12pt)[•]]))
  },footer-descent:6pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:6.5pt,spacing:6.5pt,justify:true)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  show link:set text(fill:black)
  let badge(c)=text(font:zh-strong,fill:pink,weight:"bold",c)
  let front()={
    if ok(g("category")){row([【#g("category")】],fs:10.5pt,pitch:17pt,font:zh-strong,weight:"bold",fill:pink)}
    row(meta.title,fs:18pt,pitch:24pt,font:zh-strong,weight:"bold",fill:blue,above:12pt,below:3pt)
    row(g("subtitle"),fs:14pt,pitch:20pt,font:zh-strong,fill:blue,below:3pt)
    row(names(),fs:12pt,pitch:20pt,font:zh-kai,fill:blue,below:3.6pt)
    for u in units{row([#if units.len()>1{[#num(u). ]}#u],fs:10pt,pitch:17pt,below:1.5pt)}
    if ok(sl("abstract")){row([#badge[摘要：]#sl("abstract")],fs:9pt,pitch:14pt,font:zh-kai)}
    if meta.keywords_list.len()>0{row([#badge[关键词：]#meta.keywords_list.join("；")],fs:9pt,pitch:14pt,font:zh-kai)}
    if (g("clc"),g("document_code")).any(ok){
      row([#if ok(g("clc")){[#badge[中图分类号：]#g("clc")]}#if ok(g("document_code")){h(2em);[#badge[文献标志码：]#g("document_code")]}],fs:9pt,pitch:14pt)
    }
  }
  let notes()={
    if not blind and (g("funding"),g("author_bio"),g("corresponding_bio")).any(ok){
      v(3.75pt)
      line(length:32%,stroke:.4pt+violet)
      for (k,n) in (("funding","基金项目："),("author_bio","第一作者："),("corresponding_bio","通信作者：")){
        if ok(g(k)){row([#badge(n)#g(k)],fs:7.5pt,pitch:13pt)}
      }
      v(1.25pt)
    }
  }
  let english()={
    row(g("title_en"),fs:10.5pt,pitch:14pt,font:latin-serif,weight:"bold",fill:blue,above:3pt)
    row(names(en:true),fs:10pt,pitch:14pt,font:latin-serif,fill:blue,above:3pt,below:3pt)
    for u in units{let tr=translated(u);if tr!=none{row([#if units.len()>1{[#num(u). ]}#tr.name_en],fs:9pt,pitch:14pt,font:latin-serif,below:3pt)}}
    if ok(sl("abstract-en")){row([#badge[Abstract: ]#sl("abstract-en")],fs:10pt,pitch:14pt,font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#badge[Keywords: ]#meta.keywords_en_list.join("; ")],fs:10pt,pitch:14pt,font:latin-serif)}
  }
  let body=sl("body")
  let heads=body.fields().at("children",default:(body,)).filter(h=>h.func()==heading)
  let first=heads.at(0,default:none)
  let intro=first!=none and first.depth==1 and first.body in ([引言],[前言],[绪论],[Introduction]) and (heads.len()==1 or heads.at(1).depth==1)
  set heading(numbering:if intro{(..ns)=>{
    let p=ns.pos()
    if p.len()==1 and p.first()==1{[]}
    else{p.enumerate().map(((i,n))=>str(if i==0{n - 1}else{n})).join(".")}
  }}else{"1.1"})
  show heading:set text(font:zh-strong,size:14pt,weight:"bold",fill:red)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:11pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(font:zh-serif,size:11pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:6.5pt,spacing:6.5pt,justify:false)
  show heading:set block(sticky:true,above:9pt,below:6pt)
  show heading.where(level:2):set block(above:6pt,below:6pt)
  show heading.where(level:3):set block(above:6pt,below:6pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set block(above:6pt,below:6pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(font:zh-serif,size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.where(kind:image):set figure(supplement:[图],gap:2pt)
  show figure.where(kind:table):set figure(supplement:[表],gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:3pt,below:3pt)
  show figure.where(kind:image):set text(font:zh-serif,size:9pt,fill:brown)
  show figure.where(kind:table):set text(font:zh-serif,size:9pt,fill:brown)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt,weight:"bold",fill:brown)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:9pt,fill:violet)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  front()
  english()
  notes()
  body
  if ok(sl("appendix")){render-appendix(sl("appendix"))}
  if not blind and ok(sl("acknowledgements")){row([#badge[致谢：]#sl("acknowledgements")])}
  if ok(sl("bibliography")){
    block(sticky:true,row([参考文献：],fs:9pt,pitch:12pt,font:zh-strong,weight:"bold",fill:red,above:6pt,below:6pt))
    render-bib(sl("bibliography"),size:7.5pt,leading:4.5pt)
  }
}
