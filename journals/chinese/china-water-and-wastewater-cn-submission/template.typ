#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Tab.]))
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let good(v) = v not in (none, "", [], [ ])
  let signed = not meta.is_blind
  let authors = if signed { meta.authors } else { () }
  let affs = authors.map(a => a.affiliation_list).flatten()
  let units = affs.map(u => u.name).filter(good).dedup()
  let names(en: false) = authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a => {
    let ids = a.affiliation_list.map(u => u.name).filter(n => n in units).dedup().map(n => str(units.position(x => x == n) + 1))
    let name = if en and good(a.at("name_en", default: "")) { a.name_en } else { a.name }
    [#name#if units.len() > 1 and ids.len() > 0 { super(ids.join(",")) }#if a.at("corresponding", default: false) { super(text("*")) }]
  }).join(if en { ", " } else { [　] })
  let addresses(en: false) = units.enumerate().map(((i,u)) => {
    let tr = affs.find(a => a.name == u and good(a.at("name_en", default: "")))
    [#if units.len() > 1 [#(i + 1). ]#if en and tr != none { tr.name_en } else { u }]
  }).join(if en { "; " } else { "；" })
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 25mm, y: 25mm), numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, lang: "zh", size: 10.5pt, top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 5.25pt, spacing: 5.25pt, justify: true)
  let row(c, size: 10.5pt, font: zh-serif, pos: left, weight: "regular", above: 0pt, below: 6pt, sticky: false) = block(width: 100%, above: above, below: below, sticky: sticky, {
    set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: pos == left)
    align(pos, c)
  })
  let notes = ()
  if signed {
    if good(m("funding")) { notes.push([基金项目：#m("funding")]) }
    let email = authors.filter(a => a.at("corresponding",default:false) and good(a.at("email",default:"")))
    if email.len()==0 { email = authors.filter(a => good(a.at("email",default:""))) }
    let contacts = ()
    if good(m("corresponding_bio")) { contacts.push(m("corresponding_bio")) }
    if email.len()>0 { contacts += email.map(a=>[#a.name，E-mail：#a.email]) }
    if contacts.len()>0 { notes.push([通信作者：#contacts.join("；")]) }
  }
  let first-note = if notes.len()>0 {
    footnote(numbering:n=>[], {
      set text(font:zh-serif,size:9pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
      notes.join(linebreak())
    })
  }
  if signed and good(m("doi")) { row([DOI：#m("doi")], size: 9pt) }
  row([#meta.title#first-note], size: 18pt, font: zh-strong, pos: center, below: 10pt, sticky: true)
  if notes.len() > 0 { counter(footnote).update(0) }
  if authors.len() > 0 { row(names(), size: 11pt, pos: center, below: 6pt, sticky: true) }
  if units.len() > 0 { row([（#addresses()）], font: zh-serif, pos: center, below: 9pt) }
  if good(s("abstract")) { row([*摘 要：*#s("abstract")], size: 9pt) }
  if meta.keywords_list.len() > 0 { row([*关键词：*#meta.keywords_list.join("；")], size: 9pt) }
  let codes = ()
  for (k,label) in (("classification", "中图分类号"), ("document_type", "文献标志码"), ("article_id", "文章编号")) {
    if good(m(k)) { codes.push([*#label：*#m(k)]) }
  }
  if codes.len() > 0 { row(codes.join(h(2em)), size: 9pt) }
  if good(m("title_en")) or good(s("abstract-en")) or meta.keywords_en_list.len() > 0 or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {
    if good(m("title_en")) { row(m("title_en"), size: 13pt, font: latin-serif, weight: "bold", pos: center, above: 8pt, below: 9pt, sticky: true) }
    if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) { row(names(en: true), font: latin-serif, size: 10.5pt, pos: center, below: 6pt, sticky: true) }
    if units.len() > 0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) { row([(#addresses(en: true))], font: latin-serif, size: 9pt, pos: center) }
    if good(s("abstract-en")) { row([*Abstract:* #s("abstract-en")], font: latin-serif, size: 9pt) }
    if meta.keywords_en_list.len() > 0 { row([*Keywords:* #meta.keywords_en_list.join("; ")], font: latin-serif, size: 9pt, below: 10pt) }
  }
  let body = s("body")
  let first = if body == none { none } else { body.at("children",default:(body,)).find(v=>v.func()==heading and v.depth==1) }
  let intro = first!=none and first.body in ([引言],[绪论],[前言],[Introduction])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if intro and n.len()==1 and n.first()==1 { [] }
    else { numbering("1.1.1",..(if intro { (n.first()-1,)+n.slice(1) } else {n})) }
  }, supplement:[节])
  show heading.where(level:1):it=>if intro and it.body==first.body { [] } else { it }
  show heading: set text(font: zh-serif, size: 10.5pt, weight: "bold")
  show heading.where(level: 1): set text(size: 12pt)
  show heading.where(level: 3): set text(font: zh-kai, weight: "regular")
  show heading.where(level: 4): set text(font: zh-serif, weight: "regular")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 8pt, below: 7pt, sticky: true)
  set figure(numbering: "1", gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表], gap: 6pt)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.5em))
  show figure.caption: set text(font: zh-serif, size: 9pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  show figure.caption: set align(center)
  show figure: set block(above: 7pt, below: 7pt)
  set table(align: left + top)
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  s("body")
  let render-appendix(doc) = {
    counter(heading).update(0)
    set heading(supplement: [附录], numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      content
    }
    if cuts.len() == 0 {
      heading(numbering: none)[附录 A]
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        let stop = cuts.at(i + 1, default: nodes.len())
        nodes.at(start)
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
      }
    }
  }
  if good(s("appendix")) { render-appendix(s("appendix")) }
  if signed and good(s("acknowledgements")) { row([致谢：#s("acknowledgements")]) }
  if good(s("bibliography")) {
    row([参考文献：], size: 12pt, font: zh-strong, above: 8pt, sticky: true)
    render-bib(s("bibliography"), size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt)
  }
  if signed {
    if good(m("author_bio")) { row([作者简介：#m("author_bio")], size:10pt, above:8pt) }
    if good(m("author_email")) { row([E-mail：#m("author_email")], size:10pt) }
    if good(m("received_date")) { row([收稿日期：#m("received_date")], size:9pt) }
    if good(m("revised_date")) { row([修回日期：#m("revised_date")], size:9pt) }
  }
}
