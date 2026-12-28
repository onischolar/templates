#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let field(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let units(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let all-units = authors.map(units).flatten()
  let names = all-units.map(u => u.name).dedup()
  let authors-line(en: false) = authors.map(a => {
    let name = a.at(if en { "name_en" } else { "name" }, default: "")
    if has(name) {
      let indexes = units(a).map(u => str(names.position(n => n == u.name) + 1)).dedup()
      let mark = if names.len() > 1 { indexes.join(",") } else { "" }
      [#name#if mark != "" { super(mark) }]
    }
  }).filter(has).join(if en { [, ] } else { [　] })
  let affiliations(en: false) = names.enumerate().map(((i, name)) => {
    let u = all-units.find(x => x.name == name and has(x.at("name_en", default: "")))
    let val = if en { if u != none { u.name_en } } else { name }
    if has(val) {
      [#if names.len() > 1 { [#(i + 1). ] }#val]
    }
  }).filter(has).join(if en { [; ] } else { [；] })
  let size = 10.5pt
  let lead = 5.25pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: size, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  let centered(value, font: zh-serif, size: 9pt, bold: false, en: false) = if has(value) {
    block(width: 100%, below: lead, {
      set text(font: font, size: size, weight: if bold { "bold" } else { "regular" }, lang: if en { "en" } else { "zh" })
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
      set par.line(numbering: none)
      align(center, value)
    })
  }
  let front-field(name, value, en: false) = if has(value) {
    block(width: 100%, below: lead, {
      set text(font: if en { latin-serif } else { zh-serif }, size: 9pt, lang: if en { "en" } else { "zh" })
      set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
      [#strong(name)#value]
    })
  }
  let email = authors.filter(a => has(a.at("email", default: ""))).map(a => [#a.name：#a.email]).join([；])
  let details = (
    if has(field("received")) { [收稿日期：#field("received")] },
    if has(field("revised")) { [修回日期：#field("revised")] },
    if has(field("funding")) { [基金项目：#field("funding")] },
    if has(field("correspondence")) { [通信作者：#field("correspondence")] },
    if not has(field("correspondence")) and has(email) { [通信作者：#email] },
  ).filter(has)
  if not meta.is_blind and details.len() > 0 {
    let info = block(width: 100%, {
      set text(font: zh-serif, size: 9pt)
      set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt)
      set par.line(numbering: none)
      line(length: 35%, stroke: 0.5pt)
      details.join(linebreak())
    })
    context {
      if measure(info, width: 159mm).height < 160pt {
        place(bottom, float: true, clearance: lead, info)
      } else { info }
    }
  }
  centered(meta.title, font: zh-strong, size: 22pt, bold: true)
  centered(authors-line(), font: zh-kai, size: 12pt)
  centered(affiliations(), size: 9pt)
  set par.line(numbering: n => text(font: latin-serif, size: 7.5pt, str(n)),
    number-margin: left, number-align: right, number-clearance: 10pt, numbering-scope: "document")
  front-field([摘要：], slot("abstract"))
  if meta.keywords_list.len() > 0 { front-field([关键词：], meta.keywords_list.join("；")) }
  if has(field("classification")) { front-field([中图分类号：], field("classification")) }
  if has(field("doi")) { front-field([DOI：], field("doi")) }
  if has(field("title_en")) or has(slot("abstract-en")) {
    centered(field("title_en"), font: latin-serif, size: 14pt, bold: true, en: true)
    centered(authors-line(en: true), size: 10.5pt, font: latin-serif, en: true)
    centered(affiliations(en: true), font: latin-serif, en: true)
    front-field([Abstract: ], slot("abstract-en"), en: true)
    if meta.keywords_en_list.len() > 0 { front-field([Key words: ], meta.keywords_en_list.join("; "), en: true) }
  }
  set heading(numbering: (..args) => {
    let n = args.pos()
    if n.len() == 1 { [#n.first().] } else { n.map(str).join(".") }
  }, supplement: [节])
  show heading.where(level: 1): set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading.where(level: 2): set text(font: zh-strong, size: size, weight: "bold")
  show heading.where(level: 4): set text(font: zh-strong, size: size, weight: "bold")
  show heading.where(level: 1): set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 2): set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 4): set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 1): set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading.where(level: 2): set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading.where(level: 4): set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading.where(level: 3): title => context {
    h(-21pt)
    text(font: zh-kai, size: size, weight: "regular")[
      #if title.numbering != none { numbering(title.numbering, ..counter(heading).get()) }
      #h(0.5em)#title.body#h(0.5em)
    ]
  }
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  set figure(numbering: "1", gap: lead)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 9pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: center + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  show table.cell: set par.line(numbering: none)
  show footnote.entry: set text(size: 9pt, font: zh-serif)
  show footnote.entry: set par.line(numbering: none)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  oni-run-in-headings(slot("body"), levels: (3,))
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
  if not meta.is_blind and has(slot("acknowledgements")) {
    block(width: 100%, below: lead, {
      set par(first-line-indent: 0pt, leading: lead, spacing: lead)
      [#strong[致谢：]#slot("acknowledgements")]
    })
  }
  let entries = slots.at("bib_entries", default: ())
  let manual = slot("bib_manual")
  if entries.len() > 0 or has(manual) {
    block(width: 100%, above: lead, below: lead, sticky: true, text(font: zh-strong, size: 9pt, weight: "bold")[参考文献])
    set text(font: zh-serif, size: 7.5pt)
    set par(first-line-indent: 0pt, leading: 3.75pt, spacing: 3.75pt)
    if has(manual) { manual }
    if entries.len() > 0 {
      oni-bib-default(mode: "hanging", entries: entries, hanging-indent: 14pt, leading: 3.75pt, entry-spacing: 3.75pt)
    }
  }
}
