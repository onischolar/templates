#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show: oni-caption-en-above
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let aff=authors.map(a=>a.affiliation_list).flatten()
  let units=aff.map(u=>u.name).filter(has).dedup()
  let names(en:false)=authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let nums=a.affiliation_list.map(u=>u.name).filter(n=>n in units).dedup().map(n=>str(units.position(v=>v==n)+1))
    [#if en and has(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and nums.len()>0 {super(nums.join(","))}]
  }).join(if en {", "}else{"，"})
  let institutions(en:false)=units.enumerate().map(((i,u))=>{
    let v=aff.find(x=>x.name==u and has(x.at("name_en",default:"")))
    [#if units.len()>1 {[#(i+1). ]}#if en and v!=none {v.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(body,size:12pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:6pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:where==left)
    align(where,body)
  })
  row(meta.title,size:18pt,weight:"bold",where:center,sticky:true)
  if authors.len()>0 {row(names(),where:center,sticky:true)}
  if units.len()>0 {row([（#institutions()）],size:10.5pt,where:center)}
  if has(s("abstract")) {row([#strong[摘要：]#s("abstract")],size:10.5pt)}
  if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("；")],size:10.5pt)}
  if has(m("classification")) {row([中图分类号：#m("classification")],size:10.5pt)}
  if has(m("title_en")) {row(m("title_en"),size:16pt,font:latin-serif,weight:"bold",where:center,sticky:true)}
  if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {row(names(en:true),font:latin-serif,where:center)}
  if units.len()>0 and (authors.any(a=>a.at("name_en",default:"") not in (none,"")) or authors.any(a=>a.at("affiliation_list",default:()).any(u=>u.at("name_en",default:"") not in (none,"")))) {row([(#institutions(en:true))],size:10.5pt,font:latin-serif,where:center)}
  if has(s("abstract-en")) {row([#strong[Abstract: ]#s("abstract-en")],size:10.5pt,font:latin-serif)}
  if meta.keywords_en_list.len()>0 {row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],size:10.5pt,font:latin-serif)}
  if named and has(m("funding")) {
    let fund=block(width:100%,{
      line(length:35%,stroke:.4pt)
      row([基金项目：#m("funding")],size:9pt)
    })
    context {
      if measure(fund,width:160mm).height<=150pt {place(bottom,float:true,clearance:5pt,fund)}
      else {fund}
    }
  }
  let body=s("body")
  let first=if body==none {none}else{body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)}
  let intro=first!=none and first.body in ([引言],[前言],[绪论],[Introduction])
  let hnum(..args)={
    let n=args.pos()
    if intro and n.first()==1 and n.len()==1 {[]}
    else if n.len()>=4 {numbering("（1）",n.last())}
    else{numbering("1.1.1",..(if intro {(n.first()-1,)+n.slice(1)}else{n}))}
  }
  set heading(numbering:hnum,supplement:[节])
  show heading:set text(font:zh-strong,weight:"bold",size:12pt)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):hd=>if intro and hd.body==first.body {[]}else{hd}
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  body
  if has(s("appendix")) {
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
  if named and has(s("acknowledgements")) {row([致谢：#s("acknowledgements")],size:10.5pt)}
  let manual=s("bib_manual")
  let refs=s("bibliography")
  if has(refs) {
    row([参考文献],font:zh-strong,weight:"bold",sticky:true)
    render-bib(refs,size:10.5pt,leading:4.5pt,entry-spacing:4.5pt)
  }
  if named {
    if has(m("author_bio")) {row([作者简介：#m("author_bio")],size:10.5pt)}
    if has(m("corresponding_bio")) {row([通信作者：#m("corresponding_bio")],size:10.5pt)}
  }
}
