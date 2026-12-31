#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let meta = if meta.is_blind { meta + (ai_statement: meta.at("ai_statement_blind", default: "")) } else { meta }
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
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let aff=authors.map(a=>a.affiliation_list).flatten()
  let units=aff.map(x=>x.name).filter(has).dedup()
  let names=authors.map(a=>a.name).join("、")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,lang:"zh",size:16pt,top-edge:16pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  let marker(n)=numbering("〔1〕",n)
  set footnote(numbering:marker)
  show footnote.entry:set text(font:zh-serif,size:16pt,top-edge:16pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
  let row(c,font:zh-serif,weight:"regular",pos:left,above:0pt,below:8pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:16pt,weight:weight)
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:pos==left)
    align(pos,c)
  })
  row(meta.title,pos:center,weight:"bold",below:16pt,sticky:true)
  if has(names) {
    row([#names
      #if named and (has(m("author_bio")) or has(m("funding"))) {
        footnote(numbering:n=>text("*"),{
          if has(m("author_bio")) {block(m("author_bio"))}
          if has(m("funding")) {block(m("funding"))}
        })
        counter(footnote).update(0)
      }
    ],pos:right,sticky:true)
  }else if named and has(m("funding")) {
    row([基金项目：#m("funding")])
  }
  if units.len()>0 {row(units.join("；"),pos:right)}
  if has(s("abstract")) {row([#strong[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("　")])}
  if has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 {
    if has(m("title_en")) {row(m("title_en"),font:latin-serif,pos:center,sticky:true)}
    let en=authors.map(a=>a.at("name_en",default:"")).filter(has).join(", ")
    if has(en) {row(en,font:latin-serif,pos:right)}
    if has(s("abstract-en")) {row([#strong[Abstract:] #s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0 {row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  set heading(numbering:(..args)=>{
    let n=args.pos()
    let k=n.last()
    if n.len()==1 {numbering("一、",k)}
    else if n.len()==2 {numbering("（一）",k)}
    else if n.len()==3 {numbering("1.",k)}
    else {numbering("（1）",k)}
  },supplement:[节])
  show heading:set text(font:zh-serif,size:16pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:8pt,sticky:true)
  show heading.where(level:1):set text(font:zh-strong,weight:"bold")
  show heading.where(level:2):set text(font:zh-kai)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:16pt,font:zh-serif,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:8pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:8pt,below:8pt)
  set table(align:left+top)
  show table.cell:set text(size:16pt)
  show table.cell:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  s("body")
  if has(s("appendix")) {render-appendix(s("appendix"))}
  if named and has(s("acknowledgements")) {s("acknowledgements")}
  if has(m("ai_statement")) {row([AI使用说明：#m("ai_statement")],above:8pt)}
  let manual=s("bib_manual")
  if has(manual) {
    row([注释：],above:8pt,sticky:true)
    render-bib(manual,size:16pt,leading:8pt,entry-spacing:8pt)
  }
  if named and has(m("postal_contact")) {row([联系信息：#m("postal_contact")],above:8pt)}
}
