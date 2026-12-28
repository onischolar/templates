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
  let slot(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let affiliations(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let all = authors.map(affiliations).flatten()
  let units = all.map(u => u.name).dedup()
  let people(en: false) = {
    let k = if en { "name_en" } else { "name" }
    authors.filter(a => has(a.at(k, default: ""))).map(a => {
      let ids = affiliations(a).map(u => str(units.position(n => n == u.name) + 1)).dedup()
      let marks = if units.len() > 1 { ids.join(",") } else { "" }
      if has(get("corresponding_name")) and a.name == get("corresponding_name") { marks += "*" }
      let item = [#a.at(k)#if has(marks) { super(marks) }]
      if a.at(k).len() <= 35 { box(item) } else { item }
    }).join(if en { [, ] } else { [，] })
  }
  let addresses(en: false) = units.enumerate().map(((i,n)) => {
    let u = all.find(a => a.name == n and has(a.at("name_en", default: "")))
    let value = if en { if u != none { u.name_en } } else { n }
    if has(value) { [#if units.len() > 1 { [#(i+1). ] }#value] }
  }).filter(has).join(if en { [; ] } else { [；] })
  let lead = 3pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 21mm, y: 22mm), columns: 2, numbering: "1", number-align: bottom + center)
  set columns(gutter: 21.25pt)
  set text(font: zh-serif, size: 9pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 18pt, all: true), leading: lead, spacing: lead, justify: true)
  let centered(x, size: 9pt, font: zh-serif, en: false, bold: false, gap: 6pt) = if has(x) {
    block(width: 100%, below: gap, sticky: true, {
      set text(font: font, lang: if en { "en" } else { "zh" }, size: size, weight: if bold { "bold" } else { "regular" })
      set par(first-line-indent: 0pt, leading: size * .5, spacing: size * .5, justify: false)
      align(center, x)
    })
  }
  let field(label, x, en: false) = if has(x) {
    block(width: 100%, {
      set text(font: if en { latin-serif } else { zh-serif }, lang: if en { "en" } else { "zh" }, size: 9pt)
      set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
      [#strong(label)#x]
    })
  }
  let front = {
    centered(meta.title, size: 22pt, font: zh-strong, bold: true, gap: 8pt)
    centered(people(), size: 14pt, font: zh-strong, bold: true)
    let cn = addresses()
    if has(cn) { centered([（#cn）]) }
    field([摘　要：], slot("abstract"))
    if meta.keywords_list.len() > 0 { field([关键词：], meta.keywords_list.join("；")) }
    let codes = (
      if has(get("classification")) { [中图分类号：#get("classification")] },
      if has(get("document_code")) { [文献标识码：#get("document_code")] },
    ).filter(has)
    if codes.len() > 0 { field([], codes.join([　])) }
    if has(get("title_en")) or has(slot("abstract-en")) {
      v(6pt)
      centered(get("title_en"), size: 14pt, font: latin-serif, en: true, bold: true)
      centered(people(en: true), size: 12pt, font: latin-serif, en: true)
      let en = addresses(en: true)
      if has(en) { centered([(#en)], font: latin-serif, en: true) }
      field([Abstract: ], slot("abstract-en"), en: true)
      if meta.keywords_en_list.len() > 0 { field([Keywords: ], meta.keywords_en_list.join("; "), en: true) }
    }
  }
  let corr = authors.find(a => a.name == get("corresponding_name") and has(get("corresponding_name")))
  let mail = if has(get("correspondence_en")) { get("correspondence_en") }
    else if corr != none { corr.at("email", default: "") }
    else { "" }
  let notes = (
    if named and has(get("funding")) { [基金项目：#get("funding")] },
    if named and has(get("first_author_bio")) { [第一作者简介：#get("first_author_bio")] },
    if named and has(get("corresponding_bio")) { [通信作者简介：#get("corresponding_bio")] },
    if named and has(mail) { [通信作者邮箱：#mail] },
  ).filter(has)
  let notes-block = if notes.len() > 0 {
    block(width: 100%, {
      line(length: 30%, stroke: 0.4pt)
      for n in notes { field([], n) }
    })
  } else { [] }
  context {
    if oni-exceeds-page(front + notes-block, share: 0.86) {
      set page(columns: 1)
      if notes.len() > 0 { place(bottom, float: true, clearance: 6pt, notes-block) }
      front
    } else {
      place(top, scope: "parent", float: true, clearance: 6pt, front)
      if notes.len() > 0 { place(bottom, scope: "parent", float: true, clearance: 6pt, notes-block) }
    }
  }
  set heading(numbering: "1.1.1", supplement: [节])
  show heading: set text(font: zh-strong, size: 9pt, weight: "bold")
  show heading.where(level: 1): set text(size: 12pt)
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(above: 4pt, below: 4pt, sticky: true)
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]), layout: p => {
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
  show: oni-caption-en-above
  set figure(numbering: "1", gap: 3pt)
  show figure: set block(above: 4pt, below: 4pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 9pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: center + top, inset: (x: 3pt, y: 2pt))
  show table.cell: set text(font: zh-serif, size: 8pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  set footnote(numbering: "1")
  set footnote.entry(separator: line(length: 30%, stroke: 0.4pt), clearance: 5pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 8pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: true)
  if has(slot("body")) {
    show heading.where(level: 1, numbering: "1.1.1"): h => context {
      let earlier = query(selector(heading).before(h.location(), inclusive: false))
      let following = query(selector(heading).after(h.location(), inclusive: false))
      if h.body in ([引言], [前言]) and earlier.len() == 0 and (following.len() == 0 or following.first().level == 1) {
        counter(heading).update(0)
        block(sticky: true, h.body)
      } else { h }
    }
    slot("body")
  }
  if has(slot("appendix")) {
    render-appendix(slot("appendix"))
  }
  if named { field([致谢：], slot("acknowledgements")) }
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    block(width: 100%, above: 5pt, below: 4pt, sticky: true, text(font: zh-strong, size: 12pt, weight: "bold")[参考文献：])
    render-bib(slot("bibliography"), size: 9pt, leading: 3pt, entry-spacing: 3pt, hanging-indent: 18pt)
  }
}
