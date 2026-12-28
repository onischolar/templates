#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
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
    [#if english and has(a.at("name_en",default:"")) {a.name_en}else{a.name}#if ids.len()>0 and units.len()>1 {super(ids.join(","))}]
  }).join(if english {", "}else{"，"})
  let orgs(english:false)=units.enumerate().map(((i,u))=>[
    #if units.len()>1 {[#(i+1). ]}#if english {en-unit(u)}else{u}
  ]).join(if english {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  // The editorial office requires A4 but expressly leaves the submitted
  // manuscript layout to the author. Use a legible, single-column draft.
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set footnote.entry(separator:line(length:35%,stroke:.4pt),gap:3pt,clearance:6pt,indent:0pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:true)
  let row(c,size:11pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:0pt,sticky:false)=block(width:100%,sticky:sticky,above:above,below:below,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:where==left)
    align(where,c)
  })
  if signed {
    for (k,label) in (("funding","基金项目"),("author_bio","第一作者简介"),("corresponding_bio","通信作者简介"),("postal_contact","邮寄联系人")) {
      if has(m(k)) {row([#label：#m(k)],size:10.5pt)}
    }
  }
  if has(m("innovation")) {row([#strong[创新点：]#m("innovation")],size:10.5pt,below:6pt)}
  row(meta.title,size:18pt,weight:"bold",where:center,sticky:true,above:6pt,below:8pt)
  if authors.len()>0 {row(people(),size:12pt,where:center,sticky:true)}
  if units.len()>0 {row([（#orgs()）],size:10.5pt,where:center,below:6pt)}
  if has(s("abstract")) {row([#strong[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(m("classification")) {row([中图分类号：#m("classification")],size:10.5pt,below:6pt)}
  {
    set text(font:latin-serif,lang:"en")
    if has(m("title_en")) {row(m("title_en"),size:15pt,font:latin-serif,weight:"bold",where:center,sticky:true,below:5pt)}
    if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {row(people(english:true),font:latin-serif,where:center,sticky:true)}
    if units.len()>0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {row([(#orgs(english:true))],font:latin-serif,where:center,below:5pt)}
    if has(s("abstract-en")) {row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0 {row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,below:6pt)}
  }
  set heading(numbering:"1.1",supplement:[节])
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  s("body")
  if has(s("appendix")) {render-appendix(s("appendix"))}
  if signed and has(s("acknowledgements")) {row([#strong[致谢：]#s("acknowledgements")],above:6pt)}
  let manual=s("bib_manual")
  let refs=s("bibliography")
  if has(refs) {
    row([参考文献],font:zh-strong,weight:"bold",sticky:true,above:8pt,below:4pt)
    set par(justify:false)
    render-bib(refs,size:10.5pt,leading:4pt,entry-spacing:4pt)
  }
}
