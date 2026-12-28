#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let accepted = get("layout") == "accepted"
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units-of(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let records = authors.map(units-of).flatten()
  let units = records.map(u => u.name).dedup()
  let people(en: false) = {
    let k = if en { "name_en" } else { "name" }
    authors.filter(a => has(a.at(k, default: ""))).map(a => {
      let ids = units-of(a).map(u => str(units.position(n => n == u.name) + 1)).dedup()
      let marks = if units.len() > 1 { ids.join(",") } else { "" }
      if has(get("corresponding_name")) and a.name == get("corresponding_name") { marks += "*" }
      [#a.at(k)#if has(marks) { super(marks) }]
    }).join(if en { [, ] } else { [，] })
  }
  let addresses(en: false) = units.enumerate().map(((i,n)) => {
    let r = records.find(u => u.name == n and has(u.at("name_en", default: "")))
    let value = if en { if r != none { r.name_en } } else { n }
    if has(value) { [#if units.len() > 1 { [#(i + 1). ] }#value] }
  }).filter(has).join(if en { [; ] } else { [；] })
  let lead = 5.25pt
  let fs = if accepted { 9pt } else { 10.5pt }
  let frontlead = if accepted { 4.5pt } else { lead }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 54pt, y: 72pt))
  set text(font: zh-serif, size: 10.5pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  set footnote(numbering: "1)")
  set footnote.entry(separator: line(length: 34%, stroke: 0.4pt), gap: 3pt, clearance: 7pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt)
  let centerline(c, size: fs, en: false, bold: false, black: false, below: frontlead) = if has(c) {
    block(width: 100%, below: below, {
      set text(font: if en { latin-serif } else if black { zh-strong } else { zh-serif }, size: size, lang: if en { "en" } else { "zh" }, weight: if bold { "bold" } else { "regular" })
      set par(first-line-indent: 0pt, leading: frontlead, spacing: frontlead, justify: false)
      align(center, c)
    })
  }
  let field(label, value, en: false) = if has(value) {
    block(width: 100%, {
      set text(font: if en { latin-serif } else { zh-serif }, size: fs, lang: if en { "en" } else { "zh" })
      set par(first-line-indent: 0pt, leading: frontlead, spacing: frontlead, justify: true)
      [#strong(label)#value]
    })
  }
  let notes = (
    if named and has(get("received_date")) { [收稿日期：#get("received_date")] },
    if named and has(get("funding")) { [基金项目：#get("funding")] },
    if named and has(get("first_author_bio")) { [作者简介：#get("first_author_bio")] },
    if named and has(get("corresponding_name")) and has(get("correspondence_en")) { [通信作者：#get("corresponding_name")；E-mail: #get("correspondence_en")] },
  ).filter(has)
  centerline([#meta.title#if notes.len() > 0 { footnote(numbering: n => text("*"), notes.join(linebreak())) }], size: if accepted { 16pt } else { 22pt }, black: true, bold: true, below: 12pt)
  if notes.len() > 0 { counter(footnote).update(0) }
  centerline(people(), size: if accepted { 9pt } else { 14pt })
  let cn = addresses()
  if has(cn) { centerline([（#cn）], below: lead) }
  field([摘 要：], s("abstract"))
  if meta.keywords_list.len() > 0 { field([关键词：], meta.keywords_list.join("；")) }
  field([中图分类号：], get("classification"))
  let english() = if has(get("title_en")) or has(s("abstract-en")) {
    centerline(get("title_en"), size: if accepted { 16pt } else { 18pt }, en: true, bold: true, below: 8pt)
    centerline(people(en: true), en: true, size: if accepted { 9pt } else { 10.5pt })
    let en = addresses(en: true)
    if has(en) { centerline([( #en )], en: true, size: 9pt) }
    field([Abstract: ], s("abstract-en"), en: true)
    if meta.keywords_en_list.len() > 0 { field([Key words: ], meta.keywords_en_list.join("; "), en: true) }
  }
  if accepted { english() }
  set heading(numbering: "1.1.1.1", supplement: [节])
  show heading.where(level: 1): set text(font: zh-serif, weight: "regular", size: if accepted { 14pt } else { 12pt })
  show heading.where(level: 2): set text(font: if accepted { zh-serif } else { zh-strong }, weight: if accepted { "regular" } else { "bold" }, size: 10.5pt)
  show heading.where(level: 3): set text(font: if accepted { zh-serif } else { zh-kai }, weight: "regular", size: 10.5pt)
  show heading.where(level: 1): set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading.where(level: 2): set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading.where(level: 1): set block(sticky: true, above: lead, below: lead)
  show heading.where(level: 2): set block(sticky: true, above: lead, below: lead)
  show heading.where(level: 3): it => if accepted {
    block(width: 100%, sticky: true, above: lead, below: lead, {
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
      it
    })
  } else {
    text(font: zh-kai, size: 10.5pt, weight: "regular")[#h(-21pt)#counter(heading).display("1.1.1.1") #it.body　]
  }
  show heading.where(level: 4): set text(font: zh-kai, size: 10.5pt, weight: "regular")
  show heading.where(level: 4): set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading.where(level: 4): set block(sticky: true, above: lead, below: lead)
  let arrange(p) = {
    let captions = { p.words; p.captions }
    if p.above { captions; p.body } else { p.body; captions }
    if p.note != none {
      block(width: 100%, above: 3pt, align(left, text(font: zh-serif, size: 7.5pt, p.note)))
    }
    p.footnotes
  }
  show: oni-figures.with(layout: arrange, translated: (image: [Fig.], table: [Tab.]))
  set figure(numbering: "1", gap: 6pt)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-strong, size: 9pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  set table(align: center + top, inset: (x: 4pt, y: 3pt))
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  {
    show heading.where(level: 1, numbering: "1.1.1.1"): it => context {
      let prior = query(selector(heading).before(it.location(), inclusive: false))
      let following = query(selector(heading).after(it.location(), inclusive: false))
      if it.body in ([引言], [前言]) and prior.len() == 0 and (following.len() == 0 or following.first().level == 1) {
        counter(heading).update(0)
      } else { it }
    }
    if accepted { s("body") } else { oni-run-in-headings(s("body"), levels: (3,)) }
  }
  if has(s("appendix")) {
    let app-label = [附录]
    let app = s("appendix")
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }
    let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(numbering: app-item-number)
    show figure.where(kind: table): set figure(numbering: app-item-number)
    show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    if accepted { app } else { oni-run-in-headings(app, levels: (3,)) }
  }
  if named { field([致谢：], s("acknowledgements")) }
  if has(s("bibliography")) or has(s("bib_manual")) {
    block(width: 100%, above: lead, below: lead, sticky: true, text(font: zh-strong, weight: "bold", size: 10.5pt)[参考文献])
    render-bib(s("bibliography"), size: fs, leading: frontlead, entry-spacing: frontlead, hanging-indent: 2 * fs)
  }
  if not accepted { english() }
}
