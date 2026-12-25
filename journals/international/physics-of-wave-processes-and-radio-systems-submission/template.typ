#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(
    translated: (image: [Fig.], table: [Table]),
    layout: p => {
      let captions = block(width:100%, align(left, p.captions))
      if p.above { p.words; captions; p.body } else { p.body; captions }
      if p.note != none { block(width:100%,above:3.5pt,align(left,text(size:10pt,p.note))) }
      p.footnotes
    },
  )
  let ru = meta.at("lang_code", default: "ru") != "en"
  let tr(a,b) = if ru { a } else { b }
  let val(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let records = authors.map(a => a.at("affiliation_list", default: ())).flatten()
  let units = records.map(a => a.at("name", default: "")).filter(has).dedup()
  let author-names(en: false) = authors.map(a => {
    let n = if en and has(a.at("name_en", default: "")) { a.name_en } else { a.name }
    let ns = a.at("affiliation_list", default: ()).map(x => x.at("name",default: "")).filter(has).dedup()
    let indices = ns.map(x => units.position(u=>u==x) + 1)
    [#n#if units.len() > 1 and indices.len() > 0 { super(indices.map(str).join(",")) }]
  }).join(", ")
  let affiliation(en: false) = units.enumerate().map(((i,u)) => {
    let r = records.find(x => x.at("name",default: "") == u)
    let text-name = if en { if has(r.at("name_en",default: "")) { r.name_en } else { "" } } else { u }
    if has(text-name) { [#if units.len() > 1 {super(str(i+1))}#text-name] }
  }).filter(has).join(linebreak())
  let fs = 12pt
  let lead = 2pt
  let pitch = fs + lead
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper:"a4", margin: if ru {(left:58.1pt,right:58.1pt,top:82.2pt,bottom:59.55pt)} else {(left:85.05pt,right:42.5pt,top:56.7pt,bottom:56.7pt)})
  set text(font: latin-serif, size:fs, lang:tr("ru","en"), region:tr("RU","GB"), top-edge:1em,bottom-edge:0pt, fill:black, hyphenate:false)
  set par(justify:true, first-line-indent:(amount:1cm,all:true),leading:lead,spacing:lead)
  show link: set text(fill:black)
  let small(c) = {
    set text(size:10pt)
    set par(leading:2pt,spacing:2pt,first-line-indent:(amount:5mm,all:true))
    c
  }
  let center-line(c,size:12pt,bold:false,above:0pt) = if has(c) {
    block(width:100%,above:above,below:0pt,sticky:true,{
      set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
      align(center,text(size:size,weight:if bold{"bold"}else{"regular"},c))
    })
  }
  let info(label,c) = if has(c) {
    set text(size:10pt)
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
    [#label #c]
    parbreak()
  }
  if has(val("udc")) {info(tr([УДК],[UDC]),val("udc"))}
  info([],if val("article_type")=="review"{tr("Научный обзор","Scientific review")}else{tr("Оригинальная статья","Original research")})
  if has(val("received_date")){ info(tr([Поступила в редакцию:],[Received:]),val("received_date")) }
  if named and has(val("correspondence")) { info(tr([Автор для корреспонденции:],[Corresponding author:]),val("correspondence")) }
  center-line(meta.title,size:14pt,bold:true,above:10pt)
  if authors.len()>0 { center-line(author-names(),bold:true,above:5pt) }
  if units.len()>0 { center-line(affiliation(),size:10pt,above:5pt) }
  if has(s("abstract")){v(5pt);small([#strong(tr([Аннотация.],[Abstract.])) #s("abstract")])}
  if meta.keywords_list.len()>0 {small([#strong(tr([Ключевые слова:],[Keywords:])) #meta.keywords_list.join(", ")])}
  if ru and (has(val("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0){
    set text(lang:"en",region:"GB")
    if has(val("title_en")){ center-line(val("title_en"),size:14pt,bold:true,above:10pt) }
    let en-names=authors.filter(a=>has(a.at("name_en",default:"")))
    if en-names.len()>0 { center-line(author-names(en:true),bold:true,above:5pt) }
    if has(affiliation(en:true)) { center-line(affiliation(en:true),size:10pt,above:5pt) }
    if has(s("abstract-en")) {v(5pt);small([*Abstract.* #s("abstract-en")])}
    if meta.keywords_en_list.len()>0 {small([*Keywords:* #meta.keywords_en_list.join(", ")])}
  }
  set heading(numbering:"1.1.",supplement:tr([Раздел],[Section]))
  let plain(c) = if c.has("text") { c.text } else if c.has("children") { c.children.map(plain).join() } else if c.has("body") { plain(c.body) } else { "" }
  show heading.where(level:1): h => {
    let special = lower(plain(h.body)) in ("введение","заключение","introduction","conclusion","conclusions")
    if special and h.numbering != none {
      let tag = h.at("label",default:none)
      let unnumbered = heading(level:1,numbering:none,outlined:h.outlined,supplement:h.supplement,h.body)
      if tag == none { unnumbered } else { [#unnumbered#tag] }
      if lower(plain(h.body)) in ("введение","introduction") { counter(heading).update(0) }
    } else { h }
  }
  show heading:set block(above:10pt,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading.where(level:1):set align(center)
  show heading:set text(size:12pt,weight:"bold")
  set figure(numbering:"1",gap:6pt)
  show figure:set block(above:10pt,below:10pt)
  show figure.where(kind:image):set figure(supplement:tr([Рис.],[Fig.]))
  show figure.where(kind:table):set figure(supplement:tr([Таблица],[Table]))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show figure.caption:set align(left)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:tr([формула],[Equation]))
  show math.equation.where(block:true):set align(left)
  s("body")
  if has(s("appendix")){
    heading(numbering:none)[#tr([Приложение],[Appendix])]
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:tr([Приложение],[Appendix]))
    s("appendix")
  }
  let section(c)=center-line(c,size:12pt,bold:true,above:10pt)
  if has(s("acknowledgements")) and named{section(tr([Благодарности],[Acknowledgements]));s("acknowledgements")}
  if has(val("funding")) and named{section(tr([Финансирование],[Funding]));val("funding")}
  if has(val("conflict")){section(tr([Конфликт интересов],[Conflict of interest]));val("conflict")}
  if has(s("bibliography")) or has(s("bib_manual")){
    section(tr([Список литературы],[References]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:2pt,entry-spacing:2pt,hanging-indent:5mm)}else{small(s("bib_manual"))}
  }
  if ru and has(s("references-en")){
    section([References])
    set text(lang:"en",region:"GB",size:10pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    s("references-en")
  }
  if named and has(val("author_bio")){section(tr([Информация об авторах],[Information about the authors]));small(val("author_bio"))}
  if ru and named and has(val("author_bio_en")){section([Information about the authors]);small(val("author_bio_en"))}
}
