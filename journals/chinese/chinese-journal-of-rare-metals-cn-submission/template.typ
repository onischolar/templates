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
  let units(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let records = authors.map(units).flatten()
  let keys = records.map(u => u.name).dedup()
  let names(en: false) = authors.filter(a => has(a.at(if en { "name_en" } else { "name" }, default: ""))).map(a => {
    let n = if en { a.name_en } else { a.name }
    let ids = units(a).map(u => str(keys.position(x => x == u.name) + 1)).dedup()
    [#n#if keys.len() > 1 and ids.len() > 0 { super(ids.join(",")) }]
  }).join(if en { [, ] } else { [，] })
  let affiliations(en: false) = keys.enumerate().map(((i, n)) => {
    let record = records.find(u => u.name == n and has(u.at("name_en", default: "")))
    let t = if en { if record != none { record.name_en } } else { n }
    if has(t) { [#if keys.len() > 1 { [#(i + 1). ] }#t] }
  }).filter(has).join(if en { [; ] } else { [；] })
  let pitch = 18pt
  let lead = pitch - 10.5pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (top: 93.55pt, bottom: 62.35pt, left: 62.35pt, right: 51.05pt), columns: 2, numbering: "1", number-align: bottom + center,
    header: {
      align(center, text(font: zh-serif, size: 10pt)[稀 有 金 属　CHINESE JOURNAL OF RARE METALS])
      line(length: 100%, stroke: 0.5pt)
    },
  )
  set columns(gutter: 21.2pt)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  let line-left(t, size: 10.5pt, family: zh-serif, lang: "zh", weight: "regular", italic: false, gap: 5pt) = if has(t) {
    block(width: 100%, below: gap, {
      set text(font: family, lang: lang, size: size, weight: weight, style: if italic { "italic" } else { "normal" })
      set par(first-line-indent: 0pt, leading: calc.max(4pt, pitch - size), spacing: calc.max(4pt, pitch - size), justify: false)
      align(left, t)
    })
  }
  let row(label, t, size: 9pt, family: zh-serif, lang: "zh", gap: 3pt) = if has(t) {
    block(width: 100%, below: gap, {
      set text(font: family, lang: lang, size: size)
      set par(first-line-indent: 0pt, leading: pitch - size, spacing: pitch - size, justify: true)
      [#text(font: if lang == "zh" { zh-strong } else { latin-serif }, weight: "bold", label)#t]
    })
  }
  let front = {
    line-left(meta.title, size: 21pt, family: zh-strong, weight: "bold", gap: 12pt)
    line-left(names(), size: 14pt, gap: 8pt)
    let u = affiliations()
    if has(u) { line-left([（#u）], gap: 9pt) }
    row([摘要：], slot("abstract"))
    if meta.keywords_list.len() > 0 { row([关键词：], meta.keywords_list.join("；")) }
    if has(get("doi")) { row([doi: ], get("doi"), family: latin-serif, lang: "en") }
    let fields = (
      if has(get("classification")) { [中图分类号：#get("classification")] },
      if has(get("document_code")) { [文献标识码：#get("document_code")] },
      if has(get("article_number")) { [文章编号：#get("article_number")] },
    ).filter(has)
    if fields.len() > 0 { row([], fields.join([　])) }
  }
  let email = authors.filter(a => has(a.at("email", default: ""))).map(a => [#a.name：#a.email]).join([；])
  let dates = (
    if named and has(get("received")) { [收稿日期：#get("received")] },
    if named and has(get("revised")) { [修回日期：#get("revised")] },
  ).filter(has)
  let notes = (
    if dates.len() > 0 { dates.join([；]) },
    if named and has(get("funding")) { [基金项目：#get("funding")] },
    if named and has(get("first_author_bio")) { [作者简介：#get("first_author_bio")] },
    if named and has(get("correspondence")) { [通讯作者：#get("correspondence")] },
    if named and not has(get("correspondence")) and has(email) { [E-mail：#email] },
  ).filter(has)
  let notes-block = if notes.len() > 0 {
    block(width: 100%, {
      set text(font: zh-serif, size: 7.5pt)
      set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt)
      line(length: 30%, stroke: 0.5pt)
      notes.join(linebreak())
    })
  } else { [] }
  context {
    if oni-exceeds-page(front + notes-block, share: 0.86) {
      set page(columns: 1)
      if notes.len() > 0 { place(bottom, float: true, clearance: 7pt, notes-block) }
      front
    } else {
      place(top, scope: "parent", float: true, clearance: 6pt, front)
      if notes.len() > 0 { place(bottom, scope: "parent", float: true, clearance: 7pt, notes-block) }
    }
  }
  set heading(numbering: "1.1", supplement: [节])
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 1): set text(font: zh-strong, size: 14pt, weight: "bold")
  show heading.where(level: 2): set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show heading.where(level: 3): set text(font: zh-serif, size: 10.5pt, weight: "regular")
  show heading.where(level: 4): set text(font: zh-serif, size: 10.5pt, weight: "regular")
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  set figure(numbering: "1", gap: 3pt)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-strong, size: 9pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: center + top, inset: (x: 3pt, y: 2pt))
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  {
    show heading.where(level: 1, numbering: "1.1"): h => context {
      let aft = query(selector(heading).after(h.location(), inclusive: false))
      if h.body in ([引言], [前言]) and not (aft.len() > 0 and aft.first().level > 1) {
        counter(heading).update(0)
        []
      } else { h }
    }
    slot("body")
  }
  if has(slot("appendix")) {
    render-appendix(slot("appendix"))
  }
  if named and has(slot("acknowledgements")) { row([致谢：], slot("acknowledgements")) }
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    block(width: 100%, sticky: true, above: 12pt, below: 6pt, text(font: zh-strong, size: 10pt)[参考文献：])
    render-bib(slot("bibliography"), size: 7.5pt, leading: 7.5pt, entry-spacing: 7.5pt, hanging-indent: 15pt)
  }
  if has(get("title_en")) or has(slot("abstract-en")) {
    set page(columns: 1)
    line-left(get("title_en"), size: 16pt, family: latin-serif, lang: "en", weight: "bold", gap: 5pt)
    line-left(names(en: true), family: latin-serif, lang: "en", gap: 5pt)
    let e = affiliations(en: true)
    if has(e) { line-left([(#e)], family: latin-serif, lang: "en", italic: true, gap: 6pt) }
    row([Abstract: ], slot("abstract-en"), family: latin-serif, lang: "en")
    if meta.keywords_en_list.len() > 0 { row([Key words: ], meta.keywords_en_list.join("; "), family: latin-serif, lang: "en") }
    if has(get("doi")) { row([doi: ], get("doi"), family: latin-serif, lang: "en") }
  }
}
