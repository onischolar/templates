#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(v) = v not in ("", none, [])
  let named = not meta.is_blind
  let people = if named { meta.authors } else { () }
  let body-size = 10.5pt
  let lead = 2.1pt
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: 25mm, numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: body-size, lang: "zh", top-edge: body-size, bottom-edge: 0pt, fill: black)
  set par(first-line-indent: (amount: 2em, all: true), leading: lead, spacing: lead, justify: true)
  let targets = slots.at("bib_entries", default: ()).filter(e => e.at("target", default: none) != none).map(e => label(e.target))
  show link: l => if l.dest in targets { l.body } else { l }
  set footnote(numbering: "①")
  set footnote.entry(separator: line(length: 33%, stroke: .4pt), indent: 0pt, gap: 3pt, clearance: 7pt)
  show footnote.entry: set text(size: 9pt, font: zh-serif, top-edge: 9pt, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3.5pt, spacing: 3.5pt, justify: true)
  let front(c, size: body-size, font: zh-serif, weight: "regular", where: left, above: 4pt, below: 4pt, sticky: false) = block(width: 100%, above: above, below: below, sticky: sticky, {
    set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 3pt, spacing: lead, justify: where == left)
    align(where, c)
  })
  front(meta.title, size: 16pt, weight: "bold", where: center, above: 8pt, below: 8pt, sticky: true)
  if people.len() > 0 {
    front(people.map(a => a.name).join("　"), where: center, sticky: true)
  }
  if has(s("abstract")) { front([#strong[摘　要：]#s("abstract")]) }
  if meta.keywords_list.len() > 0 { front([#strong[关键词：]#meta.keywords_list.join("；")]) }
  if has(m("title_en")) { front(m("title_en"), font: latin-serif, size: 12pt, weight: "bold", where: center, sticky: true) }
  if has(s("abstract-en")) { front([#strong[Abstract: ]#s("abstract-en")], font: latin-serif) }
  if meta.keywords_en_list.len() > 0 { front([#strong[Keywords: ]#meta.keywords_en_list.join("; ")], font: latin-serif) }
  if named {
    let units = people.map(a => a.affiliation_list).flatten().map(u => u.name).filter(has).dedup()
    let emails = people.map(a => a.at("email", default: "")).filter(has).dedup()
    if units.len() > 0 { front([#strong[作者单位：]#units.join("；")]) }
    if has(m("author_bio")) { front([#strong[作者简介：]#m("author_bio")]) }
    if has(m("contact")) { front([#strong[联系方式：]#m("contact")]) }
    if emails.len() > 0 { front([#strong[电子邮箱：]#emails.join("；")]) }
    if has(m("funding")) { front([#strong[基金项目：]#m("funding")]) }
  }
  let hnum(..args) = {
    let ns = args.pos()
    let n = ns.last()
    if ns.len() == 1 { numbering("一、", n) }
    else if ns.len() == 2 { numbering("（一）", n) }
    else if ns.len() == 3 { numbering("1.", n) }
    else if ns.len() == 4 { numbering("（1）", n) }
    else { numbering("1)", n) }
  }
  set heading(numbering: hnum, supplement: [节])
  show heading: set text(font: zh-serif, size: body-size, weight: "regular")
  show heading.where(level: 1): set block(sticky: true, above: body-size+lead, below: body-size+lead)
  show heading.where(level: 1): set par(first-line-indent: 0pt, leading: lead, justify: false)
  show heading.where(level: 1): it => block(width: 100%, sticky: true, align(center, it))
  show heading.where(level: 2): set block(sticky: true, above: lead, below: lead)
  show heading.where(level: 3): set block(sticky: true, above: lead, below: lead)
  show heading.where(level: 2): set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 3): set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 2): it => pad(left: 2 * body-size, it)
  show heading.where(level: 3): it => pad(left: 2 * body-size, it)
  show heading.where(level: 4): it => [#counter(heading).display(hnum)#it.body。]
  show heading.where(level: 5): it => [#counter(heading).display(hnum)#it.body。]
  show quote.where(block: true): it => block(width: 100%, inset: (left: 2 * body-size), {
    set text(font: zh-fangsong, size: body-size)
    set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
    it.body
  })
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.5em))
  show figure.caption: set text(size: body-size, font: zh-serif)
  show figure.caption: set par(first-line-indent: 0pt, leading: lead, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  show figure: set block(above: 5pt, below: 5pt)
  set table(align: left + top)
  show table.cell: set text(size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  if has(s("body")) { oni-run-in-headings(s("body"), levels: (4, 5)) }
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
    oni-run-in-headings(app, levels: (4, 5))
  }
  if named and has(s("acknowledgements")) { front([#strong[致谢：]#s("acknowledgements")]) }
  if has(s("bib_manual")) {
    set par(first-line-indent: 0pt, justify: false)
    render-bib(s("bib_manual"), size: 9pt, leading: 3.5pt, entry-spacing: 3.5pt)
  }
}
