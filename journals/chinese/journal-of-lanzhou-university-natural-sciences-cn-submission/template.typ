#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let people=if signed {meta.authors}else{()}
  let units-full=people.map(a=>a.affiliation_list).flatten()
  let units=units-full.map(u=>u.name).filter(has).dedup()
  let author-line(en:false)=people.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let idx=a.affiliation_list.map(u=>u.name).filter(n=>n in units).dedup().map(n=>str(units.position(x=>x==n)+1))
    let cor=a.at("corresponding",default:false)
    [#if en and has(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and idx.len()>0 or cor {super([#if units.len()>1 {idx.join(",")}#if cor {"*"}])}]
  }).join(if en {", "}else{[，]})
  let address-line(en:false)=units.enumerate().map(((i,u))=>{
    let info=units-full.find(a=>a.name==u and has(a.at("name_en",default:"")))
    [#if units.len()>1 [#(i+1). ]#if en and info!=none {info.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:28mm,y:25mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,font:zh-serif,size:10.5pt,weight:"regular",pos:left,above:0pt,below:6pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,top-edge:size,bottom-edge:0pt,weight:weight)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:pos==left)
    align(pos,c)
  })
  row(meta.title,font:zh-strong,size:20pt,pos:center,below:13pt,sticky:true)
  if people.len()>0 {row(author-line(),font:zh-kai,size:12pt,pos:center,sticky:true)}
  if units.len()>0 {row([( #address-line() )],size:10pt,pos:center,below:10pt)}
  let contact=()
  if signed {
    for (k,l) in (("funding","基金项目"),("corresponding_info","通信作者"),("postal_contact","通信地址")) {
      if has(m(k)) {contact.push([*#l：*#m(k)])}
    }
    let emails=people.filter(a=>has(a.at("email",default:""))).map(a=>[#a.name：#a.email])
    if emails.len()>0 {contact.push([*E-mail：*#emails.join("；")])}
  }
  if contact.len()>0 {
    footnote(numbering:n=>[],{
      set text(font:zh-serif,size:9pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      for c in contact {block(c)}
    })
    counter(footnote).update(0)
  }
  if has(s("abstract")) {row([#text(font:zh-strong)[摘要：]#s("abstract")],size:10pt)}
  if meta.keywords_list.len()>0 {row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],size:10pt)}
  let codes=(("classification","中图分类号"),("document_code","文献标识码")).filter(((k,l))=>has(m(k)))
  if codes.len()>0 {row(codes.map(((k,l))=>[#text(font:zh-strong)[#l：]#m(k)]).join([　　]),size:9pt)}
  let body=s("body")
  let first=if body==none {none}else{body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)}
  let intro=first!=none and first.body in ([引言],[前言],[绪论],[Introduction])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if intro and n.first()==1 and n.len()==1 {[]}
    else {numbering("1.1.1",..(if intro {(n.first()-1,)+n.slice(1)}else{n}))}
  },supplement:[节])
  show heading:set text(font:zh-strong,size:10.5pt)
  show heading.where(level:1):set text(size:13pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  show heading.where(level:1):it=>if intro and it.body==first.body {[]}else{it}
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:7pt,below:7pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:9.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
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
  if signed and has(s("acknowledgements")) {row([致谢：#s("acknowledgements")])}
  let refs=s("bibliography")
  if has(refs) {
    row([参考文献：],font:zh-strong,size:10.5pt,above:10pt,sticky:true)
    render-bib(refs,size:9.5pt,leading:5pt,entry-spacing:5pt)
  }
  if has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 or people.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {
    if has(m("title_en")) {row(m("title_en"),font:latin-serif,size:14pt,weight:"bold",pos:center,above:10pt,sticky:true)}
    if people.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {row(author-line(en:true),font:latin-serif,pos:center,sticky:true)}
    if units.len()>0 and (people.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or people.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {row([( #address-line(en:true) )],font:latin-serif,size:10pt,pos:center)}
    if has(s("abstract-en")) {row([*Abstract:* #s("abstract-en")],font:latin-serif,size:10pt)}
    if meta.keywords_en_list.len()>0 {row([*Key words:* #meta.keywords_en_list.join("; ")],font:latin-serif,size:10pt)}
  }
  if signed and has(m("author_bio")) {row([第一作者简介：#m("author_bio")],size:9pt,above:6pt)}
}
