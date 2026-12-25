#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let english = meta.lang_code.starts-with("en")
  let signed = not meta.is_blind
  let authors = if signed { meta.authors } else { () }
  let face = if english { latin-serif } else { zh-serif }
  show: oni-academic-defaults.with(continued: (i, last) => if i > 0 { block({ [#if english { [(Continued)] } else { [（續）] }]; v(4pt) }) }, repeat-caption: true)
  show: oni-figures
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (top: 30mm, bottom: 20mm, left: 30mm, right: 25mm), numbering: none)
  set text(font: face, size: 12pt, lang: if english { "en" } else { "zh" }, region: if english { "US" } else { "TW" }, top-edge: 12pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6pt, spacing: 12pt, justify: true)
  let row(c, font: none, size: 12pt, weight: "regular", pos: left, above: 6pt, below: 6pt, sticky: false) = if has(c) {
    block(width: 100%, above: above, below: below, sticky: sticky, {
      set text(font: font) if font != none
      set text(size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: calc.max(18pt - size, 3pt), spacing: 12pt, justify: pos == left)
      align(pos, c)
    })
  }
  let title-row(c, en: false) = if has(c) {
    if en { row(c, font: latin-serif, size: 18pt, weight: "bold", pos: center, below: 12pt, sticky: true) }
    else { oni-passage("zh-TW", row(c, size: 18pt, weight: "bold", pos: center, below: 12pt, sticky: true)) }
  }
  let abstract-row(c, keys, en: false) = {
    let content = {
      if has(c) {
        row(if en { [#strong[Abstract]] } else { [#strong[摘要]] }, font: if en { latin-serif } else { none }, pos: center, sticky: true)
        row(c, font: if en { latin-serif } else { none })
      }
      if has(keys) { row([#strong[#if en { [Keywords: ] } else { [關鍵詞：] }]#keys], font: if en { latin-serif } else { none }) }
    }
    if en { content } else { oni-passage("zh-TW", content) }
  }
  let use-cover = signed and (authors.len() > 0 or has(m("contact")) or has(m("funding")) or has(s("acknowledgements")) or m("data_access") in ("yes", "no"))
  if use-cover {
    title-row(meta.title, en: english)
    for a in authors {
      let name = if english and has(a.at("name_en", default: "")) { a.name_en } else { a.name }
      let units = a.at("affiliation_list", default: ()).map(u => if english and has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has)
      row(name, size: 13pt, weight: "bold", pos: left, sticky: true)
      if units.len() > 0 { row(units.join(if english { "; " } else { "；" })) }
      if has(a.at("email", default: "")) { row(a.email) }
    }
    if has(m("contact")) { row([#strong[#if english { [Contact details: ] } else { [聯絡資料：] }]#m("contact")]) }
    if has(m("funding")) { row([#strong[#if english { [Funding: ] } else { [研究資助：] }]#m("funding")]) }
    if has(s("acknowledgements")) { row([#strong[#if english { [Acknowledgments: ] } else { [感謝詞：] }]#s("acknowledgements")]) }
    if m("data_access") in ("yes", "no") {
      let choice = m("data_access") == "yes"
      row([#strong[#if english { [Willing to share data: ] } else { [資料提供意願：] }]#if english { if choice { [Yes] } else { [No] } } else { if choice { [願意] } else { [不願意] } }])
    }
    pagebreak(weak: true)
  }
  set page(numbering: "1", number-align: bottom + center)
  counter(page).update(1)
  title-row(meta.title, en: english)
  let keys = meta.keywords_list.join(if english { "; " } else { "、" })
  abstract-row(s("abstract"), keys, en: english)
  if english {
    if has(m("chinese_title")) or has(m("chinese_abstract")) or has(m("chinese_keywords")) {
      title-row(m("chinese_title"))
      abstract-row(m("chinese_abstract"), m("chinese_keywords"))
    }
  } else {
    if has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len() > 0 {
      title-row(m("title_en"), en: true)
      abstract-row(s("abstract-en"), meta.keywords_en_list.join("; "), en: true)
    }
  }
  set footnote(numbering: "1")
  set footnote.entry(separator: line(length: 40mm, stroke: .5pt), gap: 4pt, clearance: 8pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  set heading(numbering: "1.1")
  show heading: set text(font: if english { latin-serif } else { zh-strong }, size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(width: 100%, above: 12pt, below: 12pt, sticky: true)
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: 12pt, below: 12pt)
  show figure.where(kind: image): set figure(supplement: if english { [Figure] } else { [圖] })
  show figure.where(kind: table): set figure(supplement: if english { [Table] } else { [表] })
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [: ])
  show figure.caption: c => block(width: 100%, sticky: c.position == top, {
    set text(size: 12pt)
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
    align(center, c)
    if c.position == top { v(4pt) }
  })
  set table(align: center + top)
  show table.cell: set text(size: 12pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
  set math.equation(numbering: "(1)", supplement: if english { [Equation] } else { [式] })
  if has(s("body")) { s("body") }
  if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering: (..v) => {
      let n = v.pos()
      if n.len() == 1 { [#if english { [Appendix] } else { [附錄] } #numbering("A", n.first())] } else { numbering("A.1", ..n) }
    })
    s("appendix")
  }
  if has(s("notes")) { s("notes") }
  if has(s("bibliography")) {
    row(if english { [References] } else { [參考文獻] }, weight: "bold", pos: left, sticky: true)
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 12pt)
    s("bibliography")
  }
}
