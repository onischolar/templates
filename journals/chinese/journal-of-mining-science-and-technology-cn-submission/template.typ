#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  let val(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let present(k) = s(k) not in (none, [])
  let people = if meta.is_blind { () } else { meta.authors }
  let institutions = people.map(a => a.affiliation_list).flatten()
  let orgs = institutions.map(i => i.name).dedup()
  let english-name(n) = institutions.find(i => i.name == n and i.at("name_en", default: "") != "")
  let lead = 6pt
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: (x: 25mm, y: 25mm), numbering: "1")
  set text(font: zh-serif, lang: "zh", size: 10.5pt, top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), justify: true, leading: lead, spacing: lead)
  let front(c, family: zh-serif, size: 10.5pt, bold: false, pos: left, gap: 5pt, sticky: false) = block(width: 100%, sticky: sticky, above: gap, below: gap, align(pos,{
    set text(font: family, size: size, weight: if bold {"bold"} else {"regular"}, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: pos == left)
    c
  }))
  let names(en: false) = people.filter(a => not en or a.at("name_en", default: "") != "").map(a => [
    #if en { a.name_en } else { a.name }
    #if orgs.len() > 1 and a.affiliation_list.len() > 0 { super(a.affiliation_list.map(u => str(orgs.position(n => n == u.name)+1)).dedup().join(",")) }
  ]).join(if en { [, ] } else { [，] })
  let affiliations(en: false) = orgs.enumerate().filter(((i,n)) => not en or english-name(n) != none).map(((i,n)) => [
    #if orgs.len() > 1 { [#(i+1). ] }
    #if en { english-name(n).name_en } else { n }
  ]).join(linebreak())
  let first-email = people.at(0, default: (:)).at("email", default: "")
  let contacts = people.filter(a => a.at("corresponding", default: false)).map(a => a.name).join("；")
  let note = {
    if val("received_date") != "" or val("revised_date") != "" {
      if val("received_date") != "" { [#text(font: zh-sans, weight: "bold")[收稿日期：]#val("received_date")　] }
      if val("revised_date") != "" { [#text(font: zh-sans, weight: "bold")[修回日期：]#val("revised_date")] }
      parbreak()
    }
    if val("funding") != "" { [#text(font: zh-sans, weight: "bold")[基金项目：]#val("funding")]; parbreak() }
    if val("author_bio") != "" or first-email not in ("",none) {
      [#text(font: zh-sans, weight: "bold")[作者简介：]#val("author_bio")]
      if first-email not in ("",none) { [　E-mail: #first-email] }
      parbreak()
    }
    if val("corresponding_bio") != "" or contacts not in ("",none) {
      [#text(font: zh-sans, weight: "bold")[通信作者：]#if val("corresponding_bio") != "" { val("corresponding_bio") } else { contacts }]
    }
  }
  let notes-visible = not meta.is_blind and (("received_date","revised_date","funding","author_bio","corresponding_bio").any(k => val(k) != "") or first-email not in ("",none) or contacts not in ("",none))
  set footnote.entry(separator: line(length: 35%, stroke: .4pt), indent: 0pt, clearance: 8pt, gap: 3pt)
  show footnote.entry: set text(size: 8pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  front([#meta.title#if notes-visible { footnote(numbering: _ => "", note) }], family: zh-sans, size: 20pt, pos: center, bold: true, gap: 12pt, sticky: true)
  if notes-visible { counter(footnote).update(0) }
  if people.len() > 0 { front(names(), family: zh-fangsong, size: 12pt, pos: center, sticky: true) }
  if orgs.len() > 0 { front(affiliations(), size: 9pt, pos: center, sticky: true) }
  if present("abstract") { front([#text(font: zh-sans, weight: "bold")[摘　要：]#s("abstract")], family: zh-kai, gap: 8pt) }
  if meta.keywords_list.len() > 0 { front([#text(font: zh-sans, weight: "bold")[关键词：]#meta.keywords_list.join("；")]) }
  if ("classification","document_code","article_number").any(k => val(k) != "") {
    front([
      #if val("classification") != "" { [#strong[中图分类号：]#val("classification")　] }
      #if val("document_code") != "" { [#strong[文献标志码：]#val("document_code")　] }
      #if val("article_number") != "" { [#strong[文章编号：]#val("article_number")] }
    ], size: 10pt)
  }
  if val("title_en") != "" { front(val("title_en"), family: latin-serif, size: 15pt, pos: center, bold: true, gap: 10pt, sticky: true) }
  if people.any(a => a.at("name_en", default: "") != "") { front(names(en: true), family: latin-serif, size: 11pt, pos: center, sticky: true) }
  if orgs.any(n => english-name(n) != none) { front(affiliations(en: true), family: latin-serif, size: 9pt, pos: center, sticky: true) }
  if present("abstract-en") { front([#strong[Abstract: ]#s("abstract-en")], family: latin-serif) }
  if meta.keywords_en_list.len() > 0 { front([#strong[Key words: ]#meta.keywords_en_list.join("; ")], family: latin-serif) }
  let body = s("body")
  let heads = if body == none { () } else { body.fields().at("children", default: (body,)).filter(c => c.func() == heading) }
  let first-heading = heads.at(0, default: none)
  let intro = first-heading != none and first-heading.body in ([引言],[前言])
  set heading(numbering: (..args) => {
    let n = args.pos()
    if intro {
      if n.first() == 1 { return [] }
      n.at(0) -= 1
    }
    numbering("1.1", ..n)
  })
  show heading: set text(font: zh-sans, size: 10.5pt, weight: "bold")
  show heading.where(level: 1): set text(size: 12pt)
  show heading: set block(above: 8pt, below: lead, sticky: true)
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 1): it => if intro and it.body in ([引言],[前言]) { [] } else { it }
  set figure(numbering: "1", gap: 4pt)
  set figure.caption(separator: h(.75em))
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 9pt, weight: "bold")
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  set table(align: left + top)
  show table: set text(size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, justify: false, leading: 4pt)
  set math.equation(numbering: "(1)", supplement: [式])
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
  if present("appendix") { render-appendix(s("appendix")) }
  if not meta.is_blind and present("acknowledgements") { heading(numbering: none)[致谢]; s("acknowledgements") }
  if present("bibliography") or present("bib_manual") {
    heading(numbering: none)[参考文献]
    if present("bibliography") { render-bib(s("bibliography"), size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt) }
    else { render-bib(s("bib_manual"), size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt) }
  }
}
