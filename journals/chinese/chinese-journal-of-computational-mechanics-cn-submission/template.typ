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
  let data = authors.map(units).flatten()
  let keys = data.map(u => u.name).dedup()
  let author-row(en: false) = authors.filter(a => has(a.at(if en { "name_en" } else { "name" }, default: ""))).map(a => {
    let n = if en { a.name_en } else { a.name }
    let ids = units(a).map(u => str(keys.position(k => k == u.name) + 1)).dedup()
    let contact = a.at("corresponding", default: false) == true or get("correspondence").starts-with(a.name + "：") or get("correspondence").starts-with(a.name + ":")
    let marks = if keys.len() > 1 and ids.len() > 0 { ids.join(",") } else { "" }
    [#n#if contact or marks != "" { super((if contact { "*" } else { "" }) + marks) }]
  }).join(if en { [, ] } else { [，] })
  let unit-row(en: false) = keys.enumerate().map(((i, n)) => {
    let u = data.find(a => a.name == n and has(a.at("name_en", default: "")))
    let t = if en { if u != none { u.name_en } } else { n }
    if has(t) { [#if keys.len() > 1 { [#(i + 1). ] }#t] }
  }).filter(has).join(if en { [; ] } else { [；] })
  let lead = 2.5pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (top: 30mm, bottom: 22mm, x: 20mm), columns: 2, numbering: "1", number-align: bottom + center,
    header: context {
      set text(font: zh-serif, size: 9pt)
      if calc.odd(counter(page).get().first()) {
        align(center, [计 算 力 学 学 报])
        align(center, text(font: latin-serif)[Chinese Journal of Computational Mechanics])
      }
      line(length: 100%, stroke: 0.5pt)
    },
  )
  set columns(gutter: 21.2pt)
  set text(font: zh-serif, size: 10.5pt, fill: black, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  let center-line(t, size: 10.5pt, family: zh-serif, lang: "zh", weight: "regular", gap: 4pt) = if has(t) {
    block(width: 100%, below: gap, {
      set text(font: family, size: size, weight: weight, lang: lang)
      set par(first-line-indent: 0pt, leading: size * 0.2, spacing: size * 0.2, justify: false)
      align(center, t)
    })
  }
  let row(label, t, size: 9pt, family: zh-fangsong, lang: "zh", indent: 19.8pt, gap: 4pt) = if has(t) {
    block(width: 100%, below: gap, inset: (x: indent), {
      set text(font: family, size: size, lang: lang)
      set par(first-line-indent: 0pt, leading: size * 0.2, spacing: size * 0.2, justify: true)
      [#text(font: if lang == "zh" { zh-strong } else { latin-serif }, weight: "bold", label)#t]
    })
  }
  let front = {
    if has(get("doi")) { row([DOI：], get("doi"), family: latin-serif, indent: 0pt) }
    center-line(meta.title, size: 22pt, family: zh-sans, gap: 12pt)
    center-line(author-row(), size: 14pt, family: zh-kai, gap: 6pt)
    let u = unit-row()
    if has(u) { center-line([（#u）], size: 9pt, gap: 10pt) }
    row([摘　要：], slot("abstract"))
    if meta.keywords_list.len() > 0 { row([关键词：], meta.keywords_list.join("；"), gap: 2pt) }
    let fields = (
      if has(get("classification")) { [中图分类号：#get("classification")] },
      if has(get("document_code")) { [文献标识码：#get("document_code")] },
      if has(get("article_number")) { [文章编号：#get("article_number")] },
    ).filter(has)
    if fields.len() > 0 { row([], fields.join([　]), family: zh-serif) }
    if has(get("title_en")) or has(slot("abstract-en")) {
      center-line(get("title_en"), size: 14pt, family: latin-serif, lang: "en", weight: "bold", gap: 8pt)
      center-line(author-row(en: true), family: latin-serif, lang: "en")
      let e = unit-row(en: true)
      if has(e) { center-line([(#e)], size: 9pt, family: latin-serif, lang: "en", gap: 5pt) }
      row([Abstract: ], slot("abstract-en"), size: 10.5pt, family: latin-serif, lang: "en", indent: 0pt)
      if meta.keywords_en_list.len() > 0 { row([Key words: ], meta.keywords_en_list.join("; "), size: 10.5pt, family: latin-serif, lang: "en", indent: 0pt) }
    }
  }
  let emails = authors.filter(a => has(a.at("email", default: ""))).map(a => [#a.name：#a.email]).join([；])
  let notes = (
    if named and has(get("received")) { [收稿日期：#get("received")] },
    if named and has(get("revised")) { [修改稿收到日期：#get("revised")] },
    if named and has(get("funding")) { [基金项目：#get("funding")] },
    if named and has(get("first_author_bio")) { [作者简介：#get("first_author_bio")] },
    if named and has(get("corresponding_bio")) { [通讯作者简介：#get("corresponding_bio")] },
    if named and has(get("correspondence")) { [通讯作者：#get("correspondence")] },
    if named and not has(get("correspondence")) and has(emails) { [E-mail：#emails] },
  ).filter(has)
  let notes-block = if notes.len() > 0 {
    block(width: 100%, {
      set text(font: zh-serif, size: 7.5pt)
      set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
      line(length: 30%, stroke: 0.5pt)
      notes.join(linebreak())
    })
  } else { [] }
  context {
    if oni-exceeds-page(front + notes-block, share: 0.86) {
      set page(columns: 1)
      if notes.len() > 0 { place(bottom, float: true, clearance: 6pt, notes-block) }
      front
    } else {
      place(top, scope: "parent", float: true, clearance: 7pt, front)
      if notes.len() > 0 { place(bottom, scope: "parent", float: true, clearance: 6pt, notes-block) }
    }
  }
  set heading(numbering: "1.1", supplement: [节])
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 1): set text(font: zh-sans, size: 14pt, weight: "regular")
  show heading.where(level: 1): set block(above: 6.5pt, below: 6.5pt, sticky: true)
  show heading.where(level: 2): set text(font: zh-sans, size: 10.5pt, weight: "regular")
  show heading.where(level: 3): set text(font: zh-kai, size: 10.5pt, weight: "regular")
  show heading.where(level: 4): set text(font: zh-kai, size: 10.5pt, weight: "regular")
  show: oni-figures.with(translated: (image: [Fig.], table: [Tab.]), layout: p => {
    if p.above { p.captions }
    p.body
    if not p.above { p.captions }
    if p.note != none {
      block(width: 100%, above: 2pt, {
        set text(font: zh-serif, size: 7.5pt)
        set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
        align(left, p.note)
      })
    }
    p.footnotes
  })
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: 6pt, below: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 7.5pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: center + top, inset: (x: 3pt, y: 2pt))
  show table.cell: set text(font: zh-serif, size: 7.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  slot("body")
  if has(slot("appendix")) {
    render-appendix(slot("appendix"))
  }
  if named and has(slot("acknowledgements")) {
    row([致谢：], slot("acknowledgements"), size: 10.5pt, family: zh-serif, indent: 0pt)
  }
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    set page(columns: 1)
    block(width: 100%, above: 6pt, below: 6pt, sticky: true, text(font: zh-strong, size: 10.5pt)[参考文献(References):])
    set text(font: zh-kai)
    render-bib(slot("bibliography"), size: 9pt, leading: 4.05pt, entry-spacing: 4.05pt, hanging-indent: 19.8pt)
  }
}
