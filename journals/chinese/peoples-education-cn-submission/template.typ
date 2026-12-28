#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let p(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let people=if signed{meta.authors}else{()}
  let practice=p("article_type",default:"research")=="practice"
  let units=people.map(a=>a.affiliation_list).flatten().map(a=>a.name).filter(has).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:26mm,y:25mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,size:12pt,font:zh-serif,weight:"regular",above:0pt,below:6pt,inset:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,inset:(left:inset),{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:true)
    c
  })
  row(meta.title,size:22pt,font:zh-strong,weight:"bold",below:11pt,sticky:true)
  if people.len()>0{
    row([文 | #people.map(a=>a.name).join("　")],size:12pt,font:zh-sans,below:18pt)
  }
  if has(s("abstract")){row([#strong[［摘要］]#s("abstract")],size:11pt,inset:18mm)}
  if meta.keywords_list.len()>0{row([#strong[［关键词］]#meta.keywords_list.join("；")],size:11pt,inset:18mm)}
  let bio={
    if signed and (has(p("author_bio")) or units.len()>0){
      row([#strong[［作者简介］]#if has(p("author_bio")){p("author_bio")}#if units.len()>0{[#h(.5em)#units.join("；")]}],size:11pt,inset:if practice{0pt}else{18mm})
    }
  }
  if not practice{bio}
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else{numbering("(1)",n.last())}
  },supplement:[节])
  show heading:set text(font:zh-strong,weight:"bold",size:12pt)
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:6pt,below:6pt)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table:set text(font:zh-serif,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:5.25pt,justify:false)
  show footnote.entry:set text(font:zh-serif,size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,justify:false)
  s("body")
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
  if has(s("bibliography")) or has(s("bib_manual")){
    row([参考文献：],weight:"bold",size:11pt,sticky:true,above:6pt)
    render-bib(s("bibliography"),size:10.5pt,leading:5.25pt,hanging-indent:2em)
  }
  if signed and has(p("funding")){row([#strong[基金项目：]#p("funding")],size:11pt,above:6pt)}
  if practice{bio}
  if signed and has(p("correspondence")){row([#strong[联系方式：]#p("correspondence")],size:11pt)}
  if has(p("statement")){row([#strong[声明：]#p("statement")],size:11pt)}
  if has(p("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    set text(font:latin-serif,lang:"en")
    if has(p("title_en")){row(p("title_en"),font:latin-serif,size:14pt,weight:"bold",above:6pt)}
    if has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,size:11pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:11pt)}
  }
}
