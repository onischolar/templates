#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-caption-en-above
  let given(s) = s not in (none, "", [], [ ])
  let val(key) = meta.at(key,default:"")
  let slot(key) = slots.at(key,default:none)
  let byline = if meta.is_blind { () } else { meta.authors }
  let records = byline.map(a=>a.at("affiliation_list",default:())).flatten()
  let orgs = records.map(a=>a.name).filter(given).dedup()
  set document(title:meta.title,author:byline.map(a=>a.name))
  // Geometry from the downloadable Word file: A4, 1.25-inch side
  // margins, 1-inch top and bottom margins, 10.5 pt defaults.
  set page(paper:"a4",margin:(x:31.75mm,y:25.4mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.1pt,spacing:5.1pt,justify:true)
  let author(a,en:false) = {
    let translated = a.at("name_en",default:"")
    if en and given(translated) {
      let segments = translated.split(" ").filter(w=>w!="")
      if a.name.match(regex("[一-龥]")) != none and segments.len()>0 {
        (upper(segments.first()),..segments.slice(1)).join(" ")
      } else { translated }
    } else { a.name }
    let memberships = a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in orgs).dedup()
    if orgs.len()>1 and memberships.len()>0 {
      super(memberships.map(n=>str(orgs.position(v=>v==n)+1)).join(","))
    }
    if a.at("corresponding",default:false) {super([\*])}
  }
  let affiliations(en:false) = {
    let lines = ()
    for (index,name) in orgs.enumerate() {
      let tr = records.find(u=>u.name==name and given(u.at("name_en",default:"")))
      let value=if en {if tr!=none {tr.name_en}else{none}}else{name}
      if given(value) {
        lines.push(if orgs.len()>1 {[#(index+1). #value]}else{value})
      }
    }
    lines.join(linebreak())
  }
  let center-row(content,font:zh-serif,size:10.5pt,weight:"regular",gap:5pt,sticky:true)=block(width:100%,above:0pt,below:gap,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:false)
    align(center,content)
  })
  let summary(label,content,en:false)=block(width:100%,above:0pt,below:5pt,{
    set text(font:if en {latin-serif}else{zh-serif},size:10.5pt)
    set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:true)
    text(font:if en {latin-serif}else{zh-strong},weight:"bold",label)
    content
  })
  let notes=()
  for (key,label) in (("received_date","收稿日期："),("accepted_date","接收日期：")) {
    if given(val(key)) {notes.push([#label#val(key)])}
  }
  if not meta.is_blind {
    for (key,label) in (("funding","基金项目："),("author_bio","第一作者简介："),("first_author_email","第一作者邮箱："),("first_author_phone","第一作者电话："),("corresponding_info","通信作者简介：")) {
      if given(val(key)) {notes.push([#label#val(key)])}
    }
  }
  let note-added=notes.len()>0
  set footnote(numbering:n=>str(calc.max(1,n - (if note-added {1}else{0}))))
  set footnote.entry(separator:line(length:35%,stroke:.5pt),indent:0pt,clearance:8pt,gap:3pt)
  show footnote.entry: set text(font:zh-serif,size:8.5pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:4.2pt,spacing:4.2pt,justify:false)
  center-row(meta.title,font:zh-strong,size:18pt,weight:"bold",gap:9pt)
  if byline.len()>0 {
    center-row(byline.map(a=>author(a)).join("，"),font:zh-kai,size:12pt,gap:4pt)
    if orgs.len()>0 {center-row([（#affiliations()）],size:9.5pt,gap:8pt,sticky:false)}
  }
  if note-added {footnote(numbering:_=>[],notes.join(linebreak()))}
  if given(slot("abstract")) {summary("摘　要：",slot("abstract"))}
  if meta.keywords_list.len()>0 {summary("关键词：",meta.keywords_list.join("；"))}
  let codes=()
  if given(val("clc")) {codes.push([#strong[中图分类号：]#val("clc")])}
  if given(val("document_code")) {codes.push([#strong[文献标志码：]#val("document_code")])}
  if codes.len()>0 {summary("",codes.join(h(2em)))}
  if given(val("title_en")) {
    center-row(val("title_en"),font:latin-serif,size:14pt,weight:"bold",gap:6pt)
    if byline.len()>0 {
      center-row(byline.map(a=>author(a,en:true)).join(", "),font:latin-serif,size:10.5pt,gap:3pt)
      let en-address=affiliations(en:true)
      if given(en-address) {center-row([(#en-address)],font:latin-serif,size:9.5pt,gap:6pt,sticky:false)}
    }
  }
  if given(slot("abstract-en")) {summary("Abstract: ",slot("abstract-en"),en:true)}
  if meta.keywords_en_list.len()>0 {summary("Key words: ",meta.keywords_en_list.join("; "),en:true)}
  set heading(numbering:"1.1.1")
  show heading: set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1): set text(size:12pt)
  show heading.where(level:3): set text(font:zh-serif,weight:"bold")
  show heading: set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:false)
  show heading: set block(above:6pt,below:5.1pt,sticky:true)
  set figure(numbering:"1")
  show figure: set block(above:5.1pt,below:5.1pt)
  show figure.where(kind:image): set figure(supplement:[图])
  show figure.where(kind:table): set figure(supplement:[表])
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.where(kind:table): set figure.caption(position:top)
  set figure.caption(separator:h(.6em))
  show figure.caption: set text(font:zh-serif,size:9.5pt)
  show figure.caption: set par(first-line-indent:0pt,leading:4.8pt,spacing:4.8pt,justify:false)
  show figure.caption: set align(center)
  show table.cell: set text(font:zh-serif,size:9pt)
  show table.cell: set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  set math.equation(numbering:"(1)",number-align:end)
  show math.equation.where(block:true): set block(above:5.1pt,below:5.1pt)
  slot("body")
  if given(slot("appendix")) {
    let app-label = [附录]
    let app = slot("appendix")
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
  if not meta.is_blind and given(slot("acknowledgements")) {
    heading(numbering:none)[致谢]
    slot("acknowledgements")
  }
  if given(slot("bibliography")) {
    heading(numbering:none)[参考文献：]
    set par(justify:false)
    render-bib(slot("bibliography"),size:9.5pt,leading:4.8pt,entry-spacing:4.8pt)
  }
}
