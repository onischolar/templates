#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let all-units = authors.map(units).flatten()
  let addresses = all-units.map(u => u.name).dedup()
  let en-name(a) = {
    let n = a.at("name_en", default: "")
    let p = n.split(" ").filter(has)
    if p.len() > 1 { [#upper(p.first()) #p.slice(1).join(" ")] } else { n }
  }
  let author-line(en: false) = authors.filter(a => has(a.at(if en { "name_en" } else { "name" }, default: ""))).map(a => {
    let corr = if a.at("corresponding", default: false) { "*" } else { "" }
    let ids = units(a).map(u => addresses.position(x => x == u.name) + 1).dedup()
    let marks = ids.map(str).join(",") + corr
    [#if en { en-name(a) } else { a.name }#if has(marks) { super(marks) }]
  }).join(if en { [, ] } else { [，] })
  let addrs(en: false) = {
    let out = ()
    for (i, name) in addresses.enumerate() {
      let e = if en { all-units.find(u => u.name == name and has(u.at("name_en", default: ""))) } else { none }
      let val = if en { if e != none { e.name_en } else { "" } } else { name }
      if has(val) { out.push([#(i + 1). #val]) }
    }
    out.join(if en { [; ] } else { [；] })
  }
  let corrs = authors.filter(a => a.at("corresponding", default: false)).map(a => {
    [#a.name#if has(a.at("email", default: "")) { [，#a.email] }]
  })
  let first-note = if named {
    let lines = ()
    let dates = (
      if has(get("received_date")) { [收稿日期：#get("received_date")] },
      if has(get("revised_date")) { [修订日期：#get("revised_date")] },
    ).filter(has)
    if dates.len() > 0 { lines.push(dates.join([；])) }
    let dates-en = (
      if has(get("received_date")) { [Received: #get("received_date")] },
      if has(get("revised_date")) { [Revised: #get("revised_date")] },
    ).filter(has)
    if dates-en.len() > 0 { lines.push(dates-en.join([; ])) }
    if has(get("funding")) { lines.push([基金项目：#get("funding")]) }
    if has(get("funding_en")) { lines.push([Fund: #get("funding_en")]) }
    if has(get("author_bio_en")) { lines.push([Biography: #get("author_bio_en")]) }
    if has(get("author_bio")) { lines.push([作者简介：#get("author_bio")]) }
    if has(get("correspondence")) { lines.push([通信作者（Corresponding author）：#get("correspondence")]) }
    else if corrs.len() > 0 { lines.push([通信作者（Corresponding author）：#corrs.join([；])]) }
    lines.join(linebreak())
  } else { [] }
  let foot-counter = counter(footnote)
  let unmarked(_) = []
  set footnote(numbering: "1")
  set footnote.entry(separator: line(length: 30%, stroke: 0.4pt), gap: 1.5pt, clearance: 5pt)
  show footnote.entry: set text(font: zh-serif, size: 7.5pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2.5pt, spacing: 2.5pt, justify: false)
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 15mm, y: 15mm), numbering: "1", number-align: center + bottom)
  set text(font: zh-serif, size: 9pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  let lead = 15.6pt - 9pt
  set par(first-line-indent: (amount: 18pt, all: true), leading: lead, spacing: lead, justify: true)
  let center-row(body, font: zh-serif, size: 10.5pt, lang: "zh", gap: 5pt, weight: "regular") = if has(body) {
    block(width: 100%, below: gap, sticky: true, {
      set text(font: font, size: size, lang: lang, weight: weight)
      set par(first-line-indent: 0pt, leading: calc.max(2pt, 15.6pt - size), spacing: calc.max(2pt, 15.6pt - size), justify: false)
      align(center, body)
    })
  }
  center-row([#meta.title#if has(first-note) { footnote(numbering: unmarked, first-note) }], font: zh-strong, size: 16pt, weight: "bold", gap: 6pt)
  if has(first-note) { foot-counter.update(0) }
  let abstract-item(label, body, lang: "zh") = if has(body) {
    block(width: 100%, {
      set text(font: if lang == "zh" { zh-serif } else { latin-serif }, size: 9pt, lang: lang)
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
      [#text(font: if lang == "zh" { zh-strong } else { latin-sans }, weight: "bold", label)#body]
    })
  }
  if authors.len() > 0 {
    center-row(author-line())
    let u = addrs()
    if has(u) { center-row([(#u)]) }
  }
  abstract-item([摘　要：], slot("abstract"))
  if meta.keywords_list.len() > 0 { abstract-item([关键词：], meta.keywords_list.join("；")) }
  let front-codes = (
    if has(get("classification")) { [#text(font: zh-strong, weight: "bold")[中图分类号：]#get("classification")] },
    if has(get("document_code")) { [#text(font: zh-strong, weight: "bold")[文献标识码：]#get("document_code")] },
  ).filter(has)
  if front-codes.len() > 0 {
    block(width: 100%, {
      set par(first-line-indent: 0pt, justify: false)
      front-codes.join([　　])
    })
  }
  if has(meta.at("title_en", default: "")) or has(slot("abstract-en")) {
    v(7pt)
    center-row(meta.at("title_en", default: ""), font: latin-serif, size: 12pt, lang: "en")
    let aa = author-line(en: true)
    if has(aa) {
      center-row(aa, font: latin-serif, lang: "en")
      let uu = addrs(en: true)
      if has(uu) { center-row([(#uu)], font: latin-serif, lang: "en") }
    }
    abstract-item([ABSTRACT: ], slot("abstract-en"), lang: "en")
    if meta.keywords_en_list.len() > 0 { abstract-item([KEY WORDS: ], meta.keywords_en_list.join("; "), lang: "en") }
  }
  set heading(numbering: "1.1", supplement: [节])
  show heading: set text(font: zh-strong, size: 9pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 1): set text(size: 10.5pt)
  show: oni-figures.with(translated: (image: [Fig.], table: [Tab.]))
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: 5pt, below: 5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 9pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 3.6pt, spacing: 3.6pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: center + top, inset: (x: 3pt, y: 2pt))
  show table.cell: set text(font: latin-serif.slice(0, 3) + zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3.6pt, spacing: 3.6pt, justify: false)
  set math.equation(numbering: "（1）", supplement: [式], number-align: right)
  slot("body")
  let render-appendix(doc) = {
    counter(heading).update(0)
    set heading(supplement: [附录], numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      content
    }
    if cuts.len() == 0 {
      heading(numbering: none)[附录 A]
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
  if has(slot("appendix")) { render-appendix(slot("appendix")) }
  if named and has(slot("acknowledgements")) {
    heading(numbering: none)[致谢]
    slot("acknowledgements")
  }
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    block(width: 100%, above: 9pt, below: 5pt, sticky: true, text(font: zh-strong, size: 10.5pt, weight: "bold")[参考文献：])
    render-bib(slot("bibliography"), size: 9pt, leading: 3.5pt, entry-spacing: 3.5pt, hanging-indent: 18pt)
  }
}
