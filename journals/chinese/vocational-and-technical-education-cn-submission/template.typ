#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let authors = if meta.is_blind { () } else { meta.authors }
  let affiliations = authors.map(a => a.at("affiliation_list", default: ())).flatten()
  let units = affiliations.map(u => u.name).filter(has).dedup()
  let english-units = affiliations.map(u => u.at("name_en", default: "")).filter(has).dedup()
  
  set footnote.entry(separator: line(length: 35%, stroke: 0.4pt), gap: 3pt, clearance: 8pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 28mm, y: 25mm), numbering: "1", number-align: center)
  set text(font: zh-serif, lang: "zh", size: 12pt, fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 24pt, all: true), leading: 8pt, spacing: 8pt, justify: true)
  let center-line(content, font: zh-serif, size: 12pt, weight: "regular", language: "zh", gap: 8pt, sticky: true) = if has(content) {
    block(width: 100%, below: gap, sticky: sticky, {
      set text(font: font, size: size, weight: weight, lang: language)
      set par(first-line-indent: 0pt, justify: false, leading: 0.35 * size, spacing: 0.35 * size)
      align(center, content)
    })
  }
  let line(label, content, font: zh-serif, size: 11pt, language: "zh", sticky: false) = if has(content) {
    block(width: 100%, below: 5pt, sticky: sticky, {
      set text(font: font, size: size, lang: language)
      set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: true)
      strong(label)
      h(0.5em)
      content
    })
  }
  center-line(meta.title, font: zh-strong, size: 20pt, weight: "bold", gap: 10pt)
  if has(get("subtitle")) { center-line([——#get("subtitle")], size: 15pt, gap: 10pt) }
  if authors.len() > 0 { center-line(authors.map(a => a.name).join([　]), size: 13pt, gap: 7pt) }
  if units.len() > 0 { center-line(units.join("；"), size: 10.5pt, gap: 10pt, sticky: false) }
  if has(slot("abstract")) { line([摘　要], slot("abstract"), font: zh-kai, sticky: meta.keywords_list.len() > 0) }
  if meta.keywords_list.len() > 0 { line([关键词], meta.keywords_list.join("；"), font: zh-kai) }
  if has(get("classification")) or has(get("document_code")) {
    block(width: 100%, below: 10pt, {
      set text(font: zh-serif, size: 10.5pt)
      set par(first-line-indent: 0pt, justify: false)
      if has(get("classification")) { [*中图分类号* #get("classification")] }
      if has(get("classification")) and has(get("document_code")) { h(1em) }
      if has(get("document_code")) { [*文献标识码* #get("document_code")] }
    })
  }
  set heading(numbering: (..n) => {
    let h = n.pos()
    if h.len() == 1 { numbering("一、", h.last()) }
    else if h.len() == 2 { numbering("（一）", h.last()) }
    else if h.len() == 3 { numbering("1.", h.last()) }
    else { numbering("（1）", h.last()) }
  }, supplement: [节])
  show heading: set par(first-line-indent: 24pt, leading: 8pt, spacing: 8pt, justify: false)
  show heading: set block(above: 12pt, below: 8pt, sticky: true)
  show heading.where(level: 1): set text(font: zh-strong, size: 14pt, weight: "bold")
  show heading.where(level: 2): set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading.where(level: 3): set text(font: zh-serif, size: 12pt, weight: "bold")
  show heading.where(level: 4): set text(font: zh-serif, size: 12pt, weight: "regular")
  show: oni-figures
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: 8pt, below: 8pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: left + top, inset: (x: 3pt, y: 2pt))
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  slot("body")
  if has(slot("appendix")) {
    let app-label = [附录]
    let app = slot("appendix")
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
  if authors.len() > 0 and has(slot("acknowledgements")) {
    heading(numbering: none)[致谢]
    slot("acknowledgements")
  }
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    heading(numbering: none)[参考文献]
    render-bib(slot("bibliography"), size: 10.5pt, leading: 5pt, entry-spacing: 5pt, hanging-indent: 2em)
  }
  if has(meta.at("title_en", default: "")) or has(slot("abstract-en")) {
    v(12pt)
    center-line(meta.at("title_en", default: ""), font: latin-serif, size: 14pt, language: "en", weight: "bold", gap: 7pt)
    let names = authors.map(a => a.at("name_en", default: "")).filter(has)
    if names.len() > 0 { center-line(names.join(", "), font: latin-serif, size: 12pt, language: "en", gap: 7pt) }
    if has(slot("abstract-en")) { line([Abstract], slot("abstract-en"), font: latin-serif, language: "en", sticky: meta.keywords_en_list.len() > 0) }
    if meta.keywords_en_list.len() > 0 { line([Key words], meta.keywords_en_list.join("; "), font: latin-serif, language: "en") }
    if authors.len() > 0 {
      if has(get("author_bio_en")) { line([Author], get("author_bio_en"), font: latin-serif, language: "en") }
      else if english-units.len() > 0 { line([Author], english-units.join("; "), font: latin-serif, language: "en") }
    }
  }
  if authors.len() > 0 {
    line([作者简介], get("author_bio"))
    line([基金项目], get("funding"))
    line([联系方式], get("contact"))
  }
}
