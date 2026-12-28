#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(continued: (page, last) => if page == 0 { none } else {
    block(width: 100%, inset: (bottom: 5pt), align(center, [表 #counter(figure.where(kind: table)).display()（续）]))
  })
  let present(x) = x not in (none, "", [], [ ])
  let value(k) = meta.at(k, default: "")
  let content(k) = slots.at(k, default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let affiliations = authors.map(a => a.at("affiliation_list", default: ())).flatten()
  let units = affiliations.map(u => u.name).filter(present).dedup()
  let geometry = (paper: "a4", margin: (x: 20mm, top: 24mm, bottom: 20mm), numbering: "1", number-align: bottom + center)
  set page(..geometry, columns: 2)
  set columns(gutter: 7mm)
  set document(title: meta.title, author: authors.map(a => a.name))
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 4.5pt, spacing: 4.5pt, justify: true)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)

  let para(c, size: 9pt, font: zh-serif, weight: "regular", location: left, gap: 4pt, stick: false, inset: 0pt) = block(
    width: 100%, below: gap, sticky: stick, inset: (x: inset), {
      set text(font: font, size: size, weight: weight)
      set par(first-line-indent: 0pt, leading: if size == 9pt { 4pt } else { size * .25 }, spacing: 3pt, justify: location == left)
      align(location, c)
    }
  )
  let author-name(a, en: false) = {
    let n = a.at("name_en", default: "")
    if en and present(n) {
      let names = n.split(" ").filter(present)
      if names.len() > 1 and a.name.contains(regex("\\p{Han}")) {
        [#upper(names.first()) #names.slice(1).join(" ")]
      } else { n }
    } else { a.name }
    let indexes = a.at("affiliation_list", default: ()).map(u => u.name).filter(n => n in units).dedup()
    if units.len() > 1 and indexes.len() > 0 {
      super(indexes.map(n => str(units.position(u => u == n) + 1)).join(","))
    }
    if a.at("corresponding", default: false) { super("*") }
  }
  let unit-list(en: false) = {
    let result = ()
    for (i, name) in units.enumerate() {
      let item = affiliations.find(a => a.name == name and present(a.at("name_en", default: "")))
      let v = if en { if item != none { item.name_en } } else { name }
      if present(v) { result.push(if units.len() > 1 { [#(i+1). #v] } else { v }) }
    }
    result.join(if en { "; " } else { "；" })
  }
  let front() = {
    if present(value("article_number")) {
      para([#strong[文章编号：]#value("article_number")], size: 10.5pt, gap: 7pt)
    }
    para(meta.title, size: 19pt, font: zh-strong, location: center, gap: 11pt, stick: true)
    if authors.len() > 0 {
      para(authors.map(a => author-name(a)).join("，"), size: 12pt, font: zh-kai, location: center, gap: 3pt, stick: true)
      if units.len() > 0 { para([（#unit-list()）], size: 8.5pt, location: center, gap: 9pt) }
    }
    if present(content("abstract")) {
      para([#strong[摘要：]#content("abstract")], inset: 14mm, stick: meta.keywords_list.len() > 0)
    }
    if meta.keywords_list.len() > 0 {
      para([#strong[关键词：]#meta.keywords_list.join("；")], inset: 14mm)
    }
    let items = ()
    for (k, l) in (("clc", "中国分类号："), ("document_code", "文献标志码："), ("doi", "DOI: ")) {
      if present(value(k)) { items.push([#strong[#l]#value(k)]) }
    }
    if items.len() > 0 { para(items.join(h(1.5em)), inset: 14mm) }
  }
  let english() = {
    if present(value("title_en")) { para(value("title_en"), size: 14pt, font: latin-serif, weight: "bold", location: center, gap: 7pt, stick: true) }
    if authors.len() > 0 {
      para(authors.map(a => author-name(a, en: true)).join(", "), size: 10.5pt, font: latin-serif, location: center, stick: true)
      let affiliation = unit-list(en: true)
      if present(affiliation) { para([(#affiliation)], font: latin-serif, location: center, gap: 8pt) }
    }
    if present(content("abstract-en")) { para([#strong[Abstract: ]#content("abstract-en")], size: 10.5pt, font: latin-serif, stick: meta.keywords_en_list.len() > 0) }
    if meta.keywords_en_list.len() > 0 { para([#strong[Keywords: ]#meta.keywords_en_list.join("; ")], size: 10.5pt, font: latin-serif) }
  }
  let notes = if meta.is_blind { () } else {
    (("received_date", "收稿日期："), ("funding", "基金项目："), ("author_bio", "作者简介："), ("corresponding_info", "通信作者："), ("contact_address", "联系方式：")).filter(p => present(value(p.first())))
  }
  let first-notes() = block(width: 100%, {
    set text(font: zh-serif, size: 9pt)
    set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
    line(length: 60%, stroke: .5pt)
    for (k, l) in notes { [#strong[#l]#value(k)]; parbreak() }
  })
  // Introduction starts at zero in current articles; a manuscript without an introduction starts at one.
  let main = content("body")
  let first = if present(main) { main.at("children", default: (main,)).find(x => x.func() == heading and x.at("depth", default: 1) == 1) } else { none }
  let zero = first != none and first.body in ([引言], [前言], [绪论])
  set heading(numbering: (..ns) => {
    let n = ns.pos()
    (n.first() - (if zero { 1 } else { 0 }), ..n.slice(1)).map(str).join(".")
  })
  show heading.where(level: 1): set text(font: zh-strong, size: 14pt)
  show heading.where(level: 2): set text(font: zh-strong, size: 11pt)
  show heading.where(level: 1): set block(above: 9pt, below: 8pt, sticky: true)
  show heading.where(level: 2): set block(above: 5pt, below: 4pt, sticky: true)
  show heading.where(level: 1): set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  show heading.where(level: 2): set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  let run-in(it) = context {
    let number = if it.numbering != none { numbering(it.numbering, ..counter(heading).at(it.location())) } else { [] }
    [#h(-21pt)#text(font: zh-serif, size: 10.5pt, weight: "regular")[#number#h(1em)#it.body]#h(1em)]
  }
  show heading.where(level: 3): it => run-in(it)
  show heading.where(level: 4): it => run-in(it)
  show heading.where(level: 5): it => run-in(it)
  show ref: it => if it.element != none and it.element.func() == heading and it.element.numbering == none { link(it.target, it.element.body) } else { it }

  set figure(numbering: "1")
  show figure: set block(above: 5pt, below: 5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表], gap: 4pt)
  set figure.caption(separator: h(1em))
  show figure.caption: set text(font: zh-strong, size: 9pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  show: oni-figures.with(layout: p => {
    p.words
    if p.kind == table {
      block(width: 100%, sticky: true, below: 7pt, align(center, p.captions))
      align(center, p.body)
      if p.note != none { block(width: 100%, above: 3pt, align(left, text(size: 8pt, p.note))) }
    } else {
      align(center, p.body)
      if p.note != none { block(width: 100%, above: 3pt, align(center, text(size: 8pt, p.note))) }
      align(center, p.captions)
    }
    p.footnotes
  })
  set math.equation(numbering: "(1)", number-align: end)
  context {
    let fheight = measure(block(width: 100%, front()), width: 170mm).height
    let nh = if notes.len() > 0 { measure(first-notes(), width: 81.5mm).height } else { 0pt }
    if not present(main) or fheight + nh + 50pt > 250mm {
      set page(..geometry, columns: 1)
      if notes.len() > 0 and nh < 45mm { place(bottom, float: true, clearance: 6pt, first-notes()) }
      front()
      if nh >= 45mm { first-notes() }
      if present(main) { set page(..geometry, columns: 2); oni-run-in-headings(main, levels: (3,4,5)) }
    } else {
      place(top, scope: "parent", float: true, clearance: 7pt, block(width: 100%, front()))
      if notes.len() > 0 { place(bottom, float: true, clearance: 6pt, first-notes()) }
      oni-run-in-headings(main, levels: (3,4,5))
    }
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
    if present(content("appendix")) {
      render-appendix(content("appendix"),flow:x=>oni-run-in-headings(x,levels:(3,4,5)))
    }
    if not meta.is_blind and present(content("acknowledgements")) { heading(numbering: none)[致谢]; content("acknowledgements") }
    if present(content("bibliography")) {
      heading(level: 1)[参考文献]
      set par(justify: false)
      render-bib(content("bibliography"), size: 9pt, leading: 4pt, entry-spacing: 4pt)
    }
    if present(value("title_en")) or present(content("abstract-en")) or meta.keywords_en_list.len() > 0 {
      // Natural single-column continuation ensures English information stays after all references.
      if present(main) or present(content("bibliography")) { set page(..geometry, columns: 1) }
      english()
    }
  }
}
