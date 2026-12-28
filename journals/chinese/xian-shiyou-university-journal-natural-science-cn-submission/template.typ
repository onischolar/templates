#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-caption-en-above
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let m(key)=meta.at(key,default:"")
  let slot(key)=slots.at(key,default:none)
  let filled(v)=v not in (none,"",[],[ ])
  let named=not meta.is_blind
  let people=if named {meta.authors}else{()}
  let affs=people.map(a=>a.affiliation_list).flatten()
  let units=affs.map(a=>a.name).filter(filled).dedup()
  let authors(en:false)=people.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let marks=a.affiliation_list.map(u=>u.name).filter(n=>n in units).dedup().map(n=>str(units.position(v=>v==n)+1))
    [#if en and filled(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and marks.len()>0 {super(marks.join(","))}]
  }).join(", ")
  let institutions(en:false)=units.enumerate().map(((i,name))=>{
    let other=affs.find(u=>u.name==name and filled(u.at("name_en",default:"")))
    [#if units.len()>1 {[#(i+1). ]}#if en and other!=none {other.name_en}else{name}]
  }).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:11pt,lang:"zh",top-edge:11pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5pt,spacing:5pt,justify:true)
  let front(body,size:10.5pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:5pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:pos==left)
    align(pos,body)
  })
  front(meta.title,size:18pt,font:zh-strong,weight:"bold",pos:center,below:9pt,sticky:true)
  if people.len()>0 {front(authors(),font:zh-kai,size:12pt,pos:center,sticky:true)}
  if units.len()>0 {front([(#institutions())],pos:center)}
  if filled(slot("abstract")) {front([#text(font:zh-strong,weight:"bold")[摘 要：]#slot("abstract")])}
  if meta.keywords_list.len()>0 {front([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")])}
  if filled(m("classification")) {front([中图分类号：#m("classification")])}
  if filled(m("title_en")) {front(m("title_en"),font:latin-serif,size:14pt,weight:"bold",pos:center,above:8pt,sticky:true)}
  if people.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {front(authors(en:true),font:latin-serif,pos:center,sticky:true)}
  if units.len()>0 and (people.any(a=>a.at("name_en",default:"") not in (none,"")) or people.any(a=>a.at("affiliation_list",default:()).any(u=>u.at("name_en",default:"") not in (none,"")))) {front([(#institutions(en:true))],font:latin-serif,pos:center)}
  if filled(slot("abstract-en")) {front([#strong[Abstract: ]#slot("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0 {front([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  if named and ("author_bio","corresponding_bio","funding","contact_email","contact_phone","contact_address").any(k=>filled(m(k))) {
    let particulars=block(width:100%,{
      if filled(m("funding")) {front([基金项目：#m("funding")],size:9pt)}
      if filled(m("author_bio")) {front([第一作者：#m("author_bio")],size:9pt)}
      if filled(m("corresponding_bio")) {front([通信作者：#m("corresponding_bio")],size:9pt)}
      if filled(m("contact_email")) {front([E-mail：#m("contact_email")],size:9pt)}
      if filled(m("contact_phone")) {front([联系电话：#m("contact_phone")],size:9pt)}
      if filled(m("contact_address")) {front([通信地址：#m("contact_address")],size:9pt)}
    })
    context {
      if measure(particulars,width:160mm).height < 130pt {place(bottom,float:true,clearance:8pt,{line(length:35%,stroke:.4pt);particulars})}
      else {particulars}
    }
  }
  let body=slot("body")
  let first=if body==none {none}else{body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)}
  let intro=first!=none and first.body in ([引言],[前言],[绪论],[Introduction])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    numbering("1.1.1.1",..(if intro {(n.first()-1,)+n.slice(1)}else{n}))
  },supplement:[节])
  show heading:set text(font:zh-strong,weight:"bold",size:11pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:7pt,below:7pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:12pt)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10.5pt,font:zh-serif)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt)
  show figure.caption:set align(center)
  show figure:set block(above:5pt,below:5pt)
  set table(align:left+top)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  body
  if filled(slot("appendix")) {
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
  if named and filled(slot("acknowledgements")) {front([致谢：#slot("acknowledgements")])}
  let manual=slot("bib_manual")
  let refs=slot("bibliography")
  if filled(refs) {
    front([参考文献],font:zh-strong,weight:"bold",size:12pt,above:5pt,sticky:true)
    render-bib(refs,size:10pt,leading:4pt,entry-spacing:4pt)
  }
}
