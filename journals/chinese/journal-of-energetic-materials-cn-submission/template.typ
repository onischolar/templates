#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-caption-en-above
  let s(k) = slots.at(k, default: none)
  let g(k) = meta.at(k, default: "")
  let has(x) = x not in (none, [], [ ], "", ())
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let all-units = authors.map(a => a.affiliation_list).flatten()
  let units = all-units.filter(u => has(u.name)).dedup(key: u => u.name)
  let en-unit(n) = all-units.find(u => u.name == n and has(u.at("name_en", default: "")))
  let name-line(english: false) = authors.filter(a => not english or has(a.at("name_en", default: ""))).map(a => {
    let n = if english { a.name_en } else { a.name }
    let ids = a.affiliation_list.filter(u => has(u.name)).map(u => str(units.position(x => x.name == u.name) + 1)).dedup()
    [#n#if ids.len() > 0 and units.len() > 1 { super(ids.join(",")) }#if a.at("corresponding", default: false) { super(text("*")) }]
  }).join(if english {[, ]} else {[，]})
  let unit-line(english: false) = units.enumerate().filter(((i, u)) => not english or en-unit(u.name) != none).map(((i, u)) => {
    [#if units.len() > 1 { [#(i + 1). ] }#if english { en-unit(u.name).name_en } else { u.name }]
  }).join(if english {[; ]} else {[；]})
  let row(c, size: 9pt, font: zh-serif, bold: false, pos: left, above: 3pt, below: 3pt) = block(width: 100%, above: above, below: below, {
    set par(first-line-indent: 0pt, leading: 3.5pt, spacing: 3.5pt, justify: pos == left)
    align(pos, text(c, size: size, font: font, weight: if bold { "bold" } else { "regular" }, top-edge: size, bottom-edge: 0pt))
  })
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (top: 2.8cm, bottom: 1.8cm, x: 1.8cm), header-ascent: 12pt, header: context {
    set text(font: zh-serif, size: 9pt)
    set par(first-line-indent: 0pt)
    [含能材料#h(1fr)#counter(page).display("1")]
  })
  set text(font: zh-serif, lang: "zh", size: 10.5pt, top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 5.9pt, spacing: 5.9pt, justify: true)
  set footnote.entry(separator: line(length: 35mm, stroke: .5pt), clearance: 10pt, gap: 4pt, indent: 0pt)
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  let notes = if named {
    let corr = authors.filter(a => a.at("corresponding", default: false) and has(a.at("email", default: ""))).map(a => [#a.name，E-mail：#a.email])
    (
      if has(g("received_date")) { [收稿日期：#g("received_date")] } else { none },
      if has(g("funding")) { [基金项目：#g("funding")] } else { none },
      if has(g("author_bio")) { [作者简介：#g("author_bio")] } else { none },
      if has(g("corresponding_details")) { [通信作者：#g("corresponding_details")] } else if corr.len() > 0 { [通信作者：#corr.join([；])] } else { none },
    ).filter(has)
  } else { () }
  row([#meta.title#if notes.len() > 0 { footnote(numbering: _ => "*", notes.join(linebreak())) }], size: 16pt, font: zh-strong, bold: true, pos: center, above: 24.6pt, below: 8.2pt)
  if authors.len() > 0 { row(name-line(), size: 12pt, pos: center) }
  if units.len() > 0 { row([（#unit-line()）], pos: center) }
  if has(s("abstract")) { row([#strong[摘　要：]#s("abstract")]) }
  if meta.keywords_list.len() > 0 { row([#strong[关键词：]#meta.keywords_list.join("；")]) }
  if has(g("classification")) or has(g("document_code")) {
    row([#if has(g("classification")) { [#strong[中图分类号：]#g("classification")] }#if has(g("document_code")) { [　#strong[文献标志码：]#g("document_code")] }])
  }
  set heading(numbering: "1.1")
  show heading: set block(sticky: true, above: 8pt, below: 5.9pt)
  show heading: set par(first-line-indent: 0pt, leading: 5.9pt, spacing: 5.9pt)
  show heading.where(level: 1): set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading.where(level: 2): set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show heading.where(level: 3): set text(font: zh-serif, size: 10.5pt, weight: "bold")
  show heading.where(level: 4): set text(font: zh-serif, size: 10.5pt)
  show figure: set block(above: 8pt, below: 8pt)
  show figure.where(kind: image): set figure(supplement: [图], numbering: "1")
  show figure.where(kind: table): set figure(supplement: [表], numbering: "1")
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 9pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 3.5pt, spacing: 3.5pt)
  show figure.caption.where(position: top): set block(sticky: true)
  show table: set text(size: 9pt)
  show table: set par(first-line-indent: 0pt, leading: 3.5pt, spacing: 3.5pt)
  set table(align: left + top, inset: (x: 2.5pt, y: 2.5pt))
  set math.equation(numbering: "(1)", number-align: end)
  slots.body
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
  if named and has(s("acknowledgements")) {
    row([#strong[致谢：]#s("acknowledgements")])
  }
  if has(s("bibliography")) {
    heading(numbering: none)[参考文献]
    let translations = g("reference_translation").split("\n").map(l => l.split("｜")).filter(x => x.len() == 2 and has(x.last()))
    if translations.len() > 0 and slots.bib_entries.len() > 0 {
      let entries = slots.bib_entries.map(e => {
        let tr = translations.find(x => x.first() == e.key)
        if tr != none and e.lang == "zh" { e.insert("body", [#e.body#linebreak()#text(font: latin-serif, tr.last())]) }
        e
      })
      set text(size: 9pt)
      render-bib(s("bib_manual"), size: 9pt, leading: 3.5pt, entry-spacing: 3.5pt)
      oni-bib-default(entries: entries, leading: 3.5pt, entry-spacing: 3.5pt)
    } else { render-bib(s("bibliography"), size: 9pt, leading: 3.5pt, entry-spacing: 3.5pt) }
  }
  if has(g("title_en")) { row(g("title_en"), size: 14pt, font: latin-serif, bold: true, pos: center, above: 12pt) }
  if authors.any(a => has(a.at("name_en", default: ""))) { row(name-line(english: true), font: latin-serif, pos: center) }
  if units.any(u => en-unit(u.name) != none) { row(unit-line(english: true), size: 7.5pt, font: latin-serif, pos: center) }
  if has(s("abstract-en")) { row([#strong[Abstract: ]#s("abstract-en")], font: latin-serif) }
  if meta.keywords_en_list.len() > 0 { row([#strong[Key words: ]#meta.keywords_en_list.join("; ")], font: latin-serif) }
}
