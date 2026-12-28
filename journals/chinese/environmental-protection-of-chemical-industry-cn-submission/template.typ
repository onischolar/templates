#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let aff=authors.map(a=>a.affiliation_list).flatten()
  let units=aff.map(u=>u.name).filter(has).dedup()
  let english-authors = authors.filter(a => has(a.at("name_en", default: "")))
  let names(en:false)=(if en { english-authors } else { authors }).map(a=>{
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(v=>v==u)+1))
    [#if en and has(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and ids.len()>0 {super(ids.join(","))}]
  }).join(if en {", "}else{"，"})
  let addresses(en:false)=units.enumerate().map(((i,u))=>{
    let a=aff.find(x=>x.name==u and has(x.at("name_en",default:"")))
    [#if units.len()>1 {super(str(i+1))}#if en and a!=none {a.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  let frame=(paper:"a4",margin:(x:21mm,y:23mm),numbering:"1",number-align:bottom+center)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(..frame,columns:2)
  set columns(gutter:6mm)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:4pt,spacing:4pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,pos:left,weight:"regular",above:0pt,below:4pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:pos==left)
    align(pos,c)
  })
  let front={
    row(meta.title,font:zh-strong,size:16pt,weight:"bold",pos:center,below:10pt,sticky:true)
    if authors.len()>0 {row(names(),pos:center,sticky:true)}
    if units.len()>0 {row([（#addresses()）],size:9pt,pos:center)}
    if has(s("abstract")) {row([#strong[摘要：]#s("abstract")],size:10pt)}
    if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("；")],size:10pt)}
    if has(m("classification")) or has(m("document_code")) {
      row([#if has(m("classification")) [中图分类号：#m("classification")]#if has(m("document_code")) [　文献标识码：#m("document_code")]],size:9pt)
    }
    if has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 or english-authors.len() > 0 {
      if has(m("title_en")) {row(m("title_en"),font:latin-serif,size:14pt,weight:"bold",pos:center,above:6pt,sticky:true)}
      if english-authors.len() > 0 {row(names(en:true),font:latin-serif,size:10pt,pos:center,sticky:true)}
      if units.len()>0 and (english-authors.len() > 0 or aff.any(a => has(a.at("name_en", default: "")))) {row([(#addresses(en:true))],font:latin-serif,size:9pt,pos:center)}
      if has(s("abstract-en")) {row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,size:10pt)}
      if meta.keywords_en_list.len()>0 {row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:10pt)}
    }
  }
  // The metadata note is independent of the parent-scope title and abstract.
  let has-note=named and ("funding","author_bio","corresponding_bio").any(k=>has(m(k)))
  let author-note={
    if has-note {
      footnote(numbering:n=>[],{
        set text(size:9pt)
        set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
        for (k,tag) in (("funding","基金项目"),("author_bio","作者简介"),("corresponding_bio","通信作者")) {
          if has(m(k)) {block([#tag：#m(k)])}
        }
      })
      counter(footnote).update(0)
    }
  }
  let body=s("body")
  context {
    let h=measure(front,width:168mm).height
    if not has(body) or h > 510pt {
      set page(..frame,columns:1)
      front
      author-note
    }else {
      place(top,scope:"parent",float:true,clearance:8pt,front)
      author-note
    }
  }
  let first=if body==none {none}else{body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)}
  let intro=first!=none and first.body in ([引言],[绪论],[前言],[Introduction])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if intro and n.first()==1 and n.len()==1 {[]}
    else {numbering("1.1.1.1",..(if intro {(n.first()-1,)+n.slice(1)}else{n}))}
  },supplement:[节])
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:6pt,below:5pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:1):it=>if intro and it.body==first.body {[]}else{it}
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:5pt,below:5pt)
  set table(align:left+top)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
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
  if named and has(s("acknowledgements")) {row([致谢：#s("acknowledgements")])}
  let manual=s("bib_manual")
  let refs=s("bibliography")
  if has(refs) {
    row([参考文献],font:zh-strong,weight:"bold",above:7pt,sticky:true)
    render-bib(refs,size:9pt,leading:3pt,entry-spacing:3pt)
  }
}
