#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let exists(v) = v not in (none, "", [], [ ])
  let value(k) = meta.at(k, default: "")
  let section(k) = slots.at(k, default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let affs = authors.map(a => a.at("affiliation_list", default: ())).flatten()
  let units = affs.map(x => x.name).filter(exists).dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 23mm, top: 25mm, bottom: 23mm), numbering: "1", number-align: bottom+center)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6pt, spacing: 6pt, justify: true)
  let row(content, size: 9pt, font: zh-serif, weight: "regular", al: left, gap: 4pt, sticky: false) = block(width: 100%, below: gap, sticky: sticky, {
    set text(font: font, size: size, weight: weight)
    set par(first-line-indent: 0pt, leading: size*.5, spacing: size*.5, justify: al == left)
    align(al, content)
  })
  let name(a, en: false) = {
    let translated = a.at("name_en", default: "")
    if en and exists(translated) { translated } else { a.name }
    let own = a.at("affiliation_list", default: ()).map(u => u.name).filter(n => n in units).dedup()
    if units.len() > 1 and own.len() > 0 {
      super(own.map(n => str(units.position(x => x == n) + 1)).join(","))
    }
  }
  let unit-list(en: false) = {
    let result = ()
    for (index, label) in units.enumerate() {
      let source = affs.find(x => x.name == label and exists(x.at("name_en", default: "")))
      let printed = if en { if source != none { source.name_en } } else { label }
      if exists(printed) {
        result.push(if units.len() > 1 { [#(index+1). #printed] } else { printed })
      }
    }
    result.join(if en { "; " } else { "；" })
  }
  // Title centered in one or several lines; journal imprint and issue details are not invented.
  row(meta.title, size: 21pt, font: zh-serif, weight: "bold", al: center, gap: 20pt, sticky: true)
  if exists(value("subtitle")) {
    row([——#value("subtitle")], size: 14pt, al: center, gap: 12pt, sticky: true)
  }
  if authors.len() > 0 {
    row(authors.map(a => name(a)).join("　"), size: 12pt, font: zh-sans, al: center, gap: 5pt)
    if units.len() > 0 {
      row([（#unit-list()）], font: zh-kai, al: center, gap: 13pt)
    }
  }
  let codes = ()
  for (k, label) in (("clc","中图分类号："), ("document_code","文献标识码："), ("article_number","文章编号：")) {
    if exists(value(k)) { codes.push([#strong(label)#value(k)]) }
  }
  if exists(section("abstract")) or meta.keywords_list.len() > 0 or exists(value("doi")) or codes.len() > 0 {
    block(width: 100%, inset: (x: 6mm), below: 15pt, {
      if exists(section("abstract")) { row([#text(font:zh-strong,weight:"bold")[内容摘要：]#section("abstract")], font: zh-kai) }
      if meta.keywords_list.len() > 0 { row([#text(font:zh-strong,weight:"bold")[关 键 词：]#meta.keywords_list.join("；")], font: zh-kai) }
      if exists(value("doi")) { row([#strong[DOI：]#value("doi")]) }
      if codes.len() > 0 { row(codes.join(h(1.5em))) }
    })
  }
  let info = ()
  if not meta.is_blind {
    for (k, label) in (("received_date","收稿日期："), ("funding","基金项目："), ("author_bio","作者简介："), ("corresponding_info","通信作者："), ("contact_address","联系信息：")) {
      if exists(value(k)) { info.push([#strong(label)#value(k)]) }
    }
  }
  if info.len() > 0 {
    context {
      let notes = block(width: 100%, {
        line(length: 40%, stroke: .5pt)
        for item in info { row(item, size: 8.5pt, gap: 3pt) }
      })
      if measure(notes, width: 164mm).height < 65mm {
        place(bottom, float: true, clearance: 7pt, notes)
      } else { notes }
    }
  }
  // Explanatory notes are distinct from the numeric bibliographic citations.
  set footnote.entry(separator: line(length: 34%, stroke: .5pt), clearance: 8pt, indent: 0pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 8pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3.5pt, spacing: 3.5pt, justify: false)
  set heading(numbering: (..args) => {
    let ns = args.pos()
    if ns.len() > 0 {
      let n = ns.last()
      if ns.len()==1 { numbering("一、", n) }
      else if ns.len()==2 { [（#numbering("一", n)）] }
      else if ns.len()==3 { [#n.] }
      else { [（#n）] }
    }
  })
  show heading: set text(font: zh-serif, size: 10.5pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
  show heading: set block(above: 5pt, below: 5pt, sticky: true)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): set block(above: 12pt, below: 12pt, sticky: true)
  show heading.where(level: 2): set block(inset: (left: 2em))
  show heading.where(level: 3): set text(weight: "regular")
  show heading.where(level: 3): set block(inset: (left: 2em))
  show heading.where(level: 4): set text(weight: "regular")
  show heading.where(level: 4): set block(inset: (left: 2em))
  set figure(numbering: "1")
  show figure: set block(above: 6pt, below: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表], gap: 4pt)
  set figure.caption(separator: h(.5em))
  show figure.caption: set text(font: zh-serif, size: 9pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  show: oni-figures.with(layout: p => {
    p.words
    if p.kind == table {
      block(width: 100%, sticky: true, below: 7pt, align(center, p.captions))
      align(center, p.body)
    } else {
      align(center, p.body)
      align(center, p.captions)
    }
    if p.note != none { block(width: 100%, above: 3pt, align(left, text(size: .88em,p.note))) }
    p.footnotes
  })
  set math.equation(numbering: "(1)", number-align: end)
  if exists(section("body")) { section("body") }
  let render-appendix(doc, lab: "附录", formula-label: [式], flow: x => x, heading-style: none) = {
    counter(heading).update(0)
    set heading(supplement: lab, numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { lab + " " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    show heading.where(level: 1): h => if heading-style == none { h } else { context {
      let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
      heading-style(if n == [] { h.body } else { [#n #h.body] })
    }}
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      show math.equation.where(block: true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: formula-label)
      flow(content)
    }
    if cuts.len() == 0 {
      heading(numbering: none)[#lab A]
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
  if exists(section("appendix")) {
    render-appendix(section("appendix"),heading-style:v=>row(v,size:10.5pt,font:zh-strong,weight:"bold",sticky:true,gap:6pt))
  }
  if not meta.is_blind and exists(section("acknowledgements")) {
    row([致谢], size: 10.5pt, font: zh-strong, weight: "bold", sticky: true, gap: 6pt)
    section("acknowledgements")
  }
  if exists(section("bibliography")) {
    row([参 考 文 献], size: 10.5pt, font: zh-strong, weight: "bold", sticky: true, gap: 6pt)
    set text(font: zh-fangsong)
    set par(justify: false)
    render-bib(section("bibliography"), size: 9pt, leading: 3pt, entry-spacing: 3pt)
  }
  if exists(value("title_en")) or exists(section("abstract-en")) or meta.keywords_en_list.len()>0 {
    v(11pt)
    if exists(value("title_en")) {
      row(value("title_en"), size: 15.5pt, font: latin-serif, weight: "bold", al: center, gap: 10pt, sticky: true)
    }
    if authors.len()>0 {
      row(emph(authors.map(a => name(a, en: true)).join(", ")), size: 12pt, font: latin-serif, al: center, gap: 5pt)
      let en-units = unit-list(en: true)
      if exists(en-units) { row([(#en-units)], font: latin-serif, al: center, gap: 12pt) }
    }
    if exists(section("abstract-en")) {
      row([#strong[Abstract: ]#section("abstract-en")], size: 10.5pt, font: latin-serif)
    }
    if meta.keywords_en_list.len()>0 {
      row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")], size: 10.5pt, font: latin-serif)
    }
  }
}
