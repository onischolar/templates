#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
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
    if ok(name){[#name#if units.len()>1 and idx.len()>0{super(idx.join(","))}]}
  }).filter(ok).join(", ")
  let addresses(en:false)={
    let items=units.filter(u=>not en or translated(u)!=none).map(u=>[
      #if units.len()>1{[#num(u). ]}#if en{translated(u).name_en}else{u}
    ])
    if items.len()>0{[(#items.join(if en{[; ]}else{[；]}))]}
  }
  let row(c,fs:10.5pt,pitch:15pt,font:zh-serif,weight:"regular",at:left,style:"normal",above:0pt,below:0pt)=if ok(c){
    block(width:100%,breakable:true,above:above,below:below,{
      set text(font:font,size:fs,weight:weight,style:style,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:at==left)
      align(at,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,header:none,numbering:"1",number-align:center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),leading:8.7pt,spacing:8.7pt,justify:true)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  show link:set text(fill:black)
  let front()={
    row([#meta.title#if not blind and ok(g("funding")){super("*")}],fs:14pt,pitch:22pt,font:zh-serif,weight:"bold",at:center,above:12pt,below:14pt)
    row(names(),fs:12pt,pitch:20.7pt,at:center)
    row(addresses(),fs:12pt,pitch:20.7pt,at:center,below:8pt)
    if ok(sl("abstract")){row([#strong[摘要：]#sl("abstract")],fs:12pt,pitch:20.7pt)}
    if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],fs:12pt,pitch:20.7pt)}
    v(10pt)
    row(g("title_en"),fs:12pt,pitch:20.7pt,font:latin-serif,weight:"bold",at:center)
    if ok(sl("abstract-en")){row([#strong[Abstract: ]#sl("abstract-en")],fs:12pt,pitch:20.7pt,font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],fs:12pt,pitch:20.7pt,font:latin-serif)}
  }
  let funding()={
    if not blind and ok(g("funding")){
      line(length:26%,stroke:.5pt)
      row([\* #g("funding")],fs:10pt,pitch:14pt)
    }
  }
  let body=sl("body")
  let hnum(..n)={
    let ns=n.pos()
    if ns.len()==1{numbering("一、",ns.first())}
    else if ns.len()==2{numbering("1.",ns.last())}
    else if ns.len()==3{numbering("（1）",ns.last())}
    else{numbering("1.",ns.last())}
  }
  set heading(numbering:hnum)
  show heading:set text(font:zh-serif,size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:4)):set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:4)):set block(sticky:true,above:8.7pt,below:8.7pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):head=>block(width:100%,sticky:true,inset:(left:24pt),head)
  show heading.where(level:3):head=>context{
    set text(font:zh-kai,size:12pt,weight:"regular")
    if head.numbering!=none{numbering(head.numbering, ..counter(heading).at(head.location()));h(.5em)}
    head.body
    h(.5em)
  }
  show quote.where(block:true):set text(font:zh-kai,size:12pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(font:zh-serif,size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.where(kind:image):set figure(supplement:[图],gap:2pt)
  show figure.where(kind:table):set figure(supplement:[表],gap:2pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:5.1pt,below:5.1pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-kai,size:12pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:table):set text(font:zh-serif,size:9pt)
  set table(stroke:.5pt,align:center+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3.4pt,spacing:3.4pt,justify:false)
  show figure.where(kind:table):f=>context{
    let bits=f.body.fields().at("children",default:(f.body,))
    let t=bits.first()
    if t.func()!=table or f.caption==none{f}else{
      block(width:100%,sticky:true,above:5.1pt,below:f.gap,f.caption)
      set align(center)
      show block:set block(breakable:true)
      t
      bits.slice(1).join()
    }
  }
  if ok(funding()){place(bottom,float:true,clearance:10pt,funding())}
  front()
  oni-run-in-headings(body,levels:(3,))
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
  if not blind and ok(sl("acknowledgements")){row([#strong[致谢：]#sl("acknowledgements")],fs:12pt,pitch:20.7pt)}
  if slots.bib_entries.len()>0 or ok(sl("bibliography")){
    block(sticky:true,row([参考文献],fs:12pt,pitch:20.7pt,weight:"bold",at:center,above:8.7pt))
    {
      show text:it=>highlight(fill:rgb("#baffba"),it)
      render-bib(sl("bibliography"),size:12pt,leading:8.7pt)
    }
  }
  if not blind{
    if ok(g("author_bio")){row([#strong[作者简介：]#g("author_bio")],fs:12pt,pitch:20.7pt,above:8.7pt)}
    if ok(g("author_contact")){row([#strong[联系方式：]#g("author_contact")],fs:12pt,pitch:20.7pt)}
  }
}
