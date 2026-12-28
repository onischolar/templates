#import "/__oni__/prelude.typ": *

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
  set footnote(numbering: page-footnotes("①"))
  let supplied(x) = x not in (none,"",[],[ ])
  let get(k) = meta.at(k,default:"")
  let part(k) = slots.at(k,default:none)
  let people = if meta.is_blind { () } else { meta.authors }
  let affiliations = people.map(p=>p.at("affiliation_list",default:())).flatten()
  let orgs=affiliations.map(a=>a.name).filter(supplied).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  // The currently accessible journal instructions prescribe the content and page-local notes; use the observed A4 single-column layout.
  set page(paper:"a4",margin:(x:27mm,y:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5pt,spacing:5pt,justify:true)
  let centered-row(c,face:zh-serif,fs:10.5pt,w:"regular",al:center,gap:6pt,stick:false) = block(width:100%,below:gap,sticky:stick,{
    set text(font:face,size:fs,weight:w)
    set par(first-line-indent:0pt,leading:fs*.45,spacing:fs*.45,justify:al == left)
    align(al,c)
  })
  let who(p,en:false) = {
    let tr=p.at("name_en",default:"")
    if en and supplied(tr) { tr } else { p.name }
    let ids=p.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in orgs).dedup()
    if orgs.len() > 1 and ids.len() > 0 { super(ids.map(n=>str(orgs.position(x=>x == n)+1)).join(",")) }
  }
  let organization-list(en:false) = {
    let out=()
    for (i,n) in orgs.enumerate() {
      let src=affiliations.find(x=>x.name == n and supplied(x.at("name_en",default:"")))
      let u=if en { if src != none { src.name_en } } else { n }
      if supplied(u) { out.push(if orgs.len() > 1 { [#(i+1). #u] } else {u}) }
    }
    out.join(if en {"; "} else {"；"})
  }
  let info=()
  if not meta.is_blind {
    for (k,label) in (("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","联系信息：")) {
      if supplied(get(k)) { info.push([#strong[#label]#get(k)]) }
    }
  }
  let info-area()=block(width:100%,{
    line(length:40%,stroke:.5pt)
    for item in info { centered-row(item,fs:9pt,face:zh-kai,al:left,gap:3pt) }
  })
  context {
    if info.len() > 0 {
      if measure(info-area(),width:156mm).height < 55mm {
        place(bottom,float:true,clearance:7pt,info-area())
      }
    }
  }
  centered-row(meta.title,fs:22pt,face:zh-serif,gap:12pt,stick:true)
  if supplied(get("subtitle")) {
    centered-row([——#get("subtitle")],fs:14pt,face:zh-kai,gap:12pt,stick:true)
  }
  if people.len() > 0 {
    centered-row(people.map(p=>who(p)).join("，"),fs:13pt,face:zh-kai,gap:10pt,stick:true)
    if orgs.len() > 0 { centered-row([（#organization-list()）],fs:9pt,face:zh-fangsong,gap:13pt) }
  }
  if supplied(part("abstract")) {
    centered-row([#strong[摘　要：]#part("abstract")],face:zh-kai,fs:10.5pt,al:left,gap:4pt)
  }
  if meta.keywords_list.len() > 0 {
    centered-row([#strong[关键词：]#meta.keywords_list.join("；")],face:zh-kai,fs:10.5pt,al:left,gap:4pt)
  }
  if supplied(get("clc")) { centered-row([#strong[中图分类号：]#get("clc")],fs:9pt,al:left,gap:10pt) }
  context {
    if info.len() > 0 and measure(info-area(),width:156mm).height >= 55mm { info-area() }
  }
  // Each page begins with note ① as the explicit official rule requires.
  set footnote.entry(separator:line(length:33%,stroke:.5pt),clearance:8pt,indent:0pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
  let level-number(..args) = {
    let n=args.pos()
    if n.len()==1 { numbering("一、",n.last()) }
    else if n.len()==2 { numbering("（一）",n.last()) }
    else if n.len()==3 { numbering("1.",n.last()) }
    else { numbering("（1）",n.last()) }
  }
  set heading(numbering:level-number)
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-kai,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show heading:set block(above:9pt,below:8pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set block(inset:(left:2em))
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show: oni-figures.with(layout:p=>{
    p.words
    if p.kind == table {
      block(width:100%,sticky:true,below:5pt,align(center,p.captions))
      align(center,p.body)
    } else {
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note != none { block(width:100%,above:3pt,align(left,text(size:.85em,p.note))) }
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  if supplied(part("body")) { part("body") }
  if supplied(part("appendix")) { render-appendix(part("appendix")) }
  if not meta.is_blind and supplied(part("acknowledgements")) { heading(numbering:none)[致谢];part("acknowledgements") }
  // References live in the footnotes; only actual manually entered material is printed here.
  if supplied(part("bib_manual")) { heading(numbering:none)[参考文献];part("bib_manual") }
  if supplied(get("title_en")) or supplied(part("abstract-en")) or meta.keywords_en_list.len() > 0 {
    if supplied(get("title_en")) { centered-row(get("title_en"),face:latin-serif,fs:14pt,w:"bold",gap:9pt,stick:true) }
    if people.len() > 0 {
      centered-row(people.map(p=>who(p,en:true)).join(", "),face:latin-serif,fs:11pt)
      let u=organization-list(en:true)
      if supplied(u) { centered-row([(#u)],face:latin-serif,fs:10.5pt) }
    }
    if supplied(part("abstract-en")) { centered-row([#strong[Abstract: ]#part("abstract-en")],face:latin-serif,fs:11pt,al:left) }
    if meta.keywords_en_list.len() > 0 { centered-row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],face:latin-serif,fs:11pt,al:left) }
  }
}
