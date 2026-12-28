#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let affiliations=authors.map(a=>a.affiliation_list).flatten()
  let units=affiliations.map(u=>u.name).filter(has).dedup()
  let en-unit(n)={
    let u=affiliations.find(u=>u.name==n and has(u.at("name_en",default:"")))
    if u==none {n}else{u.name_en}
  }
  let people(english:false)=authors.filter(a => not english or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let ids=a.affiliation_list.map(u=>u.name).filter(n=>n in units).dedup().map(n=>str(units.position(u=>u==n)+1))
    [#if english and has(a.at("name_en",default:"")) {a.name_en}else{a.name}#if ids.len()>0 and units.len()>1 {super(ids.join(","))}#if a.at("corresponding",default:false) {super("**")}]
  }).join(if english {"　"}else{"　"})
  let orgs(english:false)=units.enumerate().map(((i,u))=>[
    #if units.len()>1 {[#(i+1). ]}#if english {en-unit(u)}else{u}
  ]).join(if english {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:11pt,lang:"zh",top-edge:11pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
  set footnote.entry(separator:line(length:35%,stroke:.45pt),clearance:6pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:0pt,sticky:false)=block(width:100%,sticky:sticky,above:above,below:below,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:where==left)
    align(where,c)
  })
  let notes=()
  if signed {
    if has(m("received_date")) or has(m("received_date_en")) {
      notes.push([#if has(m("received_date")) {[#m("received_date") 收稿]}#if has(m("received_date_en")) {[ (Received: #m("received_date_en"))]}])
    }
    if has(m("funding")) {notes.push([\* #m("funding") 资助。])}
    if has(m("funding_en")) {notes.push([Supported by #m("funding_en").])}
    if has(m("corresponding_info")) {notes.push([\*\* 通信联系人 Corresponding author: #m("corresponding_info")])}
  }
  row([#meta.title#if signed and (has(m("funding")) or has(m("funding_en"))) {super("*")}#if notes.len()>0 {footnote(numbering:_=>[],notes.join(linebreak()))}],size:18pt,weight:"bold",where:center,sticky:true,below:8pt)
  if notes.len()>0 {counter(footnote).update(0)}
  if authors.len()>0 {row(people(),size:12pt,font:zh-kai,where:center,sticky:true,below:4pt)}
  if units.len()>0 {row([（#orgs()）],size:10.5pt,where:center,below:6pt)}
  if has(s("abstract")) {row([#strong[摘 要　]#s("abstract")])}
  if meta.keywords_list.len()>0 {row([#strong[关键词　]#meta.keywords_list.join("，")])}
  let codes=()
  if has(m("classification")) {codes.push([中图分类号　#m("classification")])}
  if has(m("document_code")) {codes.push([文献标识码　#m("document_code")])}
  if codes.len()>0 {row(codes.join("　"),below:6pt)}
  {
    set text(font:latin-serif,lang:"en")
    if has(m("title_en")) {row(m("title_en"),size:15pt,font:latin-serif,weight:"bold",where:center,sticky:true,above:8pt,below:7pt)}
    if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {row(emph(people(english:true)),font:latin-serif,where:center,sticky:true)}
    if units.len()>0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {row([(#orgs(english:true))],font:latin-serif,where:center,below:5pt)}
    if has(s("abstract-en")) {row([#strong[Abstract　]#s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0 {row([#strong[Keywords　]#meta.keywords_en_list.join(", ")],font:latin-serif,below:6pt)}
  }
  let body=s("body")
  let heads=if body==none {()}else{body.fields().at("children",default:(body,)).filter(c=>c.func()==heading)}
  let first=heads.at(0,default:none)
  let intro=first!=none and first.body in ([引言],[前言],[绪论])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if intro {
      if n.first()==1 {return []}
      n.at(0)-=1
    }
    numbering("1.1",..n)
  },supplement:[节])
  show heading.where(level:1):it=>if intro and it.body in ([引言],[前言],[绪论]) {[]}else{it}
  show heading:set text(font:zh-serif,size:11pt,weight:"regular")
  show heading.where(level:1):set text(size:13pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:5.5pt,below:5.5pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table.cell:set text(font:zh-serif,size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  body
  let render-appendix(doc) = {
    counter(heading).update(0)
    set heading(supplement: [附录], numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      content
    }
    if cuts.len() == 0 {
      heading(numbering: none)[附录 A]
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        let stop = cuts.at(i + 1, default: nodes.len())
        nodes.at(start)
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
      }
    }
  }
  if has(s("appendix")) { render-appendix(s("appendix")) }
  if signed and has(s("acknowledgements")) {row([#strong[致谢：]#s("acknowledgements")],above:6pt)}
  let manual=s("bib_manual")
  let refs=s("bibliography")
  if has(refs) {
    row([参考文献（References）],font:zh-strong,weight:"bold",where:center,sticky:true,above:8pt,below:4pt)
    set par(justify:false)
    render-bib(refs,size:10pt,leading:4pt,entry-spacing:4pt)
  }
}
