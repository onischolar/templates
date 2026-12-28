#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  set footnote(numbering: page-footnotes("①"))
  show: oni-caption-en-above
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
  set page(paper:"a4",margin:(x:90pt,top:72pt,bottom:63pt),numbering:"1",number-align:center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:5.8pt,spacing:5.8pt,justify:true)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  show link:set text(fill:black)
  set par.line(numbering:"1",number-clearance:10pt) if meta.at("line_numbers",default:true)
  show raw:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  let front()={
    row(meta.title,fs:12pt,pitch:19pt,font:zh-strong,weight:"bold",at:center,below:9pt)
    row(names(),fs:10.5pt,pitch:16.3pt,font:zh-fangsong,at:center)
    row(addresses(),fs:9pt,pitch:16.3pt,font:zh-serif,at:center,below:9pt)
    if ok(sl("abstract")){row([#strong[摘要：]#sl("abstract")],fs:9pt,pitch:16.3pt)}
    if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],fs:9pt,pitch:16.3pt)}
    if ok(g("classification")){row([#strong[中图分类号：]#g("classification")],fs:9pt,pitch:16.3pt)}
    if ok(g("doi")){row([DOI: #g("doi")],fs:9pt,pitch:16.3pt)}
  }
  let english()={
    row(g("title_en"),fs:14pt,pitch:19pt,font:latin-serif,weight:"bold",at:center,above:9pt,below:5pt)
    row(names(en:true),fs:9pt,pitch:16.3pt,font:latin-serif,style:"italic",at:center)
    row(addresses(en:true),fs:7.5pt,pitch:13pt,font:latin-serif,style:"italic",at:center)
    if ok(sl("abstract-en")){row([#strong[Abstract: ]#sl("abstract-en")],fs:9pt,pitch:16.3pt,font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],fs:9pt,pitch:16.3pt,font:latin-serif)}
  }
  let notes()={
    if not blind{
      if (g("funding"),g("author_bio"),g("corresponding_bio"),g("contact"),g("contribution")).any(ok){line(length:26%,stroke:.5pt)}
      for (k,n) in (("funding","基金项目："),("author_bio","第一作者简介："),("corresponding_bio","通信作者简介："),("contact","投稿联系方式："),("contribution","作者贡献：")){
        if ok(g(k)){row([#n#g(k)],fs:7.5pt,pitch:12pt,below:2pt)}
      }
    }
  }
  let body=sl("body")
  let heads=body.fields().at("children",default:(body,)).filter(h=>h.func()==heading)
  let first=heads.at(0,default:none)
  let intro=first!=none and first.depth==1 and first.body in ([引言],[前言],[绪论],[Introduction]) and (heads.len()==1 or heads.at(1).depth==1)
  set heading(numbering:if intro{(..ns)=>{
    let p=ns.pos()
    if p.len()==1 and p.first()==1{[0]}
    else{p.enumerate().map(((i,n))=>str(if i==0{n - 1}else{n})).join(".")}
  }}else{"1.1"})
  show heading:set text(font:zh-strong,size:14pt,weight:"bold")
  show heading.where(level:2):set text(size:11pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(font:zh-serif,size:10.5pt)
  show heading:set par(first-line-indent:0pt,leading:7.65pt,spacing:7.65pt,justify:false)
  show heading:set block(sticky:true,above:7.8pt,below:7.8pt)
  show heading.where(level:2):set block(above:5.1pt,below:5.1pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set block(above:5.1pt,below:5.1pt)
  set math.equation(numbering:"(1)",number-align:right)
  let circ(n)=if n<=20{str.from-unicode(9311+n)}else if n<=35{str.from-unicode(12860+n)}else if n<=50{str.from-unicode(12941+n)}else{str(n)}
  let foot=counter(footnote)
  
  show footnote.entry:e=>context{
    let loc=e.note.location()
    set text(font:zh-serif,size:9pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    block(width:100%,[#link(loc,numbering(e.note.numbering,..counter(footnote).at(e.note.location())))#h(.5em)#e.note.body])
  }
  show figure.where(kind:image):set figure(supplement:[图],gap:2pt)
  show figure.where(kind:table):set figure(supplement:[表],gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:5.1pt,below:5.1pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:table):set text(font:zh-serif,size:10.5pt)
  set table(stroke:none,align:center+top,inset:(x:3pt,y:2pt))
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not h.children.any(x=>x.func()==table.hline or x.func()==table.vline) and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline){
      table(columns:t.columns,align:t.at("align",default:center+top),inset:t.at("inset",default:(x:3pt,y:2pt)),stroke:none,
        table.header(table.hline(stroke:.8pt),..h.children,table.hline(stroke:.5pt)),
        ..t.children.slice(1),table.hline(stroke:.8pt))
    }else{t}
  }
  let main={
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
    if not blind and ok(sl("acknowledgements")){row([#strong[致谢：]#sl("acknowledgements")])}
    if slots.bib_entries.len()>0 or ok(sl("bibliography")){
      block(sticky:true,row([References],fs:9pt,pitch:16.3pt,weight:"bold",at:left,above:7.8pt))
      render-bib(sl("bibliography"),size:9pt,leading:5pt,hanging-indent:18pt)
    }

  }
  if ok(notes()){place(bottom,float:true,clearance:10pt,notes())}
  front()
  english()
  v(10.5pt)
  main
}
