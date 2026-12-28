#import "/__oni__/prelude.typ": *

#let oni-template(meta:(:),slots:(:))={
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show: oni-academic-defaults
  show: oni-figures
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let present(v)=v not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let units=authors.map(a=>a.affiliation_list).flatten().map(u=>u.name).filter(present).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:35%,stroke:.5pt),clearance:7pt,gap:4pt,indent:0pt)
  show footnote.entry:set text(font:zh-serif,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let row(c,size:12pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:7pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:pos==left)
    align(pos,c)
  })
  row(meta.title,size:18pt,font:zh-strong,weight:"bold",pos:center,below:9pt,sticky:true)
  if authors.len()>0 {row(authors.map(a=>a.name).join("　"),font:zh-kai,size:14pt,pos:center,sticky:true)}
  if units.len()>0 {row([（#units.join("；")）],size:10.5pt,pos:center)}
  if present(slot("abstract")) {row([*内容提要：*#slot("abstract")])}
  if meta.keywords_list.len()>0 {row([*关键词：*#meta.keywords_list.join("；")])}
  if present(field("title_en")) {row(field("title_en"),font:latin-serif,size:14pt,weight:"bold",pos:center,above:8pt,sticky:true)}
  if present(slot("abstract-en")) {row([*Abstract:* #slot("abstract-en")],font:latin-serif,size:11pt)}
  if meta.keywords_en_list.len()>0 {row([*Keywords:* #meta.keywords_en_list.join("; ")],font:latin-serif,size:11pt)}
  let body=slot("body")
  let first=if body==none {none}else{body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)}
  let intro=first!=none and first.body in ([引言],[前言],[绪论],[Introduction])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    let k=n.last()
    if n.len()==1 {if intro and k==1 {[]}else{numbering("一、",if intro{k - 1}else{k})}}
    else if n.len()==2 {numbering("（一）",k)}
    else if n.len()==3 {numbering("1.",k)}
    else {numbering("（1）",k)}
  },supplement:[节])
  show heading:set text(font:zh-strong,weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:7pt,below:7pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:7pt,below:7pt)
  set table(align:left+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(supplement:[式],numbering:"(1)")
  body
  if present(slot("appendix")) {render-appendix(slot("appendix"))}
  if signed and present(slot("acknowledgements")) {row([致谢：#slot("acknowledgements")])}
  // A legal note style places citations directly in continuous footnotes, without a separate bibliography.
  // Preserve explicitly entered supplemental notes; ordinary manually written notes are put beside their source text.
  if present(slot("bib_manual")) {
    row([补充注释：],font:zh-strong,weight:"bold",sticky:true)
    slot("bib_manual")
  }
  if signed {
    if present(field("author_bio")) {row([作者简介：#field("author_bio")],size:10.5pt)}
    if present(field("postal_contact")) {row([通信信息：#field("postal_contact")],size:10.5pt)}
    if present(field("funding")) {row([基金项目：#field("funding")],size:10.5pt)}
  }
}
