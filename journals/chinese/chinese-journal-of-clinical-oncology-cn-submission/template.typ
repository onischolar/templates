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
  let unit-names = all-units.map(u => u.name).dedup()
  let circ(n) = if n <= 20 { str.from-unicode(9311 + n) } else if n <= 35 { str.from-unicode(12860 + n) } else if n <= 50 { str.from-unicode(12941 + n) } else { str(n) }
  let author-line(en: false) = {
    let key = if en { "name_en" } else { "name" }
    authors.filter(a => has(a.at(key, default: ""))).map(a => {
      let nums = units(a).map(u => unit-names.position(x => x == u.name) + 1).dedup()
      let mark = nums.map(i => if en { str(i) } else { circ(i) }).join(if en { "," } else { "" })
      [#a.at(key)#if mark != "" { super(mark) }]
    }).join(if en { [, ] } else { [　] })
  }
  let addresses(en: false) = {
    let out = ()
    for (i, name) in unit-names.enumerate() {
      let u = if en { all-units.find(a => a.name == name and has(a.at("name_en", default: ""))) } else { none }
      let txt = if en { if u != none { u.name_en } else { "" } } else { name }
      if has(txt) { out.push([#if en { super(str(i + 1)) } else { circ(i + 1) } #txt]) }
    }
    out.join(if en { [; ] } else { [；] })
  }
  let named-corresponding = authors.filter(a => a.at("corresponding", default: false) and has(a.at("email", default: "")))
  let corr = if not has(get("correspondence")) { named-corresponding.map(a => [#a.name，#a.email]).join([；]) } else { get("correspondence") }
  let corr-en = if not has(get("correspondence_en")) { named-corresponding.filter(a => has(a.at("name_en", default: ""))).map(a => [#a.name_en; E-mail: #a.email]).join([; ]) } else { get("correspondence_en") }
  let first-contact = if has(get("first_author_contact")) { get("first_author_contact") }
    else if authors.len() > 0 and has(authors.first().at("email", default: "")) { [#authors.first().name，#authors.first().email] } else { none }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: center + bottom)
  set text(font: zh-serif, size: 12pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 24pt, all: true), leading: 6pt, spacing: 6pt, justify: true)
  let row(body, font: zh-serif, size: 12pt, weight: "regular", language: "zh", gap: 6pt, sticky: false, justify: false) = if has(body) {
    block(width: 100%, below: gap, sticky: sticky, {
      set text(font: font, size: size, lang: language, weight: weight)
      set par(first-line-indent: 0pt, leading: 0.5 * size, spacing: 0.5 * size, justify: justify)
      body
    })
  }
  let field(label, value, font: zh-serif, size: 12pt, language: "zh") = if has(value) {
    row([#strong(label) #value], font: font, size: size, language: language, gap: 7pt)
  }
  if named and (authors.len() > 0 or ("first_author_contact", "correspondence", "correspondence_en", "contributions", "innovation", "funding", "funding_en").any(k => has(get(k)))) {
    row([标题页], weight: "bold", size: 14pt, sticky: true)
    field([文章题名：], meta.title)
    if authors.len() > 0 { field([作者：], author-line()) }
    if unit-names.len() > 0 { field([作者单位：], addresses()) }
    field([第一作者联系方式：], first-contact)
    field([通信作者：], corr)
    field([作者贡献：], get("contributions"))
    field([创新性介绍：], get("innovation"))
    field([基金项目：], get("funding"))
    if has(get("funding_en")) { field([Funding:], get("funding_en"), font: latin-serif, size: 10.5pt, language: "en") }
    pagebreak()
  }
  let notes = if named {
    (
      if unit-names.len() > 0 { [作者单位：#addresses()] } else { none },
      if has(get("funding")) { [*基金项目：* #get("funding")] } else { none },
      if has(corr) { [通信作者：#corr] } else { none },
    ).filter(has)
  } else { () }
  set footnote.entry(separator: line(length: 40%, stroke: 0.4pt), gap: 3pt, clearance: 7pt)
  show footnote.entry: set text(font: zh-serif, size: 10.5pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt)
  row([#meta.title#if notes.len() > 0 { footnote(numbering: _ => if has(get("funding")) { text("*") } else { [] }, notes.join(linebreak())) }], font: zh-serif, size: 12pt, weight: "bold", gap: 9pt, sticky: true)
  if notes.len() > 0 { counter(footnote).update(0) }
  if authors.len() > 0 { row(author-line(), size: 12pt, sticky: true) }
  if not named { field([创新性介绍：], get("innovation")) }
  if has(slot("abstract")) { row([*摘要*　#slot("abstract")], justify: true, sticky: meta.keywords_list.len() > 0) }
  if meta.keywords_list.len() > 0 { field([关键词], meta.keywords_list.join("　")) }
  if has(meta.at("title_en", default: "")) or has(slot("abstract-en")) {
    v(5pt)
    row(meta.at("title_en", default: ""), font: latin-serif, size: 10.5pt, weight: "bold", language: "en", sticky: true)
    if named {
      if authors.len() > 0 { row(author-line(en: true), font: latin-serif, size: 10.5pt, language: "en", sticky: true) }
      field([Correspondence to:], corr-en, font: latin-serif, size: 10.5pt, language: "en")
      row(addresses(en: true), font: latin-serif, size: 10.5pt, language: "en")
      field([Funding:], get("funding_en"), font: latin-serif, size: 10.5pt, language: "en")
    }
    if has(slot("abstract-en")) { row([*Abstract*　#slot("abstract-en")], font: latin-serif, size: 10.5pt, language: "en", justify: true, sticky: meta.keywords_en_list.len() > 0) }
    if meta.keywords_en_list.len() > 0 { field([Keywords:], meta.keywords_en_list.join(", "), font: latin-serif, size: 10.5pt, language: "en") }
  }
  if has(slot("abstract")) or has(slot("abstract-en")) { v(6pt) }
  set heading(numbering: "1.1.1", supplement: [节])
  show heading: set text(font: zh-serif, size: 12pt, weight: "bold")
  show heading.where(level: 1): set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt)
  show heading.where(level: 1): set block(above: 6pt, below: 6pt, sticky: true)
  show heading.where(level: 2): set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt)
  show heading.where(level: 2): set block(above: 6pt, below: 6pt, sticky: true)
  show heading.where(level: 3): h => context [#if h.numbering != none { [#numbering(h.numbering, ..counter(heading).get())　] }#h.body　]
  show heading.where(level: 4): set block(above: 6pt, below: 6pt, sticky: true)
  show: oni-figures
  set figure(numbering: "1", gap: 6pt)
  show figure: set block(above: 6pt, below: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt, justify: false)
  show figure.caption: set align(left)
  show figure.caption.where(position: top): set block(sticky: true)
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt, justify: false)
  set table(align: left + top, inset: (x: 3pt, y: 2pt))
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  {
    show heading.where(level: 1, numbering: "1.1.1"): h => if h.body in ([引言], [Introduction]) {
      heading(level: 1, numbering: none, h.body)
      counter(heading).update(0)
    } else { h }
    oni-run-in-headings(slot("body"), levels: (3,))
  }
  let render-appendix(doc, lab: "附录", formula-label: [式], flow: x => x, heading-style: none) = {
    counter(heading).update(0)
    set heading(supplement: lab, numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { lab + " " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    show heading.where(level: 1): h => if heading-style == none { h } else { context {
      let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
      heading-style(if n == [] { h.body } else { [#n #h.body] })
    }}
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      show math.equation.where(block: true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: formula-label)
      flow(content)
    }
    if cuts.len() == 0 {
      heading(numbering: none)[#lab A]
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
  if has(slot("appendix")) {
    render-appendix(slot("appendix"),flow:x=>oni-run-in-headings(x,levels:(3,)))
  }
  if authors.len() > 0 and has(slot("acknowledgements")) {
    heading(numbering: none)[致谢]
    slot("acknowledgements")
  }
  field([利益冲突声明：], get("conflict"))
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    block(width: 100%, above: 6pt, below: 6pt, sticky: true, align(center, text(font: zh-serif, weight: "bold")[参考文献]))
    render-bib(slot("bibliography"), size: 10.5pt, leading: 5.25pt, entry-spacing: 5.25pt, hanging-indent: 2em)
  }
  if named { field([作者简介：], get("author_bio")) }
}
