#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]), layout: p => {
    let caps = block(width: 100%, sticky: p.above, above: if p.above {0pt} else {5pt}, below: if p.above {5pt} else {0pt}, {
      set text(font: zh-strong, size: 9pt, top-edge: 9pt, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: 5.5pt, spacing: 5.5pt, justify: false)
      align(center, p.captions)
    })
    let note = if p.note != none {
      block(width: 100%, above: 3pt, below: 3pt, {
        set text(font: zh-serif, size: 9pt)
        set par(first-line-indent: 0pt, leading: 5pt, justify: false)
        align(left, p.note)
      })
    }
    if p.above { p.words; caps; align(center, p.body); note }
    else { align(center, p.body); caps; note }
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
  let names(en: false) = people.map(a => {
    let name = a.at(if en {"name_en"} else {"name"}, default: "")
    let ids = a.affiliation_list.filter(u => has(u.name) and (not en or en-unit(u) != none))
      .map(u => str(units.position(x => x.name == u.name)+1)).dedup()
    if has(name) {
      [#name#if ids.len() > 0 or corresponding(a) {super(ids.join(",") + if corresponding(a) {"*"} else {""})}]
    }
  }).filter(has).join(if en {[, ]} else {[，]})
  let addresses(en: false) = units.enumerate().filter(((i,u)) => not en or en-unit(u) != none)
    .map(((i,u)) => [#(i+1). #if en {en-unit(u).name_en} else {u.name}])
    .join(if en {[; ]} else {[；]})
  let hdr = context {
    if counter(page).get().first() == 1 {
      set text(font: zh-serif, size: 9pt)
      set par(first-line-indent: 0pt)
      pad(left: 30mm, [微电子学])
      line(length: 100%, stroke: .6pt)
      v(1pt)
      line(length: 100%, stroke: .4pt)
    } else { line(length: 100%, stroke: .5pt) }
  }
  let frame = (paper: "a4", margin: (x: 20mm, y: 25.4mm), header: hdr, header-ascent: 22pt, numbering: "1", number-align: center)
  set document(title: meta.title, author: people.map(a => a.name))
  set page(..frame, columns: if has(s("body")) {2} else {1})
  set columns(gutter: 21.25pt)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 4.65pt, spacing: 4.65pt, justify: true)
  let row(c, fs: 10.5pt, font: zh-serif, pitch: 15.15pt, weight: "regular", where: left, above: 0pt, below: 0pt, sticky: false) = if has(c) {
    block(width: 100%, above: above, below: below, sticky: sticky, {
      set text(font: font, size: fs, weight: weight, top-edge: fs, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: calc.max(1pt, pitch - fs), spacing: calc.max(1pt, pitch - fs), justify: where == left)
      align(where, c)
    })
  }
  let first(note: none) = {
    row([#meta.title#note], fs: 22pt, font: zh-strong, pitch: 30pt, where: center, above: 15.15pt, below: 8pt, weight: "regular", sticky: true)
    row(names(), fs: 10.5pt, font: zh-kai, pitch: 17pt, where: center, below: 3pt)
    if has(addresses()) { row([（#addresses()）], fs: 9pt, font: zh-serif, pitch: 13pt, where: center, below: 6pt) }
    if has(s("abstract")) { row([#h(21pt)#text(font: zh-strong)[摘要：]#s("abstract")], font: zh-kai) }
    if meta.keywords_list.len() > 0 { row([#h(21pt)#text(font: zh-strong)[关键词：]#text(font: zh-kai, meta.keywords_list.join("；"))]) }
    if has(f("clc")) or has(f("document_code")) {
      row([#h(21pt)#if has(f("clc")) {[#text(font: zh-strong)[中图分类号：]#f("clc")　]}#if has(f("document_code")) {[#strong[文献标识码：]#f("document_code")　]}])
    }
    row(f("title_en"), fs: 14pt, font: latin-serif, pitch: 21pt, where: center, weight: "bold", above: 6pt, below: 5pt, sticky: true)
    row(names(en: true), fs: 10.5pt, font: latin-serif, pitch: 17pt, where: center)
    if has(addresses(en: true)) { row([(#addresses(en: true))], fs: 7.5pt, font: latin-serif, pitch: 12pt, where: center, below: 5pt) }
    if has(s("abstract-en")) { row([#h(21pt)#strong[Abstract: ]#s("abstract-en")], fs: 9pt, font: latin-serif, pitch: 13pt) }
    if meta.keywords_en_list.len() > 0 { row([#h(21pt)#strong[Key words: ]#meta.keywords_en_list.join("; ")], font: latin-serif, pitch: 13pt) }
  }
  let notes = ()
  if not meta.is_blind {
    if has(f("received")) { notes.push([#strong[收稿日期：]#f("received")]) }
    if has(f("funding")) { notes.push([#strong[基金项目：]#f("funding")]) }
    let contact = (f("contact"), f("correspondence"), people.filter(a => a.at("corresponding", default: false)).map(a => a.at("email", default: "")).filter(has).dedup().join("；")).filter(has).join("；")
    if has(contact) { notes.push([#strong[通信联系：]#contact]) }
  }
  let first-note = if notes.len() > 0 {
    footnote(numbering: _ => [], {
      set text(font: zh-serif, size: 9pt)
      set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
      for n in notes { n; parbreak() }
    })
  }
  context {
    if not has(s("body")) {
      first(note: first-note)
      if notes.len() > 0 { counter(footnote).update(0) }
    } else if measure(first(), width: 170mm).height > 620pt {
      set page(..frame, columns: 1)
      first(note: first-note)
      if notes.len() > 0 { counter(footnote).update(0) }
    } else {
      place(top, scope: "parent", float: true, clearance: 8pt, first())
      if notes.len() > 0 { first-note; counter(footnote).update(0) }
    }
  }
  set footnote.entry(separator: line(length: 32%, stroke: .4pt), clearance: 6pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  set heading(numbering: "1.1")
  show heading: set text(font: zh-strong, size: 10.5pt, top-edge: 10.5pt, bottom-edge: 0pt)
  show heading.where(level: 1): set text(font: zh-fangsong, size: 14pt, top-edge: 14pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: 4.65pt, justify: false)
  show heading: set block(above: 6pt, below: 6pt, sticky: true)
  show heading.where(level: 1): h => {
    if h.numbering != none and h.body in ([引言], [前言], [绪论]) {
      block(sticky: true, width: 100%, [0 #h.body])
      counter(heading).update(0)
    } else { h }
  }
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.5em))
  show figure: set block(above: 6pt, below: 6pt)
  set table(align: left + top)
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, justify: false)
  set math.equation(numbering: "(1)", number-align: end)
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
  if has(s("bibliography")) {
    row([参考文献：], font: zh-strong, weight: "bold", above: 6pt, below: 5pt, sticky: true)
    render-bib(s("bibliography"), size: 9pt, leading: 5pt, hanging-indent: 2em)
  }
  if not meta.is_blind and has(f("author_bio")) {
    row([#strong[作者简介：]#f("author_bio")], fs: 9pt, pitch: 14pt, above: 6pt)
  }
}
