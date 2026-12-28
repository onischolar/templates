#import "/__oni__/prelude.typ": *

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
  set footnote(numbering: page-footnotes("①"))
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E5%9B%BD%E9%99%85%E6%94%BF%E6%B2%BB%E7%A0%94%E7%A9%B6/%E5%9B%BD%E9%99%85%E6%94%BF%E6%B2%BB%E7%A0%94%E7%A9%B6.csl")
  show: oni-academic-defaults
  show: oni-figures
  let p(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let people=if signed{meta.authors}else{()}
  let units=people.map(a=>a.affiliation_list).flatten().map(a=>a.name).filter(has).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:28mm,y:25mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  
  set footnote.entry(separator:line(length:33%,stroke:.5pt),gap:4pt,clearance:9pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  show footnote.entry:it=>{show super:s=>s.body;it}
  let row(c,size:11pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:5.5pt,inset:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,inset:(left:inset,right:inset),{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:pos==left)
    align(pos,c)
  })
  let fund=signed and has(p("funding"))
  row([#meta.title#if fund and not has(p("subtitle")){footnote(p("funding"))}],font:zh-fangsong,size:20pt,pos:center,below:if has(p("subtitle")){12pt}else{20pt},sticky:true)
  if has(p("subtitle")){
    row([—#p("subtitle")#if fund{footnote(p("funding"))}],font:zh-fangsong,size:15pt,pos:center,below:18pt,sticky:true)
  }
  if people.len()>0{
    row(people.map(a=>a.name).join("　"),font:zh-kai,size:14pt,pos:right,below:18pt)
  }
  if has(s("abstract")){
    row([#strong[［内容提要］]#s("abstract")],font:zh-fangsong,size:12pt,inset:7mm)
  }
  if meta.keywords_list.len()>0{
    row([#strong[关键词：]#meta.keywords_list.join("　")],font:zh-fangsong,size:12pt,inset:7mm,below:12pt)
  }
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if n.len()==1{numbering("一",n.last())+"　"}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else{numbering("（1）",n.last())}
  },supplement:[节])
  show heading:set text(font:zh-strong,size:11pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-strong,size:12pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(font:zh-serif,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:8pt,below:8pt)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt)
  show figure.caption:set align(center)
  show figure:set block(above:5.5pt,below:5.5pt)
  set table(align:left+top)
  show table:set text(font:zh-serif,size:10pt)
  show table:set par(first-line-indent:0pt,leading:5pt,justify:false)
  s("body")
  if signed and has(s("acknowledgements")){row([致谢],weight:"bold",sticky:true);s("acknowledgements")}
  if has(s("appendix")){render-appendix(s("appendix"))}
  if has(p("statement")){row([#strong[声明：]#p("statement")])}
  if signed {
    if units.len()>0{row([#strong[作者单位：]#units.join("；")],size:11pt)}
    if has(p("author_bio")){row([#strong[作者简介：]#p("author_bio")],size:11pt)}
    if has(p("address")){row([#strong[通信地址：]#p("address")],size:11pt)}
    if has(p("correspondence")){row([#strong[联系方式：]#p("correspondence")],size:11pt)}
  }
  let manual=slots.at("bib_manual",default:none)
  if not other-style and manual!=none and manual!=[]{footnote(manual)}
  if other-style and (slots.bib_entries.len()>0 or slots.at("bib_manual",default:none) not in (none,[],[ ])) {
    parbreak()
    slots.at("bibliography", default: none)
  }
  {
    set text(font:latin-serif,lang:"en")
    if has(p("title_en")){row(p("title_en"),font:latin-serif,size:14pt,weight:"bold",pos:center,above:9pt,sticky:true)}
    let ens=people.filter(a=>has(a.at("name_en",default:none)))
    if ens.len()>0{row(ens.map(a=>a.name_en).join(", "),font:latin-serif,size:11pt,pos:center)}
    if has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,size:11pt,sticky:meta.keywords_en_list.len()>0)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:11pt)}
  }
}
