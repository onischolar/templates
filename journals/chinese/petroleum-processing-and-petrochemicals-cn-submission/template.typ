#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(layout: p => {
    let cap = block(width: 100%, sticky: p.above, below: if p.above {5pt} else {0pt}, above: if p.above {0pt} else {5pt}, {
      set text(font: zh-serif, size: 10pt, top-edge: 10pt, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
      align(center, p.captions)
    })
    if p.above { p.words; cap; align(center, p.body) } else { align(center, p.body); cap }
    if p.note != none {
      block(width: 100%, above: 4pt, align(left, text(size: 9pt, p.note)))
    }
    p.footnotes
  })
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let has(v) = v not in (none, "", [], [ ], ())
  let people = if meta.is_blind {()} else {meta.authors}
  let n-main = calc.min(4, people.len())
  let main = people.slice(0, n-main)
  let additional = people.slice(n-main)
  let raw = main.map(a => a.affiliation_list).flatten().filter(u => has(u.name))
  let units = raw.dedup(key: u => u.name)
  let en-unit(u) = raw.find(x => x.name == u.name and has(x.at("name_en", default: "")))
  let names(en: false) = main.map(a => {
    let n = a.at(if en {"name_en"} else {"name"}, default: "")
    let ids = a.affiliation_list.filter(u => has(u.name) and (not en or en-unit(u) != none))
      .map(u => str(units.position(x => x.name == u.name) + 1)).dedup()
    if has(n) { [#n#if units.len() > 1 and ids.len() > 0 {super(ids.join(","))}] }
  }).filter(has).join(if en {[, ]} else {[，]})
  let addresses(en: false) = units.enumerate().filter(((i,u)) => not en or en-unit(u) != none).map(((i,u)) => [
    #if units.len() > 1 { [#(i+1). ] }
    #if en {en-unit(u).name_en} else {u.name}
  ]).join(if en {[; ]} else {[；]})
  let extra-name(a) = {
    let u = a.affiliation_list.map(x => x.name).filter(has).dedup()
    let en = a.at("name_en", default: "")
    let en-units = a.affiliation_list.map(x => x.at("name_en", default: "")).filter(has).dedup()
    [#a.name#if u.len() > 0 {[（#u.join("；")）]}#if has(en) {[；#en]}#if en-units.len() > 0 {[ (#en-units.join("; "))]}]
  }
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: (x: 26mm, y: 25mm), numbering: "1", number-align: center)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 5.25pt, spacing: 5.25pt, justify: true)
  set footnote.entry(separator: line(length: 35%, stroke: .5pt), clearance: 7pt, gap: 4pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt, top-edge: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  let notes = ()
  if not meta.is_blind {
    if additional.len() > 0 {
      notes.push([#strong[其他作者：]#additional.map(extra-name).join([；])])
    }
    if has(get("author_bio")) { notes.push([#strong[第一作者简介：]#get("author_bio")]) }
    if has(get("funding")) { notes.push([#strong[基金项目：]#get("funding")]) }
    let mails = people.filter(a => a.at("corresponding", default: false)).map(a => a.at("email", default: "")).filter(has).dedup()
    let contact = (get("correspondence"), get("contact"), mails.join("；")).filter(has).join("；")
    if has(contact) { notes.push([#strong[通信联系：]#contact]) }
  }
  let first-note = if notes.len() > 0 {
    footnote(numbering: _ => [], {
      for n in notes { n; parbreak() }
    })
  }
  let row(c, fs: 10.5pt, face: zh-serif, where: left, pitch: 16pt, gap: 2pt, weight: "regular") = if has(c) {
    block(width: 100%, above: gap, below: gap, {
      set text(font: face, size: fs, weight: weight, top-edge: fs, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: pitch - fs, spacing: pitch - fs, justify: where == left)
      align(where, c)
    })
  }
  row([#meta.title#first-note], fs: 18pt, pitch: 26pt, face: zh-strong, where: center, gap: 10pt, weight: "bold")
  if notes.len() > 0 { counter(footnote).update(0) }
  row(names(), fs: 12pt, pitch: 18pt, face: zh-kai, where: center)
  if has(addresses()) { row([（#addresses()）], where: center) }
  if has(slot("abstract")) { row([#strong[摘要：]#slot("abstract")]) }
  if meta.keywords_list.len() > 0 { row([#strong[关键词：]#meta.keywords_list.join("；")]) }
  if has(get("title_en")) { row(get("title_en"), fs: 14pt, face: latin-serif, pitch: 20pt, where: center, gap: 8pt, weight: "bold") }
  row(names(en: true), fs: 11pt, pitch: 16pt, face: latin-serif, where: center)
  if has(addresses(en: true)) { row([(#addresses(en: true))], face: latin-serif, where: center) }
  if has(slot("abstract-en")) { row([#strong[Abstract: ]#slot("abstract-en")], face: latin-serif) }
  if meta.keywords_en_list.len() > 0 { row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")], face: latin-serif) }
  v(8pt, weak: true)
  set heading(numbering: "1.1")
  show heading: set text(font: zh-strong, size: 10.5pt, weight: "bold", top-edge: 10.5pt)
  show heading.where(level: 1): set text(size: 12pt, top-edge: 12pt)
  show heading: set par(first-line-indent: 0pt, leading: 5.25pt, justify: false)
  show heading: set block(sticky: true, above: 6pt, below: 6pt)
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.5em))
  show figure: set block(above: 6pt, below: 6pt)
  set table(align: left + top)
  show table.cell: set text(font: zh-serif, size: 10pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, justify: false)
  set math.equation(numbering: "(1)", number-align: end)
  if has(slot("body")) { slot("body") }
  if not meta.is_blind and has(slot("acknowledgements")) { row([#strong[致谢：]#slot("acknowledgements")]) }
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
  if has(slot("bibliography")) {
    block(width: 100%, sticky: true, above: 8pt, below: 5pt, text(font: zh-strong, size: 11pt)[参考文献])
    render-bib(slot("bibliography"), size: 10pt, leading: 5pt, hanging-indent: 1.5em)
  }
}
