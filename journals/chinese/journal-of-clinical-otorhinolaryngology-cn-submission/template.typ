#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let meta = {
    let out = meta
    if meta.is_blind {
      for (key, safe) in (("conflict","anonymous_conflict"),) { out.insert(key, meta.at(safe, default: "")) }
    }
    out
  }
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
    if ok(name){[#name#if idx.len()>0{super(idx.join(","))}]}
  }).filter(ok).join(", ")
  let addresses(en:false)={
    let items=units.filter(u=>not en or translated(u)!=none).map(u=>[
      #[#num(u). ]#if en{translated(u).name_en}else{u}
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
  let frame=(paper:"a4",margin:(top:70pt,bottom:75pt,left:59pt,right:59pt),header:context{
    set text(font:zh-serif,size:8.5pt)
    set par(first-line-indent:0pt)
    let folio=[· #counter(page).display() ·]
    if calc.odd(here().page()){grid(columns:(1fr,3fr,1fr),align:(left,center,right),folio,[临床耳鼻咽喉头颈外科杂志],[])}else{grid(columns:(1fr,3fr,1fr),align:(left,center,right),[],[临床耳鼻咽喉头颈外科杂志],folio)}
    line(length:100%,stroke:.5pt)
  },header-ascent:15%,footer:none,numbering:none)
  set page(..frame,columns:2)
  set columns(gutter:12pt)
  set text(font:zh-serif,size:10pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:20pt,all:true),leading:4.9pt,spacing:4.9pt,justify:true)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  show link:set text(fill:black)
  let notes()={
    if not blind{
      
      if ok(g("funding")){row([#super("*")基金项目：#g("funding")],fs:8.2pt,pitch:11.2pt,font:zh-kai)}
      for u in units{row([#super(num(u))#u],fs:8.2pt,pitch:11.2pt,font:zh-kai)}
      if ok(g("corresponding_bio")){row([通信作者：#g("corresponding_bio")],fs:8.2pt,pitch:11.2pt,font:zh-kai)}
    }
  }
  let front()={
    block(width:100%,breakable:true,inset:(left:22pt,right:22pt),{
      row([#meta.title#if not blind and ok(g("funding")){super("*")}],fs:20pt,pitch:26pt,font:zh-serif,at:center,above:6pt,below:14pt)
      row(names(),fs:10pt,pitch:15pt,font:zh-kai,at:center,below:18pt)
      
      if ok(sl("abstract")){row([#h(2em)#text(font:zh-strong)[［摘要］]#h(.5em)#sl("abstract")],fs:8.5pt,pitch:13.1pt)}
      if meta.keywords_list.len()>0{row([#h(2em)#text(font:zh-strong)[［关键词］]#h(.5em)#meta.keywords_list.join("；")],fs:8.5pt,pitch:13.1pt)}
      row(g("title_en"),fs:13.2pt,pitch:20pt,font:latin-serif,weight:"bold",at:center,above:18pt)
      row(names(en:true),fs:10pt,pitch:14pt,font:latin-serif,at:center,style:"italic")
      row(addresses(en:true),fs:8.5pt,pitch:13.1pt,font:latin-serif,at:left,style:"normal")
      
      if not blind and ok(g("corresponding_en")){row([#strong[Corresponding author: ]#g("corresponding_en")],fs:8.5pt,pitch:13.1pt,font:latin-serif)}
      if ok(sl("abstract-en")){row([#strong[Abstract: ]#sl("abstract-en")],fs:8.5pt,pitch:13.1pt,font:latin-serif)}
      if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],fs:8.5pt,pitch:13.1pt,font:latin-serif)}
    })
  }
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:10pt,weight:"regular")
  show heading.where(level:2):set text(size:10pt)
  show heading.where(level:3):set text(font:zh-serif,size:10pt)
  show heading.where(level:4):set text(font:zh-serif,size:10pt)
  show heading:set par(first-line-indent:0pt,leading:4.9pt,spacing:4.9pt,justify:false)
  show heading:set block(sticky:true,above:7.8pt,below:7.8pt)
  show heading.where(level:2):set block(above:5.1pt,below:5.1pt)
  show heading.where(level:3):set block(above:5.1pt,below:5.1pt)
  set math.equation(numbering:"(1)",number-align:right)
  show figure.where(kind:image):set figure(supplement:[图],gap:2pt)
  show figure.where(kind:table):set figure(supplement:[表],gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:5.1pt,below:5.1pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:8.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:table):set text(font:zh-strong,size:8.5pt)
  set table(stroke:none,align:center+top,inset:(x:3pt,y:2pt))
  show table.cell:set text(font:zh-serif,size:8.5pt)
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
    if not blind and ok(g("ethics")){row([#strong[伦理审批：]#g("ethics")],fs:10.5pt,pitch:15pt)}
    if ok(g("conflict")){row([#strong[利益冲突：]#g("conflict")],fs:10.5pt,pitch:15pt)}
    if ok(sl("appendix")){render-appendix(sl("appendix"))}
    if not blind and ok(sl("acknowledgements")){row([#strong[致谢：]#sl("acknowledgements")],fs:10.5pt,pitch:15pt)}
    if ok(sl("bibliography")){
      block(sticky:true,row([参考文献],fs:10pt,pitch:14.9pt,font:zh-strong,at:left,above:7.8pt))
      render-bib(sl("bibliography"),size:8.5pt,leading:5.8pt,hanging-indent:20pt)
    }
  }
  context{
    if measure(front(),width:477.3pt).height+measure(notes(),width:477.3pt).height+13pt>696pt{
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
