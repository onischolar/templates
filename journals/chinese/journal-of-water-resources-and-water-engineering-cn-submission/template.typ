#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let present(v) = v not in (none, "", [], [ ])
  let field(k) = meta.at(k, default: "")
  let part(k) = slots.at(k, default: none)
  let anonymous = meta.is_blind
  let writers = if anonymous { () } else { meta.authors }
  set document(title: meta.title, author: writers.map(a => a.name))
  // The published instructions specify the content and reference order,
  // not manuscript page geometry. Use a readable A4 single-column draft.
  set page(paper: "a4", margin: (x: 25mm, y: 25mm), numbering: "1", number-align: center + bottom)
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6pt, spacing: 6pt, justify: true)
  let paragraph(c, family: zh-serif, size: 12pt, align-to: left, bold: false, below: 6pt, sticky: false) = block(width: 100%, above: 0pt, below: below, sticky: sticky, {
    set text(font: family, size: size, weight: if bold { "bold" } else { "regular" })
    set par(first-line-indent: 0pt, leading: size * .5, spacing: size * .5, justify: align-to == left)
    align(align-to, c)
  })
  let memberships = writers.map(w => w.at("affiliation_list", default: ())).flatten()
  let names = memberships.map(x => x.name).filter(present).dedup()
  let byline(english: false) = writers.map(w => {
    let value = w.at("name_en", default: "")
    let units = w.at("affiliation_list", default: ()).map(u => u.name).filter(n => n in names).dedup()
    let indices = units.map(n => str(names.position(x => x == n) + 1))
    if english and present(value) { value } else { w.name }
    if names.len() > 1 and indices.len() > 0 { super(indices.join(",")) }
  }).join(if english { ", " } else { "，" })
  let address(english: false) = {
    let listing = ()
    for (index, n) in names.enumerate() {
      let record = memberships.find(u => u.name == n and present(u.at("name_en", default: "")))
      let printed = if english { if record != none { record.name_en } else { none } } else { n }
      if present(printed) { listing.push(if names.len() > 1 { [#(index + 1). #printed] } else { printed }) }
    }
    listing.join(if english { "; " } else { "；" })
  }
  let notes = ()
  if not anonymous {
    for (key, label) in (("funding", "基金项目"), ("author_bio", "作者简介"), ("corresponding_info", "通信作者"), ("contact_address", "通信地址")) {
      if present(field(key)) { notes.push([#strong[#label：]#field(key)]) }
    }
  }
  let has-notes = notes.len() > 0
  set footnote(numbering: n => str(calc.max(1, n - if has-notes { 1 } else { 0 })))
  set footnote.entry(indent: 0pt, gap: 4pt, clearance: 9pt, separator: line(length: 35%, stroke: .45pt))
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
  paragraph(meta.title, family: zh-strong, size: 18pt, align-to: center, below: 10pt, sticky: true)
  if has-notes { footnote(numbering: _ => [], notes.join(linebreak())) }
  if writers.len() > 0 { paragraph(byline(), size: 12pt, align-to: center, below: 4pt) }
  let chinese-units = address()
  if present(chinese-units) { paragraph([（#chinese-units）], size: 10.5pt, align-to: center, below: 8pt) }
  if present(part("abstract")) { paragraph([#strong[摘　要：]#part("abstract")], size: 10.5pt) }
  if meta.keywords_list.len() > 0 { paragraph([#strong[关键词：]#meta.keywords_list.join("；")], size: 10.5pt) }
  if present(field("clc")) { paragraph([#strong[中图分类号：]#field("clc")], size: 10.5pt) }
  if present(field("title_en")) {
    paragraph(field("title_en"), family: latin-serif, size: 14pt, align-to: center, bold: true, below: 7pt, sticky: true)
    if writers.len() > 0 { paragraph(byline(english: true), family: latin-serif, size: 11pt, align-to: center, below: 4pt) }
    let english-units = address(english: true)
    if present(english-units) { paragraph([(#english-units)], family: latin-serif, size: 10.5pt, align-to: center, below: 8pt) }
  }
  if present(part("abstract-en")) { paragraph([#strong[Abstract: ]#part("abstract-en")], family: latin-serif, size: 10.5pt) }
  if meta.keywords_en_list.len() > 0 { paragraph([#strong[Key words: ]#meta.keywords_en_list.join("; ")], family: latin-serif, size: 10.5pt, below: 10pt) }
  set heading(numbering: "1.1.1")
  show heading: set text(font: zh-strong, size: 12pt)
  show heading.where(level: 1): set text(size: 14pt)
  show heading: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
  show heading.where(level: 1): set par(leading: 4pt)
  show heading: set block(above: 6pt, below: 6pt, sticky: true)
  set figure(numbering: "1")
  show figure: set block(above: 8pt, below: 8pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(1em))
  show figure.caption: set text(font: zh-serif, size: 10.5pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt, justify: false)
  show figure.caption: set align(center)
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt, justify: false)
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  // Ordinary native tables keep the engine's repeating three-line table header.
  set math.equation(numbering: "(1)", number-align: end)
  show math.equation.where(block: true): set block(above: 6pt, below: 6pt)
  part("body")
  if present(part("appendix")) {
    let app-label = [附录]
    let app = part("appendix")
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }
    let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(numbering: app-item-number)
    show figure.where(kind: table): set figure(numbering: app-item-number)
    show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    app
  }
  if not anonymous and present(part("acknowledgements")) {
    heading(numbering: none)[致谢]
    part("acknowledgements")
  }
  if present(part("bibliography")) {
    heading(numbering: none)[参考文献]
    render-bib(part("bibliography"), size: 10.5pt, leading: 5.25pt, entry-spacing: 5.25pt)
  }
}
