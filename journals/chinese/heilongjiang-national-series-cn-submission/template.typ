#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let filled(v) = v not in (none, "", [], [ ])
  let m(key) = meta.at(key, default: "")
  let slot(key) = slots.at(key, default: none)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units = authors.map(a => a.at("affiliation_list", default: ())).flatten()
  let distinct = units.map(x => x.name).filter(filled).dedup()
  let author(a, english: false) = {
    let alias = a.at("name_en", default: "")
    let display = if english and filled(alias) { alias } else { a.name }
    let ids = a.at("affiliation_list", default: ()).map(u => u.name).filter(u => u in distinct).dedup().map(u => str(distinct.position(v => v == u) + 1))
    [#display#if distinct.len() > 1 and ids.len() > 0 { super(ids.join(",")) }]
  }
  let organisations(english: false) = {
    let out = ()
    for (i, u) in distinct.enumerate() {
      let item = units.find(x => x.name == u and filled(x.at("name_en", default: "")))
      let val = if english { if item != none { item.name_en } else { none } } else { u }
      if filled(val) { out.push(if distinct.len() > 1 { [#(i + 1). #val] } else { val }) }
    }
    out
  }
  // A readable A4 reviewing manuscript. The 2026 printed notice prescribes
  // bibliographic/metadata elements but does not specify an exact page grid.
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: center + bottom)
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6pt, spacing: 6pt, justify: true)
  let row(c, size: 10.5pt, pitch: 16pt, font: zh-serif, bold: false, side: left, after: 4pt, sticky: false) = block(width: 100%, above: 0pt, below: after, sticky: sticky, {
    set text(font: font, size: size, weight: if bold { "bold" } else { "regular" })
    set par(first-line-indent: 0pt, leading: calc.max(0pt, pitch - size), spacing: calc.max(0pt, pitch - size), justify: side == left)
    align(side, c)
  })
  let foot-lines = ()
  if named {
    for (key, label) in (("funding", "基金项目"), ("author_bio", "作者简介"), ("author_contact", "通信地址")) {
      if filled(m(key)) { foot-lines.push([#strong[#label：]#m(key)]) }
    }
  }
  let note = foot-lines.join(linebreak())
  let has-note = foot-lines.len() > 0
  set footnote(numbering: n => numbering("①", calc.max(1, n - if has-note { 1 } else { 0 })))
  set footnote.entry(indent: 0pt, gap: 4pt, clearance: 8pt, separator: line(length: 35%, stroke: .5pt))
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)

  row(meta.title, size: 18pt, pitch: 25pt, font: zh-strong, side: center, after: 12pt, sticky: true)
  if has-note { footnote(numbering: _ => [], note) }
  if authors.len() > 0 { row(authors.map(a => author(a)).join(h(1em)), size: 12pt, pitch: 18pt, side: center, after: 5pt) }
  let org = organisations()
  if org.len() > 0 { row([（#org.join("；")）], side: center, after: 8pt) }
  if filled(slot("abstract")) { row([#strong[摘　要：]#slot("abstract")]) }
  if meta.keywords_list.len() > 0 { row([#strong[关键词：]#meta.keywords_list.join("；")]) }
  let codes = ()
  if filled(m("clc")) { codes.push([#strong[中图分类号：]#m("clc")]) }
  if filled(m("document_code")) { codes.push([#strong[文献标识码：]#m("document_code")]) }
  if codes.len() > 0 { row(codes.join(h(2em)), after: 10pt) }

  // Recent actual 2026 papers retain the humanities hierarchy 一、 / （一）.
  set heading(numbering: (..n) => {
    let a = n.pos()
    let v = a.last()
    if a.len() == 1 { numbering("一、", v) }
    else if a.len() == 2 { numbering("（一）", v) }
    else if a.len() == 3 { numbering("1.", v) }
    else { numbering("（1）", v) }
  })
  show heading: set text(font: zh-strong, size: 12pt)
  show heading.where(level: 1): set text(size: 14pt)
  show heading: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
  show heading: set block(above: 6pt, below: 6pt, sticky: true)
  set figure(numbering: "1")
  show figure: set block(above: 6pt, below: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.7em))
  show figure.caption: set text(font: zh-serif, size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5.5pt, spacing: 5.5pt, justify: false)
  show figure.caption: set align(center)
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  set math.equation(numbering: "(1)", number-align: end)
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))

  slot("body")
  if filled(slot("appendix")) {
    let appendix-content = slot("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if named and filled(slot("acknowledgements")) { heading(numbering: none)[致谢]; slot("acknowledgements") }
  if filled(slot("bibliography")) {
    heading(numbering: none)[参考文献]
    render-bib(slot("bibliography"), size: 10.5pt, leading: 5.5pt, entry-spacing: 5.5pt)
  }
  // The editors request an English counterpart to the title, abstract and keywords.
  if filled(m("title_en")) or filled(slot("abstract-en")) or meta.keywords_en_list.len() > 0 {
    v(12pt)
    if filled(m("title_en")) { row(m("title_en"), size: 14pt, pitch: 20pt, font: latin-serif, bold: true, side: center, after: 6pt, sticky: true) }
    if authors.len() > 0 { row(authors.map(a => author(a, english: true)).join(", "), size: 11pt, font: latin-serif, side: center, after: 4pt) }
    let en = organisations(english: true)
    if en.len() > 0 { row([( #en.join("; ") )], font: latin-serif, side: center, after: 6pt) }
    if filled(slot("abstract-en")) { row([#strong[Abstract: ]#slot("abstract-en")], font: latin-serif, pitch: 16pt) }
    if meta.keywords_en_list.len() > 0 { row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")], font: latin-serif, pitch: 16pt) }
  }
}
