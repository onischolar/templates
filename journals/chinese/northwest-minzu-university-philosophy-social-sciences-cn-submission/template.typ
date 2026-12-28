#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let value(k) = meta.at(k, default: "")
  let part(k) = slots.at(k, default: none)
  let has(k) = part(k) not in (none, [])
  let authors = if meta.is_blind { () } else { meta.authors }
  let affiliations = authors.map(a => a.affiliation_list).flatten()
  let names = affiliations.map(u => u.name).dedup()
  let english-unit(n) = affiliations.find(u => u.name == n and u.at("name_en", default: "") != "")
  let lead = 6pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 25mm, y: 25mm), numbering: "1")
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 12pt, bottom-edge: 0pt)
  set par(justify: true, first-line-indent: (amount: 2em, all: true), leading: lead, spacing: lead)
  let front(c, size: 11pt, font: zh-serif, weight: "regular", position: left, gap: 4pt, sticky: false) = block(width: 100%, above: gap, below: gap, sticky: sticky, align(position, {
    set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 5.5pt, spacing: 5.5pt, justify: position == left)
    c
  }))
  let authors-line(en: false) = authors.filter(a => not en or a.at("name_en", default: "") != "").map(a => [
    #if en { a.name_en } else { a.name }
    #if names.len() > 1 and a.affiliation_list.len() > 0 {
      super(a.affiliation_list.map(u => str(names.position(n => n == u.name) + 1)).dedup().join(","))
    }
  ]).join(if en { [, ] } else { h(1em) })
  let affiliation-line(en: false) = names.enumerate().filter(((i,n)) => not en or english-unit(n) != none).map(((i,n)) => [
    #if names.len() > 1 { [#(i+1). ] }
    #if en { english-unit(n).name_en } else { n }
  ]).join(if en { [; ] } else { [；] })
  let first-email = authors.at(0, default: (:)).at("email", default: "")
  let has-note = not meta.is_blind and (
    ("received_date", "funding", "author_bio", "contact_phone").any(k => value(k) != "") or first-email not in ("", none)
  )
  let private-note = {
    for (k,l) in (("received_date", "收稿日期"), ("funding", "基金项目"), ("author_bio", "作者简介"), ("contact_phone", "联系电话")) {
      if value(k) != "" {
        [#text(font: zh-sans, weight: "bold")[［#l］]#value(k)]
        parbreak()
      }
    }
    if first-email not in ("", none) { [［电子邮箱］#first-email] }
  }
  set footnote(numbering: "①")
  set footnote.entry(separator: line(length: 30%, stroke: .4pt), indent: 0pt, clearance: 8pt, gap: 3pt)
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  front([#meta.title#if has-note { footnote(numbering: _ => "", private-note) }], size: 20pt, font: zh-sans, weight: "bold", position: center, gap: 10pt, sticky: true)
  if has-note { counter(footnote).update(0) }
  if authors.len() > 0 { front(authors-line(), size: 13pt, font: zh-serif, position: center, sticky: true) }
  if names.len() > 0 { front([（#affiliation-line()）], size: 10.5pt, position: center, sticky: true) }
  if has("abstract") { front([#text(font: zh-sans, weight: "bold")[［摘　要］]#part("abstract")]) }
  if meta.keywords_list.len() > 0 { front([#text(font: zh-sans, weight: "bold")[［关键词］]#meta.keywords_list.join("；")]) }
  if ("classification", "document_code", "article_number").any(k => value(k) != "") {
    front([
      #if value("classification") != "" { [［中图分类号］#value("classification")　] }
      #if value("document_code") != "" { [［文献标识码］#value("document_code")　] }
      #if value("article_number") != "" { [［文章编号］#value("article_number")] }
    ], size: 10.5pt)
  }
  let body = part("body")
  let headings = if body == none { () } else { body.fields().at("children", default: (body,)).filter(c => c.func() == heading) }
  let first = headings.at(0, default: none)
  let second = headings.at(1, default: none)
  let intro = first != none and first.body in ([引言], [前言]) and (second == none or second.at("depth", default: 1) == 1)
  set heading(numbering: (..args) => {
    let n = args.pos()
    if intro {
      if n.len() == 1 and n.first() == 1 { return [] }
      n.at(0) -= 1
    }
    let i = n.last()
    if n.len() == 1 { [#numbering("一", i)、] }
    else if n.len() == 2 { [（#numbering("一", i)）] }
    else if n.len() == 3 { numbering("1.", i) }
    else { [（#i）] }
  })
  show heading: set text(font: zh-serif, size: 12pt, weight: "bold")
  show heading.where(level: 1): set text(font: zh-sans, size: 14pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false, leading: lead)
  show heading: set block(above: 8pt, below: lead, sticky: true)
  show heading.where(level: 1): it => if intro and it.body in ([引言], [前言]) { [] } else { it }
  set figure(numbering: "1", gap: 6pt)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 10.5pt)
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, justify: false)
  show table: set text(size: 10.5pt)
  set table(align: left + top)
  show table.cell: set par(first-line-indent: 0pt, justify: false, leading: 5pt)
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
  if has("appendix") { render-appendix(part("appendix")) }
  if not meta.is_blind and has("acknowledgements") {
    heading(numbering: none)[致谢]
    part("acknowledgements")
  }
  if has("bibliography") or has("bib_manual") {
    block(sticky: true, text(font: zh-sans, size: 12pt, weight: "bold")[参考文献：])
    if has("bibliography") {
      render-bib(part("bibliography"), size: 10.5pt, leading: 5pt, entry-spacing: 5pt)
    } else {
      render-bib(part("bib_manual"), size: 10.5pt, leading: 5pt, entry-spacing: 5pt)
    }
  }
  if value("title_en") != "" { front(value("title_en"), size: 14pt, font: latin-serif, weight: "bold", position: center, gap: 9pt, sticky: true) }
  if authors.any(a => a.at("name_en", default: "") != "") { front(authors-line(en: true), size: 12pt, font: latin-serif, position: center, sticky: true) }
  if names.any(n => english-unit(n) != none) { front([(#affiliation-line(en: true))], font: latin-serif, position: center, sticky: true) }
  if has("abstract-en") { front([#strong[［Abstract］]#part("abstract-en")], font: latin-serif) }
  if meta.keywords_en_list.len() > 0 { front([#strong[［Key words］]#meta.keywords_en_list.join("; ")], font: latin-serif) }
}
