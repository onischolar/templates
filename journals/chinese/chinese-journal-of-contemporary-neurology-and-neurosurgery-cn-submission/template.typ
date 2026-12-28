#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind { (("ethics", meta.at("anonymous_ethics", default: "")), ("conflict-of-interest", meta.at("anonymous_conflict_of_interest", default: ""))).filter(x => x.last() != "").fold(slots, (acc, pair) => acc + ((pair.first()): text(pair.last()))) } else { slots }
  show: oni-academic-defaults.with(table-align: left)
  show: oni-figures.with(translated: (image: [Figure], table: [Table]))
  let v(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [])
  let authors = if meta.is_blind { () } else { meta.authors }
  let units = authors.map(a => a.affiliation_list).flatten()
  let orgs = units.map(u => u.name).dedup()
  let en-unit(n) = units.find(u => u.name == n and u.at("name_en", default: "") != "")
  let contacts = authors.filter(a => a.at("corresponding", default: false))
  let gap = 7pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25mm, numbering: "1")
  set text(font: zh-serif, size: 11pt, lang: "zh", top-edge: 11pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), justify: true, leading: gap, spacing: gap)
  let front(c, size: 10.5pt, family: zh-serif, weight: "regular", pos: left, indent: 0pt, sticky: false) = block(width: 100%, sticky: sticky, above: 6pt, below: 6pt, align(pos,{
    set text(font: family,size: size,weight: weight,top-edge: size,bottom-edge: 0pt)
    set par(first-line-indent: indent, justify: pos == left, leading: 5.5pt, spacing: 5.5pt)
    c
  }))
  let zh-units = orgs.map(n => [
    #n
    #if orgs.len()>1 {
      let group = authors.filter(a => a.affiliation_list.any(u => u.name == n)).map(a => a.name)
      if group.len()>0 { [（#group.join("，")）] }
    }
  ]).join("；")
  let en-units = orgs.filter(n => en-unit(n) != none).map(n => en-unit(n).name_en).join("; ")
  let contact-line(en: false) = contacts.filter(a => not en or a.at("name_en", default:"") != "").map(a => [
    #if en { a.name_en } else { a.name }
    #if a.at("email",default:"") not in ("",none) { [ (Email: #a.email)] }
  ]).join(if en { [; ] } else { [；] })
  let footer = {
    if v("doi") != "" { [doi：#v("doi")]; parbreak() }
    if v("funding") != "" { [基金项目：#v("funding")]; parbreak() }
    if orgs.len()>0 { [作者单位：#zh-units]; parbreak() }
    if v("corresponding_bio") != "" or contacts.len()>0 {
      [通讯作者：#if contacts.len()>0 { contact-line() }#if v("corresponding_bio") != "" {
        if contacts.len()>0 { [；] }
        v("corresponding_bio")
      }]
    }
  }
  let has-footer = not meta.is_blind and (orgs.len()>0 or contacts.len()>0 or ("funding","corresponding_bio","doi").any(k => v(k)!=""))
  set footnote.entry(separator: line(length: 30%, stroke: .4pt),indent: 0pt,clearance: 8pt,gap: 3pt)
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt,leading: 4pt,justify: false)
  if v("article_type") != "" { front([·#v("article_type")·], size: 10.5pt, pos: right) }
  front([#meta.title#if has-footer { footnote(numbering: _ => "", footer) }], size: 20pt, family: zh-serif, sticky: true)
  if has-footer { counter(footnote).update(0) }
  if authors.len()>0 { front(authors.map(a => a.name).join([　]), size: 11pt, sticky: true) }
  if has("abstract") { front([#text(font: zh-sans, weight:"bold")[【摘要】]　#s("abstract")]) }
  if meta.keywords_list.len()>0 { front([#text(font: zh-sans,weight:"bold")[【关键词】]　#meta.keywords_list.join("；")]) }
  if v("title_en") != "" { front(v("title_en"), family: latin-serif, size: 13pt, weight:"bold", sticky:true) }
  if authors.any(a => a.at("name_en",default:"")!="") {
    front(authors.filter(a => a.at("name_en",default:"")!="").map(a => a.name_en).join(", "), family: latin-serif, sticky:true)
  }
  if orgs.any(n=>en-unit(n)!=none) { front(emph(en-units), family: latin-serif, size: 10pt, sticky:true) }
  if contacts.any(a=>a.at("name_en",default:"")!="") { front(emph[Corresponding author: #contact-line(en:true)], family:latin-serif, size:10pt, sticky:true) }
  if has("abstract-en") { front([#strong[【Abstract】]　#s("abstract-en")], family:latin-serif) }
  if meta.keywords_en_list.len()>0 { front([#strong[【Key words】]　#meta.keywords_en_list.join("; ")], family:latin-serif) }
  let body=s("body")
  let hs=if body==none { () } else { body.fields().at("children",default:(body,)).filter(c=>c.func()==heading) }
  let first=hs.at(0,default:none)
  let intro=first != none and first.body in ([引言],[前言])
  set heading(numbering:(..args)=>{
    let a=args.pos()
    let n=a.last()
    if a.len()==1 { [] }
    else if a.len()==2 { [#numbering("一",n)、] }
    else if a.len()==3 { [#n.] }
    else { [(#n)] }
  })
  show heading: set text(font: zh-serif, size: 11pt, weight:"bold")
  show heading.where(level:1): set align(center)
  show heading: set block(above: 8pt,below: gap,sticky:true)
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1): it=>if intro and it.body in ([引言],[前言]) { [] } else { it }
  set figure(numbering:"1",gap:4pt)
  set figure.caption(separator:h(.6em))
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:table): set align(left)
  show figure.caption: set text(size:9pt)
  show figure.caption: set block(width:100%,sticky:true)
  show figure.caption: set align(left)
  show figure.caption: set par(first-line-indent:0pt,justify:false,leading:3pt)
  set table(align:left+top)
  show table: set text(size:9pt)
  show table.cell: set par(first-line-indent:0pt,justify:false,leading:4pt)
  set math.equation(numbering:"(1)", supplement:[式])
  body
  if has("appendix") { heading(numbering:none)[附录];s("appendix") }
  if v("ethics")!="" or has("ethics") {
    block(width:100%, sticky:true)[#strong[伦理声明：]#if has("ethics") { s("ethics") } else { v("ethics") }]
  }
  if v("conflict")!="" or has("conflict-of-interest") {
    block(width:100%, sticky:true)[#strong[利益冲突：]#if has("conflict-of-interest") { s("conflict-of-interest") } else { v("conflict") }]
  }
  if not meta.is_blind and has("acknowledgements") { heading(numbering:none)[致谢];s("acknowledgements") }
  if has("bibliography") or has("bib_manual") {
    heading(numbering:none)[参 考 文 献]
    if has("bibliography") { render-bib(s("bibliography"),size:9pt,leading:4.5pt,entry-spacing:4.5pt) }
    else { render-bib(s("bib_manual"),size:9pt,leading:4.5pt,entry-spacing:4.5pt) }
  }
  if not meta.is_blind and v("received_date")!="" { front([（收稿日期：#v("received_date")）], size:9pt,pos:right) }
}
