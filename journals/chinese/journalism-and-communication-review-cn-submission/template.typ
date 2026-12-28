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
  set footnote(numbering: page-footnotes("①"))
  show: oni-figures
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let people = if named { meta.authors } else { () }
  let fs = 10.5pt
  let lead = 5.5pt
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: 25mm, numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: fs, lang: "zh", top-edge: fs, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: lead, spacing: lead, justify: true)
  let note-counter = counter(footnote)
  
  set footnote.entry(separator: line(length: 35%, stroke: .4pt), clearance: 6pt, gap: 3pt, indent: 0pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt, top-edge: 9pt, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: true)
  let line-row(c, size: fs, font: zh-serif, weight: "regular", where: left, above: 0pt, below: 0pt, sticky: false, indent: 0pt) = block(width: 100%, above: above, below: below, sticky: sticky, {
    set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: indent, leading: lead, spacing: lead, justify: where == left)
    align(where, c)
  })
  let core-label(t) = text(font: zh-strong, weight: "bold", t)
  line-row(meta.title, size: 22pt, font: zh-serif, weight: "bold", where: center, above: 10pt, below: 9pt, sticky: true)
  if has(m("subtitle")) { line-row([——#m("subtitle")], size: 15pt, font: zh-fangsong, where: center, below: 6pt, sticky: true) }
  if people.len() > 0 { line-row(people.map(a => a.name).join("　"), font: zh-kai, where: center, below: 9pt, sticky: true) }
  pad(x: 2 * fs, {
    if has(s("abstract")) { line-row([#core-label("摘要：")#s("abstract")], font: zh-fangsong, indent: 2em) }
    if meta.keywords_list.len() > 0 { line-row([#core-label("关键词：")#meta.keywords_list.join("；")], font: zh-fangsong, indent: 2em) }
    let codes = (
      if has(m("classification")) { [#core-label("中图分类号：")#m("classification")] },
      if has(m("document_code")) { [#core-label("文献标志码：")#m("document_code")] },
      if named and has(m("article_number")) { [#core-label("文章编号：")#m("article_number")] },
    ).filter(has)
    if codes.len() > 0 { line-row(codes.join("　"), indent: 2em) }
    if named and has(m("funding")) { line-row([#core-label("基金项目：")#m("funding")], indent: 2em, below: 4pt) }
  })
  let hn(..values) = {
    let n = values.pos()
    if n.len() == 1 { numbering("一、", n.last()) }
    else if n.len() == 2 { numbering("（一）", n.last()) }
    else if n.len() == 3 { numbering("1.", n.last()) }
    else { numbering("（1）", n.last()) }
  }
  set heading(numbering: hn, supplement: [节])
  show heading.where(level: 1): set block(sticky: true, above: 6pt, below: 6pt)
  show heading.where(level: 1): set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 1): set text(font: zh-strong, size: 14pt, weight: "bold")
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set text(font: zh-strong, size: fs, weight: "bold")
  show heading.where(level: 3): set text(font: zh-kai, size: fs)
  let indent-heading(it) = context block(width: 100%, inset: (left: 2 * fs), sticky: true, above: 6pt, below: 6pt, {
    set par(first-line-indent: 0pt, justify: false)
    if it.numbering != none { numbering(it.numbering, ..counter(heading).at(it.location())); h(.25em) }
    it.body
  })
  show heading.where(level: 2): indent-heading
  show heading.where(level: 3): indent-heading
  let inline-heading(it) = context {
    text(font: zh-serif, size: fs, weight: "regular", [#if it.numbering != none { counter(heading).display(it.numbering); h(.35em) }#it.body。])
    h(.35em)
  }
  show heading.where(level: 4): inline-heading
  show heading.where(level: 5): inline-heading
  show heading.where(level: 6): inline-heading
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.5em))
  show figure.caption: set text(size: fs, font: zh-strong, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  show figure.caption: set align(center)
  show figure: set block(above: 5pt, below: 5pt)
  set table(align: left + top)
  show table.cell: set text(size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  if has(s("body")) { oni-run-in-headings(s("body"), levels: (4, 5, 6)) }
  if has(s("appendix")) {
    render-appendix(oni-run-in-headings(s("appendix"), levels: (4, 5, 6)))
  }
  if named and has(s("acknowledgements")) { line-row([#core-label("致谢：")#s("acknowledgements")], above: 6pt) }
  let refs = if has(s("bibliography")) { s("bibliography") } else { s("bib_manual") }
  if has(refs) {
    line-row([参考文献], font: zh-strong, weight: "bold", sticky: true, above: 9pt, below: 3pt)
    set par(justify: false)
    render-bib(refs, size: 9pt, leading: 4pt, entry-spacing: 4pt)
  }
  if has(m("title_en")) or has(s("abstract-en")) {
    line-row(m("title_en"), font: latin-serif, size: 15pt, weight: "bold", where: center, above: 10pt, below: 6pt, sticky: true)
  }
  if named {
    let english-names = people.map(oni-a => oni-a.at("name_en", default: "")).filter(oni-name => oni-name not in (none, ""))
    let english-units = people.map(a => a.affiliation_list).flatten().map(u => u.at("name_en", default: "")).filter(has).dedup()
    if english-names.len() > 0 or english-units.len() > 0 {
      line-row([ #if english-names.len()>0 {english-names.join(", ")}#if english-units.len() > 0 { [ (#english-units.join("; "))] }], size: 10.5pt, font: latin-serif, where: center, below: 7pt, sticky: true)
    }
  }
  if has(s("abstract-en")) { line-row([#strong[Abstract: ]#s("abstract-en")], font: latin-serif, indent: 2em) }
  if meta.keywords_en_list.len() > 0 { line-row([#strong[Key words: ]#meta.keywords_en_list.map(k => lower(k)).join("; ")], font: latin-serif, indent: 2em) }
  if named {
    if has(m("received_date")) { line-row([#core-label("收稿日期：")#m("received_date")], size: 9pt, above: 8pt) }
    for a in people {
      let units = a.affiliation_list.map(u => u.name).filter(has).dedup()
      if units.len() > 0 { line-row([#core-label("作者单位：")#a.name，#units.join("；")], size: 9pt) }
    }
    if has(m("author_bio")) { line-row([#core-label("作者简介：")#m("author_bio")], size: 9pt) }
    if has(m("contact")) { line-row([#core-label("通信信息：")#m("contact")], size: 9pt) }
    let emails = people.map(a => a.at("email", default: "")).filter(has).dedup()
    if emails.len() > 0 { line-row([#core-label("电子邮箱：")#emails.join("；")], size: 9pt) }
    if has(m("editor")) { line-row([#core-label("责任编辑：")#m("editor")], size: 9pt) }
  }
}
