#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(v) = v not in (none, "", [], [ ])
  let named = not meta.is_blind and g("submission_part") == "accepted"
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let all-units = authors.map(units).flatten()
  let names = all-units.map(u => u.name).dedup()
  let byline(en: false) = {
    let key = if en { "name_en" } else { "name" }
    authors.filter(a => has(a.at(key, default: ""))).map(a => {
      let ids = units(a).map(u => str(names.position(v => v == u.name) + 1)).dedup()
      [#a.at(key)#if names.len() > 1 and ids.len() > 0 { super(ids.join(",")) }]
    }).join(if en { [, ] } else { [，] })
  }
  let addresses(en: false) = names.enumerate().map(((i, n)) => {
    let match = all-units.find(u => u.name == n and has(u.at("name_en", default: "")))
    let val = if en { if match != none { match.name_en } } else { n }
    if has(val) { [#if names.len() > 1 { [#(i + 1). ] }#val] }
  }).filter(has).join(if en { [; ] } else { [；] })
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 31.7mm, numbering: "1", number-align: center + bottom)
  let lead = 2.4pt
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 12pt, all: true), leading: lead, spacing: lead, justify: true)
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 7pt, gap: 4pt)
  show footnote.entry: set text(font: latin-serif, size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  let line-row(value, fs: 10.5pt, font: zh-serif, en: false, weight: "regular", edge: left, gap: 5pt) = if has(value) {
    block(width: 100%, below: gap, {
      set text(font: font, size: fs, lang: if en { "en" } else { "zh" }, weight: weight)
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: edge == left)
      align(edge, value)
    })
  }
  let field(tag, value, en: false) = if has(value) {
    line-row([#strong(tag)#value], font: if en { latin-serif } else { zh-serif }, en: en)
  }
  line-row(meta.title,fs:16pt,font:latin-serif,en:true,weight:"bold",edge:center,gap:10pt)
  if named{
    line-row(authors.map(a=>if has(a.at("name_en",default:"")){a.name_en}else{a.name}).join(", "),fs:12pt,font:latin-serif,en:true,edge:center)
    line-row(if has(addresses(en:true)){addresses(en:true)}else{addresses()},fs:12pt,font:latin-serif,en:true,edge:center)
  }
  let main-abstract=if has(s("abstract")){s("abstract")}else{s("abstract-en")}
  if has(main-abstract){line-row([#strong[Abstract: ]#main-abstract],fs:12pt,font:latin-serif,en:true)}
  if meta.keywords_list.len()>0{line-row([#strong[Keywords: ]#meta.keywords_list.join(", ")],fs:12pt,font:latin-serif,en:true,gap:10pt)}
  set heading(numbering:"1.1",supplement:[Section])
  show heading:set text(font:latin-serif,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:12pt,below:4pt)
  show quote.where(block:true):it=>block(width:100%,above:6pt,below:6pt,{
    set par(first-line-indent:0pt)
    pad(left:2em,it.body)
  })
  show: oni-figures.with(layout: p => {
    let caption = block(width: 100%, sticky: p.above, below: if p.above { 5pt } else { 0pt }, align(center, p.captions))
    if p.above { p.words; caption }
    p.body
    if not p.above { v(4pt); caption }
    if p.note != none { block(width: 100%, above: 4pt, align(left, text(size: 9pt, p.note))) }
    p.footnotes
  })
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: 5pt, below: 5pt)
  show figure.where(kind: image): set figure(supplement: [Figure])
  show figure.where(kind: table): set figure(supplement: [Table])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: latin-serif, size: 10pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  slots.body
  if named{
    if has(s("acknowledgements")) or has(g("funding")){
      heading(numbering:none)[Acknowledgements]
      if has(s("acknowledgements")){s("acknowledgements")}
      if has(g("funding")){g("funding")}
    }
    if has(g("contact")){line-row(g("contact"),fs:10pt,font:latin-serif,en:true)}
  }
  let bib=s("bibliography")
  if has(bib){heading(numbering:none)[References];render-bib(bib,size:12pt,leading:2.4pt,entry-spacing:2.4pt,hanging-indent:2em)}
  if has(s("appendix")){heading(numbering:none)[Appendix];s("appendix")}
  if has(g("title_zh")){line-row(g("title_zh"),fs:14pt,font:zh-serif,weight:"bold",edge:center)}
  if has(g("abstract_zh")){line-row([#strong[提要：]#g("abstract_zh")],fs:12pt,font:zh-serif,gap:5pt)}
  if has(g("keywords_zh")){line-row([#strong[關鍵詞：]#g("keywords_zh")],fs:12pt,font:zh-serif,gap:5pt)}
  if has(s("abstract")) and has(s("abstract-en")){line-row([#strong[Abstract: ]#s("abstract-en")],fs:12pt,font:latin-serif,en:true)}
  if meta.keywords_en_list.len()>0{line-row(meta.keywords_en_list.join(", "),fs:12pt,font:latin-serif,en:true)}
}
