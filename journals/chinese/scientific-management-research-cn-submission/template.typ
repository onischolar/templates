#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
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
    if items.len()>0{[(#items.join(linebreak()))]}
  }
  let row(c,fs:10.3pt,pitch:15pt,font:zh-serif,weight:"regular",at:left,style:"normal",above:0pt,below:0pt)=if ok(c){
    block(width:100%,breakable:true,above:above,below:below,{
      set text(font:font,size:fs,weight:weight,style:style,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:at==left)
      align(at,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  let frame=(paper:"a4",margin:(top:78pt,bottom:72pt,x:56.6pt),header:context{
    set text(font:zh-serif,size:9.0pt)
    set par(first-line-indent:0pt)
    grid(columns:(1fr,2fr,1fr),align:(left,center,right),[科 学 管 理 研 究],text(font:latin-serif)[Scientific Management Research],counter(page).display())
    line(length:100%,stroke:.5pt)
  },header-ascent:15%,footer:none,numbering:none)
  set page(..frame,columns:2)
  set columns(gutter:16pt)
  set text(font:zh-serif,size:10.3pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:20.6pt,all:true),leading:4.7pt,spacing:4.7pt,justify:true)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  show link:set text(fill:black)
  let notes()={
    if not blind{
      if (g("received_date"),g("funding"),g("author_bio"),g("corresponding_bio")).any(ok){line(length:23%,stroke:.5pt)}
      if ok(g("received_date")){row([收稿日期：#g("received_date")],fs:8.8pt,pitch:13.5pt,font:zh-fangsong)}
      if ok(g("funding")){row([#strong[基金项目：]#g("funding")],fs:8.8pt,pitch:13.5pt,font:zh-fangsong)}
      if ok(g("author_bio")){row([#strong[作者简介：]#g("author_bio")],fs:8.8pt,pitch:13.5pt,font:zh-fangsong)}
      if ok(g("corresponding_bio")){row([#strong[通讯作者：]#g("corresponding_bio")],fs:8.8pt,pitch:13.5pt,font:zh-fangsong)}
    }
  }
  let front()={
    if ok(g("article_number")){row([文章编号：#g("article_number")],fs:8.8pt,pitch:13.5pt)}
    row(meta.title,fs:19.7pt,pitch:24pt,font:zh-strong,at:center,above:28pt,below:15pt)
    row(names(),fs:13.7pt,pitch:18pt,font:zh-kai,at:center)
    row(addresses(),fs:10.3pt,pitch:14.4pt,font:zh-fangsong,at:center,below:20pt)
    align(center,block(width:84%,breakable:true,{
      if ok(sl("abstract")){row([#text(font:zh-strong)[摘要：]#sl("abstract")],fs:8.8pt,pitch:13pt,font:zh-kai)}
      if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],fs:8.8pt,pitch:13pt,font:zh-kai)}
      let ids=()
      if ok(g("classification")){ids.push([中图分类号：#g("classification")])}
      if ok(g("document_code")){ids.push([文献标识码：#g("document_code")])}
      if ok(g("doi")){ids.push([DOI：#g("doi")])}
      if ids.len()>0{row(ids.join(h(1em)),fs:8.8pt,pitch:13pt)}
    }))
    row(g("title_en"),fs:11.8pt,pitch:18pt,font:latin-serif,weight:"bold",at:center,above:15pt,below:12pt)
    row(names(en:true),fs:10.3pt,pitch:14.3pt,font:latin-serif,weight:"bold",at:center)
    row(addresses(en:true),fs:10.3pt,pitch:14.3pt,font:latin-serif,at:center,below:18pt)
    align(center,block(width:84%,breakable:true,{
      if ok(sl("abstract-en")){row([#strong[Abstract: ]#sl("abstract-en")],fs:8.8pt,pitch:13pt,font:latin-serif)}
      if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],fs:8.8pt,pitch:13pt,font:latin-serif)}
    }))
  }
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:11.8pt,weight:"regular")
  show heading.where(level:2):set text(font:zh-strong,size:10.3pt)
  show heading.where(level:3):set text(font:zh-serif,size:10.3pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(font:zh-serif,size:10.3pt)
  show heading:set par(first-line-indent:0pt,leading:4.7pt,spacing:4.7pt,justify:false)
  show heading:set block(sticky:true,above:7.8pt,below:7.8pt)
  show heading.where(level:2):set block(above:5.1pt,below:5.1pt)
  show heading.where(level:3):set block(above:5.1pt,below:5.1pt)
  set math.equation(numbering:"(1)",number-align:right)
  show figure.where(kind:image):set figure(supplement:[图],gap:2pt)
  show figure.where(kind:table):set figure(supplement:[表],gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:5.1pt,below:5.1pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9.0pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:table):set text(font:zh-strong,size:8.8pt)
  set table(stroke:none,align:center+top,inset:(x:3pt,y:2pt))
  show table.cell:set text(font:zh-serif,size:9.0pt)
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
    if not blind and ok(sl("acknowledgements")){row([#strong[致谢：]#sl("acknowledgements")],fs:10.3pt,pitch:15pt)}
    if ok(sl("bibliography")){
      block(sticky:true,row([参考文献：],fs:10.3pt,pitch:13.1pt,font:zh-strong,at:left,above:7.8pt))
      render-bib(sl("bibliography"),size:8.8pt,leading:5.8pt,hanging-indent:16pt)
    }
  }
  context{
    if measure(front(),width:482pt).height+measure(notes(),width:482pt).height>640pt{
      set page(..frame,columns:1)
      front()
      if ok(notes()){notes()}
      set page(..frame,columns:2)
      main
    }else{
      place(top,scope:"parent",float:true,clearance:7.8pt,front())
      if ok(notes()){place(bottom,scope:"parent",float:true,clearance:6pt,notes())}
      main
    }
  }
}
