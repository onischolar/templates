#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let nonempty(x) = x not in (none, "", [], [ ])
  let param(key) = meta.at(key, default: "")
  let body(key) = slots.at(key, default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let affiliations = authors.map(a => a.at("affiliation_list", default: ())).flatten()
  let distinct = affiliations.map(u => u.name).filter(nonempty).dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 25mm, y: 25mm), numbering: "1", number-align: bottom + center)
  // The stated manuscript text is five-size Chinese (10.5 pt), not the
  // journal's denser typeset production columns; 1.5 x 10.5 pt = 15.75 pt.
  set text(font: zh-serif,size: 10.5pt,lang: "zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let signature(a, en:false) = {
    let v = a.at("name_en", default: "")
    if en and nonempty(v) { v } else { a.name }
    let numbers = a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in distinct).dedup()
    if distinct.len()>1 and numbers.len()>0 {
      super(numbers.map(n=>str(distinct.position(v=>v==n)+1)).join(","))
    }
    if a.at("corresponding",default:false) { super([\*]) }
  }
  let units(en:false) = {
    let lines=()
    for (i,n) in distinct.enumerate() {
      let translated = affiliations.find(a=>a.name==n and nonempty(a.at("name_en",default:"")))
      let text-value=if en {if translated != none { translated.name_en } else { none } } else { n }
      if nonempty(text-value) {
        lines.push(if distinct.len()>1 {[#(i+1). #text-value]}else{text-value})
      }
    }
    lines.join(linebreak())
  }
  let aligned(content,font:zh-serif,size:10.5pt,weight:"regular",gap:5pt,sticky:true) = block(width:100%,above:0pt,below:gap,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
    align(center,content)
  })
  let label-row(label,content,en:false) = block(width:100%,above:0pt,below:5.25pt,{
    set text(font:if en {latin-serif}else{zh-serif},size:10.5pt)
    set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:true)
    text(font:if en {latin-serif}else{zh-strong},weight:"bold",label)
    content
  })
  let notes=()
  if not meta.is_blind {
    for (key,label) in (("funding","基金项目："),("author_bio","作者简介："),("first_author_email","第一作者邮箱："),("corresponding_info","通信作者："),("contact_address","联系地址：")) {
      if nonempty(param(key)) { notes.push([#label#param(key)]) }
    }
  }
  let note-added = notes.len()>0
  set footnote(numbering:n=>str(calc.max(1,n - (if note-added { 1 } else { 0 }))))
  set footnote.entry(separator:line(length:35%,stroke:.5pt),indent:0pt,clearance:8pt,gap:3pt)
  show footnote.entry: set text(font:zh-serif,size:9pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  aligned(meta.title,font:zh-strong,size:16pt,weight:"bold",gap:9pt)
  if authors.len()>0 {
    aligned(authors.map(a=>signature(a)).join("，"),size:11pt)
    if distinct.len()>0 { aligned(units(),size:10.5pt,gap:8pt,sticky:false) }
  }
  if note-added { footnote(numbering:_=>[],notes.join(linebreak())) }
  if nonempty(body("abstract")) { label-row("摘要：",body("abstract")) }
  if meta.keywords_list.len()>0 { label-row("关键词：",meta.keywords_list.join("；")) }
  if nonempty(param("title_en")) {
    aligned(param("title_en"),font:latin-serif,size:13pt,weight:"bold",gap:6pt)
    if authors.len()>0 {
      aligned(authors.map(a=>signature(a,en:true)).join(", "),font:latin-serif,size:10.5pt)
      let en-units=units(en:true)
      if nonempty(en-units) { aligned(en-units,font:latin-serif,size:10pt,sticky:false) }
    }
  }
  if nonempty(body("abstract-en")) { label-row("Abstract: ",body("abstract-en"),en:true) }
  if meta.keywords_en_list.len()>0 { label-row("Key words: ",meta.keywords_en_list.join("; "),en:true) }
  if nonempty(param("ethics")) { label-row("伦理审批：",param("ethics")) }
  set heading(numbering:"1.1.1")
  show heading: set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1): set text(size:12pt)
  show heading: set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show heading: set block(above:6pt,below:5.25pt,sticky:true)
  set figure(numbering:"1")
  show figure: set block(above:5.25pt,below:5.25pt)
  show figure.where(kind:image): set figure(supplement:[图])
  show figure.where(kind:table): set figure(supplement:[表])
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.where(kind:table): set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption: set text(font:zh-serif,size:10pt)
  show figure.caption: set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption: set align(center)
  show table.cell: set text(font:zh-serif,size:9.5pt)
  show table.cell: set par(first-line-indent:0pt,leading:4.75pt,spacing:4.75pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  show math.equation.where(block:true): set block(above:5.25pt,below:5.25pt)
  body("body")
  if nonempty(body("appendix")) {
    let app-label = [附录]
    let app = body("appendix")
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
  if not meta.is_blind and nonempty(body("acknowledgements")) {
    heading(numbering:none)[致谢]
    body("acknowledgements")
  }
  if nonempty(body("bibliography")) {
    heading(numbering:none)[参考文献]
    set par(justify:false)
    render-bib(body("bibliography"),size:10.5pt,leading:5.25pt,entry-spacing:5.25pt)
  }
}
