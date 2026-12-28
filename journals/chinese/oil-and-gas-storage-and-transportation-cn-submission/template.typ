#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-caption-en-above
  show: oni-figures.with(translated:(image:[Fig],table:[Table]))
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let good(v)=v not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let records=authors.map(a=>a.affiliation_list).flatten()
  let units=records.map(u=>u.name).filter(good).dedup()
  let names(en:false)=authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let ids=a.affiliation_list.map(u=>u.name).filter(n=>n in units).dedup().map(n=>str(units.position(v=>v==n)+1))
    [#if en and good(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and ids.len()>0 {super(ids.join(","))}]
  }).join(if en {", "}else{[　]})
  let affiliations(en:false)=units.enumerate().map(((i,u))=>{
    let v=records.find(a=>a.name==u and good(a.at("name_en",default:"")))
    [#if units.len()>1 [#(i+1). ]#if en and v!=none {v.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:20mm)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:10.5pt * .25,spacing:10.5pt * .25,justify:true)
  let field(c,font:zh-serif,size:9pt,weight:"regular",pos:left,above:0pt,below:4pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:pos==left)
    align(pos,c)
  })
  if good(m("article_id")) {field([文章编号：#m("article_id")],size:15pt,weight:"bold",below:7pt)}
  field(meta.title,font:zh-strong,size:18pt,pos:center,below:9pt,sticky:true)
  if authors.len()>0 {field(names(),size:10.5pt,pos:center,sticky:true)}
  if units.len()>0 {field(affiliations(),size:9pt,pos:center)}
  if good(s("abstract")) {field([*摘要：*#s("abstract")])}
  if meta.keywords_list.len()>0 {field([*关键词：*#meta.keywords_list.join("；")])}
  let codes=()
  if good(m("classification")) {codes.push([中图分类号：#m("classification")])}
  if good(m("document_type")) {codes.push([文献标识码：#m("document_type")])}
  if good(m("doi")) {codes.push([doi：#m("doi")])}
  if codes.len()>0 {field(codes.join(h(2.5em)))}
  let online=()
  if good(m("online_date")) {online.push([网络出版时间：#m("online_date")])}
  if good(m("online_url")) {online.push([网络出版地址：#m("online_url")])}
  if online.len()>0 {field(online.join(h(3em)),size:7.5pt)}
  let body=s("body")
  let first=if body==none {none}else{body.at("children",default:(body,)).find(v=>v.func()==heading and v.depth==1)}
  let intro=first!=none and first.body in ([引言],[前言],[绪论],[Introduction])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if intro and n.len()==1 and n.first()==1 {[]}
    else {numbering("1.1.1.1",..(if intro {(n.first() - 1,)+n.slice(1)}else{n}))}
  },supplement:[节])
  show heading:set text(font:zh-serif,weight:"bold",size:10.5pt)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:9pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:3pt,below:3pt,sticky:true)
  show heading.where(level:1):it=>if intro and it.body==first.body {[]}else{it}
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-strong,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:5pt,below:5pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  body
  if good(s("appendix")) {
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
  if signed and good(s("acknowledgements")) {field([致谢：#s("acknowledgements")])}
  if good(s("bibliography")) {
    field([参考文献],font:zh-strong,size:10.5pt,above:8pt,sticky:true)
    render-bib(s("bibliography"),size:9pt,leading:3pt,entry-spacing:3pt)
  }
  if signed {
    let dates=()
    for (k,l) in (("received_date","收稿日期"),("revised_date","修回日期"),("editor","编辑")) {
      if good(m(k)) {dates.push([#l：#m(k)])}
    }
    if dates.len()>0 {field([（#dates.join("；")）],pos:right)}
    for (k,l) in (("funding","基金项目"),("author_bio","作者简介"),("corresponding_bio","通信作者")) {
      if good(m(k)) {field([*#l：*#m(k)])}
    }
  }
  if good(m("innovation_title")) {field([创新点名称：#m("innovation_title")],above:5pt)}
  if good(m("innovation")) {field([创新点内容：#m("innovation")])}
  if good(m("title_en")) or good(s("abstract-en")) or meta.keywords_en_list.len()>0 or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {
    if good(m("title_en")) {field(m("title_en"),font:latin-serif,size:14pt,weight:"bold",pos:center,above:10pt,sticky:true)}
    if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {field(names(en:true),font:latin-serif,size:10.5pt,pos:center,sticky:true)}
    if units.len()>0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {field(affiliations(en:true),font:latin-serif,size:9pt,pos:center)}
    if good(s("abstract-en")) {field([*Abstract:* #s("abstract-en")],font:latin-serif,size:10.5pt)}
    if meta.keywords_en_list.len()>0 {field([*Keywords:* #meta.keywords_en_list.join("; ")],font:latin-serif,size:10pt)}
  }
}
