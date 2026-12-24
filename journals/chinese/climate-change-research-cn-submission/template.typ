#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units-of(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let records = authors.map(units-of).flatten()
  let units = records.map(u => u.name).dedup()
  let names(en: false) = {
    let key = if en { "name_en" } else { "name" }
    authors.filter(a => has(a.at(key, default: ""))).map(a => {
      let numbers = units-of(a).map(u => str(units.position(n => n == u.name) + 1)).dedup()
      let suffix = if units.len() > 1 { numbers.join(",") } else { "" }
      if has(get("corresponding_name")) and a.name == get("corresponding_name") { suffix += "*" }
      [#a.at(key)#if has(suffix) { super(suffix) }]
    }).join(if en { [, ] } else { [，] })
  }
  let addresses(en: false) = units.enumerate().map(((i,n)) => {
    let rec = records.find(u => u.name == n and has(u.at("name_en", default: "")))
    let value = if en { if rec != none { rec.name_en } } else { n }
    if has(value) {
      [#if units.len() > 1 { [#(i + 1). ] }#value]
    }
  }).filter(has).join(if en { [; ] } else { [；] })
  let lead = if get("body_spacing") == "1.25" { 10.5pt * 0.25 } else { 5.25pt }
  let fn = counter(footnote)
  let star(_) = text("*")
  let circle(n) = if n <= 20 { numbering("①", n) } else { str(n) }
  let page-note(n, p) = context {
    let first = query(footnote).find(f => f.location().page() == p and f.numbering != star)
    circle(if first == none { n } else { calc.max(1, n - fn.at(first.location()).first() + 1) })
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  set footnote(numbering: n => context page-note(n, here().page()))
  set footnote.entry(separator: line(length: 35%, stroke: 0.4pt), clearance: 7pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt)
  let centered(c, sz: 10.5pt, en: false, bold: false) = if has(c) {
    block(width: 100%, below: lead, {
      set text(font: if en { latin-serif } else { zh-serif }, lang: if en { "en" } else { "zh" }, size: sz, weight: if bold { "bold" } else { "regular" })
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
      align(center, c)
    })
  }
  let info(label, c, en: false) = if has(c) {
    block(width: 100%, {
      set text(font: if en { latin-serif } else { zh-serif }, lang: if en { "en" } else { "zh" })
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
      [#strong(label)#c]
    })
  }
  let notes = (
    if named and has(get("funding")) { [基金项目：#get("funding")] },
    if named and has(get("first_author_bio")) { [第一作者简介：#get("first_author_bio")] },
    if named and has(get("corresponding_name")) and has(get("correspondence_en")) { [通信作者：#get("corresponding_name")；E-mail: #get("correspondence_en")] },
  ).filter(has)
  centered([#meta.title#if notes.len() > 0 { footnote(numbering: star, notes.join(linebreak())) }], sz: 18pt, bold: true)
  if notes.len() > 0 { fn.update(0) }
  centered(names(), sz: 12pt)
  let cn = addresses()
  if has(cn) { centered([（#cn）]) }
  info([摘要：], s("abstract"))
  if meta.keywords_list.len() > 0 { info([关键词：], meta.keywords_list.join("；")) }
  set heading(numbering: "1.1.1.1", supplement: [节])
  show heading: set text(font: zh-strong, weight: "bold", size: 10.5pt)
  show heading.where(level: 1): set text(size: 12pt)
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(above: lead, below: lead, sticky: true)
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  set figure(numbering: "1", gap: 5pt)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 9pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  set table(inset: (x: 4pt, y: 3pt), align: center + top)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  s("body")
  if has(s("appendix")) {
    heading(numbering: none)[附录]
    s("appendix")
  }
  if named { info([致谢：], s("acknowledgements")) }
  if has(s("bibliography")) or has(s("bib_manual")) {
    block(width: 100%, above: lead, below: lead, sticky: true, text(font: zh-strong, weight: "bold", size: 12pt)[参考文献])
    render-bib(s("bibliography"), size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt, hanging-indent: 18pt)
  }
  if has(get("title_en")) or has(s("abstract-en")) {
    v(lead)
    centered(get("title_en"), sz: 14pt, en: true, bold: true)
    centered(names(en: true), en: true)
    centered(addresses(en: true), en: true, sz: 9pt)
    info([Abstract: ], s("abstract-en"), en: true)
    if meta.keywords_en_list.len() > 0 { info([Keywords: ], meta.keywords_en_list.join("; "), en: true) }
  }
}
