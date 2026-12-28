#import "/__oni__/prelude.typ": *

#let oni-template(meta:(:),slots:(:))={
  set footnote(numbering: page-footnotes("①"))
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6.csl")
  show: oni-academic-defaults
  show: oni-figures
  let p(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let people=if signed{meta.authors}else{()}
  let units=people.map(a=>a.affiliation_list).flatten().map(a=>a.name).filter(has).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:29mm,y:25mm),numbering:"1",number-align:left+bottom)
  set text(font:zh-serif,size:11pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
  
  set footnote.entry(separator:line(length:33%,stroke:.5pt),gap:4pt,clearance:9pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  show footnote.entry:it=>{show super:s=>s.body;it}
  let row(c,size:11pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:5.5pt,inset:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,inset:(left:inset,right:inset),{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:pos==left)
    align(pos,c)
  })
  let fund=signed and has(p("funding"))
  row([#meta.title#if fund and not has(p("subtitle")){super("*")}],font:zh-strong,size:18pt,weight:"bold",pos:center,below:if has(p("subtitle")){10pt}else{16pt},sticky:true)
  if has(p("subtitle")){row([—#p("subtitle")#if fund{super("*")}],size:14pt,pos:center,below:16pt,sticky:true)}
  if people.len()>0{row(people.map(a=>a.name).join("　"),font:zh-kai,size:12pt,pos:center,below:16pt)}
  if has(s("abstract")){row([#strong[摘　要]　#s("abstract")],size:10.5pt,inset:7mm)}
  if meta.keywords_list.len()>0{row([#strong[关键词]　#meta.keywords_list.join("　")],size:10.5pt,inset:7mm)}
  if has(p("clc")) or has(p("document_code")){
    row([#if has(p("clc")){[#strong[中图分类号] #p("clc")]} #h(1em) #if has(p("document_code")){[#strong[文献标识码] #p("document_code")]}],size:10.5pt,inset:7mm)
  }
  if signed and (has(p("author_bio")) or units.len()>0){
    row([#strong[作者：]#if has(p("author_bio")){p("author_bio")}#if units.len()>0{[#h(.5em)#units.join("；")]}],size:10.5pt,inset:7mm,above:6pt,below:9pt)
  }
  if signed and has(p("correspondence")){row([#strong[联系方式：]#p("correspondence")],size:10.5pt,inset:7mm)}
  if fund{
    place(bottom,float:true,clearance:8pt,row([\*　#p("funding")],size:9pt,below:3pt))
  }
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else{numbering("（1）",n.last())}
  },supplement:[节])
  show heading:set text(font:zh-strong,size:11pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-serif,size:12pt)
  show heading.where(level:1):set align(center)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:5.5pt,below:5.5pt)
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
  {
    // The journal's inline citation convention uses a classical book and chapter inside fullwidth parentheses.
    show regex("（《[^》]+·[^》]+》）"):set text(font:zh-kai)
    s("body")
  }
  if signed and has(s("acknowledgements")){row([致谢],weight:"bold",sticky:true);s("acknowledgements")}
  if has(s("appendix")){
    let app-label = [附录]
    let app = s("appendix")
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
  if has(p("statement")){row([#strong[声明：]#p("statement")])}
  let manual=slots.at("bib_manual",default:none)
  if not other-style and manual!=none and manual!=[]{footnote(manual)}
  if other-style and (slots.bib_entries.len()>0 or slots.at("bib_manual",default:none) not in (none,[],[ ])) {
    parbreak()
    slots.at("bibliography", default: none)
  }
  {
    set text(font:latin-serif,lang:"en")
    if has(p("title_en")){row(p("title_en"),font:latin-serif,size:14pt,weight:"bold",pos:center,above:9pt,sticky:true)}
    if has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,size:11pt,sticky:meta.keywords_en_list.len()>0)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:11pt)}
  }
}
