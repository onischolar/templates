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
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let all-units = authors.map(units).flatten()
  let names = all-units.map(u => u.name).dedup()
  let author-line(en: false) = authors.filter(a => has(a.at(if en { "name_en" } else { "name" }, default: ""))).map(a => {
    let key = if en { "name_en" } else { "name" }
    let indexes = units(a).map(u => names.position(x => x == u.name) + 1).dedup()
    [#a.at(key)#if names.len() > 1 and indexes.len() > 0 { super(indexes.map(str).join(",")) }]
  }).join(if en { [, ] } else { [，] })
  let addresses(en: false) = {
    let out = ()
    for (i, name) in names.enumerate() {
      let e = if en { all-units.find(u => u.name == name and has(u.at("name_en", default: ""))) } else { none }
      let v = if en { if e == none { "" } else { e.name_en } } else { name }
      if has(v) { out.push(if names.len() > 1 { [#(i + 1). #v] } else { [#v] }) }
    }
    out.join(if en { [; ] } else { [；] })
  }
  let corr = authors.filter(a => a.at("corresponding", default: false)).map(a => {
    [#a.name#if has(a.at("email", default: "")) { [；E-mail: #a.email] }]
  })
  let contact = if has(get("corresponding_bio")) { get("corresponding_bio") }
    else if has(get("correspondence")) { get("correspondence") }
    else if corr.len() > 0 { corr.join([；]) }
    else { [] }
  let notes = if named {
    let n = ()
    if has(get("funding")) { n.push([基金项目：#get("funding")]) }
    if has(get("author_bio")) { n.push([作者简介：#get("author_bio")]) }
    if has(contact) { n.push([通信作者：#contact]) }
    if has(get("phone")) { n.push([联系电话：#get("phone")]) }
    n.join(linebreak())
  } else { [] }
  let foot = counter(footnote)
  let unmarked(_) = []
  set footnote(numbering: "1")
  set footnote.entry(separator: line(length: 30%, stroke: 0.4pt), clearance: 6pt, gap: 2pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 30mm, numbering: "1", number-align: center + bottom)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  let lead = 2.1pt
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  let center-row(body, font: zh-serif, size: 10.5pt, lang: "zh", weight: "regular", gap: 4pt) = if has(body) {
    block(width: 100%, below: gap, sticky: true, {
      set text(font: font, size: size, lang: lang, weight: weight)
      set par(first-line-indent: 0pt, leading: 0.2 * size, spacing: 0.2 * size, justify: false)
      align(center, body)
    })
  }
  let field(label, body, lang: "zh") = if has(body) {
    block(width: 100%, {
      set text(font: if lang == "zh" { zh-serif } else { latin-serif }, lang: lang, size: 10.5pt)
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
      [#text(font: if lang == "zh" { zh-strong } else { latin-serif }, weight: "bold", label)#body]
    })
  }
  center-row([#meta.title#if has(notes) { footnote(numbering: unmarked, notes) }], font: zh-strong, size: 16pt, weight: "bold", gap: 6pt)
  if has(notes) { foot.update(0) }
  if authors.len() > 0 {
    center-row(author-line(), size: 12pt)
    let u = addresses()
    if has(u) { center-row([(#u)]) }
  }
  field([摘　要：], slot("abstract"))
  if meta.keywords_list.len() > 0 { field([关键词：], meta.keywords_list.join("；")) }
  field([中图分类号：], get("classification"))
  if has(meta.at("title_en", default: "")) or has(slot("abstract-en")) {
    v(5pt)
    center-row(meta.at("title_en", default: ""), font: latin-serif, lang: "en", size: 13pt, weight: "bold")
    let a = author-line(en: true)
    if has(a) {
      center-row(a, font: latin-serif, lang: "en", size: 11pt)
      let u = addresses(en: true)
      if has(u) { center-row([(#u)], font: latin-serif, lang: "en") }
    }
    field([Abstract: ], slot("abstract-en"), lang: "en")
    if meta.keywords_en_list.len() > 0 { field([Key words: ], meta.keywords_en_list.join("; "), lang: "en") }
    v(5pt)
  }
  let hnum(..ns) = {
    let n = ns.pos()
    if n.first() == 0 { [] } else { n.map(str).join(".") }
  }
  set heading(numbering: hnum, supplement: [节])
  show heading: set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 1): h => if h.body == [引言] {
    counter(heading).update(0)
  } else { h }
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
  set figure(numbering: "1", gap: 3pt)
  show figure: set block(above: 4pt, below: 4pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 10.5pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: left + top, inset: (x: 3pt, y: 2pt))
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  show ref: r => {
    if r.element != none and r.element.func() == math.equation and r.supplement == auto and r.element.numbering != none {
      let n = counter(math.equation).at(r.element.location()).first()
      link(r.target, [式#numbering(r.element.numbering, n)])
    } else { r }
  }
  slot("body")
  if has(slot("appendix")) {
    render-appendix(slot("appendix"))
  }
  if named and has(slot("acknowledgements")) {
    heading(numbering: none)[致谢]
    slot("acknowledgements")
  }
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    block(width: 100%, above: 6pt, below: 3pt, sticky: true, text(font: zh-strong, size: 10.5pt, weight: "bold")[参考文献：])
    render-bib(slot("bibliography"), size: 10.5pt, leading: lead, entry-spacing: lead, hanging-indent: 21pt)
  }
}
