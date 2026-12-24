#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let size = 11pt
  let lead = 5.5pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: center + bottom)
  set text(font: zh-serif, size: size, lang: "zh", top-edge: 1em, bottom-edge: 0pt, fill: black)
  set par(first-line-indent: (amount: 22pt, all: true), leading: lead, spacing: lead, justify: true)
  let center-row(body, size: 11pt, family: zh-serif, lang: "zh", weight: "regular") = if has(body) {
    block(width: 100%, below: lead, {
      set text(font: family, size: size, lang: lang, weight: weight)
      set par(first-line-indent: 0pt, leading: 5.5pt, spacing: 5.5pt, justify: false)
      align(center, body)
    })
  }
  let para-field(label, content, en: false) = if has(content) {
    block(width: 100%, {
      set text(font: if en { latin-serif } else { zh-serif }, lang: if en { "en" } else { "zh" })
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
      [#strong(label)#content]
    })
  }
  if has(get("article_kind")) { block(width: 100%, align(right, get("article_kind"))) }
  center-row(meta.title, size: 18pt, family: zh-strong, weight: "bold")
  if authors.len() > 0 {
    center-row(authors.map(a => a.name).join("　"))
  }
  if has(get("subtitle")) { center-row(get("subtitle"), size: 13pt, family: zh-kai) }
  para-field([摘要：], slot("abstract"))
  if meta.keywords_list.len() > 0 { para-field([关键词：], meta.keywords_list.join("；")) }
  if has(get("title_en")) or has(slot("abstract-en")) {
    center-row(get("title_en"), size: 13pt, family: latin-serif, lang: "en", weight: "bold")
    let en-names = authors.filter(a => has(a.at("name_en", default: ""))).map(a => a.name_en)
    if en-names.len() > 0 { center-row(en-names.join(", "), family: latin-serif, lang: "en") }
    para-field([Abstract: ], slot("abstract-en"), en: true)
    if meta.keywords_en_list.len() > 0 {
      para-field([Keywords: ], meta.keywords_en_list.join("; "), en: true)
    }
  }
  let h-number(..ns) = {
    let n = ns.pos()
    if n.len() == 1 { numbering("一、", n.last()) }
    else if n.len() == 2 { numbering("（一）", n.last()) }
    else if n.len() == 3 { numbering("1.", n.last()) }
    else { numbering("(1)", n.last()) }
  }
  set heading(numbering: h-number, supplement: [节])
  show heading: set text(font: zh-strong, size: size, weight: "bold")
  let block-level = selector(heading.where(level: 1)).or(heading.where(level: 3), heading.where(level: 4))
  show block-level: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show block-level: set block(above: lead, below: lead, sticky: true, inset: (left: 22pt))
  show heading.where(level: 2): it => strong[#counter(heading).display(h-number)#(it.body)。 ]
  set footnote(numbering: "①")
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  show: oni-figures
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 9pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: center + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  if has(slot("body")) { oni-run-in-headings(slot("body"), levels: (2,)) }
  if has(slot("appendix")) {
    heading(numbering: none)[附录]
    oni-run-in-headings(slot("appendix"), levels: (2,))
  }
  if not meta.is_blind and has(slot("acknowledgements")) { para-field([致谢：], slot("acknowledgements")) }
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    block(width: 100%, above: lead, below: 4pt, sticky: true, strong[参考文献])
    render-bib(slot("bibliography"), size: 10pt, leading: 5pt, entry-spacing: 5pt, hanging-indent: 20pt)
  }
  if not meta.is_blind {
    let author-details = authors.map(a => {
      let u = a.at("affiliation_list", default: ()).filter(x => has(x.name)).map(x => x.name).dedup()
      if u.len() > 0 { [#a.name：#u.join("；")] }
    }).filter(has)
    let last-note = (
      if author-details.len() > 0 { [作者单位：#author-details.join("；")] },
      if has(get("author_bio")) { [#get("author_bio")] },
      if has(get("funding")) { [基金项目：#get("funding")] },
      if has(get("correspondence")) { [通信作者：#get("correspondence")] },
      if has(get("phone")) { [联系电话：#get("phone")] },
    ).filter(has)
    let mail = authors.filter(a => has(a.at("email", default: ""))).map(a => [#a.name：#a.email]).join([；])
    if has(mail) { last-note.push([邮箱：#mail]) }
    if last-note.len() > 0 {
      block(width: 100%, above: lead, {
        set text(size: 10pt)
        set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
        align(right, [（#last-note.join("。")。）])
      })
    }
  }
}
