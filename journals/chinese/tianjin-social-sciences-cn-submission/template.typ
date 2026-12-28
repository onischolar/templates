#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  show: oni-figures.with(layout: p => {
    let cap = block(width: 100%, sticky: p.above, below: if p.above {5pt} else {0pt}, above: if p.above {0pt} else {5pt}, {
      set text(font: zh-serif, size: 10.5pt, top-edge: 10.5pt, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt, justify: false)
      align(center, p.captions)
    })
    if p.above { p.words; cap; align(center, p.body) } else { align(center, p.body); cap }
    if p.note != none {
      block(width: 100%, above: 3pt, align(left, text(size: 9pt, p.note)))
    }
    p.footnotes
  })
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let has(v) = v not in (none, "", [], [ ], ())
  let authors = if meta.is_blind {()} else {meta.authors}
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: center)
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 12pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6pt, spacing: 6pt, justify: true)
  let row(c, fs: 12pt, face: zh-serif, where: left, pitch: 18pt, gap: 3pt, weight: "regular", sticky: false) = if has(c) {
    block(width: 100%, above: gap, below: gap, sticky: sticky, {
      set text(font: face, size: fs, weight: weight, top-edge: fs, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: pitch - fs, spacing: pitch - fs, justify: where == left)
      align(where, c)
    })
  }
  let mails = authors.map(a => a.at("email", default: "")).filter(has).dedup()
  let identity = authors.len() > 0 or ("author_bio", "funding", "correspondence", "contact").any(k => has(get(k)))
  // The editorial office requires an anonymous article body; identity is a separate first sheet.
  if not meta.is_blind and identity {
    row([作者信息], fs: 18pt, face: zh-strong, pitch: 26pt, where: center, weight: "bold", gap: 12pt, sticky: true)
    row(meta.title, fs: 16pt, face: zh-strong, pitch: 24pt, where: center, weight: "bold", gap: 8pt)
    for (i, a) in authors.enumerate() {
      row([#strong[作者 #(i+1)：]#a.name#if has(a.at("name_en", default: "")) {[（#a.name_en）]}], sticky: true)
      let names = a.affiliation_list.map(u => u.name).filter(has).dedup()
      if names.len() > 0 { row([单位：#names.join("；")]) }
      let addresses = a.affiliation_list.map(u => u.at("name_en", default: "")).filter(has).dedup()
      if addresses.len() > 0 { row([Affiliation: #addresses.join("; ")], face: latin-serif) }
    }
    for (k, label) in (("author_bio", "作者简介："), ("funding", "基金项目："), ("correspondence", "通信作者："), ("contact", "联系方式：")) {
      if has(get(k)) { row([#strong(label)#get(k)]) }
    }
    if mails.len() > 0 { row([#strong[电子邮箱：]#mails.join("；")]) }
    if has(slot("acknowledgements")) { row([#strong[致谢：]#slot("acknowledgements")]) }
    pagebreak(weak: true)
  }
  // Native notes use a physical-page-local ordinal while retaining their semantic links.
  set footnote.entry(separator: line(length: 35%, stroke: .5pt), clearance: 8pt, gap: 4pt, indent: 0pt)
  show footnote.entry: set text(font: zh-serif, size: 10pt, top-edge: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  show footnote.entry: it => { show super: s => s.body; it }
  row(meta.title, fs: 18pt, face: zh-strong, pitch: 26pt, where: center, weight: "bold", gap: 12pt, sticky: true)
  if has(slot("abstract")) { row([#strong[摘　要：]#slot("abstract")], fs: 11pt, pitch: 17pt) }
  if meta.keywords_list.len() > 0 { row([#strong[关键词：]#meta.keywords_list.join("；")], fs: 11pt, pitch: 17pt) }
  let hnum(..args) = {
    let n = args.pos()
    if n.len() == 1 { numbering("一、", n.last()) }
    else if n.len() == 2 { numbering("（一）", n.last()) }
    else if n.len() == 3 { numbering("1.", n.last()) }
    else if n.len() == 4 { numbering("（1）", n.last()) }
    else { numbering("1.1", ..n) }
  }
  set heading(numbering: hnum, supplement: [节])
  show heading: set text(font: zh-strong, size: 12pt, weight: "bold", top-edge: 12pt)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): set text(size: 14pt, top-edge: 14pt)
  show heading: set par(first-line-indent: 0pt, leading: 6pt, justify: false)
  show heading: set block(above: 8pt, below: 6pt, sticky: true)
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.5em))
  show figure: set block(above: 6pt, below: 6pt)
  set table(align: left + top)
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5.25pt, justify: false)
  set math.equation(numbering: "(1)", number-align: end)
  if has(slot("body")) { slot("body") }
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
  let manual = slot("bib_manual")
  if has(manual) { footnote(manual) }
  if has(get("title_en")) { row(get("title_en"), fs: 14pt, face: latin-serif, pitch: 20pt, where: center, weight: "bold", gap: 10pt, sticky: true) }
  if has(slot("abstract-en")) { row([#strong[Abstract: ]#slot("abstract-en")], fs: 11pt, face: latin-serif, pitch: 17pt) }
  if meta.keywords_en_list.len() > 0 { row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")], fs: 11pt, face: latin-serif, pitch: 17pt) }
}
