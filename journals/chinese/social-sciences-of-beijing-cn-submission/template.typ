#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let present(x) = x not in (none, "", [], [ ])
  let param(k) = meta.at(k, default: "")
  let part(k) = slots.at(k, default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let institutions = authors.map(a => a.at("affiliation_list", default: ())).flatten()
  let units = institutions.map(a => a.name).filter(present).dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 7pt, spacing: 7pt, justify: true)
  // Explanatory footnotes are semantically collected, numbered and linked at the end of the body.
  let note-target(n) = label("bjss-note-" + str(n))
  set footnote(numbering: "(1)")
  set footnote.entry(separator: none, clearance: 0pt, gap: 0pt)
  show footnote.entry: _ => none
  show footnote: f => context {
    let n = counter(footnote).at(f.location()).first()
    super(link(note-target(n), numbering("(1)", n)))
  }
  let row(c, size: 10.5pt, font: zh-serif, weight: "regular", destination: left, gap: 5pt, stick: false) = block(
    width: 100%, below: gap, sticky: stick, {
      set text(size: size, font: font, weight: weight)
      set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: destination == left)
      align(destination, c)
    }
  )
  let byline(en: false) = authors.map(a => {
    let e = a.at("name_en", default: "")
    if en and present(e) { e } else { a.name }
    if a.at("corresponding", default: false) { super("*") }
  }).join(if en { ", " } else { "　" })

  row(meta.title, size: 20pt, font: zh-strong, weight: "bold", destination: center, gap: 12pt, stick: true)
  if present(param("subtitle")) { row([——#param("subtitle")], size: 15pt, destination: center, stick: true) }
  if authors.len() > 0 {
    row(byline(), size: 12pt, destination: center, stick: true)
    if units.len() > 0 { row([（#units.join("；")）], destination: center, stick: present(part("abstract"))) }
  }
  if present(part("abstract")) { row([#strong[摘　要：]#part("abstract")], stick: meta.keywords_list.len() > 0) }
  if meta.keywords_list.len() > 0 { row([#strong[关键词：]#meta.keywords_list.join("；")]) }
  let codes = ()
  for (k,l) in (("clc","中图分类号："),("document_code","文献标识码：")) {
    if present(param(k)) { codes.push([#strong[#l]#param(k)]) }
  }
  if codes.len() > 0 { row(codes.join(h(2em))) }

  set heading(numbering: (..ns) => {
    let seq = ns.pos()
    if seq.len() == 1 { numbering("一、",seq.last()) }
    else if seq.len() == 2 { [（#numbering("一",seq.last())）] }
    else if seq.len() == 3 { numbering("1.",seq.last()) }
    else { [（#seq.last()）] }
  })
  show heading: set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 2): set text(font: zh-serif)
  show heading.where(level: 3): set text(font: zh-serif, weight: "regular")
  show heading: set par(first-line-indent: 0pt, leading: 7pt, spacing: 7pt, justify: false)
  show heading: set block(above: 9pt, below: 6pt, sticky: true)
  show heading: set align(left)
  show ref: it => if it.element != none and it.element.func() == heading and it.element.numbering == none {
    link(it.target,it.element.body)
  } else { it }
  show quote.where(block: true): set text(font: zh-kai)
  set figure(numbering: "1")
  show figure: set block(above: 6pt, below: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表], gap: 4pt)
  set figure.caption(separator: h(.5em))
  show figure.caption: set text(font: zh-serif, size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  show: oni-figures.with(layout: p => {
    p.words
    if p.kind == table {
      block(width: 100%, sticky: true, below: 7pt, align(center,p.captions))
      align(center,p.body)
    } else {
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note != none { block(width: 100%, above: 3pt, align(left,text(size: 9pt,p.note))) }
    // Endnote content is emitted exactly once in the following list.
  })
  set math.equation(numbering: "(1)", number-align: end)
  if present(part("body")) {
    {
      show regex("（[^（）]+）"): set text(font: zh-kai)
      part("body")
    }
  }
  if present(part("appendix")) {
    let app-label = [附录]
    let app = part("appendix")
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
  if not meta.is_blind and present(part("acknowledgements")) {
    heading(numbering: none)[致谢]; part("acknowledgements")
  }
  context {
    let notes = query(footnote)
    if notes.len() > 0 {
      row([注释], size: 12pt, weight: "bold", stick: true)
      for f in notes {
        let n = counter(footnote).at(f.location()).first()
        block(width: 100%, {
          set text(font: zh-serif, size: 10.5pt)
          set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
          [#numbering("(1)",n)#note-target(n) #f.body]
        })
      }
    }
  }
  if present(part("bibliography")) {
    row([参考文献], size: 12pt, weight: "bold", stick: true)
    {
      set par(justify: false)
      render-bib(part("bibliography"), size: 10.5pt, leading: 4.5pt, entry-spacing: 4.5pt)
    }
  }
  if present(param("title_en")) or present(part("abstract-en")) or meta.keywords_en_list.len() > 0 {
    if present(param("title_en")) {
      row(param("title_en"), size: 14pt, font: latin-serif, weight: "bold", destination: center, stick: true)
    }
    if authors.len() > 0 {
      row(byline(en: true), size: 11pt, font: latin-serif, destination: center, stick: true)
      let translated = institutions.map(a => a.at("name_en", default: "")).filter(present).dedup()
      if translated.len() > 0 { row(translated.join("; "), font: latin-serif, destination: center) }
    }
    if present(part("abstract-en")) { row([#strong[Abstract: ]#part("abstract-en")], font: latin-serif, stick: meta.keywords_en_list.len() > 0) }
    if meta.keywords_en_list.len() > 0 { row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")], font: latin-serif) }
  }
  if not meta.is_blind {
    for (k,l) in (("author_bio","作者简介："),("funding","基金项目："),("corresponding_info","通信作者："),("contact_address","联系方式："),("rights_statement","特别声明：")) {
      if present(param(k)) { row([#strong[#l]#param(k)]) }
    }
  }
}
