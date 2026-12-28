#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(v) = v not in (none,"",[],[ ])
  let data(k) = meta.at(k,default:"")
  let section(k) = slots.at(k,default:none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let affiliations = authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let orgs = affiliations.map(a=>a.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  // Current guide specifies the manuscript order and long abstracts, but leaves exact page geometry to an unavailable attachment.
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let meta-row(body,fs:10.5pt,face:zh-serif,w:"regular",al:left,after:6pt,stick:false) = block(width:100%,below:after,sticky:stick,{
    set text(font:face,size:fs,weight:w)
    set par(first-line-indent:0pt,leading:fs/2,spacing:fs/2,justify:al == left)
    align(al,body)
  })
  let author(a,en:false) = {
    let tr = a.at("name_en",default:"")
    if en and has(tr) { tr } else { a.name }
    let ids=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in orgs).dedup()
    if orgs.len() > 1 and ids.len() > 0 { super(ids.map(n=>str(orgs.position(x=>x == n)+1)).join(",")) }
    if a.at("corresponding",default:false) { super("*") }
  }
  let units(en:false) = {
    let out=()
    for (i,org) in orgs.enumerate() {
      let found=affiliations.find(x=>x.name == org and has(x.at("name_en",default:"")))
      let print-unit=if en { if found != none { found.name_en } } else { org }
      if has(print-unit) { out.push(if orgs.len() > 1 { [#(i+1). #print-unit] } else { print-unit }) }
    }
    out.join(if en {"; "} else {"；"})
  }
  let foot-info=()
  if not meta.is_blind {
    for (k,label) in (("funding","基金项目："),("author_bio","第一作者简介："),("mentor_bio","导师简介："),("corresponding_info","通信作者："),("contact_address","联系信息：")) {
      if has(data(k)) { foot-info.push([#strong[#label]#data(k)]) }
    }
  }
  let info-block()=block(width:100%,{
    set text(font:zh-serif,size:9pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
    line(length:45%,stroke:.5pt)
    for i in foot-info { i; parbreak() }
  })
  let front() = {
    meta-row(meta.title,fs:18pt,face:zh-strong,w:"bold",al:center,after:10pt,stick:true)
    if authors.len() > 0 {
      meta-row(authors.map(a=>author(a)).join("，"),fs:12pt,face:zh-kai,al:center,stick:true)
      if orgs.len() > 0 { meta-row([（#units()）],al:center,after:9pt) }
    }
    if has(section("abstract")) { meta-row([#strong[摘　要：]#section("abstract")]) }
    if meta.keywords_list.len() > 0 { meta-row([#strong[关键词：]#meta.keywords_list.join("；")]) }
    if has(data("clc")) { meta-row([#strong[中图分类号：]#data("clc")],after:10pt) }
    if has(data("title_en")) or has(section("abstract-en")) or meta.keywords_en_list.len() > 0 {
      if has(data("title_en")) { meta-row(data("title_en"),fs:14pt,face:latin-serif,w:"bold",al:center,after:9pt,stick:true) }
      if authors.len() > 0 {
        meta-row(authors.map(a=>author(a,en:true)).join(", "),fs:11pt,face:latin-serif,al:center,stick:true)
        let trans=units(en:true)
        if has(trans) { meta-row([(#trans)],face:latin-serif,al:center,after:8pt) }
      }
      if has(section("abstract-en")) { meta-row([#strong[Abstract: ]#section("abstract-en")],face:latin-serif) }
      if meta.keywords_en_list.len() > 0 { meta-row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],face:latin-serif,after:12pt) }
    }
  }
  context {
    if foot-info.len() > 0 {
      let size=measure(info-block(),width:160mm).height
      if size < 60mm { place(bottom,float:true,clearance:8pt,info-block()); front() }
      else { front(); info-block() }
    } else { front() }
  }
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:3):set text(font:zh-kai,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:9pt,below:8pt,sticky:true)
  show heading:set align(left)
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:p=>{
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
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  if has(section("body")) { section("body") }
  if has(section("appendix")) {
    let app-label = [附录]
    let app = section("appendix")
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
  if not meta.is_blind and has(section("acknowledgements")) { heading(numbering:none)[致谢];section("acknowledgements") }
  if has(section("bibliography")) {
    heading(numbering:none)[参考文献]
    render-bib(section("bibliography"),size:10.5pt,leading:4pt,entry-spacing:4pt)
  }
}
