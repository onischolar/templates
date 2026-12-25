#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let p(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let units=authors.map(a=>a.affiliation_list).flatten().map(a=>a.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"· 1 ·",number-align:center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set footnote(numbering:n=>context {
    let all-notes = query(footnote)
    let anchor = all-notes.find(f => counter(footnote).at(f.location()).first() == n)
    let anchor-page = if anchor == none { here().page() } else { anchor.location().page() }
    let notes = all-notes.filter(f => f.location().page() == anchor-page)
    let start=if notes.len()>0 {counter(footnote).at(notes.first().location()).first()}else{n}
    numbering("①",calc.max(1,n - start + 1))
  })
  set footnote.entry(separator:line(length:35%,stroke:0.5pt),gap:4pt,clearance:8pt)
  show footnote.entry:set text(font:zh-serif,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt)
  show footnote.entry:it=>{show super:s=>s.body;it}
  let row(c,size:12pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:size/2,spacing:size/2,justify:where==left)
    align(where,c)
  })
  row([#meta.title#if signed and has(p("funding")) {footnote(numbering:_=>[\*],p("funding"))}],size:22pt,font:zh-strong,weight:"bold",where:center,below:12pt)
  if signed and has(p("funding")) {counter(footnote).update(0)}
  if authors.len()>0 {row(authors.map(a=>a.name).join("　"),size:14pt,where:center,below:12pt)}
  if has(slot("abstract")) or meta.keywords_list.len()>0 {
    block(width:100%,inset:(left:18pt,right:18pt,top:6pt,bottom:6pt),stroke:(top:0.5pt,bottom:0.5pt),above:6pt,below:12pt,breakable:true,{
      if has(slot("abstract")) {row([#strong[【内容提要】] #slot("abstract")],size:12pt,font:zh-serif,below:6pt)}
      if meta.keywords_list.len()>0 {row([#strong[【关键词】] #meta.keywords_list.join("　")],size:12pt)}
    })
  }
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if n.len()==1 {numbering("一、",n.last())}
    else if n.len()==2 {numbering("1．",n.last())}
    else if n.len()==3 {numbering("（1）",n.last())}
    else {numbering("a.",n.last())}
  },supplement:[节])
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:9pt,below:6pt)
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set align(center)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table:set text(font:zh-serif,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:5.25pt,justify:false)
  slot("body")
  if signed and has(slot("acknowledgements")) {row([致谢],weight:"bold",above:12pt);slot("acknowledgements")}
  if has(slot("appendix")) {heading(numbering:none)[附录];slot("appendix")}
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    row([参考文献：],size:11pt,font:zh-strong,weight:"bold",above:12pt,below:6pt,sticky:true)
    render-bib(slot("bibliography"),size:10.5pt,leading:5.25pt,hanging-indent:2em)
  }
  if signed and units.len()>0 {row([（作者单位：#units.join("；")）],where:right,above:12pt)}
  if signed and has(p("author_bio")) {row([作者简介：#p("author_bio")],size:10.5pt,where:left)}
  if signed and has(p("correspondence")) {row([联系方式：#p("correspondence")],size:10.5pt,where:left)}
  // Current journal submission asks for Chinese abstract. Optional English material remains at the end.
  if has(p("title_en")) or has(slot("abstract-en")) or meta.keywords_en_list.len()>0 {
    set text(font:latin-serif,lang:"en")
    if has(p("title_en")) {row(p("title_en"),font:latin-serif,size:14pt,weight:"bold",where:center,above:12pt,below:6pt)}
    let ens=authors.map(a=>a.at("name_en",default:none)).filter(has)
    if ens.len()>0 {row(ens.join("  "),font:latin-serif,where:center)}
    if has(slot("abstract-en")) {row([#strong[Abstract:] #slot("abstract-en")],font:latin-serif,size:11pt)}
    if meta.keywords_en_list.len()>0 {row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:11pt)}
  }
}
