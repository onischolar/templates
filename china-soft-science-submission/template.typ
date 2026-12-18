#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let song = zh-serif
  let hei = zh-sans
  let field(body, font: song, size: 9pt, weight: "regular", centered: false) = {
    set par(first-line-indent: 0pt, spacing: 0pt, leading: 5pt, justify: not centered)
    set text(font: font, size: size, weight: weight)
    if centered { align(center, body) } else { body }
  }
  let label-cn(body) = text(font: hei, body)
  let src(fig, key) = context {
    let entries = meta.at(key, default: "").split("\n")
    let idx = counter(figure.where(kind: fig.kind)).at(fig.location()).first() - 1
    let value = if idx < 0 { "" } else { entries.at(idx, default: "") }
    if value != "" {
      set par(first-line-indent: 0pt, leading: 4pt)
      set align(left)
      text(font: song, size: 7.5pt)[#label-cn[资料来源：]#value]
    }
  }
  let authors = if meta.is_blind { () } else { meta.authors }
  let unit-names=meta.at("affiliations",default:()).filter(x=>not repr(x).starts-with("\"")).map(x=>x.name)
  let split-units(s)={
    if s==""{()}
    else if s in unit-names{(s,)}
    else{
      let first=unit-names.sorted(key:x=>-x.len()).find(x=>s.starts-with(x+", "))
      if first==none{s.split(regex("[;；]")).filter(x=>x!="")}else{(first,)+split-units(s.slice(first.len()+2))}
    }
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 31.75mm, y: 25.4mm),
    footer: align(left, move(dy: -10.8pt,[#h(135.7pt)#text(font: latin-serif, size: 9pt, context counter(page).display("1"))])))
  set text(font: song, size: 9pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(spacing: 11pt, leading: 11pt, first-line-indent: (amount:18pt,all:true), justify: true)
  block(sticky: true, below: 13pt, field(meta.title, size: 26pt, centered: true))
  if "abstract" in slots {
    block(below: 6pt, field([#label-cn[摘要:] #slots.abstract]))
  }
  if meta.keywords_list.len() > 0 {
    block(below: 6pt, field([#label-cn[关键词:] #meta.keywords_list.join("；")]))
  }
  let clc = meta.at("clc", default: "")
  block(below: 7pt, field([#if clc != "" { [中图分类号: #clc #h(1.7em)] }文献标识码: A], font: hei))
  let en-title = meta.at("title_en", default: "")
  if en-title != "" {
    block(sticky: true, below: 6pt, field(en-title, font: latin-serif, size: 12pt, weight: "bold", centered: true))
  }
  if authors.len()>0{
    let keep=authors.filter(x=>x.at("name_en",default:"")!="")
    let units=keep.map(a=>split-units(a.at("affiliation",default:""))).flatten().dedup()
    let registry=meta.at("affiliations",default:()).filter(x=>not repr(x).starts-with("\""))
    if keep.len()>0{
      block(below:5pt,field(keep.map(a=>{
        let ii=split-units(a.at("affiliation",default:"")).dedup().map(u=>str(units.position(x=>x==u)+1))
        [#a.name_en#if ii.len()>0{super(ii.join(","))}]
      }).join([, ]),font:latin-serif,size:12pt,centered:true))
      for (i,u) in units.enumerate(){
        let match=registry.find(x=>x.name==u and x.at("name_en",default:"")!="")
        let v=if match==none{""}else{match.name_en}
        if v!=""{block(below:4pt,field([#(i+1). #v],font:latin-serif,centered:true))}
      }
    }else{
      block(below:6pt,field(authors.map(a=>a.name).join("，"),centered:true))
      let units=authors.map(a=>split-units(a.at("affiliation",default:""))).flatten().dedup()
      if units.len()>0{block(below:6pt,field(units.join("；"),centered:true))}
    }
  }
  if "abstract-en" in slots {
    block(below: 6pt, field([#strong[Abstract:] #slots.at("abstract-en")], font: latin-serif))
  }
  if meta.keywords_en_list.len() > 0 {
    block(below: 8pt, field([#strong[Key words:] #meta.keywords_en_list.join("; ")], font: latin-serif))
  }
  if not meta.is_blind{
    let fund=meta.at("funding",default:"")
    let bio=meta.at("biography",default:"")
    if fund!=""{block(below:6pt,field([#label-cn[基金项目：]#fund]))}
    if bio!=""{block(below:6pt,field([#label-cn[作者简介：]#bio]))}
  }
  let hnum(..ns) = {
    let n = ns.pos()
    let i = n.last()
    if n.len() == 1 { numbering("一、", i) }
    else if n.len() == 2 { numbering("（一）", i) }
    else if n.len() == 3 { numbering("1.", i) + " " }
    else { numbering("（1）", i) }
  }
  set heading(numbering: hnum)
  show heading: set block(sticky: true, above: 5pt, below: 3pt)
  show heading: set par(first-line-indent: 18pt, leading: 11pt, justify: false)
  show heading.where(level: 1): set text(font: hei, size: 10.5pt, weight: "regular")
  show heading.where(level: 2): set text(font: zh-kai, size: 9pt, weight: "regular")
  show heading.where(level: 3): set text(font: zh-kai, size: 9pt, weight: "bold")
  show heading.where(level: 4): set text(font: song, size: 9pt, weight: "regular")
  set math.equation(numbering: "(1)", number-align: right, supplement: [式])
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: "oni-subfigure"): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set align(center)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  show figure.caption: set text(font: hei, size: 9pt)
  set figure.caption(separator: h(.6em))
  set table(inset: (x: 2pt, y: 3pt))
  show table: set text(font: song, size: 9pt)
  show figure.where(kind: image): f => block(breakable: false, {f; src(f, "figure_sources")})
  show figure.where(kind: table): f => { f; src(f, "table_sources") }
  show regex("[!-~]{50,}"): s => s.text.clusters().chunks(9).map(x => x.join("")).join(sym.zws)
  slots.body
  if "appendix" in slots { slots.appendix }
  if not meta.is_blind and "acknowledgements" in slots { heading(numbering:none)[致谢]; slots.acknowledgements }
  if slots.bib_entries.len() > 0 {
    block(sticky: true, above: 9pt, below: 5pt, field([参考文献：], font: hei, size: 14pt))
    render-bib(slots.bibliography, size: 9pt, leading: 5pt, entry-spacing: 2pt)
  }
}
