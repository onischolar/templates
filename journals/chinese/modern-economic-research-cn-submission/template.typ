#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let visible=not meta.is_blind
  let authors=if visible {meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,size:12pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:6pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(size:size,font:font,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:where==left)
    align(where,c)
  })
  let fund-note=visible and has(m("funding"))
  set footnote(numbering:n=>numbering("①",n - (if fund-note {1}else{0})))
  show footnote.entry:set text(size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  row(meta.title,font:zh-strong,size:18pt,weight:"bold",where:center,sticky:true)
  if has(m("subtitle")) {row([——#m("subtitle")],size:14pt,where:center,sticky:true)}
  if authors.len()>0 {row(authors.map(a=>a.name).join("　"),where:center,sticky:true)}
  if fund-note {
    footnote(numbering:n=>[\*],{
      set text(size:10.5pt)
      [基金项目：#m("funding")]
    })
  }
  if has(s("abstract")) {row([#strong[内容提要：]#s("abstract")])}
  if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("；")],below:9pt)}
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if n.len()==1 {numbering("一、",n.last())}
    else if n.len()==2 {numbering("（一）",n.last())}
    else if n.len()==3 {numbering("1.",n.last())}
    else {numbering("（1）",n.last())}
  },supplement:[节])
  show heading:set text(font:zh-strong,weight:"bold",size:12pt)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set text(size:14pt)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"（1）",supplement:[式],number-align:right)
  s("body")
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
  if visible and has(s("acknowledgements")) {row([#strong[致谢：]#s("acknowledgements")])}
  let manual=s("bib_manual")
  let refs=s("bibliography")
  if has(refs) {
    row([参考文献：],font:zh-strong,weight:"bold",sticky:true,above:6pt)
    render-bib(refs,size:10.5pt,leading:4.5pt,entry-spacing:4.5pt)
  }
  if has(m("title_en")) {row(m("title_en"),font:latin-serif,size:15pt,weight:"bold",where:center,sticky:true,above:10pt)}
  if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {row(authors.map(oni-a => oni-a.at("name_en", default: "")).filter(oni-name => oni-name not in (none, "")).join(", "),font:latin-serif,where:center,sticky:true)}
  if has(s("abstract-en")) {row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,size:10.5pt)}
  if meta.keywords_en_list.len()>0 {row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt)}
  if authors.len()>0 or (visible and has(m("author_bio"))) {
    row([作者简介：],font:zh-strong,weight:"bold",sticky:true,above:6pt)
    for a in authors {
      let units=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      row([#a.name#if units.len()>0 {[　#units.join("；")]}],size:10.5pt)
      if has(a.at("email",default:"")) {row(a.email,font:latin-serif,size:10.5pt)}
    }
    if has(m("author_bio")) {row(m("author_bio"),size:10.5pt)}
    if has(m("corresponding_bio")) {row([通信作者：#m("corresponding_bio")],size:10.5pt)}
    if has(m("contact_address")) {row([通讯地址：#m("contact_address")],size:10.5pt)}
    if has(m("contact_phone")) {row([联系电话：#m("contact_phone")],size:10.5pt)}
  }
}
