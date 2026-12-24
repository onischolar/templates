#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let lead = 6pt
  let targets = slots.at("bib_entries", default: ()).filter(e => e.at("target", default: none) != none).map(e => label(e.target))
  show link: l => if l.dest in targets { l.body } else { l }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 12pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 24pt, all: true), leading: lead, spacing: lead, justify: true)
  let fc = counter(footnote)
  let circled(n, p) = context {
    let first = query(footnote).find(f => f.location().page() == p)
    let i = if first != none { calc.max(1, n - fc.at(first.location()).first() + 1) } else { n }
    if i <= 20 { str.from-unicode(9311 + i) }
    else if i <= 35 { str.from-unicode(12860 + i) }
    else if i <= 50 { str.from-unicode(12941 + i) }
    else { str(i) }
  }
  set footnote(numbering: n => context circled(n, here().page()))
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 6pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: true)
  let centered(x, size: 12pt, family: zh-serif, weight: "regular", en: false) = if has(x) {
    block(width: 100%, below: lead, {
      set text(font: family, size: size, weight: weight, lang: if en { "en" } else { "zh" })
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
      align(center, x)
    })
  }
  let info(label, x, en: false) = if has(x) {
    block(width: 100%, {
      set text(font: if en { latin-serif } else { zh-serif }, lang: if en { "en" } else { "zh" }, size: 11pt)
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
      [#strong(label)#x]
    })
  }
  centered(meta.title, size: 18pt, weight: "bold")
  if has(get("subtitle")) { centered(get("subtitle"), size: 14pt) }
  if authors.len() > 0 { centered(authors.map(a => a.name).join("　"), family: zh-kai) }
  info([摘要：], slot("abstract"))
  if meta.keywords_list.len() > 0 { info([关键词：], meta.keywords_list.join("；")) }
  if has(get("title_en")) or has(slot("abstract-en")) {
    centered(get("title_en"), size: 13pt, family: latin-serif, weight: "bold", en: true)
    info([Abstract: ], slot("abstract-en"), en: true)
    if meta.keywords_en_list.len() > 0 { info([Keywords: ], meta.keywords_en_list.join("; "), en: true) }
  }
  let hnum(..ns) = {
    let n = ns.pos()
    if n.len() == 1 { numbering("一、", n.last()) }
    else if n.len() == 2 { numbering("（一）", n.last()) }
    else if n.len() == 3 { numbering("1.", n.last()) }
    else { numbering("（1）", n.last()) }
  }
  set heading(numbering: hnum, supplement: [节])
  show heading: set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 1): set align(center)
  show quote.where(block: true): q => block(width: 100%, inset: (x: 24pt), {
    set text(font: zh-serif, size: 11pt)
    set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
    q.body
  })
  show: oni-figures
  set figure(numbering: "1", gap: 5pt)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 10.5pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set table(align: center + top, inset: (x: 3pt, y: 2pt))
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  slot("body")
  if has(slot("appendix")) {
    heading(numbering: none)[附录]
    slot("appendix")
  }
  if has(slot("bib_manual")) { footnote(slot("bib_manual")) }
  if not meta.is_blind {
    info([〖文章说明〗], get("article_note"))
    info([〖基金项目〗], get("funding"))
    if has(slot("acknowledgements")) { info([致谢：], slot("acknowledgements")) }
    if has(get("author_info")) {
      info([〖作者简介〗], get("author_info"))
    } else if authors.len() > 0 {
      let rows = authors.map(a => {
        let units = a.at("affiliation_list", default: ()).map(u => u.at("name", default: "")).filter(has)
        [#a.name#if units.len() > 0 { [，#units.join("；")] }]
      })
      info([〖作者简介〗], rows.join(linebreak()))
    }
    info([联系方式：], get("contact"))
  }
}
