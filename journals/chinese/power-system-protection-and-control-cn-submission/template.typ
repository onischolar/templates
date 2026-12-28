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
  let affiliations(a) = a.at("affiliation_list", default: ()).filter(x => has(x.name))
  let records = authors.map(affiliations).flatten()
  let names = records.map(u => u.name).dedup()
  let author-line(en: false) = authors.filter(a => has(a.at(if en { "name_en" } else { "name" }, default: ""))).map(a => {
    let k = if en { "name_en" } else { "name" }
    let ids = affiliations(a).map(u => str(names.position(x => x == u.name) + 1)).dedup()
    let suffix = if names.len() > 1 { ids.join(",") } else { "" }
    if has(g("corresponding_name")) and a.name == g("corresponding_name") { suffix += "*" }
    [#a.at(k)#if has(suffix) { super(suffix) }]
  }).join(if en { [, ] } else { [，] })
  let units(en: false) = names.enumerate().map(((i,n)) => {
    let u = records.find(x => x.name == n and has(x.at("name_en", default: "")))
    let value = if en { if u != none { u.name_en } } else { n }
    if has(value) { [#if names.len() > 1 { [#(i + 1). ] }#value] }
  }).filter(has).join(if en { [; ] } else { [；] })
  let lead = 3.85pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(width: 21cm, height: 28.5cm, margin: (left: 20mm, right: 20mm, top: 31.5mm, bottom: 20mm), columns: 2,
    header: context {
      set text(font: zh-serif, size: 9pt)
      set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
      let n = counter(page).get().first()
      if n == 1 {
        align(center, [电力系统保护与控制])
        align(center, text(font: latin-serif)[Power System Protection and Control])
      } else {
        grid(columns: (1fr, 2fr, 1fr), align: (left, center, right),
          if calc.even(n) { [- #n -] } else { [] }, [电力系统保护与控制], if calc.odd(n) { [- #n -] } else { [] })
      }
      line(length: 100%, stroke: 0.5pt)
    }, header-ascent: 40%)
  set columns(gutter: 21.2pt)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 8pt, gap: 4pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  let center-line(value, size: 10.5pt, font: zh-serif, en: false, bold: false, gap: 5pt) = if has(value) {
    block(width: 100%, below: gap, {
      set text(font: font, size: size, lang: if en { "en" } else { "zh" }, weight: if bold { "bold" } else { "regular" })
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
      align(center, value)
    })
  }
  let field(label, value, en: false, size: 9pt) = if has(value) {
    block(width: 100%, below: 3pt, {
      set text(font: if en { latin-serif } else { zh-serif }, size: size, lang: if en { "en" } else { "zh" })
      set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
      [#strong(label)#value]
    })
  }
  let front = {
    if has(g("revision_number")) { field([修改稿　], g("revision_number")) }
    if has(g("doi")) { field([DOI: ], g("doi"), en: true) }
    v(14.35pt)
    center-line(meta.title, size: 18pt, font: zh-strong, bold: true, gap: 14.35pt)
    center-line(author-line(), size: 12pt, font: zh-kai, gap: 7.15pt)
    if has(units()) { center-line([（#units()）], size: 9pt, font: zh-kai, gap: 14.35pt) }
    block(width: 100%, inset: (x: 18pt), { field([摘要：], s("abstract")) })
    if meta.keywords_list.len() > 0 { block(width: 100%, inset: (x: 18pt), field([关键词：], meta.keywords_list.join("；"))) }
    let codes = (if has(g("classification")) { [中图分类号：#g("classification")] }, if has(g("document_code")) { [文献标志码：#g("document_code")] }).filter(has)
    if codes.len() > 0 { field([], codes.join([　])) }
    center-line(g("title_en"), size: 10.5pt, font: latin-serif, en: true, bold: true, gap: 14.35pt)
    center-line(author-line(en: true), size: 9pt, font: latin-serif, en: true)
    if has(units(en: true)) { center-line([(#units(en: true))], font: latin-serif, en: true, size: 9pt) }
    block(width: 100%, inset: (x: 18pt), field([Abstract: ], s("abstract-en"), en: true))
    if meta.keywords_en_list.len() > 0 { block(width: 100%, inset: (x: 18pt), field([Key words: ], meta.keywords_en_list.join("; "), en: true)) }
  }
  let notes = (
    if named and has(g("funding")) { text(font: zh-kai)[基金项目：#g("funding")] },
    if named and has(g("funding_en")) { [Foundation item: #g("funding_en")] },
    if named and has(g("corresponding_name")) and has(g("correspondence_en")) { [通信作者：#g("corresponding_name")，#g("correspondence_en")] },
  ).filter(has)
  let notebox = if notes.len() > 0 {
    block(width: 100%, {
      line(length: 33%, stroke: 0.5pt)
      for n in notes { field([], n) }
    })
  } else { [] }
  context {
    if oni-exceeds-page(front + notebox, share: 0.86) {
      set page(columns: 1)
      if notes.len() > 0 { place(bottom, float: true, clearance: 7pt, notebox) }
      front
    } else {
      place(top, scope: "parent", float: true, clearance: 7pt, front)
      if notes.len() > 0 { place(bottom, scope: "parent", float: true, clearance: 7pt, notebox) }
    }
  }
  set heading(numbering: "1.1.1.1", supplement: [节])
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(above: lead, below: lead, sticky: true)
  show heading: set text(font: zh-serif, size: 10.5pt)
  show heading.where(level: 1): set text(font: zh-strong, size: 12pt)
  show heading.where(level: 2): set text(font: zh-strong, size: 10.5pt)
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  set figure(numbering: "1", gap: 6pt)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-strong, size: 9pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(inset: (x: 3pt, y: 3pt))
  show table.cell: set text(font: zh-serif, size: 7.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5.5pt, spacing: 5.5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  {
    show heading.where(level: 1, numbering: "1.1.1.1"): h => context {
      let later = query(selector(heading).after(h.location(), inclusive: false))
      let sub = later.len() > 0 and later.first().level > 1
      if h.body == [引言] and not sub {
        counter(heading).update(0)
        block(sticky: true, [0　#h.body])
      } else { h }
    }
    s("body")
  }
  if has(s("appendix")) { render-appendix(s("appendix")) }
  if named { field([致谢：], s("acknowledgements")) }
  if has(s("bib_manual")) or has(s("bibliography")) {
    heading(numbering: none)[参考文献]
    render-bib(s("bibliography"), size: 9pt, leading: 4.7pt, entry-spacing: 4.7pt, hanging-indent: 18pt)
  }
  let dates = (if has(g("received")) { [收稿日期：#g("received")] }, if has(g("revised")) { [修回日期：#g("revised")] }).filter(has)
  if dates.len() > 0 { field([], dates.join([　])) }
  if named and has(g("author_bio")) {
    heading(numbering: none)[作者简介]
    field([], g("author_bio"))
  }
}
