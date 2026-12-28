#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let filled(v) = v not in ("", none, [])
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let records = authors.map(a => a.affiliation_list).flatten()
  let units = records.map(u => u.name).filter(filled).dedup()
  let en-unit(n) = records.find(u => u.name == n and filled(u.at("name_en", default: "")))
  let contacts = authors.filter(a => a.at("corresponding", default: false))
  let byline(en: false) = authors.filter(a => not en or filled(a.at("name_en", default: ""))).map(a => {
    let indexes = a.affiliation_list.map(u => units.position(n => n == u.name)).filter(j => j != none).map(j => str(j + 1)).dedup()
    [#if en { a.name_en } else { a.name }#if units.len() > 1 and indexes.len() > 0 { super(indexes.join(",")) }#if a.at("corresponding", default: false) { super("*") }]
  }).join(if en { [, ] } else { [，] })
  let institute(en: false) = units.enumerate().filter(((j,n)) => not en or en-unit(n) != none).map(((j,n)) => [
    #if units.len() > 1 { [#(j+1). ] }
    #if en { en-unit(n).name_en } else { n }
  ]).join(if en { [; ] } else { [；] })
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25mm, numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, lang: "zh", size: 12pt, top-edge: 12pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6pt, spacing: 6pt, justify: true)
  let front(c, where: left, weight: "regular", font: zh-serif, sticky: false) = block(width: 100%, above: 6pt, below: 6pt, sticky: sticky, {
    set text(font: font, weight: weight)
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: where == left)
    align(where, c)
  })
  let contact = contacts.map(a => [
    #a.name#if filled(a.at("email", default: "")) { [，E-mail: #a.email] }
  ]).join([；])
  let note-present = named and (contacts.len() > 0 or ("funding","funding_en","author_bio","corresponding_bio","received_date").any(k => filled(get(k))))
  let note-body = {
    if filled(get("received_date")) { [收稿日期：#get("received_date")]; parbreak() }
    if filled(get("funding")) { [基金项目：#get("funding")]; parbreak() }
    if filled(get("funding_en")) { [Foundation: #get("funding_en")]; parbreak() }
    if filled(get("author_bio")) { [第一作者简介：#get("author_bio")]; parbreak() }
    if contacts.len() > 0 or filled(get("corresponding_bio")) { [通信作者：#contact #get("corresponding_bio")] }
  }
  set footnote.entry(separator: line(length: 30%, stroke: .4pt), clearance: 7pt, gap: 4pt, indent: 0pt)
  show footnote.entry: set text(size: 12pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
  if filled(get("article_type")) { front(get("article_type"), where: left) }
  front([#meta.title#if note-present { footnote(numbering: _ => "", note-body) }], where: center, weight: "bold", sticky: true)
  if note-present { counter(footnote).update(0) }
  if authors.len() > 0 { front(byline(), where: center, sticky: true) }
  if units.len() > 0 { front([( #institute() )], where: center) }
  if filled(slot("abstract")) { front([#strong[摘要：]#slot("abstract")]) }
  if meta.keywords_list.len() > 0 { front([#strong[关键词：]#meta.keywords_list.join("；")]) }
  if filled(get("title_en")) { front(get("title_en"), where: center, weight: "bold", font: latin-serif, sticky: true) }
  if authors.any(a => filled(a.at("name_en", default: ""))) { front(byline(en: true), where: center, font: latin-serif, sticky: true) }
  if units.any(n => en-unit(n) != none) { front(institute(en: true), where: center, font: latin-serif) }
  if filled(slot("abstract-en")) { front([#strong[Abstract:] #slot("abstract-en")], font: latin-serif) }
  if meta.keywords_en_list.len() > 0 { front([#strong[Key words:] #meta.keywords_en_list.join("; ")], font: latin-serif) }
  let body = slot("body")
  let hs = if body == none { () } else { body.fields().at("children", default: (body,)).filter(c => c.func() == heading) }
  let first = hs.at(0, default: none)
  let intro = first != none and first.body in ([引言], [前言])
  set heading(numbering: (..nums) => {
    let n = nums.pos()
    if intro { n.at(0) -= 1 }
    if n.len() == 1 and n.at(0) == 0 { [] } else { numbering("1.1", ..n) }
  })
  show heading: set text(font: zh-serif, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: 6pt, justify: false)
  show heading: set block(above: 6pt, below: 6pt, sticky: true)
  set math.equation(numbering: "(1)", supplement: [式])
  set figure(numbering: "1", gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.where(kind: table): set figure(supplement: [Tab.])
  show ref: r => context {
    let e = r.element
    if e != none and e.func() == figure and e.kind in (image, table) {
      let n = numbering(e.numbering, ..counter(figure.where(kind: e.kind)).at(e.location()))
      link(e.location(), if e.kind == table { [表#n] } else { [图#n] })
    } else { r }
  }
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.5em))
  show figure.caption: set text(font: latin-serif, size: 12pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
  show figure.caption: set align(center)
  show figure: set block(above: 6pt, below: 6pt)
  set table(align: left + top)
  show table.cell: set align(left + top)
  show table: set text(size: 12pt)
  show table: set par(first-line-indent: 0pt, leading: 6pt, justify: false)
  body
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
  if filled(slot("appendix")) { render-appendix(slot("appendix")) }
  if named and (filled(get("contributions")) or filled(slot("contributions"))) {
    front([#strong[作者贡献声明：]#if filled(slot("contributions")) { slot("contributions") } else { get("contributions") }])
  }
  if filled(get(if named{"conflict"}else{"anonymous_conflict"})) or filled(slot(if named{"conflict-of-interest"}else{"anonymous-conflict-of-interest"})) {
    front([#strong[利益冲突声明：]#if filled(slot(if named{"conflict-of-interest"}else{"anonymous-conflict-of-interest"})) { slot(if named{"conflict-of-interest"}else{"anonymous-conflict-of-interest"}) } else { get(if named{"conflict"}else{"anonymous_conflict"}) }])
  }
  if named and filled(slot("acknowledgements")) { heading(numbering: none)[致谢]; slot("acknowledgements") }
  let refs = if filled(slot("bibliography")) { slot("bibliography") } else { slot("bib_manual") }
  if filled(refs) {
    heading(numbering: none)[参考文献]
    set par(justify: false)
    render-bib(refs, size: 12pt, leading: 6pt, entry-spacing: 6pt)
  }
}
