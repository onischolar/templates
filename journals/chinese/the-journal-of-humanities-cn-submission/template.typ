#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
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
  set page(paper: "a4", margin: (left: 76.5pt, right: 76.5pt, top: 90pt, bottom: 72pt), numbering: "1", number-align: center)
  set text(font: zh-serif, size: 9.7pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 7.3pt, spacing: 7.3pt, justify: true)
  let row(c, font: zh-serif, size: 10.5pt, weight: "regular", where: left, above: 0pt, below: 0pt, sticky: false) = if has(c) {
    block(width: 100%, above: above, below: below, sticky: sticky, {
      set text(font: font, size: size, weight: weight)
      set par(first-line-indent: 0pt, leading: 7.3pt, spacing: 7.3pt, justify: where == left)
      align(where, c)
    })
  }
  let title() = {
    row(meta.title, font: zh-strong, size: 22.5pt, weight: "regular", where: center, above: 22pt, below: 18pt, sticky: true)
    if has(f("subtitle")) {row([——#f("subtitle")], font: zh-kai, size: 13.7pt, where: center, below: 11pt, sticky: true)}
  }
  let private-key = ("author_bio", "correspondence", "contact", "funding")
  // The identity sheet is independent of the anonymizable research text.
  if not meta.is_blind and (people.len() > 0 or private-key.any(k => has(f(k)))) {
    title()
    row(names, font: zh-kai, size: 14pt, where: center, below: 14pt)
    if units.len() > 0 {row([（#aff）], where: center, below: 10.5pt)}
    let en-authors = people.map(a => a.at("name_en", default: "")).filter(has).join(", ")
    row(en-authors, font: latin-serif, size: 10.5pt, where: center, below: 5.25pt)
    let en-units = all.map(a => a.at("name_en", default: "")).filter(has).dedup()
    if en-units.len() > 0 {row([(#en-units.join("; "))], font: latin-serif, where: center, below: 10.5pt)}
    if has(f("author_bio")) {row([#strong[作者简介：]#f("author_bio")])}
    if has(f("correspondence")) {row([#strong[通信作者：]#f("correspondence")])}
    if has(f("contact")) {row([#strong[通信信息：]#f("contact")])}
    if email.len() > 0 {row([#strong[电子邮箱：]#email.join("；")])}
    if has(f("funding")) {
      row([#strong[基金项目：]#f("funding")], size: 9pt)
    }
    pagebreak()
  }
  title()
  if has(s("abstract")) {pad(x:41pt,row([#h(2em)#text(font: zh-strong)[内容提要　]#s("abstract")],font:zh-fangsong,size:9.7pt,below:4pt))}
  if meta.keywords_list.len() > 0 {pad(x:41pt,row([#h(2em)#text(font: zh-strong)[关键词　]#meta.keywords_list.join("　")],font:zh-fangsong,size:9.7pt,below:4pt))}
  if has(f("clc")) or has(f("document_code")) {
    row([#if has(f("clc")) {[#strong[中图分类号：]#f("clc")]}#if has(f("document_code")) {h(2em);[#strong[文献标志码：]#f("document_code")]}],size:8.5pt,below:5.25pt)
  }
  // The consecutive semantic footnotes display a fresh circled sequence on each page.
  set footnote.entry(separator: line(length: 30%, stroke: .4pt), gap: 3pt, clearance: 8pt, indent: 0pt)
  show footnote.entry: set text(font: zh-serif, size: 8pt, top-edge: 1em, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
  show footnote.entry: it => {show super: sub => sub.body; it}
  let hnum(..args) = {
    let n = args.pos()
    if n.len() == 1 {numbering("一、", n.last())}
    else if n.len() == 2 {numbering("1.", n.last())}
    else if n.len() == 3 {numbering("（1）", n.last())}
    else if n.len() == 4 {numbering("①", n.last())}
    else {numbering("a.", n.last())}
  }
  set heading(numbering: hnum, supplement: [节])
  show heading.where(level: 1): set text(font: zh-strong, size: 9.7pt, weight: "bold")
  show heading.where(level: 1): set par(first-line-indent: 0pt, leading: 7pt, spacing: 7pt, justify: false)
  show heading.where(level: 1): set block(above: 7.3pt, below: 7.3pt, sticky: true)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set text(font: zh-serif, size: 9.7pt, weight: "regular")
  show heading.where(level: 2): set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 2): set block(above: 5.25pt, below: 5.25pt, sticky: true)
  show heading.where(level: 2): it => pad(left: 21pt, it)
  show heading.where(level: 3): set text(font: zh-serif, size: 9.7pt, weight: "regular")
  show heading.where(level: 3): set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 3): set block(above: 5.25pt, below: 5.25pt, sticky: true)
  show heading.where(level: 3): it => pad(left: 21pt, it)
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
  set table(align: left + top, inset: (x: 4pt, y: 3pt), stroke: .35pt)
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  if has(s("body")) {oni-run-in-headings(s("body"), levels: (4, 5))}
  if has(s("appendix")) {
    let appendix-content = s("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        oni-run-in-headings(appendix-content, levels: (4, 5))
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if not meta.is_blind and has(s("acknowledgements")) {row([#strong[致谢：]#s("acknowledgements")])}
  // The current detailed rules and published specimen use full citations in footnotes.
  // An expressly supplied bibliography remains available rather than being discarded.
  let manual = s("bib_manual")
  if has(manual) {
    heading(numbering: none)[参考文献]
    manual
  }
  if has(f("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len() > 0 {
    v(10.5pt)
    row(f("title_en"), font: latin-serif, size: 12pt, weight: "bold", where: center, below: 5.25pt, sticky: true)
    if has(s("abstract-en")) {row([#strong[Summary: ]#s("abstract-en")], font: latin-serif)}
    if meta.keywords_en_list.len() > 0 {row([#strong[Key words: ]#meta.keywords_en_list.join("; ")], font: latin-serif, above: 5.25pt)}
  }
}
