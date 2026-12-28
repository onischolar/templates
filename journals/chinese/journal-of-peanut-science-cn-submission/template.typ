#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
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
  let p(k,d:"") = meta.at(k,default:d)
  let slot(k) = slots.at(k,default:none)
  let ok(x) = x not in (none,"",[],[ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let raw = authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let units = raw.map(u=>u.name).filter(ok).dedup()
  let unit-en(n) = {
    let u = raw.find(x=>x.name == n and ok(x.at("name_en",default:"")))
    if u != none {u.name_en}
  }
  let corresponding = p("corresponding_author").split("；")
  let author(a,en:false) = {
    let n = if en {a.at("name_en",default:"")} else {
      if a.name.match(regex("^[一-龥]{2}$")) != none {a.name.clusters().join("　")} else {a.name}
    }
    let ids = a.at("affiliation_list",default:()).map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x == u)+1))
    let marks = if units.len() > 1 {ids} else {()}
    if a.name in corresponding {marks.push("*")}
    [#n#if marks.len() > 0 {super(marks.join(","))}]
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",at:left,pitch:16.5pt,after:5pt,sticky:false) = block(width:100%,above:0pt,below:after,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:at == left)
    align(at,c)
  })
  let notes = ()
  if named {
    for (k,label) in (("funding","基金项目"),("author_bio","作者简介"),("corresponding_info","*通信作者"),("first_author_phone","第一作者电话"),("corresponding_phone","通信作者电话"),("received_date","收稿日期")) {
      if ok(p(k)) {notes.push([#label：#p(k)])}
    }
  }
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  row(meta.title,size:18pt,font:zh-serif,weight:"bold",at:center,pitch:24pt,after:8pt,sticky:true)
  if notes.len() > 0 {footnote(numbering:_=>[],notes.join(linebreak()))}
  if authors.len() > 0 {
    row(authors.map(a=>author(a)).join("，"),size:12pt,at:center,pitch:18pt,after:5pt,sticky:units.len() > 0)
  }
  if units.len() > 0 {
    let entries = units.enumerate().map(((i,u))=>[#if units.len() > 1 {[#(i+1). ]}#u])
    row([（#entries.join("；")）],at:center,after:8pt)
  }
  if ok(slot("abstract")) {
    row([#strong[摘要：]#slot("abstract")])
  }
  if meta.keywords_list.len() > 0 {row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if ok(p("clc")) {row([中图分类号：#p("clc")])}
  if ok(p("publication_doi")) {row([DOI：#p("publication_doi")])}
  if ok(p("title_en")) {
    row(p("title_en"),size:14pt,font:latin-serif,weight:"bold",at:center,pitch:20pt,after:5pt,sticky:true)
  }
  let en-au = authors.filter(a=>ok(a.at("name_en",default:"")))
  if en-au.len() > 0 {row(en-au.map(a=>author(a,en:true)).join(", "),font:latin-serif,at:center)}
  let en-units = ()
  for (i,u) in units.enumerate() {
    if ok(unit-en(u)) {en-units.push([#if units.len() > 1 {[#(i+1). ]}#unit-en(u)])}
  }
  if en-units.len() > 0 {row([(#en-units.join("; "))],font:latin-serif,at:center)}
  if ok(slot("abstract-en")) {row([#strong[Abstract: ]#slot("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len() > 0 {row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  v(8pt)
  set heading(numbering:"1.1.1")
  show heading:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show figure.caption:set block(above:3pt,below:3pt)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  show:oni-figures.with(translated:(image:[Fig.],table:[Table]))
  slot("body")
  if named and ok(slot("acknowledgements")) {heading(numbering:none)[致谢];slot("acknowledgements")}
  if ok(slot("appendix")) {render-appendix(slot("appendix"))}
  if ok(slot("bibliography")) {
    heading(numbering:none)[参考文献：]
    render-bib(slot("bibliography"),size:9pt,leading:4.5pt,entry-spacing:4.5pt)
  }
}
