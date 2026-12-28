#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align: left)
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let signed = not meta.is_blind
  let authors = if signed { meta.authors } else { () }
  let units = authors.map(a => a.affiliation_list).flatten().map(u => u.name).filter(has).dedup()
  let eng-unit(n) = {
    let u = authors.map(a => a.affiliation_list).flatten().find(u => u.name == n and has(u.at("name_en", default: "")))
    if u == none { n } else { u.name_en }
  }
  let names(english: false) = authors.filter(a => not english or a.at("name_en", default: "") not in (none, "")).map(a => {
    let ns = a.affiliation_list.map(u => u.name).filter(n => n in units).dedup()
    let ids = ns.map(n => str(units.position(x => x == n) + 1))
    [#if english and has(a.at("name_en", default: "")) { a.name_en } else { a.name }#if units.len() > 1 and ids.len() > 0 { super(ids.join(",")) }#if a.at("corresponding", default: false) { super("*") }]
  }).join(if english { ", " } else { "，" })
  let orgs(english: false) = units.enumerate().map(((k, u)) => {
    [#if units.len() > 1 { [#(k + 1). ] }#if english { eng-unit(u) } else { u }]
  }).join(if english { "; " } else { "；" })
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25mm, numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 10.5pt * .5, spacing: 10.5pt * .5, justify: true)
  set footnote.entry(separator: line(length: 35%, stroke: .4pt), clearance: 6pt, gap: 3pt, indent: 0pt)
  show footnote.entry: set text(size: 10.5pt, font: zh-serif, top-edge: 10.5pt, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: true)
  let row(x, size: 10.5pt, font: zh-serif, weight: "regular", where: left, above: 0pt, below: 0pt, sticky: false) = block(width: 100%, sticky: sticky, above: above, below: below, {
    set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: size * .5, spacing: size * .5, justify: where == left)
    align(where, x)
  })
  let notes = if signed {
    (
      if has(m("received_date")) { [收稿日期：#m("received_date")] },
      if has(m("accepted_date")) { [接受日期：#m("accepted_date")] },
      if has(m("funding")) { [基金项目：#m("funding")] },
      if has(m("funding_en")) { m("funding_en") },
      if has(m("author_bio")) { [作者简介：#m("author_bio")] },
      if has(m("corresponding_bio")) { [通讯作者：#m("corresponding_bio")] },
    ).filter(has)
  } else { () }
  row([#meta.title#if notes.len() > 0 { footnote(numbering: _ => [], notes.join(linebreak())) }], size: 22pt, weight: "bold", font: zh-serif, where: left, sticky: true, below: 7pt)
  if notes.len() > 0 { counter(footnote).update(0) }
  if authors.len() > 0 { row(names(), size: 16pt, font: zh-kai, where: left, sticky: true, below: 3pt) }
  if units.len() > 0 { row([（#orgs()）], size: 10.5pt, where: left, below: 6pt) }
  if has(s("abstract")) { row([#strong[摘要：]#s("abstract")], size: 10.5pt) }
  if meta.keywords_list.len() > 0 { row([#strong[关键词：]#meta.keywords_list.join("；")], size: 10.5pt) }
  if has(m("title_en")) { row(m("title_en"), size: 16pt, font: latin-serif, weight: "bold", where: left, above: 7pt, below: 5pt, sticky: true) }
  if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) { row(names(english: true), size: 12pt, font: latin-serif, where: left, sticky: true) }
  if units.len() > 0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) { row(emph([(#orgs(english: true))]), size: 10.5pt, font: latin-serif, where: left, below: 5pt) }
  if has(s("abstract-en")) { row([#strong[Abstract: ]#s("abstract-en")], size: 10.5pt, font: latin-serif) }
  if meta.keywords_en_list.len() > 0 { row([#strong[Key words: ]#meta.keywords_en_list.join("; ")], size: 10.5pt, font: latin-serif, below: 6pt) }
  let body = s("body")
  let heads = if body == none { () } else {
    body.fields().at("children", default: (body,)).filter(c => c.func() == heading)
  }
  let first = heads.at(0, default: none)
  let intro = first != none and first.body in ([引言], [前言])
  set heading(numbering: (..args) => {
    let n = args.pos()
    if intro {
      if n.first() == 1 { return [] }
      n.at(0) -= 1
    }
    numbering("1.1", ..n)
  }, supplement: [节])
  show heading: set text(font: zh-serif, size: 10.5pt, weight: "regular")
  show heading.where(level: 1): set text(size: 12pt)
  show heading.where(level: 2): set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show heading.where(level: 1): it => if intro and it.body in ([引言], [前言]) { [] } else { it }
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(sticky: true, above: 7pt, below: 7pt)
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.5em))
  show figure.caption: set text(size: 10.5pt, font: zh-serif)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  show figure.caption: set align(left)
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.where(kind: table): set align(left)
  show figure: set block(above: 6pt, below: 6pt)
  set table(align: left + top)
  show table.cell: set text(size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  body
  if signed and has(s("acknowledgements")) { row([#strong[致谢：]#s("acknowledgements")], above: 6pt) }
  let refs = if has(s("bibliography")) { s("bibliography") } else { s("bib_manual") }
  if has(refs) {
    row([参考文献], font: zh-strong, weight: "bold", sticky: true, above: 8pt, below: 4pt)
    set par(justify: false)
    render-bib(refs, size: 10.5pt, leading: 10.5pt * .5, entry-spacing: 10.5pt * .5)
  }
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
}
