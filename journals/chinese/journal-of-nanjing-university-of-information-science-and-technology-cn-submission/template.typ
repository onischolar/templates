#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let filled(x) = x not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let part(k) = slots.at(k, default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let all-units = authors.map(a => a.at("affiliation_list", default: ())).flatten()
  let unit-names = all-units.map(u => u.name).filter(filled).dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  // A readable single-column submission manuscript. The editorial instructions do not specify font metrics.
  set page(paper: "a4", margin: 25mm, numbering: "1", number-align: bottom+center)
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount:2em,all:true), leading:6pt, spacing:6pt, justify:true)
  let panel(c, face:zh-serif, sz:10.5pt, w:"regular", alignment:left, after:6pt, sticky:false) = {
    block(width:100%,below:after,sticky:sticky,{
      set text(font:face,size:sz,weight:w)
      set par(first-line-indent:0pt,leading:sz/2,spacing:sz/2,justify:alignment == left)
      align(alignment,c)
    })
  }
  let byline(en:false) = authors.map(a => {
    let translated = a.at("name_en", default:"")
    if en and filled(translated) { translated } else { a.name }
    let affiliations = a.at("affiliation_list",default:()).map(u=>u.name).filter(x=>x in unit-names).dedup()
    if unit-names.len() > 1 and affiliations.len() > 0 {
      super(affiliations.map(x=>str(unit-names.position(n=>n == x)+1)).join(","))
    }
    if a.at("corresponding",default:false) { super("*") }
  }).join(if en {", "} else {"，"})
  let units(en:false) = {
    let result = ()
    for (number, u) in unit-names.enumerate() {
      let item = all-units.find(x => x.name == u and filled(x.at("name_en",default:"")))
      let printed = if en { if item != none { item.name_en } } else { u }
      if filled(printed) {
        result.push(if unit-names.len() > 1 { [#(number+1). #printed] } else { printed })
      }
    }
    result.join(if en {"; "} else {"；"})
  }
  panel(meta.title,face:zh-strong,sz:18pt,w:"bold",alignment:center,after:10pt,sticky:true)
  if authors.len() > 0 {
    panel(byline(),face:zh-kai,sz:12pt,alignment:center,sticky:true)
    if unit-names.len() > 0 { panel([（#units()）],alignment:center,after:9pt) }
  }
  if filled(part("abstract")) { panel([#strong[摘　要：]#part("abstract")],sz:11pt) }
  if meta.keywords_list.len() > 0 { panel([#strong[关键词：]#meta.keywords_list.join("；")],sz:11pt) }
  if filled(get("clc")) { panel([#strong[中图分类号：]#get("clc")]) }
  if not meta.is_blind {
    let notes = ()
    for (key,label) in (("funding","基金项目："),("author_bio","第一作者简介："),("corresponding_info","通信作者简介："),("contact_address","联系信息：")) {
      if filled(get(key)) { notes.push([#strong[#label]#get(key)]) }
    }
    // The submission guide lists the biographical information before the main text.
    for n in notes { panel(n,sz:9pt,after:3pt) }
  }
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:3):set text(font:zh-serif)
  show heading:set block(above:9pt,below:8pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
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
  if filled(part("body")) { part("body") }
  if filled(part("appendix")) {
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
    app
  }
  if not meta.is_blind and filled(part("acknowledgements")) {
    heading(numbering:none)[致谢]
    part("acknowledgements")
  }
  if filled(part("bibliography")) {
    heading(numbering:none)[参考文献]
    render-bib(part("bibliography"),size:10.5pt,leading:4pt,entry-spacing:4pt)
  }
  // The English metadata is submitted after the reference list rather than before the body.
  if filled(get("title_en")) or filled(part("abstract-en")) or meta.keywords_en_list.len() > 0 {
    if filled(get("title_en")) { panel(get("title_en"),face:latin-serif,sz:14pt,w:"bold",alignment:center,after:9pt,sticky:true) }
    if authors.len() > 0 {
      panel(byline(en:true),face:latin-serif,sz:11pt,alignment:center,sticky:true)
      let translated = units(en:true)
      if filled(translated) { panel([(#translated)],face:latin-serif,alignment:center) }
    }
    if filled(part("abstract-en")) { panel([#strong[Abstract: ]#part("abstract-en")],face:latin-serif) }
    if meta.keywords_en_list.len() > 0 { panel([#strong[Key words: ]#meta.keywords_en_list.join("; ")],face:latin-serif) }
  }
}
