#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let names(s) = if has(s) { s.split(regex("[；;、,，]\\s*")).filter(has) } else { () }
  let corr = names(get("corresponding_name"))
  let cofirst = names(get("cofirst_names"))
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let affiliations(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let records = authors.map(affiliations).flatten()
  let units = records.map(u => u.name).dedup()
  let people(en: false) = {
    let k = if en { "name_en" } else { "name" }
    authors.filter(a => has(a.at(k, default: ""))).map(a => {
      let ids = affiliations(a).map(u => str(units.position(n => n == u.name) + 1)).dedup()
      let marks = if units.len() > 1 { ids.join(",") } else { "" }
      if a.name in cofirst { marks += "#" }
      if a.name in corr { marks += "*" }
      [#a.at(k)#if has(marks) { super(marks) }]
    }).join(if en { [, ] } else { [，] })
  }
  let addresses(en: false) = units.enumerate().map(((i,n)) => {
    let u = records.find(a => a.name == n and has(a.at("name_en", default: "")))
    let value = if en { if u != none { u.name_en } } else { n }
    if has(value) { [#if units.len() > 1 { [#(i+1). ] }#value] }
  }).filter(has).join(if en { [; ] } else { [；] })
  let lead = 5.25pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 20mm, numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  set footnote(numbering: "1")
  set footnote.entry(separator: line(length: 30%, stroke: 0.4pt), clearance: 6pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
  let centered(x, size: 10.5pt, en: false, bold: false) = if has(x) {
    block(width: 100%, below: lead, sticky: true, {
      set text(font: if en { latin-serif } else { zh-serif }, lang: if en { "en" } else { "zh" }, size: size, weight: if bold { "bold" } else { "regular" })
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
      align(center, x)
    })
  }
  let field(label, x, en: false) = if has(x) {
    block(width: 100%, {
      set text(font: if en { latin-serif } else { zh-serif }, lang: if en { "en" } else { "zh" })
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
      [#strong(label)#x]
    })
  }
  let contact-emails = authors.filter(a => a.name in corr and has(a.at("email", default: ""))).map(a => [#a.name（#a.email）]).join([；])
  let mail = if has(get("correspondence_en")) { get("correspondence_en") } else { contact-emails }
  let notes = (
    if named and has(get("funding")) { [基金项目：#get("funding")] },
    if named and has(get("funding_en")) { [#text(font: latin-serif, lang: "en")[Funding: #get("funding_en")]] },
    if named and cofirst.len() > 0 { [#text("#") 并列第一作者：#cofirst.join("、")] },
    if named and has(get("first_author_bio")) { [第一作者简介：#get("first_author_bio")] },
    if named and has(get("corresponding_bio")) { [*通信作者简介：*#get("corresponding_bio")] },
    if named and has(mail) { [通信作者邮箱：#mail] },
  ).filter(has)
  centered([#meta.title#if notes.len() > 0 {
    footnote(numbering: n => [], notes.join(linebreak()))
    counter(footnote).update(0)
  }], size: 18pt, bold: true)
  centered(people(), size: 12pt)
  let cn = addresses()
  if has(cn) { centered([（#cn）], size: 10pt) }
  field([摘要：], slot("abstract"))
  if meta.keywords_list.len() > 0 { field([关键词：], meta.keywords_list.join("；")) }
  field([中图分类号：], get("classification"))
  if has(get("title_en")) or has(slot("abstract-en")) {
    centered(get("title_en"), size: 14pt, en: true, bold: true)
    centered(people(en: true), en: true)
    let en = addresses(en: true)
    if has(en) { centered([(#en)], en: true, size: 10pt) }
    field([Abstract: ], slot("abstract-en"), en: true)
    if meta.keywords_en_list.len() > 0 { field([Keywords: ], meta.keywords_en_list.join("; "), en: true) }
  }
  set heading(numbering: "1.1.1", supplement: [节])
  show heading: set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(above: lead, below: lead, sticky: true)
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  show: oni-caption-en-above
  set figure(numbering: "1", gap: 4pt)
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
  if has(slot("body")) {
    show heading.where(level: 1, numbering: "1.1.1"): h => context {
      let earlier = query(selector(heading).before(h.location(), inclusive: false))
      let following = query(selector(heading).after(h.location(), inclusive: false))
      if h.body in ([引言], [前言]) and earlier.len() == 0 and (following.len() == 0 or following.first().level == 1) {
        counter(heading).update(0)
      } else { h }
    }
    slot("body")
  }
  if has(slot("appendix")) {
    let app-label = [附录]
    let app = slot("appendix")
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
    app
  }
  if named { field([致谢：], slot("acknowledgements")) }
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    block(width: 100%, above: lead, below: lead, sticky: true, text(font: zh-strong, weight: "bold")[参考文献：])
    render-bib(slot("bibliography"), size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt, hanging-indent: 18pt)
  }
}
