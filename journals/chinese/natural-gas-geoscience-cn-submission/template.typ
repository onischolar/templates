#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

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
  let people(en:false)=authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let ids=a.affiliation_list.map(u=>u.name).filter(n=>n in units).dedup().map(n=>str(units.position(v=>v==n)+1))
    [#if en and has(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and ids.len()>0 {super(ids.join(","))}]
  }).join(if en {", "}else{"，"})
  let orgs(en:false)=units.enumerate().map(((i,u))=>[
    #if units.len()>1 {[#(i+1). ]}#if en {en-unit(u)}else{u}
  ]).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  // The August revision explicitly asks for a full-width submission.
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  set footnote.entry(separator:line(length:35%,stroke:.45pt),clearance:6pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:0pt,sticky:false)=block(width:100%,sticky:sticky,above:above,below:below,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:where==left)
    align(where,c)
  })
  let dates=if signed {
    (
      if has(m("received_date")) {[收稿日期：#m("received_date")]},
      if has(m("revised_date")) {[修回日期：#m("revised_date")]},
      if has(m("published_online")) {[网络首发日期：#m("published_online")]},
    ).filter(has)
  }else{()}
  let notes=if signed {
    (
      if dates.len()>0 {dates.join([；])},
      if has(m("funding")) {[基金项目：#m("funding")]},
      if has(m("author_bio")) {[第一作者：#m("author_bio")]},
      if has(m("corresponding_bio")) {[通信作者：#m("corresponding_bio")]},
    ).filter(has)
  }else{()}
  row([#meta.title#if notes.len()>0 {footnote(numbering:_=>[],notes.join(linebreak()))}],size:18pt,font:zh-sans,weight:"bold",where:center,sticky:true,below:8pt)
  if notes.len()>0 {counter(footnote).update(0)}
  if authors.len()>0 {row(people(),size:12pt,where:center,sticky:true,below:4pt)}
  if units.len()>0 {row([（#orgs()）],where:center,below:6pt)}
  if has(s("abstract")) {row([#text(font:zh-strong)[摘要：]#s("abstract")],font:zh-kai)}
  if meta.keywords_list.len()>0 {row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],font:zh-kai)}
  let codes=()
  if has(m("classification")) {codes.push([中图分类号：#m("classification")])}
  if has(m("document_code")) {codes.push([文献标志码：#m("document_code")])}
  if codes.len()>0 {row(codes.join([　　]),below:6pt)}
  let body=s("body")
  let heads=if body==none {()}else{body.fields().at("children",default:(body,)).filter(c=>c.func()==heading)}
  let first=heads.at(0,default:none)
  let intro=first!=none and first.body in ([引言],[前言],[绪论])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if intro {n.at(0)-=1}
    numbering("1.1",..n)
  },supplement:[节])
  show heading:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-sans,size:12pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:5.25pt,below:5.25pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:5.25pt,below:5.25pt)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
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
  if signed and has(s("acknowledgements")) {row([致谢：#s("acknowledgements")],above:6pt)}
  let manual=s("bib_manual")
  let refs=slots.at("bib_entries",default:())
  if has(manual) or refs.len()>0 {
    row([参考文献（References）],font:zh-strong,weight:"bold",sticky:true,above:6pt,below:5pt)
    set text(size:9pt)
    set par(first-line-indent:0pt,justify:false,leading:4.5pt,spacing:4.5pt)
    let group(e)=if e.lang=="zh" {0}else if e.lang=="ja" {1}else if e.lang=="en" {2}else if e.lang=="ru" {3}else{4}
    if has(manual) {
      render-bib(manual,size:9pt,leading:4.5pt,entry-spacing:4.5pt,hanging-indent:18pt)
 parbreak()}
    {
      let ordered=if refs.any(e=>e.label!=none){refs}else{refs.sorted(key:e=>(group(e),e.order))}
      oni-bib-default(mode:"hanging",entries:ordered,hanging-indent:18pt,leading:4.5pt,entry-spacing:4.5pt)
    }
  }
  {
    set text(font:latin-serif,lang:"en")
    if has(m("title_en")) {row(m("title_en"),size:14pt,font:latin-serif,weight:"bold",where:center,sticky:true,above:9pt,below:6pt)}
    if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {row(people(en:true),font:latin-serif,where:center,sticky:true,below:3pt)}
    if units.len()>0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {row(emph([(#orgs(en:true))]),size:9pt,font:latin-serif,where:center,below:6pt)}
    if has(s("abstract-en")) {row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0 {row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
    if signed and has(m("funding_en")) {row([#strong[Foundation item: ]#m("funding_en")],font:latin-serif)}
  }
}
