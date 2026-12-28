#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let filled(v)=v not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let affs=authors.map(a=>a.affiliation_list).flatten()
  let units=affs.map(a=>a.name).filter(filled).dedup()
  let names(en:false)=authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let labels=a.affiliation_list.map(u=>u.name).filter(n=>n in units).dedup().map(n=>str(units.position(x=>x==n)+1))
    [#if en and filled(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and labels.len()>0 {super(labels.join(","))}]
  }).join(if en {", "}else{[，]})
  let addresses(en:false)=units.enumerate().map(((i,u))=>{
    let info=affs.find(a=>a.name==u and filled(a.at("name_en",default:"")))
    [#if units.len()>1 [#(i+1). ]#if en and info!=none {info.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:11pt,lang:"zh",top-edge:11pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,size:11pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:6pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:pos==left)
    align(pos,c)
  })
  row(meta.title,size:18pt,font:zh-strong,pos:center,sticky:true,below:10pt)
  if authors.len()>0 {row(names(),size:12pt,pos:center,sticky:true)}
  if units.len()>0 {row([（#addresses()）],size:10.5pt,pos:center)}
  if filled(slot("abstract")) {row([*摘要：*#slot("abstract")],size:10.5pt)}
  if meta.keywords_list.len()>0 {row([*关键词：*#meta.keywords_list.join("；")],size:10.5pt)}
  if filled(get("classification")) {row([*中图分类号：*#get("classification")],size:10.5pt)}
  if filled(get("title_en")) or filled(slot("abstract-en")) or meta.keywords_en_list.len()>0 or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {
    if filled(get("title_en")) {row(get("title_en"),size:15pt,font:latin-serif,weight:"bold",pos:center,above:8pt,sticky:true)}
    if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {row(names(en:true),font:latin-serif,pos:center,sticky:true)}
    if units.len()>0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {row([( #addresses(en:true) )],size:10.5pt,font:latin-serif,pos:center)}
    if filled(slot("abstract-en")) {row([*Abstract:* #slot("abstract-en")],size:10.5pt,font:latin-serif)}
    if meta.keywords_en_list.len()>0 {row([*Keywords:* #meta.keywords_en_list.join("; ")],size:10.5pt,font:latin-serif)}
  }
  if named and filled(get("funding")) {
    footnote(numbering:n=>[],{
      set text(font:zh-serif,size:9pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
      [基金项目：#get("funding")]
    })
    counter(footnote).update(0)
  }
  let body=slot("body")
  let first=if body==none {none}else{body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)}
  let intro=first!=none and first.body in ([引言],[前言],[绪论],[Introduction])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    numbering("1.1.1",..(if intro {(n.first() - 1,)+n.slice(1)}else{n}))
  },supplement:[节])
  show heading:set text(font:zh-strong,size:11pt)
  show heading.where(level:1):set text(size:13pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:7pt,below:7pt)
  set table(align:left+top)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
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
  if named and filled(slot("acknowledgements")) {row([致谢：#slot("acknowledgements")])}
  let refs=slot("bibliography")
  if filled(refs) {
    row([参考文献],font:zh-strong,size:12pt,above:8pt,sticky:true)
    render-bib(refs,size:10pt,leading:5pt,entry-spacing:5pt)
  }
  if filled(get("innovation")) {row([*创新性说明：*#get("innovation")],above:8pt)}
  if named {
    for (k,tag) in (("author_bio","第一作者简介"),("corresponding_bio","通信作者"),("postal_contact","联系地址")) {
      if filled(get(k)) {row([*#tag：*#get(k)],size:10.5pt)}
    }
    let emails=authors.filter(a=>filled(a.at("email",default:""))).map(a=>[#a.name：#a.email])
    if emails.len()>0 {row([*电子邮箱：*#emails.join("；")],size:10.5pt)}
  }
}
