#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let meta = {
    let out = meta
    if meta.is_blind {
      for (key, safe) in (("conflict_statement","anonymous_conflict_statement"),) { out.insert(key, meta.at(safe, default: "")) }
    }
    out
  }
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Tab.]))
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let affiliations=authors.map(a=>a.affiliation_list).flatten()
  let units=affiliations.map(a=>a.name).filter(has).dedup()
  let byline(en:false)=authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(n=>n==u)+1))
    [#if en and has(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and ids.len()>0 {super(ids.join(","))}]
  }).join(if en {", "}else{"，"})
  let addresses(en:false)=units.enumerate().map(((i,u))=>{
    let e=affiliations.find(x=>x.name==u and has(x.at("name_en",default:"")))
    [#if units.len()>1 {[#(i+1). ]}#if en and e!=none {e.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  let category=m("article_type")
  let label-map=(research:"论著",brief:"短篇论著",review:"综述",forum:"专家论坛",comment:"述评",method:"技术与方法",case:"病例报道")
  let kind=label-map.at(category,default:"论著")
  let size=if category in ("forum","comment","method","case") {9pt}else{10.5pt}
  let title-size=if category in ("brief","case") {15pt}else if category=="method" {17pt}else{20pt}
  let frame=(paper:"a4",margin:(x:20mm,y:20mm),numbering:"1",number-align:bottom+center)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(..frame,columns:1)
  set text(font:zh-serif,lang:"zh",size:size,top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:4.5pt,spacing:4.5pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:4pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:pos==left)
    align(pos,c)
  })
  // Front matter is naturally paginated; all private information belongs outside a parent float.
  if has(category) {row([· #kind ·],font:zh-serif,size:12pt,pos:right,sticky:true)}
  row(meta.title,size:title-size,font:zh-serif,weight:"bold",below:7pt,sticky:true)
  if authors.len()>0 {row(byline(),size:10.5pt,sticky:true)}
  if units.len()>0 {row(addresses(),size:10.5pt)}
  if signed and has(m("author_bio")) {row([作者简介：#m("author_bio")],size:9pt)}
  if signed and has(m("corresponding_bio")) {row([*通讯作者：*#m("corresponding_bio")],size:10.5pt)}
  if has(s("abstract")) {row([*摘要：*#s("abstract")],size:9pt,above:5pt)}
  if meta.keywords_list.len()>0 {row([*关键词：*#meta.keywords_list.join("；")],size:9pt)}
  if signed and has(m("funding")) {row([*基金项目：*#m("funding")],size:9pt)}
  if has(m("classification")) or has(m("document_code")) {
    row([#if has(m("classification")) [中图分类号：#m("classification")]#if has(m("document_code")) [　文献标志码：#m("document_code")]],size:9pt)
  }
  if has(m("doi")) {row([DOI: #m("doi")],font:latin-serif,size:9pt)}
  if has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {
    if has(m("title_en")) {row(m("title_en"),font:latin-serif,size:12pt,weight:"bold",above:8pt,sticky:true)}
    if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {row(byline(en:true),font:latin-serif,size:10.5pt,sticky:true)}
    if units.len()>0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {row(addresses(en:true),font:latin-serif,size:9pt)}
    if has(s("abstract-en")) {row([*ABSTRACT:* #s("abstract-en")],font:latin-serif,size:9pt)}
    if meta.keywords_en_list.len()>0 {row([*Key words:* #meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt)}
    if signed and has(m("funding_en")) {row([*Fund program:* #m("funding_en")],font:latin-serif,size:9pt)}
    if signed and has(m("corresponding_en")) {row([*Corresponding author:* #m("corresponding_en")],font:latin-serif,size:9pt)}
  }
  set heading(numbering:"1.1",supplement:[节])
  show heading:set text(font:zh-strong,weight:"bold",size:size)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:5pt,below:4.5pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  // Use a new native two-column page for the actual body and any end matter.
  let body=s("body")
  let two=has(body) and (has(s("abstract")) or has(s("abstract-en")) or authors.len()>0 or has(m("title_en")))
  set page(..frame,columns:2) if two
  set columns(gutter:7mm)
  body
  if has(s("appendix")) { context {
    let saved-headings = counter(heading).get()
    let saved-images = counter(figure.where(kind: image)).get().first()
    let saved-tables = counter(figure.where(kind: table)).get().first()
    let saved-equations = counter(math.equation).get().first()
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
    counter(figure.where(kind: image)).update(saved-images)
    counter(figure.where(kind: table)).update(saved-tables)
    counter(math.equation).update(saved-equations)
    counter(heading).update(saved-headings)
  } }
  if signed and has(s("acknowledgements")) {row([*致谢：*#s("acknowledgements")],size:9pt)}
  if signed and has(m("ethics_statement")) {row([*伦理声明：*#m("ethics_statement")],size:9pt)}
  if has(m("conflict_statement")) {row([*利益冲突：*#m("conflict_statement")],size:9pt)}
  if has(s("figures")) {s("figures")}
  if has(s("figure-legends")) {
    row([图注],font:zh-strong,weight:"bold",size:10.5pt,sticky:true)
    s("figure-legends")
  }
  let refs=s("bibliography")
  if has(refs) {
    row([参考文献],font:zh-strong,weight:"bold",size:10.5pt,above:6pt,sticky:true)
    render-bib(refs,size:9pt,leading:3pt,entry-spacing:3pt)
  }
}
