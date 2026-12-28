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
  set page(width:175mm,height:250mm,margin:(top:83pt,bottom:73pt,x:68pt),header:context{
    set text(font:zh-strong,size:10.3pt)
    set par(first-line-indent:0pt)
    if calc.odd(here().page()){
      grid(columns:(1fr,3fr),align:(left,right),[论　文],if ok(g("running_title")){g("running_title")}else{[青年研究]})
    }else{[青年研究]}
  },header-ascent:19pt,footer:context{
    set text(font:latin-serif,size:10.3pt)
    align(if calc.odd(here().page()){right}else{left},counter(page).display("1"))
  },footer-descent:16pt,numbering:none)
  set text(font:zh-serif,size:11.3pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:22.6pt,all:true),leading:7.8pt,spacing:7.8pt,justify:true)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  show link:set text(fill:black)
  let front()={
    row([#meta.title#if not blind and (ok(g("funding")) or ok(g("corresponding_bio"))){super("*")}],fs:21.1pt,pitch:32pt,font:zh-serif,at:left,below:21pt)
    row(names(),fs:11.3pt,pitch:19.1pt,font:zh-strong,at:left,below:16pt)
    pad(left:91.6pt,{
      if ok(sl("abstract")){row([#text(font:zh-strong)[摘　要：]#sl("abstract")],fs:11.3pt,pitch:19.1pt,font:zh-fangsong)}
      if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("　")],fs:11.3pt,pitch:19.1pt,font:zh-strong)}
      if not blind and ok(g("doi")){row([DOI:#g("doi")],fs:9pt,pitch:14pt,font:latin-serif)}
    })
  }
  let notes()={
    if not blind{
      if ok(g("funding")){row([#text("*") 基金项目：#g("funding")],fs:8.8pt,pitch:13.5pt,font:zh-kai)}
      if ok(g("corresponding_bio")){row([#text("*") 通信作者：#g("corresponding_bio")],fs:8.8pt,pitch:13.5pt,font:zh-kai)}
    }
  }
  set heading(numbering:(..p)=>{
    let n=p.pos()
    if n.len()==1{numbering("一、",n.first())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else if n.len()==4{numbering("（1）",n.last())}
    else{numbering("1）",n.last())}
  })
  show heading:set text(font:zh-serif,size:13.5pt,weight:"regular")
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(font:zh-strong,size:11.3pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(font:zh-serif,size:11.3pt)
  show heading:set par(first-line-indent:0pt,leading:7.8pt,spacing:7.8pt,justify:false)
  show heading:set block(sticky:true,above:17.9pt,below:15.8pt)
  show heading.where(level:2):set block(above:5.1pt,below:5.1pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set block(above:5.1pt,below:5.1pt)
  set math.equation(numbering:"(1)",number-align:right)
  show figure.where(kind:image):set figure(supplement:[图],gap:2pt)
  show figure.where(kind:table):set figure(supplement:[表],gap:2pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:5.1pt,below:5.1pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:table):set text(font:zh-serif,size:10.5pt)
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
    if f.caption!=none{block(width:100%,sticky:true,above:8.7pt,below:f.gap,f.caption)}
    show block:set block(breakable:true)
    align(center,f.body)
    v(8.7pt)
  }
  set footnote(numbering:"①")
  show footnote.entry:set text(font:zh-kai,size:8.8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let main={
    sl("body")
    if not blind and ok(sl("acknowledgements")){row([#strong[致谢：]#sl("acknowledgements")],pitch:20.7pt)}
    if ok(sl("bibliography")){
      block(sticky:true,row([参考文献：],fs:9.7pt,pitch:16pt,font:zh-strong,above:7.8pt))
      render-bib(sl("bibliography"),size:9.7pt,leading:5.3pt,hanging-indent:19.4pt)
    }
    let render-appendix(doc) = {
      counter(heading).update(0)
      set heading(supplement: [附录], numbering: (..args) => {
        let ns = args.pos()
        if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
        else { numbering("A.1", ..ns) }
      })
      let nodes = doc.fields().at("children", default: (doc,))
      let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
      let part(content, letter) = {
        for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
        counter(math.equation).update(0)
        let num(n) = letter + str(n)
        show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
        set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
        content
      }
      if cuts.len() == 0 {
        heading(numbering: none)[附录 A]
        counter(heading).update((1,))
        part(doc, "A")
      } else {
        for (i, start) in cuts.enumerate() {
          let stop = cuts.at(i + 1, default: nodes.len())
          nodes.at(start)
          let prefix = if i == 0 { nodes.slice(0, start) } else { () }
          part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
        }
      }
    }
    if ok(sl("appendix")){ render-appendix(sl("appendix")) }
  }
  front()
  if ok(notes()){place(bottom,float:true,clearance:8.7pt,pad(left:91.6pt,notes()))}
  v(8.7pt)
  main
  if not blind{
    if ok(addresses()){row([作者单位：#addresses()],fs:10.8pt,pitch:18.3pt,font:zh-kai,at:right,above:8pt)}
    if ok(g("author_bio")){row([作者简介：#g("author_bio")],fs:10.8pt,pitch:18.3pt,font:zh-kai,at:right)}
    if ok(g("contact")){row([联系信息：#g("contact")],fs:10pt,pitch:17pt)}
  }
  if ok(sl("abstract-en")) or ok(g("title_en")){
    block(sticky:true,row(g("title_en"),fs:10.8pt,pitch:18.3pt,font:latin-serif,weight:"bold",at:left,above:15pt))
    row(names(en:true),fs:10.8pt,pitch:18.3pt,font:latin-serif,style:"italic",at:right)
    row(addresses(en:true),fs:9.7pt,pitch:16pt,font:latin-serif,at:right)
    if ok(sl("abstract-en")){row([#strong[Abstract: ]#sl("abstract-en")],fs:10.8pt,pitch:18.3pt,font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],fs:10.8pt,pitch:18.3pt,font:latin-serif)}
  }
}
