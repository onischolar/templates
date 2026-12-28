#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-caption-en-above
  show: oni-figures.with(translated:(image:[Figure],table:[Table]))
  let m(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let named=not meta.is_blind
  let people=if named {meta.authors}else{()}
  let affiliations=people.map(a=>a.affiliation_list).flatten()
  let units=affiliations.map(u=>u.name).filter(has).dedup()
  let authors(en:false)=people.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let idx=a.affiliation_list.map(u=>u.name).filter(n=>n in units).dedup().map(n=>str(units.position(x=>x==n)+1))
    let cor=a.at("corresponding",default:false)
    [#if en and has(a.at("name_en",default:"")) {a.name_en}else{a.name}#if idx.len()>0 or cor {super([#idx.join(",")#if cor {text("*")}])}]
  }).join("，")
  let addresses(en:false)=units.enumerate().map(((i,u))=>{
    let other=affiliations.find(a=>a.name==u and has(a.at("name_en",default:"")))
    [#(i+1). #if en and other!=none {other.name_en}else{u}]
  }).join("；")
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:12pt,spacing:12pt,justify:true)
  let row(body,size:12pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:7pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:pos==left)
    align(pos,body)
  })
  row(meta.title,size:18pt,font:zh-strong,weight:"bold",pos:center,below:10pt,sticky:true)
  if people.len()>0 {row(authors(),size:12pt,pos:center,sticky:true)}
  if units.len()>0 {row([（#addresses()）],size:10.5pt,pos:center)}
  // Supply the requested structured objective, method, results and conclusion in the abstract text.
  if has(slot("abstract")) {row([#text(font:zh-strong,weight:"bold")[摘要：]#slot("abstract")])}
  if meta.keywords_list.len()>0 {row([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")])}
  if has(m("classification")) {row([中图分类号：#m("classification")],size:10.5pt)}
  if named and ("funding","author_bio","corresponding_bio").any(k=>has(m(k))) {
    let foot=block(width:100%,{
      if has(m("funding")) {row([基金项目：#m("funding")],size:9pt)}
      if has(m("author_bio")) {row([作者简介：#m("author_bio")],size:9pt)}
      if has(m("corresponding_bio")) {row([责任作者：#m("corresponding_bio")],size:9pt)}
    })
    context {
      if measure(foot,width:160mm).height <= 135pt {place(bottom,float:true,clearance:8pt,{line(length:30%,stroke:.4pt);foot})}
      else {foot}
    }
  }
  let body=slot("body")
  let first=if body==none {none}else{body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)}
  let intro=first!=none and first.body in ([引言],[前言],[绪论],[Introduction])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if intro and n.first()==1 and n.len()==1 {[]}
    else {numbering("1.1.1.1",..(if intro {(n.first()-1,)+n.slice(1)}else{n}))}
  },supplement:[节])
  show heading:set text(font:zh-strong,weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:12pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):hd=>if intro and hd.body==first.body {[]}else{hd}
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:10.5pt,weight:"regular")
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure:set block(above:7pt,below:7pt)
  set table(align:left+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  body
  if has(slot("appendix")) {
    let app-label = [附录]
    let app = slot("appendix")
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
  if named and has(slot("acknowledgements")) {row([致谢：#slot("acknowledgements")])}
  let manual=slot("bib_manual")
  let refs=slot("bibliography")
  if has(refs) {
    row([参考文献：],font:zh-strong,size:12pt,weight:"bold",above:10pt,sticky:true)
    render-bib(refs,size:10.5pt,leading:5.5pt,entry-spacing:5.5pt)
  }
  // The submission guide specifically requires the English abstract block after references.
  let english=has(m("title_en")) or has(slot("abstract-en")) or meta.keywords_en_list.len()>0 or people.any(oni-a => oni-a.at("name_en", default: "") not in (none, ""))
  if english {
    if has(m("title_en")) {row(m("title_en"),font:latin-serif,size:14pt,weight:"bold",pos:center,above:12pt,sticky:true)}
    if people.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {row(authors(en:true),font:latin-serif,pos:center,sticky:true)}
    if units.len()>0 and (people.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or people.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {row([(#addresses(en:true))],size:10.5pt,font:latin-serif,pos:center)}
    if has(slot("abstract-en")) {row([#strong[Abstract: ]#slot("abstract-en")],font:latin-serif,size:11pt)}
    if meta.keywords_en_list.len()>0 {row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:11pt)}
  }
}
