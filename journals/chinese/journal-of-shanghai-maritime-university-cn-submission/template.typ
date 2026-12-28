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
  let get(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units-of(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let records = authors.map(units-of).flatten()
  let units = records.map(u => u.name).dedup()
  let people(en: false) = {
    let k = if en { "name_en" } else { "name" }
    authors.filter(a => has(a.at(k, default: ""))).map(a => {
      let nums = units-of(a).map(u => str(units.position(n => n == u.name) + 1)).dedup()
      let mark = if units.len() > 1 { nums.join(",") } else { "" }
      [#a.at(k)#if has(mark) { super(mark) }]
    }).join(if en { [, ] } else { [，] })
  }
  let addresses(en: false) = {
    let rows = units.enumerate().map(((i,n)) => {
      let r = records.find(u => u.name == n and has(u.at("name_en", default: "")))
      let value = if en { if r != none { r.name_en } } else { n }
      if has(value) { [#if units.len() > 1 { [#(i + 1). ] }#value] }
    }).filter(has)
    if rows.len() > 0 {
      let open = if en { "(" } else { "（" }
      let close = if en { ")" } else { "）" }
      let semicolon = if en { ";" } else { "；" }
      [#open#rows.join([#semicolon#linebreak()])#close]
    }
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 20mm, top: 22mm, bottom: 20mm),
    header-ascent: 16.5pt,
    header: line(length: 100%, stroke: 0.75pt))
  set text(font: zh-serif, size: 10.5pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: 7.5pt, spacing: 7.5pt, justify: true)
  let centerline(c, size: 10.5pt, font: zh-serif, en: false, bold: false, above: 0pt, below: 0pt, baseline: 15pt) = if has(c) {
    block(width: 100%, above: above, below: below, {
      set text(font: font, size: size, lang: if en { "en" } else { "zh" }, weight: if bold { "bold" } else { "regular" })
      set par(first-line-indent: 0pt, leading: calc.max(0pt, baseline - size), spacing: calc.max(0pt, baseline - size), justify: false)
      align(center, c)
    })
  }
  let field(label, c, en: false, bold: true) = if has(c) {
    block(width: 100%, {
      set text(font: if en { latin-serif } else { zh-serif }, size: 10.5pt, lang: if en { "en" } else { "zh" })
      set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
      pad(x: 10pt, [#if bold { strong(label) } else { label }#c])
    })
  }
  centerline(meta.title, size: 20pt, font: zh-strong, bold: true, above: 8pt, below: 18pt, baseline: 30pt)
  centerline(people(), size: 14pt, font: zh-kai, below: 12pt, baseline: 21pt)
  centerline(addresses(), size: 10pt, font: zh-kai, below: 15pt, baseline: 15pt)
  field([摘要：], s("abstract"))
  if meta.keywords_list.len() > 0 { field([关键词：], meta.keywords_list.join("；")) }
  if has(get("classification")) or has(get("document_code")) {
    field([], [#if has(get("classification")) { [#strong([中图分类号：])#get("classification")　] }#if has(get("document_code")) { [#strong([文献标志码：])#get("document_code")] }])
  }
  if has(get("title_en")) or has(s("abstract-en")) {
    centerline(get("title_en"), size: 16pt, font: latin-serif, en: true, bold: true, above: 16pt, below: 10pt, baseline: 24pt)
    centerline(people(en: true), size: 12pt, font: latin-serif, en: true, below: 6pt, baseline: 18pt)
    centerline(addresses(en: true), size: 10pt, font: latin-serif, en: true, below: 15pt, baseline: 14pt)
    field([Abstract: ], s("abstract-en"), en: true)
    if meta.keywords_en_list.len() > 0 { field([Key words: ], meta.keywords_en_list.join("; "), en: true) }
  }
  if named {
    let dates = (
      if has(get("received_date")) { [收稿日期：#get("received_date")] },
      if has(get("revised_date")) { [修回日期：#get("revised_date")] },
    ).filter(has)
    if dates.len() > 0 { field([], dates.join([　]), bold: false) }
    field([基金项目：], get("funding"), bold: false)
    if has(get("corresponding_name")) or has(get("corresponding_bio")) or has(get("correspondence_en")) {
      let corr = (
        get("corresponding_name"),
        get("corresponding_bio"),
        if has(get("correspondence_en")) { [（E-mail）#get("correspondence_en")] },
      ).filter(has)
      field([通信作者：], corr.join([，]), bold: false)
    }
  }
  let heading-parts = (slots.at("body", default: []), slots.at("appendix", default: [])).filter(x => x != none).map(x => if x.has("children") { x.children } else { (x,) }).flatten()
  let first-heading = heading-parts.find(x => x.func() == heading and x.depth == 1)
  let has-intro = first-heading != none and first-heading.body in ([引言], [前言], [绪论])
  let numbers(..args) = {
    let ns = args.pos()
    let n = if has-intro { ns.first() - 1 } else { ns.first() }
    numbering("1.1.1.1", n, ..ns.slice(1))
  }
  set heading(numbering: numbers, supplement: [节])
  show heading: set text(font: zh-strong, weight: "regular", size: 10.5pt)
  show heading.where(level: 1): set text(size: 14pt)
  show heading: set par(first-line-indent: 0pt, leading: 7.5pt, spacing: 7.5pt, justify: false)
  show heading: set block(above: 7.5pt, below: 7.5pt, sticky: true)
  show: oni-figures
  set figure(numbering: "1", gap: 6pt)
  show figure: set block(above: 7.5pt, below: 7.5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-strong, weight: "bold", size: 9pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(stroke: 0.5pt, align: center + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  set footnote(numbering: "1)")
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt)
  s("body")
  if has(s("appendix")) {
    render-appendix(s("appendix"))
  }
  if named { field([致谢：], s("acknowledgements")) }
  if has(s("bibliography")) or has(s("bib_manual")) {
    block(width: 100%, above: 7.5pt, below: 7.5pt, sticky: true, text(font: zh-strong, size: 10.5pt, weight: "bold")[参考文献：])
    render-bib(s("bibliography"), size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt, hanging-indent: 18pt)
  }
}
