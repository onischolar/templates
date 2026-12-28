#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]), layout: p => {
    let cap = block(width: 100%, sticky: p.above, above: if p.above {0pt} else {5pt}, below: if p.above {5pt} else {0pt}, {
      set text(font: zh-serif, size: 9pt, weight: "bold", top-edge: 9pt, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
      align(center, p.captions)
    })
    if p.above { p.words; cap; align(center, p.body) } else { align(center, p.body); cap }
    if p.note != none { block(width: 100%, above: 3pt, align(left, text(size: 8.5pt, p.note))) }
    p.footnotes
  })
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let has(v) = v not in (none, "", [], [ ], ())
  let people = if meta.is_blind {()} else {meta.authors}
  let raw = people.map(a => a.affiliation_list).flatten().filter(u => has(u.name))
  let units = raw.dedup(key: u => u.name)
  let en-unit(u) = raw.find(x => x.name == u.name and has(x.at("name_en", default: "")))
  let names(en: false) = people.map(a => {
    let name = a.at(if en {"name_en"} else {"name"}, default: "")
    let ids = a.affiliation_list.filter(u => has(u.name) and (not en or en-unit(u) != none)).map(u => str(units.position(v => v.name == u.name) + 1)).dedup()
    if has(name) { [#name#if units.len() > 1 and ids.len() > 0 {super(ids.join(","))}] }
  }).filter(has).join(if en {[, ]} else {[，]})
  let address(en: false) = units.enumerate().filter(((i, u)) => not en or en-unit(u) != none).map(((i, u)) => [
    #if units.len() > 1 { [#(i+1). ] }
    #if en {en-unit(u).name_en} else {u.name}
  ]).join(if en {[; ]} else {[；]})
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: (x: 72pt, y: 72pt), numbering: "1", number-align: center)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 4pt, spacing: 4pt, justify: true)
  set footnote.entry(separator: line(length: 55%, stroke: .5pt), clearance: 8pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 8.5pt, top-edge: 8.5pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  let notes = ()
  if not meta.is_blind {
    for (k, label) in (("funding", "基金项目："), ("author_bio", "作者简介：")) {
      if has(get(k)) { notes.push([#strong(label)#get(k)]) }
    }
    let mails = people.filter(a => a.at("corresponding", default: false)).map(a => a.at("email", default: "")).filter(has).dedup()
    let contact = (get("correspondence"), get("contact"), mails.join("；")).filter(has).join("；")
    if has(contact) { notes.push([#strong[通信作者：]#contact]) }
  }
  let front-note = if notes.len() > 0 { footnote(numbering: _ => [], { for n in notes { n; parbreak() } }) }
  let row(c, fs: 10.5pt, face: zh-serif, where: left, pitch: 16.5pt, gap: 3pt, weight: "regular", inset: 0pt, sticky: false) = if has(c) {
    block(width: 100%, above: gap, below: gap, inset: (x: inset), sticky: sticky, {
      set text(font: face, size: fs, weight: weight, top-edge: fs, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: pitch - fs, spacing: pitch - fs, justify: where == left)
      align(where, c)
    })
  }
  row([#meta.title#front-note], fs: 18pt, face: zh-strong, pitch: 26pt, where: center, gap: 14pt, sticky: true, weight: "bold")
  if notes.len() > 0 { counter(footnote).update(0) }
  row(names(), fs: 12pt, face: zh-kai, pitch: 19pt, where: center, gap: 6pt)
  if has(address()) { row([（#address()）], fs: 9.5pt, face: zh-kai, pitch: 15pt, where: center) }
  if has(slot("abstract")) { row([#strong[摘要：]#slot("abstract")], fs: 10.5pt, face: zh-kai, pitch: 16.5pt, inset: 13pt, gap: 6pt) }
  if meta.keywords_list.len() > 0 { row([#strong[关键词：]#meta.keywords_list.join("；")], fs: 10pt, face: zh-kai, pitch: 15pt, inset: 13pt) }
  let marks = ()
  for (k, l) in (("clc", "中图分类号："), ("document_code", "文献标志码：")) {
    if has(get(k)) { marks.push([#strong(l)#get(k)]) }
  }
  if marks.len() > 0 { row(marks.join(h(1.5em)), fs: 10pt, pitch: 15pt, inset: 13pt) }
  if has(get("title_en")) { row(get("title_en"), fs: 15pt, face: latin-serif, pitch: 20pt, where: center, weight: "bold", gap: 10pt, sticky: true) }
  row(emph(names(en: true)), fs: 11pt, face: latin-serif, pitch: 16pt, where: center)
  if has(address(en: true)) { row([(#address(en: true))], fs: 9.5pt, face: latin-serif, pitch: 15pt, where: center) }
  if has(slot("abstract-en")) { row([#strong[Abstract: ]#slot("abstract-en")], fs: 10.5pt, face: latin-serif, pitch: 16.5pt, gap: 5pt) }
  if meta.keywords_en_list.len() > 0 { row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")], fs: 10pt, face: latin-serif, pitch: 15pt) }
  v(8pt, weak: true)
  set heading(numbering: "1.1", supplement: [节])
  show heading: set text(font: zh-strong, size: 10.5pt, weight: "bold", top-edge: 10.5pt)
  show heading.where(level: 1): set text(size: 12pt, top-edge: 12pt)
  show heading: set par(first-line-indent: 0pt, leading: 6pt, justify: false)
  show heading: set block(above: 6pt, below: 6pt, sticky: true)
  show heading.where(level: 1): h => {
    if h.numbering != none and h.body in ([引言], [前言], [序言]) {
      counter(heading).update(0)
      text(font: zh-serif, weight: "regular", size: 10.5pt, h.body)
    } else { h }
  }
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.5em))
  show figure: set block(above: 7pt, below: 7pt)
  set table(align: left + top)
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  set math.equation(numbering: "(1)", number-align: end)
  if has(slot("body")) { slot("body") }
  if not meta.is_blind and has(slot("acknowledgements")) { row([#strong[致谢：]#slot("acknowledgements")]) }
  if has(slot("appendix")) {
    let appendix-content = slot("appendix")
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
  if has(slot("bibliography")) {
    block(width: 100%, sticky: true, above: 8pt, below: 5pt, text(font: zh-strong, size: 11pt)[参考文献])
    render-bib(slot("bibliography"), size: 9pt, leading: 5pt, hanging-indent: 1.5em)
  }
}
