#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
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
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units-of(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let records = authors.map(units-of).flatten()
  let units = records.map(u => u.name).dedup()
  let names(en: false) = {
    let k = if en { "name_en" } else { "name" }
    authors.filter(a => has(a.at(k, default: ""))).map(a => {
      let ns = units-of(a).map(u => str(units.position(n => n == u.name) + 1)).dedup()
      let ix = if units.len() > 0 { ns.join(",") } else { "" }
      if has(g("corresponding_name")) and a.name == g("corresponding_name") { ix += "*" }
      [#a.at(k)#if has(ix) { super(ix) }]
    }).join(if en { [, ] } else { [，] })
  }
  let addresses(en: false) = units.enumerate().map(((i,n)) => {
    let u = records.find(u => u.name == n and has(u.at("name_en", default: "")))
    let value = if en { if u != none { u.name_en } } else { n }
    if has(value) { [#if units.len() > 0 { [#super(str(i + 1))#h(3pt)] }#value] }
  }).filter(has).join(linebreak())
  let lead = 6pt
  let star(_) = text("*")
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 12pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 24pt, all: true), leading: lead, spacing: lead, justify: true)
  set footnote(numbering: "1")
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 8pt, gap: 4pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
  let left-row(c, sz: 10.5pt, ft: zh-serif, en: false, bold: false) = if has(c) {
    block(width: 100%, below: lead, {
      set text(font: ft, size: sz, lang: if en { "en" } else { "zh" }, weight: if bold { "bold" } else { "regular" })
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
      align(left, c)
    })
  }
  let field(k, c, en: false) = if has(c) {
    block(width: 100%, {
      set text(font: if en { latin-serif } else { zh-serif }, size: 10.5pt, lang: if en { "en" } else { "zh" })
      set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
      [#strong(k)#c]
    })
  }
  let notes = (
    if named and has(g("received")) { [收稿日期 Received: #g("received")] },
    if named and has(g("accepted")) { [接受日期 Accepted: #g("accepted")] },
    if named and has(g("corresponding_name")) { [#text("*")通信作者：#g("corresponding_name")#if has(g("correspondence_en")) { [　E-mail: #g("correspondence_en")] }] },
    if named and has(g("funding")) { [基金项目：#g("funding")] },
    if named and has(g("funding_en")) { [Supported by: #g("funding_en")] },
  ).filter(has)
  set par.line(numbering: n => text(font: latin-serif, size: 7.5pt, str(n)), number-margin: left, number-align: right, number-clearance: 9pt, numbering-scope: "document")
  show footnote.entry: set par.line(numbering: none)
  left-row([#meta.title#if notes.len() > 0 { footnote(numbering: star, notes.join(linebreak())) }], sz: 20pt, ft: zh-strong, bold: true)
  if notes.len() > 0 { counter(footnote).update(0) }
  left-row(names(), sz: 12pt, ft: zh-serif)
  left-row(addresses())
  if has(s("highlights")) { field([研究亮点 ], s("highlights")) }
  if has(s("graphical-abstract")) {
    {
      set figure(numbering: none)
      set par.line(numbering: none)
      s("graphical-abstract")
    }
    counter(figure.where(kind: image)).update(0)
  }
  field([摘要 ], s("abstract"))
  if meta.keywords_list.len() > 0 { field([关键词 ], meta.keywords_list.join("；")) }
  left-row(g("title_en"), sz: 16pt, ft: latin-serif, en: true, bold: true)
  left-row(names(en: true), ft: latin-serif, en: true)
  left-row(addresses(en: true), ft: latin-serif, en: true)
  field([Abstract ], s("abstract-en"), en: true)
  if meta.keywords_en_list.len() > 0 { field([Keywords ], meta.keywords_en_list.join("; "), en: true) }
  set heading(numbering: "1.1.1.1", supplement: [节])
  show heading: set text(font: zh-serif, size: 12pt, weight: "regular")
  show heading.where(level: 1): set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading.where(level: 2): set text(font: zh-strong, size: 11pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(above: lead, below: lead, sticky: true)
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]), layout: p => {
    let titles = block(width: 100%, sticky: p.above, below: if p.above { 4pt } else { 0pt }, align(left, p.captions))
    if p.above { p.words; titles }
    p.body
    if not p.above { v(6pt); titles }
    if p.note != none { block(width: 100%, above: 4pt, align(left, text(size: 9pt, p.note))) }
    p.footnotes
  })
  set figure(numbering: "1", gap: 6pt)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-strong, size: 9pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  show figure.caption: set align(left)
  show figure.caption: set par.line(numbering: none)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: center + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set par.line(numbering: none)
  show table.cell: set text(font: zh-serif, size: 7.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3.5pt, spacing: 3.5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  {
    show heading.where(level: 1, numbering: "1.1.1.1"): it => context {
      let later = query(selector(heading).after(it.location(), inclusive: false))
      let sub = later.len() > 0 and later.first().level > 1
      if it.body in ([引言], [前言]) and not sub {
        counter(heading).update(0)
      } else { it }
    }
    s("body")
  }
  if has(s("appendix")) {
    heading(numbering:none)[补充材料]
    let doc = s("appendix")
    let headings = (if doc.func() == [].func() { doc.children } else { (doc,) }).filter(it => it.func() == heading and it.depth == 1)
    if headings.len() > 0 {
      for (i, item) in headings.enumerate() {
        block([附录 #numbering("A", i + 1)　#item.body])
      }
    }
    render-appendix(doc)
  }
  if named { field([致谢：], s("acknowledgements")) }
  if named { field([作者贡献：], g("author_contributions")) }
  if has(s("bibliography")) or has(s("bib_manual")) {
    block(width: 100%, above: lead, below: lead, sticky: true, text(font: zh-strong, weight: "bold", size: 10.5pt)[参考文献 #"[References]"])
    render-bib(s("bibliography"), size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt, hanging-indent: 18pt)
  }
  if has(s("supporting-contents")) or has(s("supporting-information")) {
    heading(numbering: none)[补充材料]
    if has(s("supporting-contents")) { s("supporting-contents"); parbreak() }
    if has(s("supporting-information")) { s("supporting-information") }
  }
}
