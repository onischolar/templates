#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let field(k)=meta.at(k,default:"")
  let part(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let people=if named {meta.authors}else{()}
  let records=people.map(a=>a.affiliation_list).flatten()
  let units=records.map(u=>u.name).filter(has).dedup()
  let english-unit(n)=records.find(u=>u.name==n and has(u.at("name_en",default:"")))
  let byline(en:false)=people.filter(a=>not en or has(a.at("name_en",default:""))).map(a=>{
    let ids=a.affiliation_list.map(u=>units.position(n=>n==u.name)).filter(i=>i!=none).map(i=>str(i+1)).dedup()
    [#if en {a.name_en}else{a.name}#if units.len()>1 and ids.len()>0 {super(ids.join(","))}#if a.at("corresponding",default:false) {super("*")}]
  }).join(if en {[, ]}else{[，]})
  let institute-lines(en:false)=units.enumerate().filter(((i,n))=>not en or english-unit(n)!=none).map(((i,n))=>[
    #if units.len()>1 { [#(i+1). ] }
    #if en {english-unit(n).name_en}else{n}
  ]).join(linebreak())
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:20mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5pt,spacing:5pt,justify:true)
  let front(c,size:10.5pt,font:zh-serif,bold:false,where:left,above:3pt,below:3pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:if bold {"bold"}else{"regular"})
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:where==left)
    align(where,c)
  })
  let contacts=people.filter(a=>a.at("corresponding",default:false))
  let contact=contacts.map(a=>[
    #a.name#if has(a.at("email",default:"")) {[，E-mail: #a.email]}
  ]).join([；])
  let note-present=named and (("received_date","revised_date","accepted_date","funding","author_bio","corresponding_bio","citation_cn","citation_en").any(k=>has(field(k))) or contacts.len()>0)
  let note={
    if ("received_date","revised_date","accepted_date").any(k=>has(field(k))) {
      if has(field("received_date")) {[收稿日期：#field("received_date")；]}
      if has(field("revised_date")) {[修回日期：#field("revised_date")；]}
      if has(field("accepted_date")) {[录用日期：#field("accepted_date")]}
      parbreak()
    }
    if has(field("funding")) {[基金项目：#field("funding")];parbreak()}
    if has(field("author_bio")) {[第一作者简介：#field("author_bio")];parbreak()}
    if contacts.len()>0 or has(field("corresponding_bio")) {[\* 通信作者：#contact #field("corresponding_bio")];parbreak()}
    if has(field("citation_cn")) {[引用格式：#field("citation_cn")];parbreak()}
    if has(field("citation_en")) {[#field("citation_en")]}
  }
  set footnote.entry(separator:line(length:35%,stroke:0.4pt),clearance:7pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(size:8.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  if named and has(field("doi")) {front([DOI: #field("doi")],size:9pt)}
  front([#meta.title#if note-present {footnote(numbering:_=>"",note)}],font:zh-strong,size:18pt,bold:true,where:center,above:8pt,below:8pt,sticky:true)
  if note-present {counter(footnote).update(0)}
  if people.len()>0 {front(byline(),size:12pt,where:center,sticky:true)}
  if units.len()>0 {front(institute-lines(),size:10pt,where:center)}
  if has(part("abstract")) {front([#strong[摘　要：]#part("abstract")])}
  if meta.keywords_list.len()>0 {front([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(field("classification")) or has(field("document_code")) {
    front([
      #if has(field("classification")) {[中图分类号：#field("classification")　]}
      #if has(field("document_code")) {[文献标识码：#field("document_code")]}
    ],size:9pt)
  }
  if has(field("title_en")) {front(field("title_en"),size:15pt,font:latin-serif,bold:true,where:center,above:8pt,sticky:true)}
  if people.any(a=>has(a.at("name_en",default:""))) {front(byline(en:true),font:latin-serif,size:11pt,where:center,sticky:true)}
  if units.any(n=>english-unit(n)!=none) {front(institute-lines(en:true),font:latin-serif,size:10pt,where:center)}
  if has(part("abstract-en")) {front([#strong[Abstract:] #part("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0 {front([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif,below:6pt)}
  let body=part("body")
  let headings=if body==none {()}else{body.fields().at("children",default:(body,)).filter(x=>x.func()==heading)}
  let first=headings.at(0,default:none)
  let intro=first!=none and first.body in ([引言],[前言])
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if intro {n.at(0)-=1}
    numbering("1.1",..n)
  },supplement:[节])
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:5pt,below:5pt,sticky:true)
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(0.5em))
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption:set align(center)
  show figure:set block(above:5pt,below:5pt)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  body
  if has(part("appendix")) {
    let app-label = [附录]
    let app = part("appendix")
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
  if named and has(field("contributions")) {front([#strong[作者贡献：]#field("contributions")])}
  if has(field("conflict")) {front([#strong[利益冲突：]#field("conflict")])}
  if named and has(part("acknowledgements")) {heading(numbering:none)[致谢];part("acknowledgements")}
  let refs=if has(part("bibliography")) {part("bibliography")}else{part("bib_manual")}
  if has(refs) {
    heading(numbering:none)[参考文献]
    set par(justify:false)
    render-bib(refs,size:9pt,leading:4pt,entry-spacing:4pt)
  }
}
