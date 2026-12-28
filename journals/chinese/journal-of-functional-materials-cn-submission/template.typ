#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let units(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let all-units = authors.map(units).flatten()
  let names = all-units.map(u => u.name).dedup()
  let name-line(en: false) = {
    let k = if en { "name_en" } else { "name" }
    authors.filter(a => has(a.at(k, default: ""))).map(a => {
      let ids = units(a).map(u => names.position(x => x == u.name) + 1).dedup()
      [#a.at(k)#if ids.len() > 0 { super(ids.map(str).join(",")) }]
    }).join(if en { [, ] } else { [，] })
  }
  let units-line(en: false) = {
    let output = ()
    for (i, n) in names.enumerate() {
      let u = all-units.find(x => x.name == n and has(x.at("name_en", default: "")))
      let s = if en { if u != none { u.name_en } } else { n }
      if has(s) { output.push([#(i + 1). #s]) }
    }
    output.join(if en { [; ] } else { [；] })
  }
  let size = 12pt
  let lead = 6pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (left: 90pt, right: 90pt, top: 72pt, bottom: 72pt), numbering: "1", number-align: center + bottom)
  set text(font: zh-serif, size: size, lang: "zh", top-edge: 1em, bottom-edge: 0pt, fill: black)
  set par(first-line-indent: (amount: 24pt, all: true), leading: lead, spacing: lead, justify: true)
  set footnote(numbering: "1")
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 6pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  let center-row(body, size: 12pt, family: zh-serif, lang: "zh", weight: "regular") = if has(body) {
    block(width: 100%, below: 4pt, {
      set text(font: family, size: size, lang: lang, weight: weight)
      set par(first-line-indent: 0pt, leading: 0.5 * size, spacing: 0.5 * size, justify: false)
      align(center, body)
    })
  }
  let labeled(label, body, family: zh-serif, lang: "zh", size: 10.5pt) = if has(body) {
    block(width: 100%, {
      set text(font: family, lang: lang, size: size)
      set par(first-line-indent: 0pt, leading: 0.5 * size, spacing: 0.5 * size, justify: true)
      [#text(weight: "bold", font: if lang == "zh" { zh-strong } else { latin-sans }, label)#body]
    })
  }
  let contact = if not meta.is_blind {
    if has(get("correspondence")) { get("correspondence") }
    else { authors.filter(a => has(a.at("email", default: ""))).map(a => [#a.name：#a.email]).join([；]) }
  } else { [] }
  let notes = if not meta.is_blind {
    (
      if has(get("funding")) { [基金项目：#get("funding")] },
      if has(contact) { [通信作者：#contact] },
      if has(get("first_author_bio")) { [第一作者简介：#get("first_author_bio")] },
    ).filter(has)
  } else { () }
  center-row([#meta.title#if notes.len() > 0 {
    footnote(numbering: n => text("*"))[#notes.join(parbreak())]
    counter(footnote).update(0)
  }], size: 16pt, family: zh-strong, weight: "bold")
  center-row(name-line(), family: zh-kai)
  let cn = units-line()
  if has(cn) { center-row([(#cn)], size: 10.5pt) }
  labeled([摘　要：], slot("abstract"), family: zh-kai)
  if meta.keywords_list.len() > 0 {
    labeled([关键词：], meta.keywords_list.join("；"), family: zh-strong)
  }
  let codes = (
    if has(get("classification")) { [中图分类号：#get("classification")] },
    if has(get("document_code")) { [文献标识码：#get("document_code")] },
  ).filter(has)
  if codes.len() > 0 { labeled([], codes.join([　]), family: zh-strong) }
  if has(get("title_en")) or has(slot("abstract-en")) {
    center-row(get("title_en"), size: 16pt, family: latin-sans, lang: "en", weight: "bold")
    center-row(name-line(en: true), family: latin-sans, lang: "en")
    let en = units-line(en: true)
    if has(en) { center-row([(#en)], family: latin-sans, lang: "en", size: 10.5pt) }
    labeled([Abstract: ], slot("abstract-en"), family: latin-sans, lang: "en")
    if meta.keywords_en_list.len() > 0 {
      labeled([Key words: ], meta.keywords_en_list.join("; "), family: latin-sans, lang: "en")
    }
  }
  set heading(numbering: "1.1", supplement: [节])
  show heading: set text(font: zh-strong, size: 12pt, weight: "regular")
  show heading: set block(above: lead, below: lead, sticky: true)
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  set figure(numbering: "1", gap: 3pt)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: center + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  if has(slot("body")) {
    show heading.where(level: 1, numbering: "1.1"): h => context {
      if h.body in ([引言], [前言]) {
        let later = query(selector(heading).after(h.location(), inclusive: false))
        if later.len() == 0 or later.first().level == 1 {
          counter(heading).update(0)
          block(sticky: true, [0　#h.body])
        } else { h }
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
  if not meta.is_blind and has(slot("acknowledgements")) {
    labeled([致谢：], slot("acknowledgements"))
  }
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    block(width: 100%, above: lead, below: lead, sticky: true, text(font: zh-strong, size: 12pt)[参考文献：])
    render-bib(slot("bibliography"), size: 10.5pt, leading: 5.25pt, entry-spacing: 5.25pt, hanging-indent: 21pt)
  }
}
