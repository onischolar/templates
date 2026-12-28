#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show: oni-academic-defaults.with(continued: (none, none, none), repeat-caption: true)
  let has(x) = x not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units-of(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let records = authors.map(units-of).flatten()
  let units = records.map(u => u.name).dedup()
  let names(en: false) = {
    let k = if en { "name_en" } else { "name" }
    authors.filter(a => has(a.at(k, default: ""))).map(a => {
      let n = units-of(a).map(u => str(units.position(x => x == u.name) + 1)).dedup()
      let ix = if units.len() > 1 { n.join(", ") } else { "" }
      if not en and has(get("corresponding_name")) and a.name == get("corresponding_name") { ix += "①" }
      [#a.at(k)#if has(ix) { super(ix) }]
    }).join(if en { [，] } else { [　] })
  }
  let addresses(en: false) = units.enumerate().map(((i,n)) => {
    let u = records.find(u => u.name == n and has(u.at("name_en", default: "")))
    let value = if en { if u != none { u.name_en } } else { n }
    if has(value) { [#if units.len() > 1 { [#(i + 1). ] }#value] }
  }).filter(has).join(if en { [; ] } else { [；] })
  let lead = 5.25pt
  let star(_) = text("*")
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  set footnote(numbering: "1")
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 7pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt)
  let centered(c, sz: 10.5pt, en: false, bold: false) = if has(c) {
    block(width: 100%, below: lead, {
      set text(font: if en { latin-serif } else { if bold { zh-strong } else { zh-serif } }, size: sz, lang: if en { "en" } else { "zh" }, weight: if bold { "bold" } else { "regular" })
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
      align(center, c)
    })
  }
  let field(k, c, en: false) = if has(c) {
    block(width: 100%, {
      set text(font: if en { latin-serif } else { zh-serif }, size: 10.5pt, lang: if en { "en" } else { "zh" })
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
      [#strong(k)#c]
    })
  }
  let notes = (
    if named and has(get("funding")) { [#get("funding")] },
    if named and has(get("first_author_bio")) { [#get("first_author_bio")] },
    if named and has(get("corresponding_name")) { [① 通信作者：#get("corresponding_name")#if has(get("correspondence_en")) { [，E-mail: #get("correspondence_en")] }] },
  ).filter(has)
  centered([#meta.title#if notes.len() > 0 { footnote(numbering: star, notes.join(linebreak())) }], sz: 18pt, bold: true)
  if notes.len() > 0 { counter(footnote).update(0) }
  centered(names(), sz: 12pt)
  if has(addresses()) { centered([（#addresses()）], sz: 9pt) }
  field([摘 要　], s("abstract"))
  if meta.keywords_list.len() > 0 { field([关键词　], meta.keywords_list.join("；")) }
  field([中图分类号　], get("clc"))
  set heading(numbering: "1.1.1", supplement: [节])
  show heading: set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show heading.where(level: 1): set text(size: 12pt)
  show heading: set align(left)
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(above: lead, below: lead, sticky: true)
  show: oni-figures.with(translated: (image: [Fig.], table: [Tab.]))
  set figure(numbering: "1", gap: 6pt)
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
  set table(align: center + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  s("body")
  if has(s("appendix")) {
    render-appendix(s("appendix"))
  }
  if named { field([致谢　], s("acknowledgements")) }
  let refs = slots.at("bib_entries", default: ())
  let manual = s("bib_manual")
  if refs.len() > 0 or has(manual) {
    block(width: 100%, above: lead, below: lead, sticky: true, align(center, text(font: zh-strong, weight: "bold", size: 10.5pt)[参 考 文 献]))
    set text(font: zh-serif, size: 10.5pt)
    set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
    if has(manual) { manual }
    if refs.len() > 0 {
      let sorted = refs.filter(e => e.lang == "zh").sorted(key: e => e.index) + refs.filter(e => e.lang != "zh").sorted(key: e => e.index)
      oni-bib-default(mode: "hanging", entries: sorted, hanging-indent: 21pt, leading: lead, entry-spacing: lead)
    }
  }
  if has(get("title_en")) or has(s("abstract-en")) {
    v(lead)
    centered(upper(get("title_en")), en: true, sz: 14pt, bold: true)
    centered(names(en: true), en: true)
    if has(addresses(en: true)) { centered([(#addresses(en: true))], sz: 9pt, en: true) }
    field([Abstract　], s("abstract-en"), en: true)
    if meta.keywords_en_list.len() > 0 { field([Key words　], meta.keywords_en_list.join("; "), en: true) }
  }
}
