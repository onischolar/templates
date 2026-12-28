#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(layout: p => {
    let caps = block(width: 100%, sticky: p.above, above: if p.above {0pt} else {5pt}, below: if p.above {5pt} else {0pt}, {
      set text(font: zh-kai, size: 9pt, top-edge: 9pt, bottom-edge: 0pt)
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
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: (x: 90pt, y: 72pt), numbering: "1", number-align: center)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 2.6pt, spacing: 2.6pt, justify: true)
  let row(c, fs: 10.5pt, font: zh-serif, pitch: 13.1pt, weight: "regular", where: left, above: 0pt, below: 0pt, sticky: false) = if has(c) {
    block(width: 100%, above: above, below: below, sticky: sticky, {
      set text(font: font, size: fs, weight: weight, top-edge: fs, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: calc.max(1pt, pitch - fs), spacing: calc.max(1pt, pitch - fs), justify: where == left)
      align(where, c)
    })
  }
  let first(note: none) = {
    row(f("section"), fs: 9pt, pitch: 12pt, where: right, below: 3pt)
    row([#meta.title#note], fs: 16pt, font: zh-strong, pitch: 20pt, where: center, above: 6pt, below: 6pt, weight: "bold", sticky: true)
    row(names(), fs: 12pt, font: zh-kai, pitch: 15pt, where: center, below: 3pt)
    if has(addresses()) { row([（#addresses()）], fs: 7.5pt, font: zh-serif, pitch: 10pt, where: center, below: 6pt) }
    if has(s("abstract")) { row([#h(21pt)#text(font: zh-strong)[摘要：]#s("abstract")], fs: 9pt, font: zh-kai, pitch: 12pt) }
    if meta.keywords_list.len() > 0 { row([#h(21pt)#text(font: zh-strong)[关键词：]#text(font: zh-kai, meta.keywords_list.join("；"))], fs: 9pt, pitch: 12pt) }
    if has(f("clc")) or has(f("document_code")) {
      row([#h(21pt)#if has(f("clc")) {[#text(font: zh-strong)[中图分类号：]#f("clc")　]} #if has(f("document_code")) {[#strong[文献标识码：]#f("document_code")　]}], fs:9pt, pitch:12pt)
    }
    row(f("title_en"), fs: 16pt, font: latin-serif, pitch: 20pt, where: center, weight: "bold", above: 6pt, below: 5pt, sticky: true)
    row(names(en: true), fs: 10.5pt, font: latin-serif, pitch: 17pt, where: center)
    if has(addresses(en: true)) { row([(#addresses(en: true))], fs: 7.5pt, font: latin-serif, pitch: 12pt, where: center, below: 5pt) }
    if has(s("abstract-en")) { row([#h(21pt)#strong[Abstract: ]#s("abstract-en")], fs: 9pt, font: latin-serif, pitch: 13pt) }
    if meta.keywords_en_list.len() > 0 { row([#h(21pt)#strong[Key words: ]#meta.keywords_en_list.join("; ")], font: latin-serif, pitch: 13pt) }
  }
  first()
  set footnote.entry(separator: line(length: 32%, stroke: .4pt), clearance: 6pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  set heading(numbering: "1.1")
  show heading: set text(font: zh-serif, size: 10.5pt, top-edge: 10.5pt, bottom-edge: 0pt)
  show heading.where(level: 1): set text(font: zh-serif, size: 12pt, top-edge: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: 2.6pt, justify: false)
  show heading: set block(above: 6pt, below: 6pt, sticky: true)
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.5em))
  show figure: set block(above: 6pt, below: 6pt)
  set table(align: left + top)
  show table.cell: set text(font: zh-kai, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, justify: false)
  set math.equation(numbering: "(1)", number-align: end)
  if has(s("body")) { s("body") }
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
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if not meta.is_blind and has(s("acknowledgements")) { row([#strong[致谢：]#s("acknowledgements")]) }
  if has(s("bibliography")) {
    row([参考文献：], font: zh-strong, weight: "bold", above: 6pt, below: 5pt, sticky: true)
    render-bib(s("bibliography"), size: 9pt, leading: 5pt, hanging-indent: 2em)
  }
  if not meta.is_blind {
    if has(f("funding")) { row([#strong[基金项目：]#f("funding")], fs: 9pt, pitch: 12pt, above: 6pt) }
    if has(f("author_bio")) { row([#strong[作者简介：]#f("author_bio")], fs: 9pt, pitch: 12pt, above: 3pt) }
    let contact = (f("contact"), f("correspondence"), people.filter(a => a.at("corresponding", default: false)).map(a => a.at("email", default: "")).filter(has).dedup().join("；")).filter(has).join("；")
    if has(contact) { row([#strong[通信联系：]#contact], fs: 9pt, pitch: 12pt, above: 3pt) }
  }
  if not meta.is_blind and has(f("reviewers")) {
    row([#strong[推荐审稿专家：]#f("reviewers")], fs: 10.5pt, pitch: 13.1pt, above: 6pt)
  }
}
