#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig],table:[Table]))
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let present(v)=v not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let affiliations=authors.map(a=>a.affiliation_list).flatten()
  let units=affiliations.map(u=>u.name).filter(present).dedup()
  let byline(en:false)=authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(v=>v==u)+1))
    [#if en and present(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and ids.len()>0 {super(ids.join(","))}]
  }).join(if en {", "}else{[，]})
  let addresses(en:false)=units.enumerate().map(((i,u))=>{
    let a=affiliations.find(v=>v.name==u and present(v.at("name_en",default:"")))
    [#if units.len()>1 {[#(i+1). ]}#if en and a!=none {a.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  let page-header=context {
    let first=counter(page).get().first()==1
    align(center,text(font:zh-serif,size:10.5pt,[建筑科学与工程学报]))
    if first {align(center,text(font:latin-serif,size:9pt,[Journal of Architecture and Civil Engineering]))}
    line(length:100%,stroke:if first {1.2pt}else{.4pt})
  }
  let frame=(paper:"a4",margin:(x:53.85pt,y:72pt),header:page-header,header-ascent:9pt,numbering:none)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(..frame,columns:1)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8.8pt,spacing:8.8pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:8.8pt,leading:8.8pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:leading,spacing:leading,justify:pos==left)
    align(pos,c)
  })
  row(meta.title,size:18pt,font:zh-serif,weight:"bold",pos:center,above:16pt,below:15.6pt,sticky:true)
  if authors.len()>0 {row(byline(),font:zh-kai,size:12pt,pos:center,below:8pt,sticky:true)}
  if units.len()>0 {row([（#addresses()）],font:zh-kai,pos:center,leading:15pt,below:12pt)}
  if signed and ("received","funding","author_bio","corresponding_bio").any(k=>present(field(k))) {
    footnote(numbering:n=>[],{
      set text(font:zh-serif,size:9pt)
      set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt)
      for (k,l) in (("received","收稿日期"),("funding","基金项目"),("author_bio","作者简介"),("corresponding_bio","通信作者")) {
        if present(field(k)) {block([*#l：*#field(k)])}
      }
    })
    counter(footnote).update(0)
  }
  if present(slot("abstract")) {
    row([#text(font:zh-serif,weight:"bold",size:9pt)[摘要：]#slot("abstract")],font:zh-kai,leading:20.7pt,below:10pt)
  }
  if meta.keywords_list.len()>0 {
    row([#text(font:zh-serif,weight:"bold",size:9pt)[关键词：]#meta.keywords_list.join("；")],font:zh-kai,leading:11pt)
  }
  if present(field("classification")) or present(field("document_code")) {
    row([#if present(field("classification")) [*中图分类号：*#field("classification")]#if present(field("document_code")) [　　　*文献标志码：*#field("document_code")]],size:9pt,below:10pt)
  }
  if present(field("title_en")) or present(slot("abstract-en")) or meta.keywords_en_list.len()>0 or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {
    if present(field("title_en")) {row(field("title_en"),font:latin-serif,size:14pt,weight:"bold",pos:center,above:15.6pt,below:15.6pt,sticky:true)}
    if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {row(byline(en:true),font:latin-serif,size:12pt,pos:center,sticky:true)}
    if units.len()>0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {row([( #addresses(en:true) )],font:latin-serif,size:10.5pt,pos:center,leading:15pt,below:12pt)}
    if present(slot("abstract-en")) {row([*Abstract:* #slot("abstract-en")],font:latin-serif,leading:20.7pt,below:10pt)}
    if meta.keywords_en_list.len()>0 {row([*Keywords:* #meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt)}
  }
  if signed and present(field("author_bio_en")) {row([*About the author:* #field("author_bio_en")],font:latin-serif,size:10pt,leading:15pt)}
  let body=slot("body")
  let first=if body==none {none}else{body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)}
  let intro=first!=none and first.body in ([引言],[前言],[绪论],[Introduction])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    numbering("1.1.1",..(if intro {(n.first()-1,)+n.slice(1)}else{n}))
  },supplement:[节])
  show heading:set text(font:zh-serif,weight:"bold",size:10.5pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:5pt,below:5pt,sticky:true)
  show heading.where(level:1):set text(size:14pt,weight:"bold")
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:5pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:7.8pt,below:7.8pt)
  set table(align:left+top)
  show table.cell:set text(size:9pt,font:zh-serif)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set math.equation(supplement:[式],numbering:"(1)")
  let two=present(body) and (present(slot("abstract")) or present(slot("abstract-en")) or authors.len()>0 or present(field("title_en")))
  set page(..frame,columns:2) if two
  set columns(gutter:24pt)
  body
  if present(slot("appendix")) {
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
  if signed and present(slot("acknowledgements")) {row([致谢：#slot("acknowledgements")])}
  let refs=slot("bibliography")
  if present(refs) {
    row([参考文献：],font:zh-serif,weight:"bold",size:10.5pt,above:8pt,sticky:true)
    row([References:],font:latin-serif,weight:"bold",size:10.5pt,sticky:true)
    render-bib(refs,size:9pt,leading:3pt,entry-spacing:3pt)
  }
}
