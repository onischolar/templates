#import "/__oni__/prelude.typ": *

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let units=authors.map(a=>a.affiliation_list).flatten().map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  set footnote(numbering:n=>[\[#n\]])
  set footnote.entry(separator:line(length:35%,stroke:.5pt),clearance:7pt,gap:4pt,indent:0pt)
  show footnote.entry:set text(font:zh-serif,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let body=s("body")
  let sections=if body==none {()}else{body.at("children",default:(body,)).filter(x=>x.func()==heading and x.depth==1)}
  let intro=sections.len()>0 and sections.first().body in ([引言],[前言],[绪论],[Introduction])
  let conclusion=sections.len()>1 and sections.last().body in ([结语],[结论],[结束语],[Conclusion])
  let hnum(..args)={
    let n=args.pos()
    if n.len()==1 {
      if intro and n.first()==1 or conclusion and n.first()==sections.len() {[]}
      else {numbering("一、",n.first()-if intro {1}else{0})}
    }else if n.len()==2 {numbering("（一）",n.last())}
    else if n.len()==3 {numbering("1.",n.last())}
    else {numbering("（1）",n.last())}
  }
  set heading(numbering:hnum,supplement:[节])
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set block(above:7pt,below:7pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set text(size:14pt)
  let row(c,size:12pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:7pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:where==left)
    align(where,c)
  })
  row(meta.title,size:18pt,weight:"bold",where:center,sticky:true)
  if authors.len()>0 {row(authors.map(a=>a.name).join("　"),size:14pt,font:zh-kai,where:center,sticky:true)}
  if units.len()>0 {row([（#units.join("；")）],size:10.5pt,where:center)}
  if has(s("abstract")) {row([#strong[内容提要：]#s("abstract")])}
  if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(m("title_en")) {row(m("title_en"),size:14pt,font:latin-serif,weight:"bold",where:center,sticky:true)}
  if has(s("abstract-en")) {row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,size:11pt)}
  if meta.keywords_en_list.len()>0 {row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:11pt)}
  if m("show_contents")!=false and sections.len()>1 {
    row([目次],font:zh-strong,weight:"bold",where:center,sticky:true)
    context {
      for hd in query(heading.where(level:1)) {
        if hd.outlined {
          let nums=counter(heading).at(hd.location())
          let prefix=if hd.numbering==none {[]}else{numbering(hd.numbering,..nums)}
          block(width:100%,above:0pt,below:3pt,{
            set text(size:10.5pt)
            set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
            link(hd.location(),[#if prefix!=[] {prefix;h(.5em)}#hd.body])
          })
        }
      }
    }
  }
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:7pt,below:7pt)
  set table(align:left+top)
  show table.cell:set text(size:10.5pt)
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
  if named and has(s("acknowledgements")) {row([致谢：#s("acknowledgements")])}
  if has(s("bib_manual")) {
    row([补充注释：],font:zh-strong,weight:"bold",sticky:true)
    s("bib_manual")
  }
  if named {
    if has(m("author_bio")) {row([作者简介：#m("author_bio")],size:10.5pt)}
    if has(m("funding")) {row([基金项目：#m("funding")],size:10.5pt)}
    if has(m("postal_contact")) {row([通信信息：#m("postal_contact")],size:10.5pt)}
  }
}
