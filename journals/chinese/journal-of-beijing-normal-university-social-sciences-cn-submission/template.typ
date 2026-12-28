#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E4%B8%AD%E5%9B%BD%E7%A4%BE%E4%BC%9A%E7%A7%91%E5%AD%A6/%E4%B8%AD%E5%9B%BD%E7%A4%BE%E4%BC%9A%E7%A7%91%E5%AD%A6.csl")
  let emit-auto = other-style and slots.bib_entries.len()>0
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  show: oni-figures
  let param(key) = meta.at(key, default: "")
  let get(key) = slots.at(key, default: [])
  let has(value) = value not in (none, "", [], [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let entries = authors.map(a => a.affiliation_list).flatten()
  let units = entries.map(e => e.name).filter(has).dedup()
  let english-unit(unit) = {
    let found = entries.find(e => e.name == unit and has(e.at("name_en", default:none)))
    if found != none { found.name_en } else { "" }
  }
  let person(a, english:false) = {
    let name = if english { a.name_en } else { a.name }
    let ix = a.affiliation_list.map(x => x.name).filter(x => x in units).dedup().map(x => str(units.position(y => y == x) + 1))
    [#name#if units.len() > 1 and ix.len() > 0 {super(ix.join(","))}]
  }
  let affiliations(english:false) = units.enumerate().filter(((i,u)) => not english or has(english-unit(u))).map(((i,u)) => [
    #if units.len() > 1 {[(#(i+1)) ]}#if english {english-unit(u)} else {u}
  ]).join(if english {"; "} else {"；"})
  set document(title:meta.title, author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  // Note-style citation targets have no printed bibliography in this journal.
  let targets = slots.bib_entries.filter(e=>e.target!=none).map(e=>label(e.target))
  show link: it => if not other-style and it.dest in targets { it.body } else { it }
  set footnote.entry(separator:line(length:32%,stroke:0.5pt),gap:4pt,clearance:9pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:it=>{show super:s=>s.body;it}
  let row(content,size:11pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:0pt)=block(width:100%,above:above,below:below,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:where==left)
    align(where,content)
  })
  row(meta.title,size:18pt,weight:"bold",where:center,below:12pt)
  if authors.len()>0 {row(authors.map(a=>person(a)).join("　"),size:12pt,where:center)}
  if units.len()>0 {row([（#affiliations()）],size:10.5pt,where:center,below:8pt)}
  for (key, name) in (("author_bio","作者简介"),("funding","基金项目"),("correspondence","通信作者")) {
    if named and has(param(key)) {row([#name：#param(key)],size:10.5pt)}
  }
  if has(get("abstract")) {row([#strong[[摘要]] #get("abstract")],above:6pt)}
  if meta.keywords_list.len()>0 {row([#strong[[关键词]] #meta.keywords_list.join("；")])}
  if has(param("clc")) or has(param("document_code")) {
    row([#if has(param("clc")){[#strong[[中图分类号]] #param("clc")]} #if has(param("document_code")){[#strong[[文献标识码]] #param("document_code")]}])
  }
  set heading(numbering:(..nums)=>{
    let n=nums.pos()
    if n.len()==1 {numbering("一、",n.last())}
    else if n.len()==2 {numbering("（一）",n.last())}
    else if n.len()==3 {numbering("1.",n.last())}
    else {numbering("（1）",n.last())}
  },supplement:[节])
  show heading:set block(sticky:true,above:8pt,below:7pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-serif,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(font:zh-strong,size:12pt)
  show heading.where(level:2):set align(left)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(0.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(center,it))
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:5pt,justify:false)
  get("body")
  if named and has(get("acknowledgements")) {
    heading(numbering:none)[致谢]
    get("acknowledgements")
  }
  if has(get("appendix")) {
    let app-label = [附录]
    let app = get("appendix")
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
  let manual=slots.at("bib_manual",default:none)
  if emit-auto {parbreak();slots.at("bibliography",default:none)} else if manual!=none and manual!=[] {footnote(manual)}
  if has(param("title_en")) or has(get("abstract-en")) or meta.keywords_en_list.len()>0 {
    v(8pt)
    {
      set text(font:latin-serif,lang:"en")
      if has(param("title_en")) {row(param("title_en"),font:latin-serif,size:14pt,weight:"bold",where:center,below:6pt)}
      let english-authors=authors.filter(a=>has(a.at("name_en",default:none)))
      if english-authors.len()>0 {row(english-authors.map(a=>person(a,english:true)).join(", "),font:latin-serif,size:11pt,where:center)}
      if units.any(u=>has(english-unit(u))) {row([(#affiliations(english:true))],font:latin-serif,size:10pt,where:center,below:5pt)}
      if has(get("abstract-en")) {row([#strong[Abstract:] #get("abstract-en")],font:latin-serif,size:11pt)}
      if meta.keywords_en_list.len()>0 {row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:11pt)}
    }
  }
}
