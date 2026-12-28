#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let journal-red = rgb("#ff0000")
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]), layout: p => {
    let main = if p.title != none {
      [#text(fill: journal-red, p.number)#h(.5em)#p.title]
    } else { p.caption }
    let caption = block(width: 100%, sticky: p.above, above: if p.above {0pt} else {5pt}, below: if p.above {5pt} else {0pt}, {
      set text(font: zh-serif, size: 9pt, top-edge: 9pt, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: 11pt, spacing: 11pt, justify: false)
      align(center, strong(main))
      if p.translated != none {
        let en-number = {
          show "图": [Fig.]
          show "表": [Table]
          p.number
        }
        align(center, text(font: latin-serif, weight: "regular", [#en-number#h(.5em)#p.translated]))
      }
    })
    let note = if p.note != none {
      block(width: 100%, above: 4pt, below: 4pt, {
        set text(font: zh-serif, size: 9pt)
        set par(first-line-indent: 0pt, leading: 5pt, justify: false)
        align(if p.above {left} else {center}, p.note)
      })
    }
    if p.above { p.words; caption; align(center, p.body); note }
    else { align(center, p.body); note; caption }
    p.footnotes
  })
  let f(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(v) = v not in (none, "", [], [ ], ())
  let people = if meta.is_blind {()} else {meta.authors}
  let raw = people.map(a => a.affiliation_list).flatten().filter(u => has(u.name))
  let units = raw.dedup(key: u => u.name)
  let en-unit(u) = raw.find(x => x.name == u.name and has(x.at("name_en", default: "")))
  let corresponding(a) = a.at("corresponding", default: false)
  let name-line(en: false) = people.map(a => {
    let n = a.at(if en {"name_en"} else {"name"}, default: "")
    let ids = a.affiliation_list.filter(u => has(u.name) and (not en or en-unit(u) != none))
      .map(u => str(units.position(v => v.name == u.name) + 1)).dedup()
    if has(n) {
      [#n#if ids.len() > 0 or corresponding(a) {super(ids.join(",") + if corresponding(a) {"*"} else {""})}]
    }
  }).filter(has).join(if en {[, ]} else {[，]})
  let addresses(en: false) = units.enumerate().filter(((i,u)) => not en or en-unit(u) != none)
    .map(((i,u)) => [#(i+1). #if en {en-unit(u).name_en} else {u.name}])
    .join(if en {[; ]} else {[；]})
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: (x: 90pt, y: 76pt), numbering: "-1-", number-align: center)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 9.5pt, spacing: 9.5pt, justify: true)
  let row(c, font: zh-serif, fs: 10.5pt, pitch: 20pt, where: left, above: 0pt, below: 0pt, weight: "regular", sticky: false) = if has(c) {
    block(width: 100%, above: above, below: below, sticky: sticky, {
      set text(font: font, size: fs, weight: weight, top-edge: fs, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: pitch - fs, spacing: pitch - fs, justify: where == left)
      align(where, c)
    })
  }
  let notes = ()
  if not meta.is_blind {
    let dates = ()
    if has(f("received")) { dates.push([收稿日期：#f("received")]) }
    if has(f("revised")) { dates.push([修回日期：#f("revised")]) }
    if has(f("accepted")) { dates.push([接受日期：#f("accepted")]) }
    if dates.len() > 0 { notes.push(dates.join("；")) }
    if has(f("funding")) { notes.push([#strong[基金项目：]#f("funding")]) }
    if has(f("author_bio")) { notes.push([#strong[第一作者：]#f("author_bio")]) }
    let mails = people.filter(corresponding).map(a => a.at("email", default: "")).filter(has).dedup()
    let contact = (f("correspondence"), f("contact"), mails.join("；")).filter(has).join("；")
    if has(contact) { notes.push([#strong[通信作者：]#contact]) }
  }
  let first-note = if notes.len() > 0 {
    footnote(numbering: _ => [], {
      set text(font: zh-serif, size: 10.5pt)
      set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
      for n in notes { n; parbreak() }
    })
  }
  row([#meta.title#first-note], fs: 14pt, pitch: 20pt, where: center, above: 12pt, below: 12pt, weight: "bold", sticky: true)
  if notes.len() > 0 { counter(footnote).update(0) }
  row(name-line(), where: center)
  if has(addresses()) { row([（#addresses()）], where: center, below: 12pt) }
  if has(s("abstract")) { row([#strong[摘要：]#s("abstract")]) }
  if meta.keywords_list.len() > 0 { row([#strong[关键词：]#meta.keywords_list.join("；")]) }
  let highlights(c, en: false) = if has(c) {
    row(if en {[HIGHLIGHTS]} else {[要点：]}, font: if en {latin-serif} else {zh-serif}, weight: "bold", sticky: true)
    for (i,t) in c.split("\n").filter(has).enumerate() {
      row([#if en {[(#(i+1)) ]} else {[（#(i+1)）]}#t], font: if en {latin-serif} else {zh-serif})
    }
  }
  highlights(f("highlights"))
  if has(f("clc")) or has(f("document_code")) {
    row([#if has(f("clc")) {[#strong[中图分类号：]#f("clc")　]}#if has(f("document_code")) {[#strong[文献标识码：]#f("document_code")]}])
  }
  v(10pt, weak: true)
  set footnote.entry(separator: line(length: 35%, stroke: .4pt), clearance: 9pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 10.5pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set heading(numbering: "1.1")
  show heading: set text(font: zh-serif, size: 10.5pt, weight: "regular", top-edge: 10.5pt, bottom-edge: 0pt)
  show heading.where(level: 1): set text(size: 12pt, top-edge: 12pt, weight: "bold")
  show heading.where(level: 2): set text(weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: 9.5pt, justify: false)
  show heading: set block(above: 9.5pt, below: 9.5pt, sticky: true)
  show heading.where(level: 1): set block(above: 18pt, below: 9.5pt, sticky: true)
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.5em))
  show figure: set block(above: 9.5pt, below: 9.5pt)
  set table(align: left + top)
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, justify: false)
  set math.equation(numbering: "(1)", number-align: end)
  let citation-targets = slots.at("bib_entries", default: ()).filter(e => e.target != none).map(e => label(e.target))
  show link: it => if it.dest in citation-targets { text(fill: journal-red, it) } else { it }

 show cite: it => text(fill: journal-red, it)
  show ref: it => context {
    let el = it.element
    if el != none and el.func() == figure and el.kind in (image, table) {
      text(fill: journal-red, it)
    } else { it }
  }
  if has(s("body")) { s("body") }
  let render-appendix(doc) = {
    counter(heading).update(0)
    set heading(supplement: [附录], numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      content
    }
    if cuts.len() == 0 {
      heading(numbering: none)[附录 A]
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        let stop = cuts.at(i + 1, default: nodes.len())
        nodes.at(start)
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
      }
    }
  }
  if has(s("appendix")) { render-appendix(s("appendix")) }
  if not meta.is_blind and has(s("acknowledgements")) { row([#strong[致谢：]#s("acknowledgements")]) }
  row(f("title_en"), font: latin-serif, fs: 12pt, where: center, above: 19pt, below: 12pt, weight: "bold", sticky: true)
  row(name-line(en: true), font: latin-serif, where: center)
  if has(addresses(en: true)) { row([(#addresses(en: true))], font: latin-serif, where: center, below: 10pt) }
  highlights(f("highlights_en"), en: true)
  if has(s("abstract-en")) {
    row([ABSTRACT], font: latin-sans, fs: 12pt, weight: "bold", above: 10pt, sticky: true)
    row(s("abstract-en"), font: latin-serif)
  }
  if meta.keywords_en_list.len() > 0 { row([#strong[KEY WORDS: ]#meta.keywords_en_list.join("; ")], font: latin-serif) }
  if has(f("brief_report")) {
    row([BRIEF REPORT], font: latin-sans, fs: 12pt, weight: "bold", above: 10pt, sticky: true)
    for p in f("brief_report").split("\n").filter(has) { row(p, font: latin-serif) }
  }
  if has(s("bibliography")) {
    row([参考文献], fs: 12pt, weight: "bold", above: 15pt, below: 9.5pt, sticky: true)
    render-bib(s("bibliography"), size: 10.5pt, leading: 9.5pt, hanging-indent: 2em)
  }
}
