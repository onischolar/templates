#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let kind = meta.at("article_kind", default: "research")
  let authors = if meta.is_blind { () } else { meta.authors }
  let units(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let all-units = authors.map(units).flatten()
  let names = all-units.map(u => u.name).dedup()
  let author-line(en: false) = {
    let key = if en { "name_en" } else { "name" }
    authors.filter(a => has(a.at(key, default: ""))).map(a => {
      let ids = units(a).map(u => names.position(x => x == u.name) + 1).dedup()
      [#a.at(key)#if names.len() > 1 and ids.len() > 0 { super(ids.map(str).join(",")) }]
    }).join(if en { [, ] } else { [　] })
  }
  let address-line(en: false) = {
    let lines = ()
    for (i, n) in names.enumerate() {
      let u = all-units.find(x => x.name == n and has(x.at("name_en", default: "")))
      let s = if en { if u != none { u.name_en } } else { n }
      if has(s) { lines.push([#if names.len() > 1 { super(str(i + 1)) }#s]) }
    }
    lines.join(if en { [; ] } else { [；] })
  }
  let contact = if not meta.is_blind {
    if has(get("correspondence")) { get("correspondence") }
    else {
      authors.filter(a => has(a.at("email", default: ""))).map(a => [#a.name：#a.email]).join([；])
    }
  } else { [] }
  let size = 10.5pt
  let lead = 5.25pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: center + bottom)
  set text(font: zh-serif, size: size, lang: "zh", top-edge: 1em, bottom-edge: 0pt, fill: black)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  set footnote(numbering: "1")
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 6pt, gap: 4pt)
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  let center-line(body, en: false, size: 10.5pt, italic: false, bold: false, font: auto) = if has(body) {
    block(width: 100%, {
      set text(font: if font != auto { font } else if en { latin-serif } else { zh-serif }, size: size, lang: if en { "en" } else { "zh" }, weight: if bold { "bold" } else { "regular" }, style: if italic { "italic" } else { "normal" })
      set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt, justify: false)
      align(center, body)
    })
  }
  let field(label, body, en: false) = if has(body) {
    block(width: 100%, {
      set text(font: if en { latin-serif } else { zh-serif }, lang: if en { "en" } else { "zh" })
      set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
      [#strong(label) #body]
    })
  }
  let label = if kind == "research" { "论著" }
    else if kind == "short" { "短篇论著" }
    else if kind == "review" { "综述" }
    else if kind == "case" { "病例报告" }
    else { get("other_kind") }
  if has(label) { block(width: 100%, align(right, strong[·#(label)·])) }
  let notes = if not meta.is_blind {
    (
      if has(get("funding")) { [基金项目：#get("funding")] },
      if has(contact) { [通信作者：#contact] },
      if has(get("author_bio")) { [第一作者简介：#get("author_bio")] },
    ).filter(has)
  } else { () }
  center-line([#meta.title#if notes.len() > 0 {
    footnote(numbering: n => [])[#notes.join(parbreak())]
    counter(footnote).update(0)
  }], size: 18pt, bold: true, font: zh-strong)
  center-line(author-line(), font: zh-kai)
  center-line(address-line(), size: 9pt)
  field([【摘要】], slot("abstract"))
  if meta.keywords_list.len() > 0 {
    field([【关键词】], meta.keywords_list.join("；"))
  }
  if has(get("title_en")) or has(slot("abstract-en")) {
    v(lead)
    center-line(get("title_en"), en: true, size: 12pt, bold: true)
    center-line(author-line(en: true), en: true, italic: true)
    let a = address-line(en: true)
    if has(a) { center-line([(#a)], en: true, italic: true, size: 9pt) }
    if not meta.is_blind and has(get("correspondence_en")) {
      center-line([Corresponding author: #get("correspondence_en")], en: true, italic: true, size: 9pt)
    }
    field([【Abstract】], slot("abstract-en"), en: true)
    if meta.keywords_en_list.len() > 0 {
      field([【Key words】], meta.keywords_en_list.join("; "), en: true)
    }
  }
  let heading-num(..ns) = {
    let n = ns.pos()
    let l = n.len()
    if kind == "review" or kind == "other" {
      if l == 1 { numbering("一、", n.last()) }
      else if l == 2 { numbering("1.", n.last()) }
      else { numbering("(1)", n.last()) }
    } else {
      if l == 1 { [] }
      else if l == 2 and kind != "short" { numbering("一、", n.last()) }
      else if l == 2 or (l == 3 and kind != "short") { numbering("1.", n.last()) }
      else { numbering("(1)", n.last()) }
    }
  }
  set heading(numbering: heading-num, supplement: [节])
  show heading: set text(font: zh-strong, size: size, weight: "bold")
  show heading: set block(above: lead, below: lead, sticky: true)
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading.where(level: 1): set align(if kind in ("review", "other") { left } else { center })
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  set figure(numbering: "1", gap: 3pt)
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
  if has(slot("body")) { slot("body") }
  if has(slot("appendix")) {
    heading(numbering: none)[附录]
    slot("appendix")
  }
  if not meta.is_blind and has(slot("acknowledgements")) {
    block(width: 100%, [（志谢：#slot("acknowledgements")）])
  }
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    block(width: 100%, above: lead, below: lead, sticky: true, align(center, strong[参考文献]))
    render-bib(slot("bibliography"), size: 9pt, leading: 5pt, entry-spacing: 5pt, hanging-indent: 18pt)
  }
}
