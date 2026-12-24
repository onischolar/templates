#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let all-units = authors.map(units).flatten()
  let names = all-units.map(u => u.name).dedup()
  let author-line(en: false) = {
    let key = if en { "name_en" } else { "name" }
    authors.filter(a => has(a.at(key, default: ""))).map(a => {
      let indexes = units(a).map(u => names.position(x => x == u.name) + 1).dedup()
      [#a.at(key)#if names.len() > 1 and indexes.len() > 0 { super(indexes.map(str).join(",")) }]
    }).join(if en { [, ] } else { [，] })
  }
  let addresses(en: false) = {
    let out = ()
    for (i, n) in names.enumerate() {
      let u = all-units.find(x => x.name == n and has(x.at("name_en", default: "")))
      let value = if en { if u != none { u.name_en } } else { n }
      if has(value) {
        out.push([#if names.len() > 1 { super(str(i + 1)) }#value])
      }
    }
    out.join(if en { [; ] } else { [；] })
  }
  let identity = if named {
    let x = (get("correspondence"), get("contact")).filter(has)
    let emails = authors.filter(a => has(a.at("email", default: ""))).map(a => [#a.name：#a.email])
    if x.len() > 0 { x.join([；]) } else { emails.join([；]) }
  } else { [] }
  let pitch = 15.6pt
  let lead = 5.1pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 20mm, numbering: "1", number-align: center + bottom)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  set footnote(numbering: "1")
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 6pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 8pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: true)
  let centered(body, size: 10.5pt, font: zh-serif, lang: "zh", weight: "regular", gap: 5pt) = if has(body) {
    block(width: 100%, below: gap, {
      set text(font: font, size: size, lang: lang, weight: weight)
      set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
      align(center, body)
    })
  }
  let field(label, body, size: 10.5pt, font: zh-serif, lang: "zh") = if has(body) {
    block(width: 100%, {
      set text(size: size, font: font, lang: lang)
      set par(first-line-indent: (amount: 21pt, all: true), leading: pitch - size, spacing: pitch - size, justify: true)
      [#text(weight: "bold", label)#body]
    })
  }
  if has(get("article_kind")) {
    block(width: 100%, align(right, text(font: zh-strong, size: 10.5pt)[·#get("article_kind")·]))
  }
  centered(meta.title, size: 20pt, gap: 9pt)
  if named and authors.len() > 0 {
    centered(author-line(), font: zh-kai)
    let a = addresses()
    if has(a) { centered([（#a）], size: 9pt, gap: 8pt) }
  }
  if has(identity) {
    footnote(numbering: n => [])[通信作者：#identity]
    counter(footnote).update(0)
  }
  field([摘要：], slot("abstract"))
  if meta.keywords_list.len() > 0 { field([关键词：], meta.keywords_list.join("；")) }
  if named { field([基金资助：], get("funding")) }
  if has(get("title_en")) or has(slot("abstract-en")) {
    v(8pt)
    centered(get("title_en"), size: 13pt, font: latin-serif, lang: "en", weight: "bold")
    let a = author-line(en: true)
    let u = addresses(en: true)
    if has(a) { centered(a, font: latin-serif, lang: "en") }
    if has(u) { centered([(#u)], font: latin-serif, lang: "en", size: 9pt) }
    field([Abstract: ], slot("abstract-en"), font: latin-serif, lang: "en")
    if meta.keywords_en_list.len() > 0 {
      field([Keywords: ], meta.keywords_en_list.join("; "), font: latin-serif, lang: "en")
    }
    if named { field([Funding: ], get("funding_en"), font: latin-serif, lang: "en") }
  }
  v(10pt)
  let hnum(..ns) = {
    let n = ns.pos()
    if n.len() == 1 { [] }
    else if n.len() == 2 { numbering("1.", n.last()) }
    else { numbering("1.1", ..n.slice(1)) }
  }
  set heading(numbering: hnum, supplement: [节])
  show heading: set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show heading.where(level: 1): set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 1): set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading.where(level: 2): it => [#counter(heading).display(hnum) #it.body　]
  show heading.where(level: 3): it => [#counter(heading).display(hnum) #it.body　]
  show heading.where(level: 4): it => [#counter(heading).display(hnum) #it.body　]
  show: oni-figures.with(layout: p => {
    let captions = { p.words; p.captions }
    if p.above {
      captions
      if p.kind == table { v(3pt) }
      p.body
    } else {
      p.body
      captions
    }
    if p.note != none {
      block(above: 0.35em, align(left, text(size: 0.85em, p.note)))
    }
    p.footnotes
  })
  set figure(numbering: "1", gap: 3pt)
  show figure: set block(above: 4pt, below: 4pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 9pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: center + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3.5pt, spacing: 3.5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  if has(slot("body")) { oni-run-in-headings(slot("body"), levels: (2, 3, 4)) }
  if has(slot("appendix")) {
    heading(numbering: none)[附录]
    oni-run-in-headings(slot("appendix"), levels: (2, 3, 4))
  }
  if named and has(slot("acknowledgements")) { field([致谢：], slot("acknowledgements")) }
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    block(width: 100%, above: 10pt, below: 5pt, sticky: true, align(center, text(font: zh-strong, weight: "bold")[参考文献]))
    render-bib(slot("bibliography"), size: 9pt, leading: 5pt, entry-spacing: 5pt, hanging-indent: 18pt)
  }
}
