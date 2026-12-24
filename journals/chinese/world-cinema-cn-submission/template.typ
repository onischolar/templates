#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let translated = g("article_kind") == "translation"
  let authors = if named { meta.authors } else { () }
  let records = authors.map(a => a.at("affiliation_list", default: ())).flatten()
  let units = records.map(u => u.name).filter(has).dedup()
  let english-units = records.map(u => u.at("name_en", default: "")).filter(has).dedup()
  let pitch = 18pt
  let lead = pitch - 12pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 27mm, numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 12pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 24pt, all: true), leading: lead, spacing: lead, justify: true)
  let row(value, size: 12pt, font: zh-serif, bold: false, en: false, gap: 6pt) = if has(value) {
    block(width: 100%, below: gap, {
      set text(font: font, size: size, lang: if en { "en" } else { "zh" }, weight: if bold { "bold" } else { "regular" })
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
      align(center, value)
    })
  }
  let info(label,value,en: false) = if has(value) {
    block(width: 100%, {
      set text(font: if en { latin-serif } else { zh-serif }, size: 10.5pt, lang: if en { "en" } else { "zh" })
      set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
      [#strong(label)#value]
    })
  }
  row(meta.title, size: 20pt, font: zh-strong, bold: true, gap: 10pt)
  if has(g("subtitle")) { row(g("subtitle"), size: 15pt, gap: 7pt) }
  if translated and has(g("original_author")) { row(g("original_author")) }
  if authors.len() > 0 {
    row([#authors.map(a => a.name).join("　")#if translated { [　译] }])
    if units.len() > 0 { row(units.join("；"), size: 10.5pt) }
  }
  if translated and has(g("original_source")) { info([原文出处：], g("original_source")) }
  info([摘要：], s("abstract"))
  if meta.keywords_list.len() > 0 { info([关键词：], meta.keywords_list.join("；")) }
  row(g("title_en"), size: 14pt, font: latin-serif, bold: true, en: true)
  if named {
    row(authors.map(a => a.at("name_en", default: "")).filter(has).join(", "), font: latin-serif, en: true, size: 10.5pt)
    if english-units.len() > 0 { row(english-units.join("; "), font: latin-serif, en: true, size: 10.5pt) }
  }
  info([Abstract: ], s("abstract-en"), en: true)
  if meta.keywords_en_list.len() > 0 { info([Keywords: ], meta.keywords_en_list.join("; "), en: true) }
  if named {
    if has(g("author_bio")) { info(if translated { [译者简介：] } else { [作者简介：] },g("author_bio")) }
    if has(g("contact")) { info([联系方式：], g("contact")) }
    if has(g("funding")) { info([基金项目：], g("funding")) }
  }
  let perpage(n) = context {
    let all = query(footnote)
    let note = all.at(n - 1, default: none)
    let i = if note == none { n } else { all.slice(0,n).filter(f => f.location().page() == note.location().page()).len() }
    numbering("①", calc.max(i,1))
  }
  set footnote(numbering: perpage)
  set footnote.entry(separator: line(length: 33%, stroke: 0.5pt), clearance: 8pt, gap: 3pt, indent: 0pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
  show quote.where(block: true): it => block(width: 100%, above: pitch, below: pitch, inset: (left: 24pt), {
    set text(font: zh-fangsong, size: 12pt)
    set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
    h(24pt)
    it.body
    if it.attribution != none { align(right, [— #it.attribution]) }
  })
  set heading(numbering: (..ns) => {
    let v = ns.pos()
    if v.len() == 1 { numbering("一、", v.last()) }
    else if v.len() == 2 { numbering("（一）", v.last()) }
    else if v.len() == 3 { numbering("1.", v.last()) }
    else { numbering("（1）", v.last()) }
  }, supplement: [节])
  show heading: set text(font: zh-strong, size: 12pt, weight: "regular")
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(above: lead, below: lead, sticky: true)
  show: oni-figures
  set figure(numbering: "1", gap: 6pt)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: center + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  s("body")
  if has(s("appendix")) { heading(numbering: none)[附录]; s("appendix") }
  if named { info([致谢：], s("acknowledgements")) }
  if has(s("bib_manual")) or has(s("bibliography")) {
    heading(numbering: none)[参考文献]
    render-bib(s("bibliography"), size: 10.5pt, leading: 5.25pt, entry-spacing: 5.25pt, hanging-indent: 21pt)
  }
}
