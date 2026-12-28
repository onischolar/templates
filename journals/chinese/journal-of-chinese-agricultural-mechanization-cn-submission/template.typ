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
      show math.equation.where(block: true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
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
  let present(x) = x not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let part(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let unit-list(a) = a.at("affiliation_list", default: ()).filter(u => present(u.name))
  let addresses = authors.map(unit-list).flatten()
  let names = addresses.map(u => u.name).dedup()
  let author-row(en: false) = authors.filter(a => present(a.at(if en { "name_en" } else { "name" }, default: ""))).map(a => {
    let name = if en { a.name_en } else { a.name }
    let ids = unit-list(a).map(u => str(names.position(n => n == u.name) + 1)).dedup()
    [#name#if names.len() > 1 and ids.len() > 0 { super(ids.join(",")) }]
  }).join(if en { [, ] } else { [，] })
  let unit-row(en: false) = names.enumerate().map(((i,n)) => {
    let a = addresses.find(u => u.name == n and present(u.at("name_en", default: "")))
    let label = if en { if a != none { a.name_en } } else { n }
    if present(label) { [#if names.len() > 1 { [#(i + 1). ] }#label] }
  }).filter(present).join(if en { [; ] } else { [；] })
  let pitch = 15.7pt
  let lead = pitch - 10.5pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(
    paper: "a4",
    margin: (top: 73.7pt, bottom: 56.7pt, left: 44pt, right: 44pt),
    columns: 2,
    header: {
      set text(font: zh-serif, size: 10pt)
      align(center, [中国农机化学报])
      v(3pt)
      line(length: 100%, stroke: 0.5pt)
    },
    numbering: "1",
    number-align: bottom + center,
  )
  set columns(gutter: 21.2pt)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  let centered(content, size: 10.5pt, family: zh-serif, lang: "zh", weight: "regular", gap: 4pt, italic: false) = if present(content) {
    block(width: 100%, below: gap, {
      set text(font: family, size: size, lang: lang, weight: weight, style: if italic { "italic" } else { "normal" })
      set par(first-line-indent: 0pt, leading: 3.5pt, spacing: 3.5pt, justify: false)
      align(center, content)
    })
  }
  let label-line(label, content, size: 9pt, family: zh-serif, lang: "zh", gap: 2pt) = if present(content) {
    block(width: 100%, below: gap, {
      set text(font: family, size: size, lang: lang)
      set par(first-line-indent: 0pt, leading: 3.5pt, spacing: 3.5pt, justify: true)
      [#text(font: if lang == "zh" { zh-strong } else { latin-serif }, weight: "bold", label)#content]
    })
  }
  let front = {
    if present(get("doi")) { label-line([DOI: ], get("doi"), gap: 5pt) }
    if named {
      label-line([], get("published_citation_cn"))
      label-line([], get("published_citation_en"), family: latin-serif, lang: "en")
    }
    centered([#meta.title#if named and present(get("funding")) { super("*") }], size: 22pt, family: zh-strong, gap: 14pt)
    centered(author-row(), size: 12pt, gap: 6pt)
    let u = unit-row()
    if present(u) { centered([（#u）], size: 10.5pt, gap: 8pt) }
    label-line([摘要：], part("abstract"))
    if meta.keywords_list.len() > 0 { label-line([关键词：], meta.keywords_list.join("；")) }
    let fields = (
      if present(get("classification")) { [中图分类号：#get("classification")] },
      if present(get("document_code")) { [文献标识码：#get("document_code")] },
      if present(get("article_number")) { [文章编号：#get("article_number")] },
    ).filter(present)
    if fields.len() > 0 { label-line([], fields.join([　])) }
    if present(get("title_en")) or present(part("abstract-en")) {
      v(10pt)
      centered(get("title_en"), size: 12pt, family: latin-serif, lang: "en", weight: "bold", gap: 7pt)
      centered(author-row(en: true), family: latin-serif, lang: "en", gap: 6pt)
      let a = unit-row(en: true)
      if present(a) { centered([(#a)], size: 9pt, family: latin-serif, lang: "en", italic: true, gap: 7pt) }
      label-line([Abstract: ], part("abstract-en"), family: latin-serif, lang: "en")
      if meta.keywords_en_list.len() > 0 {
        label-line([Keywords: ], meta.keywords_en_list.join("; "), family: latin-serif, lang: "en")
      }
    }
  }
  let contacts = authors.filter(a => present(a.at("email", default: ""))).map(a => [#a.name（#a.email）]).join([；])
  let dates = (
    if present(get("received")) { [收稿日期：#get("received")] },
    if present(get("revised")) { [修回日期：#get("revised")] },
    if present(get("accepted")) { [录用日期：#get("accepted")] },
  ).filter(present)
  let notes = (
    if dates.len() > 0 { dates.join([　]) },
    if named and present(get("funding")) { [#text("*")基金项目：#get("funding")] },
    if named and present(get("first_author_bio")) { [第一作者：#get("first_author_bio")] },
    if named and present(get("corresponding_bio")) { [通信作者：#get("corresponding_bio")] },
    if named and present(get("correspondence")) { [通信信息：#get("correspondence")] },
    if named and not present(get("corresponding_bio")) and not present(get("correspondence")) and present(contacts) { [E-mail：#contacts] },
  ).filter(present)
  let notes-block = if notes.len() > 0 {
    block(width: 100%, {
      line(length: 30%, stroke: 0.5pt)
      for note in notes { label-line([], note, size: 9pt, gap: 1pt) }
    })
  } else { [] }
  context {
    if oni-exceeds-page(front + notes-block, share: 0.86) {
      set page(columns: 1)
      if notes.len() > 0 { place(bottom, float: true, clearance: 7pt, notes-block) }
      front
    } else {
      place(top, scope: "parent", float: true, clearance: 8pt, front)
      if notes.len() > 0 { place(bottom, scope: "parent", float: true, clearance: 7pt, notes-block) }
    }
  }
  set heading(numbering: "1.1", supplement: [节])
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 1): set text(font: zh-strong, size: 12pt)
  show heading.where(level: 1): set block(above: 9pt, below: 9pt, sticky: true)
  show heading.where(level: 2): set text(font: zh-strong, size: 10.5pt)
  show heading.where(level: 3): set text(font: zh-serif, size: 10.5pt, weight: "regular")
  show heading.where(level: 4): set text(font: zh-serif, size: 10.5pt, weight: "regular")
  show: oni-figures.with(translated: (image: [Fig.], table: [Tab.]), layout: p => {
    if p.above { p.captions }
    p.body
    if not p.above { p.captions }
    if p.note != none {
      block(width: 100%, above: 3pt, {
        set text(font: zh-serif, size: if p.kind == table { 7.5pt } else { 9pt })
        set par(first-line-indent: 0pt, leading: if p.kind == table { 5.5pt } else { 4pt }, spacing: 4pt, justify: false)
        align(left, p.note)
      })
    }
    p.footnotes
  })
  set figure(numbering: "1", gap: 3pt)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-strong, size: 9pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 3.5pt, spacing: 3.5pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3.5pt, spacing: 3.5pt, justify: false)
  set table(align: center + top, inset: (x: 3pt, y: 2pt))
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  show math.equation.where(block: true): set align(left)
  show math.equation.where(block: true): set block(inset: (left: 21pt))
  {
    show heading.where(level: 1, numbering: "1.1"): h => context {
      let later = query(selector(heading).after(h.location(), inclusive: false))
      let sub = later.len() > 0 and later.first().level > 1
      if h.body in ([引言], [前言]) and not sub {
        counter(heading).update(0)
        block(sticky: true, [0　#h.body])
      } else { h }
    }
    part("body")
  }
  if present(part("appendix")) {
    render-appendix(part("appendix"))
  }
  if named and present(part("acknowledgements")) { label-line([致谢：], part("acknowledgements")) }
  if present(part("bibliography")) or present(part("bib_manual")) {
    block(width: 100%, above: 9pt, below: 9pt, sticky: true, align(center, text(font: zh-strong, size: 9pt)[参　考　文　献]))
    render-bib(part("bibliography"), size: 9pt, leading: 3.5pt, entry-spacing: 3.5pt, hanging-indent: 18pt)
  }
}
