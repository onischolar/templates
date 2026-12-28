#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let filled(x) = x not in (none, "", [], [ ])
  let field(k) = meta.at(k, default: "")
  let part(k) = slots.at(k, default: none)
  let wide-math = field("manuscript_layout") == "math-double"
  let persons = if meta.is_blind { () } else { meta.authors }
  let affiliations = persons.map(a => a.at("affiliation_list", default: ())).flatten()
  let units = affiliations.map(a => a.name).filter(filled).dedup()
  let margins = if wide-math { (left: 21.7mm, right: 21.7mm, top: 25.4mm, bottom: 25.4mm) } else { (left: 20mm, right: 15.6mm, top: 25.5mm, bottom: 15.1mm) }
  let width = 210mm - margins.left - margins.right
  let geo = (paper: "a4", margin: margins, header: context {
    let page-no = counter(page).get().first()
    if page-no > 1 {
      set text(font: zh-serif, size: 9pt)
      set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
      let short = if filled(field("running_title")) { field("running_title") } else { meta.title }
      let author = if persons.len() == 0 { [] } else if persons.len() == 1 { persons.first().name } else { [#persons.first().name，等] }
      align(center,[#author#if filled(author){[：]}#short])
      line(length: 100%, stroke: .4pt)
    }
  })
  set page(..geo,columns:if wide-math{2}else{1})
  set columns(gutter: 7.5mm)
  set document(title: meta.title, author: persons.map(a => a.name))
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 5.1pt, spacing: 5.1pt, justify: true)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)

  let row(c, size: 9pt, font: zh-serif, weight: "regular", destination: left, gap: 4pt, stick: false, inset: 0pt) = block(
    width: 100%, below: gap, sticky: stick, inset: (x: inset), {
      set text(font: font, size: size, weight: weight)
      set par(first-line-indent: 0pt, leading: if size == 9pt { 4pt } else { size * .25 }, spacing: 3pt, justify: destination == left)
      align(destination,c)
    }
  )
  let byline(a, en: false) = {
    let e = a.at("name_en",default:"")
    if en and filled(e) {
      let p = e.split(" ").filter(filled)
      if p.len() > 1 and a.name.contains(regex("\\p{Han}")) { [#upper(p.first()) #p.slice(1).join("")] } else { e }
    } else { a.name }
    let ids = a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in units).dedup()
    if units.len() > 1 and ids.len() > 0 { super(ids.map(u=>str(units.position(n=>n==u)+1)).join(",")) }
    if a.at("corresponding",default:false) { super("*") }
  }
  let institute(en: false) = {
    let list = ()
    for (i,u) in units.enumerate() {
      let item = affiliations.find(a=>a.name==u and filled(a.at("name_en",default:"")))
      let n = if en { if item != none { item.name_en } } else { u }
      if filled(n) { list.push(if units.len() > 1{[#(i+1). #n]}else{n}) }
    }
    list.join(if en{"; "}else{"；"})
  }
  let front() = {
    row(meta.title,size:18pt,font:zh-strong,destination:center,gap:9pt,stick:true)
    if persons.len() > 0 {
      row(persons.map(a=>byline(a)).join("，"),size:10.5pt,font:zh-kai,destination:center,gap:4pt,stick:true)
      if units.len() > 0 { row([（#institute()）],destination:center,gap:10pt) }
    }
    if filled(part("abstract")) {
      row([#text(font:zh-strong)[摘要：]#part("abstract")],inset:7mm,stick:meta.keywords_list.len()>0)
    }
    if meta.keywords_list.len()>0 {
      row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],inset:7mm)
    }
    let codes = ()
    for (k,l) in (("clc","中图分类号："),("document_code","文献标志码："),("article_number","文章编号：")) {
      if filled(field(k)) { codes.push([#text(font:zh-strong)[#l]#field(k)]) }
    }
    if codes.len() > 0 { row(codes.join(h(1.5em)),inset:7mm,gap:7pt) }
  }
  let date-present=not meta.is_blind and (filled(field("received_date")) or filled(field("revised_date")))
  let information = if meta.is_blind{()}else{
    (("funding","资助项目："),("author_bio","第一作者简介："),("corresponding_info","通信作者："),("contact_address","联系方式：")).filter(p=>filled(field(p.first())))
  }
  let footer() = block(width:100%,{
    set text(font:zh-serif,size:9pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    line(length:45%,stroke:.5pt)
    if date-present {
      if filled(field("received_date")) { [#strong[收稿日期：]#field("received_date")] }
      if filled(field("revised_date")) { h(1.5em); [#strong[修回日期：]#field("revised_date")] }
      parbreak()
    }
    for (k,l) in information { [#strong[#l]#field(k)];parbreak() }
  })
  let body=part("body")
  set heading(numbering:(..ns)=>{
    let seq=ns.pos()
    if seq.len() < 4 { seq.map(str).join(".") } else { numbering("1)",seq.last()) }
  })
  show heading.where(level:1):set text(font:zh-strong,size:12pt,weight:"regular")
  show heading.where(level:2):set text(font:zh-strong,size:10.5pt,weight:"regular")
  show heading.where(level:1):set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:false)
  show heading.where(level:2):set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:false)
  show heading.where(level:1):set block(above:7pt,below:7pt,sticky:true)
  show heading.where(level:2):set block(above:4pt,below:4pt,sticky:true)
  show heading.where(level:3):it=>context{
    let n=if it.numbering!=none {numbering(it.numbering,..counter(heading).at(it.location()))}else{[]}
    if wide-math{[#h(-21pt)#text(font:zh-kai,weight:"regular")[#n#h(1em)#it.body]#h(1em)]}
    else{
      block(width:100%,above:4pt,below:4pt,sticky:true,{
        set par(first-line-indent:0pt,justify:false)
        text(font:zh-kai,weight:"regular")[#n#h(1em)#it.body]
      })
    }
  }
  show heading.where(level:4):it=>context{
    let n=if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()))}else{[]}
    [#text(font:zh-serif,weight:"regular")[#n #it.body。]]
  }
  show heading.where(body:[引言]):set heading(numbering:none)
  show heading.where(body:[引言]):it=>[]
  show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}

  set figure(numbering:"1")
  show figure:set block(above:5pt,below:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show:oni-figures.with(translated:(image:[Fig.],table:[Tab.]),layout:p=>{
    p.words
    if p.kind==table{
      block(width:100%,sticky:true,below:7pt,align(center,p.captions))
      align(center,p.body)
      if p.note!=none{block(width:100%,above:3pt,align(left,p.note))}
    }else{
      align(center,p.body)
      if p.note!=none{block(width:100%,above:3pt,align(center,p.note))}
      align(center,p.captions)
    }
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  let runlevels=if wide-math{(3,4)}else{(4,)}
  context{
    let n=information.len()>0 or date-present
    let foot-width=if wide-math{(width - 7.5mm)/2}else{width}
    let nh=if n{measure(footer(),width:foot-width).height}else{0pt}
    let fh=measure(block(width:100%,front()),width:width).height
    if wide-math and filled(body) and fh+nh+60pt < 240mm{
      place(top,scope:"parent",float:true,clearance:7pt,block(width:100%,front()))
      if n{place(bottom,float:true,clearance:6pt,footer())}
      oni-run-in-headings(body,levels:runlevels)
    }else{
      if wide-math{set page(..geo,columns:1)}
      if n and nh < 55mm{place(bottom,float:true,clearance:6pt,footer())}
      front()
      if nh >= 55mm{footer()}
      if filled(body){
        if wide-math{set page(..geo,columns:2);oni-run-in-headings(body,levels:runlevels)}
        else{oni-run-in-headings(body,levels:runlevels)}
      }
    }
    if filled(part("appendix")){
      let app-label = [附录]
      let app = part("appendix")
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
      oni-run-in-headings(app,levels:runlevels)
    }
    if not meta.is_blind and filled(part("acknowledgements")){heading(numbering:none)[致谢];part("acknowledgements")}
    let endmatter() = {
    if filled(part("bibliography")){
      row([参考文献：],size:10.5pt,font:zh-strong,stick:true)
      {set par(justify:false);render-bib(part("bibliography"),size:9pt,leading:4pt,entry-spacing:4pt)}
    }
    if filled(field("title_en")) or filled(part("abstract-en")) or meta.keywords_en_list.len()>0{
      if filled(field("title_en")){row(field("title_en"),size:16pt,font:latin-serif,weight:"bold",destination:center,gap:8pt,stick:true)}
      if persons.len() > 0{
        row(persons.map(a=>byline(a,en:true)).join(", "),size:10.5pt,font:latin-serif,destination:center,stick:true)
        if filled(institute(en:true)){row([(#institute(en:true))],font:latin-serif,destination:center,gap:8pt)}
      }
      if filled(part("abstract-en")){row([#strong[Abstract: ]#part("abstract-en")],font:latin-serif,stick:meta.keywords_en_list.len()>0)}
      if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
    }
    }
    if wide-math and (filled(part("bibliography")) or filled(field("title_en")) or filled(part("abstract-en"))){
      set page(..geo,columns:1)
      endmatter()
    }else{endmatter()}
  }
}
