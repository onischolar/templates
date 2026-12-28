#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(layout: p => {
    let caps = block(width: 100%, sticky: p.above, above: if p.above {0pt} else {4pt}, below: if p.above {6pt} else {0pt}, {
      set text(font: zh-serif, size: 9pt, weight: "regular", top-edge: 9pt, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
      align(center, p.captions)
    })
    let note = if p.note != none {
      block(width: 100%, above: 3pt, below: 3pt, {
        set text(font: zh-serif, size: 9pt)
        set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
        align(left, p.note)
      })
    }
    if p.above {p.words; caps; align(center,p.body); note}
    else {align(center,p.body); caps; note}
    p.footnotes
  })
  let has(v) = v not in (none, [], [ ], "", ())
  let s(k) = slots.at(k, default: none)
  let f(k) = meta.at(k, default: "")
  let people = if meta.is_blind {()} else {meta.authors}
  let all = people.map(a => a.affiliation_list).flatten()
  let units = all.map(a => a.name).filter(has).dedup()
  let idx(u) = str(units.position(x => x == u) + 1)
  let names = people.map(a => {
    let us = a.affiliation_list.map(x => x.name).filter(x => x in units).dedup().map(idx)
    if has(a.name) {[#a.name#if units.len() > 1 and us.len() > 0 {super(us.join(","))}]}
  }).filter(has).join("　")
  let aff = units.enumerate().map(((i,u)) => [#if units.len() > 1 {[(#(i+1)) ]}#u]).join("；")
  let email = people.map(a => a.at("email", default: "")).filter(has).dedup()
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: (left: 70pt, right: 70pt, top: 73pt, bottom: 73pt), numbering: "1", number-align: center)
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 8pt, spacing: 8pt, justify: true)
  let row(c, font: zh-serif, size: 10.5pt, weight: "regular", where: left, above: 0pt, below: 0pt, sticky: false) = if has(c) {
    block(width: 100%, above: above, below: below, sticky: sticky, {
      set text(font: font, size: size, weight: weight)
      set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: where == left)
      align(where, c)
    })
  }
  set footnote(numbering: "①")
  set footnote.entry(separator: line(length: 30%, stroke: .4pt), gap: 3pt, clearance: 8pt, indent: 0pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt, top-edge: 1em, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: true)
  show footnote.entry: it => {show super: sub => sub.body; it}
  let info = if meta.is_blind {()} else {
    let fields = (
      ("投稿日期", f("received")),
      ("基金项目", f("funding")),
      ("作者简介", f("author_bio")),
      ("通信作者", f("correspondence")),
      ("联系方式", f("contact")),
      ("通信地址", f("address")),
    )
    fields.filter(x => has(x.last())).map(x => [#text(font:zh-strong)[［#x.first()］]#x.last()])
  }
  let title-note = if info.len() > 0 {
    [#footnote(numbering: _ => [], info.join(parbreak()))<xjnu-metadata-note>]
  }
  row([#meta.title#title-note], font: zh-serif, size: 22pt, weight:"bold", where: center, above: 14pt, below: 15pt, sticky: true)
  if info.len() > 0 {counter(footnote).update(0)}
  if has(f("subtitle")) {row([——#f("subtitle")], font: zh-serif, size: 14pt, where: center, below: 10pt, sticky: true)}
  row(names, font: zh-kai, size: 12pt, where: center, below: 8pt, sticky: true)
  if units.len() > 0 {row([（#aff）], size: 9pt, where: center, below: 10pt, sticky: true)}
  if has(s("abstract")) {pad(x:27pt,row([#text(font:zh-strong)[摘　要：]#s("abstract")],font:zh-kai,size:10.5pt,below:4pt))}
  if meta.keywords_list.len() > 0 {pad(x:27pt,row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],font:zh-kai,size:10.5pt,below:4pt))}
  if has(f("clc")) or has(f("document_code")) {
    pad(x:27pt,row([#if has(f("clc")){[#strong[中图分类号：]#f("clc")]}#if has(f("document_code")){h(1em);[#strong[文献标识码：]#f("document_code")]}],size:9pt,below:5pt))
  }
  let hnum(..args) = {
    let n = args.pos()
    if n.len() == 1 {numbering("一、", n.last())}
    else if n.len() == 2 {numbering("（一）", n.last())}
    else if n.len() == 3 {numbering("1.", n.last())}
    else if n.len() == 4 {numbering("①", n.last())}
    else {numbering("a.", n.last())}
  }
  set heading(numbering: hnum, supplement: [节])
  show heading.where(level: 1): set text(font: zh-sans, size: 14pt, weight: "bold")
  show heading.where(level: 1): set par(first-line-indent: 0pt, leading: 7pt, spacing: 7pt, justify: false)
  show heading.where(level: 1): set block(above: 7.3pt, below: 7.3pt, sticky: true)
  show heading.where(level: 1): set align(left)
  show heading.where(level: 2): set text(font: zh-sans, size: 12pt, weight: "bold")
  show heading.where(level: 2): set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 2): set block(above: 5.25pt, below: 5.25pt, sticky: true)
  show heading.where(level: 2): it => pad(left: 24pt, it)
  show heading.where(level: 3): set text(font: zh-serif, size: 12pt, weight: "regular")
  show heading.where(level: 3): set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 3): set block(above: 5.25pt, below: 5.25pt, sticky: true)
  show heading.where(level: 3): it => pad(left: 24pt, it)
  show heading.where(level: 4): it => [#if it.numbering != none {counter(heading).display(it.numbering)}#it.body。]
  show heading.where(level: 5): it => [#if it.numbering != none {counter(heading).display(it.numbering)}#it.body。]
  show quote.where(block: true): it => block(width: 100%, {
    set text(font: zh-kai, size: 10.5pt)
    set par(first-line-indent: (amount: 2em, all: true), leading: 7.3pt, spacing: 7.3pt)
    pad(left: 21pt, it.body)
  })
  set figure(numbering: "1", gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  set figure.caption(separator: h(.5em))
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure: set block(above: 5.25pt, below: 5.25pt)
  set table(align: left + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  if has(s("body")) {oni-run-in-headings(s("body"), levels: (4, 5))}
  let render-appendix(doc, lab: "附录", formula-label: [式], flow: x => x, heading-style: none) = {
    counter(heading).update(0)
    set heading(supplement: lab, numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { lab + " " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    show heading.where(level: 1): h => if heading-style == none { h } else { context {
      let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
      heading-style(if n == [] { h.body } else { [#n #h.body] })
    }}
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      show math.equation.where(block: true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: formula-label)
      flow(content)
    }
    if cuts.len() == 0 {
      heading(numbering: none)[#lab A]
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
  if has(s("appendix")) {
    render-appendix(s("appendix"),flow:x=>oni-run-in-headings(x,levels:(4, 5)))
  }
  if not meta.is_blind and has(s("acknowledgements")) {row([#strong[致谢：]#s("acknowledgements")])}
  // The signed September 2026 guidelines give page-footnote reference examples.
  // An expressly supplied bibliography remains available rather than being discarded.
  let manual = s("bib_manual")
  if has(manual) {
    heading(numbering: none)[参考文献]
    manual
  }
  if has(f("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len() > 0 {
    v(10.5pt)
    row(f("title_en"), font: latin-serif, size: 12pt, weight: "bold", where: center, below: 5.25pt, sticky: true)
    row(people.map(a => a.at("name_en",default:"")).filter(has).join(", "), font:latin-serif, size:10.5pt, where:center, below:4pt, sticky:has(s("abstract-en")))
    let en-units = all.map(a=>a.at("name_en",default:"")).filter(has).dedup()
    if en-units.len()>0 {row([(#en-units.join("; "))],font:latin-serif,size:9pt,where:center,below:4pt,sticky:has(s("abstract-en")))}
    if has(s("abstract-en")) {
      context {
        let short=measure(s("abstract-en"),width:140mm).height < 90pt
        row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,sticky:short and meta.keywords_en_list.len() > 0)
      }
    }
    if meta.keywords_en_list.len() > 0 {row([#strong[Key words: ]#meta.keywords_en_list.join("; ")], font: latin-serif, above: 5.25pt)}
  }
  if not meta.is_blind {
    if email.len()>0 {row([电子邮箱：#email.join("；")],size:9pt)}
  }
}
