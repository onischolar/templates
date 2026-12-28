#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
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
  set page(paper:"a4",margin:(y:72pt,x:89.85pt),header:context{
    set text(size:9pt,font:latin-serif)
    set par.line(numbering:none)
    align(left,counter(page).display())
  },header-ascent:24%,footer:none,numbering:none)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:20.7pt,spacing:20.7pt,justify:true)
  set par.line(numbering:n=>text(font:latin-serif,size:8pt,str(n)),number-clearance:10pt)
  show raw:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  show link:set text(fill:black)
  let front()={
    row(meta.title,fs:12pt,pitch:31.2pt,font:zh-serif,weight:"bold",at:left)
    let note=if not blind and (ok(g("funding")) or ok(g("corresponding_bio"))){
      footnote({
        if ok(g("funding")){[#strong[基金项目：]#g("funding")]}
        if ok(g("corresponding_bio")){if ok(g("funding")){parbreak()};[#strong[通信作者：]#g("corresponding_bio")]}
      })
    }
    row([#names()#note],fs:9pt,pitch:15.6pt,at:left)
    row(addresses(),fs:9pt,pitch:15.6pt,at:left)
    if ok(sl("abstract")){row([#strong[摘　要　]#sl("abstract")],pitch:31.2pt)}
    if meta.keywords_list.len()>0{row([#strong[关键词　]#meta.keywords_list.join("；")],pitch:31.2pt)}
    row(g("title_en"),fs:10.5pt,pitch:15.6pt,font:latin-serif,weight:"bold",at:left)
    row(names(en:true),fs:9pt,pitch:15.6pt,font:latin-serif,at:left)
    row(addresses(en:true),fs:9pt,pitch:15.6pt,font:latin-serif,at:left)
    if ok(sl("abstract-en")){row([#strong[Abstract　]#sl("abstract-en")],pitch:15.6pt,font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords　]#meta.keywords_en_list.join("; ")],pitch:15.6pt,font:latin-serif)}
  }
  set heading(numbering:"1.1")
  show heading:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading.where(level:2):set text(size:10.5pt)
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt)
  show heading:set par(first-line-indent:0pt,leading:20.7pt,spacing:20.7pt,justify:false)
  show heading:set block(sticky:true,above:20.7pt,below:20.7pt)
  show heading.where(level:2):set block(above:20.7pt,below:20.7pt)
  show heading.where(level:3):set block(above:20.7pt,below:20.7pt)
  set math.equation(numbering:"(1)",number-align:right)
  show figure.where(kind:image):set figure(supplement:[图],gap:2pt)
  show figure.where(kind:table):set figure(supplement:[表],gap:2pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:20.7pt,below:20.7pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show figure.caption:set align(left)
  show figure.where(kind:table):set text(font:zh-serif,size:9pt,weight:"bold")
  set table(stroke:none,align:center+top,inset:(x:3pt,y:2pt))
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not h.children.any(x=>x.func()==table.hline or x.func()==table.vline) and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline){
      table(columns:t.columns,align:t.at("align",default:center+top),inset:t.at("inset",default:(x:3pt,y:2pt)),stroke:none,
        table.header(table.hline(stroke:.8pt),..h.children,table.hline(stroke:.5pt)),
        ..t.children.slice(1),table.hline(stroke:.8pt))
    }else{t}
  }
  show figure.where(kind:table): f=>context{
    if f.caption!=none{block(width:100%,sticky:true,above:10.5pt,below:f.gap,f.caption)}
    show block:set block(breakable:true)
    align(center,f.body)
    v(10.5pt)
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
    if not blind and ok(sl("acknowledgements")){row([#strong[致谢：]#sl("acknowledgements")],pitch:31.2pt)}
    if ok(sl("bibliography")){
      block(sticky:true,row([参考文献],fs:9pt,pitch:15.6pt,weight:"bold",above:10.5pt))
      render-bib(sl("bibliography"),size:9pt,leading:12pt,hanging-indent:24pt)
    }
    if not blind and ok(g("author_bio")){row([#strong[作者简介：]#g("author_bio")],fs:9pt,pitch:15.6pt,above:10.5pt)}
  }
  front()
  v(20.7pt)
  main
}
