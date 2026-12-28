#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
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
  show: oni-academic-defaults
  show: oni-caption-en-above
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let ok(c)=c not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let all=authors.map(a=>a.affiliation_list).flatten().filter(u=>ok(u.name))
  let units=all.dedup(key:u=>u.name)
  let translated(u)=all.find(x=>x.name==u.name and ok(x.at("name_en",default:none)))
  let num(u)=str(units.position(x=>x.name==u)+1)
  let names(en:false)=authors.filter(a=>not en or ok(a.at("name_en",default:none))).map(a=>{
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>units.any(v=>v.name==u)).dedup().map(num)
    [#if en{a.name_en}else{a.name}#if units.len()>1 and ids.len()>0{super(ids.join(","))}#if not en and a.at("corresponding",default:false){super("*")}]
  }).join(if en{", "}else{"，"})
  let af(en:false)=units.filter(u=>not en or translated(u)!=none).map(u=>[
    #if units.len()>1{[#num(u.name). ]}#if en{translated(u).name_en}else{u.name}
  ]).join(if en{"; "}else{"；"})
  let row(c,size:10.5pt,pitch:31.2pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:none,sticky:false)=if ok(c){
    block(width:100%,sticky:sticky,above:above,below:if below==none{pitch - size}else{below},align(where,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:where==left)
      c
    }))
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:90.1pt,top:78pt,bottom:72pt),header:align(center,{
    text(font:zh-serif,size:9pt,[稿件编号：#g("manuscript_id")])
    v(2pt)
    line(length:100%,stroke:.5pt)
  }))
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:20.7pt,spacing:20.7pt,justify:true)
  set heading(numbering:"1.1")
  show heading.where(level:1):h=>context{
    let first=query(heading.where(level:1)).first(default:none)
    if first!=none and first.location()==h.location() and h.body in ([引言],[前言],[前沿],[Introduction]){
      counter(heading).update(0)
      row(h.body,size:14pt,pitch:31.2pt,font:zh-fangsong,sticky:true)
    }else{h}
  }
  show heading:set text(font:zh-fangsong,size:14pt,top-edge:14pt,bottom-edge:0pt)
  show heading:set par(first-line-indent:0pt,leading:17.2pt,spacing:17.2pt,justify:false)
  show heading:set block(sticky:true,above:20.7pt,below:20.7pt)
  show heading.where(level:2):set text(font:zh-strong,size:10.5pt)
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(font:zh-serif,size:10.5pt,weight:"regular")
  let notes=(
    if ok(g("received_date")) or ok(g("revised_date")){[#if ok(g("received_date")){[收稿日期：#g("received_date")]} #if ok(g("revised_date")){[修改稿收到日期：#g("revised_date")]}]},
    if not meta.is_blind and ok(g("funding")){[基金项目：#g("funding")]},
    if not meta.is_blind and ok(g("author_bio")){[第一作者简介：#g("author_bio")]},
    if not meta.is_blind and ok(g("corresponding")){[通讯作者：#g("corresponding")]}else if authors.len()>0{
      let cs=authors.enumerate().filter(x=>x.first()>0 and x.last().at("corresponding",default:false)).map(x=>x.last())
      if cs.len()>0{[通讯作者：#cs.map(a=>[#a.name#if ok(a.at("email",default:none)){[，E-mail：#a.email]}]).join("；")]}
    },
  ).filter(x=>x!=none)
  set footnote(numbering:n=>str(calc.max(1,n - int(notes.len()>0))))
  set footnote.entry(separator:line(length:32%,stroke:.4pt),gap:3pt,clearance:8pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt)
  row(meta.title,size:22pt,pitch:31.2pt,font:zh-serif,where:center,sticky:true)
  row(names(),size:14pt,pitch:31.2pt,font:zh-kai,where:center,sticky:true)
  if ok(af()){row([( #af() )],where:center,below:15.6pt)}
  if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()))}
  if ok(s("abstract")){row([#strong[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if ok(g("classification")){row([#strong[中图分类号：]#g("classification")])}
  if ok(g("document_code")) or ok(g("article_number")){
    row([#if ok(g("document_code")){[#strong[文献标志码：]#g("document_code")]} #if ok(g("article_number")){[#strong[文章编号：]#g("article_number")]}])
  }
  if ok(g("doi")){row([doi：#g("doi")])}
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.5em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:10.5pt,below:10.5pt)
  show figure.caption:set text(font:zh-kai,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:center+top,inset:4pt)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  s("body")
  if ok(s("appendix")){render-appendix(s("appendix"))}
  if not meta.is_blind and ok(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")])}
  if ok(s("bibliography")) or slots.bib_entries.len()>0{
    row([参考文献：],size:10.5pt,pitch:20pt,weight:"bold",sticky:true,above:8pt)
    render-bib(s("bibliography"),size:9pt,leading:7.5pt,entry-spacing:7.5pt,hanging-indent:16pt)
  }
  row(g("title_en"),font:latin-serif,size:10.5pt,pitch:31.2pt,where:center,above:16pt,sticky:true)
  row(names(en:true),font:latin-serif,where:center,sticky:true)
  if ok(af(en:true)){row([( #af(en:true) )],font:latin-serif,where:center)}
  if ok(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,sticky:meta.keywords_en_list.len()>0)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
}
