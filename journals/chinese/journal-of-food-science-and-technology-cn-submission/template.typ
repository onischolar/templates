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
  let all-units = authors.map(units).flatten()
  let names = all-units.map(u => u.name).dedup()
  let author-line(en: false) = authors.filter(a => has(a.at(if en {"name_en"} else {"name"}, default: ""))).map(a => {
    let key = if en {"name_en"} else {"name"}
    let ids = units(a).map(u => names.position(n => n == u.name) + 1).dedup()
    let marks = if names.len() > 1 { ids.map(str) } else { () }
    if a.at("corresponding", default: false) { marks.push("*") }
    [#a.at(key)#if marks.len() > 0 { super(marks.join(",")) }]
  }).join(if en { [, ] } else { [，] })
  let addresses(en: false) = {
    let out = ()
    for (i, name) in names.enumerate() {
      let e = all-units.find(u => u.name == name and has(u.at("name_en", default: "")))
      let value = if en { if e != none { e.name_en } } else { name }
      if has(value) {
        out.push(if names.len() > 1 { [#(i + 1). #value] } else { [#value] })
      }
    }
    out.join(if en { [; ] } else { [；#linebreak()] })
  }
  let correspondence = authors.filter(a => a.at("corresponding", default: false)).map(a => {
    [#a.name#if has(a.at("email", default: "")) { [；E-mail：#a.email] }]
  }).join([；])
  let contact = if has(get("corresponding_bio")) {
    let bio = get("corresponding_bio")
    let emails = authors.filter(a => a.at("corresponding", default: false) and has(a.at("email", default: ""))).map(a => a.email).dedup()
    let missing = emails.filter(e => not bio.contains(e))
    [#bio#if missing.len() > 0 { [；E-mail：#missing.join("；")] }]
  } else { correspondence }
  let notes = (
    if has(get("received_date")) { [收稿日期：#get("received_date")] },
    if named and has(get("funding")) { [基金项目：#get("funding")] },
    if named and has(get("funding_en")) { [Foundation: #get("funding_en")] },
    if named and has(get("author_bio")) { [第一作者：#get("author_bio")] },
    if named and has(contact) { [#text("*")通信作者：#contact] },
  ).filter(has)
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 30mm, y: 20mm), footer: context {
    if counter(page).get().first() > 1 {
      align(right, text(font: latin-serif, size: 9pt, counter(page).display("1")))
    }
  })
  set text(font: zh-serif, size: 9.5pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  let pitch = 31.2pt
  let lead = pitch - 9.5pt
  set par(first-line-indent: (amount: 19pt, all: true), leading: lead, spacing: lead, justify: true)
  let row(body, size: 9pt, font: zh-serif, lang: "zh", weight: "regular", centered: false, gap: 6pt, line: pitch) = if has(body) {
    block(width: 100%, below: gap, {
      set text(size: size, font: font, lang: lang, weight: weight)
      set par(first-line-indent: 0pt, leading: line - size, spacing: line - size, justify: not centered)
      align(if centered { center } else { left }, body)
    })
  }
  set footnote.entry(separator: line(length: 34%, stroke: 0.5pt), clearance: 5pt, gap: 2pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  row([#meta.title#if notes.len() > 0 {
    footnote(numbering: n => [], notes.join(linebreak()))
  }], size: 15pt, font: zh-strong, weight: "bold", centered: true, gap: 44pt)
  if notes.len() > 0 { counter(footnote).update(0) }
  if authors.len() > 0 {
    row(author-line(), size: 10.5pt, centered: true, gap: 18pt)
    let addr = addresses()
    if has(addr) { row([(#addr)], centered: true, gap: 22pt) }
  }
  if has(slot("abstract")) {
    row([*摘　要：*#slot("abstract")], gap: 12pt)
  }
  if meta.keywords_list.len() > 0 { row([*关键词：*#meta.keywords_list.join("；")], gap: 12pt) }
  let indexing = (
    if has(get("classification")) { [中图分类号：#get("classification")] },
    if has(get("document_code")) { [文献标识码：#get("document_code")] },
    if has(get("article_number")) { [文章编号：#get("article_number")] },
  ).filter(has)
  if indexing.len() > 0 { row(indexing.join([　　]), gap: 21pt) }
  if has(meta.at("title_en", default: "")) or has(slot("abstract-en")) {
    row(meta.at("title_en", default: ""), size: 10.5pt, font: latin-serif, lang: "en", weight: "bold", centered: true, gap: 12pt)
    let a = author-line(en: true)
    let u = addresses(en: true)
    if has(a) { row(a, font: latin-serif, lang: "en", centered: true, gap: 18pt) }
    if has(u) { row([(#emph(u))], font: latin-serif, lang: "en", centered: true, gap: 18pt) }
    if has(slot("abstract-en")) { row([*Abstract:* #slot("abstract-en")], font: latin-serif, lang: "en", line: 15.6pt, gap: 12pt) }
    if meta.keywords_en_list.len() > 0 {
      row([*Keywords:* #meta.keywords_en_list.join("; ")], font: latin-serif, lang: "en", line: 15.6pt, gap: 20pt)
    }
  }
  let hnum(..ns) = {
    let nums = ns.pos()
    if nums.first() == 0 { [] } else { nums.map(str).join(".") }
  }
  set heading(numbering: hnum, supplement: [节])
  show heading: set text(font: zh-serif, size: 9.5pt, weight: "regular")
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 1): set text(font: zh-strong, size: 9.5pt, weight: "bold")
  show heading.where(level: 1): set block(above: pitch + lead, below: pitch + lead, sticky: true)
  show heading.where(level: 1): it => if it.body in ([引言], [前言]) {
    counter(heading).update(0)
  } else { it }
  show: oni-figures.with(translated: (image: [Fig.], table: [Tab.]), layout: p => {
    if p.above { p.captions }
    p.body
    if p.note != none {
      block(width: 100%, above: 3pt, text(font: zh-serif, size: 7.5pt, align(left, p.note)))
    }
    if not p.above { p.captions }
    p.footnotes
  })
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: 8pt, below: 8pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 7.5pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: center + top, inset: (x: 4pt, y: 2pt))
  show table.cell: set text(font: zh-serif, size: 7.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  show ref: r => {
    if r.element != none and r.element.func() == math.equation and r.supplement == auto and r.element.numbering != none {
      let n = counter(math.equation).at(r.element.location()).first()
      link(r.target, [式（#n）])
    } else { r }
  }
  slot("body")
  if has(slot("appendix")) or (named and has(get("supplementary_link"))) {
    block(width: 100%, above: lead, below: lead, sticky: true, strong[附录：补充数据])
    if has(slot("appendix")) { render-appendix(slot("appendix")) }
    if named and has(get("supplementary_link")) {
      row([与本文相关的补充数据：#link(get("supplementary_link"))], size: 9.5pt)
      block(width: 100%, sticky: true, above: 6pt, below: 2pt, text(font: latin-serif, lang: "en", size: 9pt, weight: "bold")[Appendix: supplementary data])
      row([Supplementary data: #link(get("supplementary_link"))], font: latin-serif, lang: "en", line: 15.6pt)
    }
  }
  if named and has(slot("acknowledgements")) {
    row([*致谢：*#slot("acknowledgements")])
  }
  if named and has(get("conflict")) { row([*利益冲突声明：*#get("conflict")]) }
  if named and has(get("conflict_en")) {
    row([*Conflict of Interest Statement:* #get("conflict_en")], font: latin-serif, lang: "en", line: 15.6pt)
  }
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    block(width: 100%, above: lead, below: lead, sticky: true, text(size: 9pt, weight: "bold")[参考文献：])
    render-bib(slot("bibliography"), size: 9pt, leading: 6.6pt, entry-spacing: 6.6pt, hanging-indent: 18pt)
  }
}
