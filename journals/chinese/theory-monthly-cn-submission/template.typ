#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let valid(x) = x not in (none, "", [], [ ])
  let val(k) = meta.at(k, default: "")
  let section(k) = slots.at(k, default: none)
  let persons = if meta.is_blind { () } else { meta.authors }
  let institutions = persons.map(a => a.at("affiliation_list", default: ())).flatten()
  let orgs = institutions.map(a => a.name).filter(valid).dedup()
  let layout = (paper: "a4", margin: (x: 23mm, top: 25mm, bottom: 24mm), numbering: "1", number-align: bottom + center)
  set page(..layout, columns: 2)
  set columns(gutter: 7mm)
  set document(title: meta.title, author: persons.map(a => a.name))
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6pt, spacing: 6pt, justify: true)
  set footnote(numbering: "①")
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  let field(c, size: 10.5pt, face: zh-serif, weight: "regular", align-to: left, gap: 4pt, sticky: false, offset: 0pt) = block(
    width: 100%, inset: (x: offset), below: gap, sticky: sticky, {
      set text(font: face, size: size, weight: weight)
      set par(first-line-indent: 0pt, leading: 5.5pt, spacing: 5.5pt, justify: align-to == left)
      align(align-to, c)
    }
  )
  let title-page() = {
    field(meta.title, size: 22pt, face: zh-serif, weight: "bold", align-to: center, gap: 14pt, sticky: true)
    if valid(val("subtitle")) {
      field([——#val("subtitle")], size: 15pt, face: zh-kai, align-to: center, gap: 10pt, sticky: true)
    }
    if persons.len() > 0 {
      field(persons.map(a => a.name).join("　"), size: 12pt, face: zh-strong, align-to: center, gap: 6pt, sticky: true)
      if orgs.len() > 0 {
        field([（#orgs.join("；")）], size: 10.5pt, face: zh-kai, align-to: center, gap: 9pt)
      }
    }
    if valid(section("abstract")) {
      field([#text(font: zh-strong)[\[摘　要\]] #section("abstract")], sticky: meta.keywords_list.len() > 0, offset: 7mm)
    }
    if meta.keywords_list.len() > 0 {
      field([#text(font: zh-strong)[\[关键词\]] #meta.keywords_list.join("；")], offset: 7mm)
    }
    if valid(val("doi")) { field([\[DOI编号\] #val("doi")], offset: 7mm) }
    let codes = ()
    for (k,l) in (("clc","中图分类号"),("document_code","文献标识码"),("article_number","文章编号")) {
      if valid(val(k)) { codes.push([\[#l\] #val(k)]) }
    }
    if codes.len() > 0 { field(codes.join(h(1.25em)), offset: 7mm) }
    let info = if meta.is_blind { () } else {
      (("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","联系方式：")).filter(p => valid(val(p.first())))
    }
    if info.len() > 0 {
      block(width: 100%, inset: (x: 7mm), line(length: 100%, stroke: .4pt))
      for (k,l) in info {
        field([#text(font: zh-strong)[#l]#val(k)], size: 9pt, offset: 7mm)
      }
    }
    if valid(val("title_en")) or valid(section("abstract-en")) or meta.keywords_en_list.len() > 0 or persons.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {
      if valid(val("title_en")) {
        field(val("title_en"), size: 14pt, face: latin-serif, weight: "bold", align-to: center, sticky: true)
      }
      if persons.len() > 0 {
        if persons.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {field(persons.map(oni-a => oni-a.at("name_en", default: "")).filter(oni-name => oni-name not in (none, "")).join(", "), face: latin-serif, align-to: center, sticky: true)}
        let en-orgs = institutions.map(a => a.at("name_en", default: "")).filter(valid).dedup()
        if en-orgs.len() > 0 { field(en-orgs.join("; "), face: latin-serif, align-to: center) }
      }
      if valid(section("abstract-en")) { field([#strong[Abstract: ]#section("abstract-en")], face: latin-serif, sticky: meta.keywords_en_list.len() > 0, offset: 7mm) }
      if meta.keywords_en_list.len() > 0 { field([#strong[Keywords: ]#meta.keywords_en_list.join("; ")], face: latin-serif, offset: 7mm) }
    }
  }
  set heading(numbering: (..n) => {
    let seq = n.pos()
    if seq.len() == 1 { numbering("一、", seq.last()) }
    else if seq.len() == 2 { [（#numbering("一",seq.last())）] }
    else if seq.len() == 3 { numbering("1.",seq.last()) }
    else { [（#seq.last()）] }
  })
  show heading: set text(font: zh-strong, size: 10.5pt)
  show heading.where(level: 2): set text(font: zh-serif, weight: "regular")
  show heading.where(level: 3): set text(font: zh-serif, weight: "regular")
  show heading: set par(first-line-indent: (amount: 2em, all: true), leading: 6pt, spacing: 6pt, justify: false)
  show heading: set block(above: 6pt, below: 4pt, sticky: true)
  show heading: set align(left)
  show ref: it => if it.element != none and it.element.func() == heading and it.element.numbering == none {
    link(it.target,it.element.body)
  } else { it }
  set figure(numbering: "1")
  show figure: set block(above: 5pt, below: 5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表], gap: 4pt)
  set figure.caption(separator: h(.5em))
  show figure.caption: set text(font: zh-serif, size: 9pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  show: oni-figures.with(layout: p => {
    p.words
    if p.kind == table { block(width: 100%, sticky: true, below: 7pt, align(center,p.captions));align(center,p.body) }
    else { align(center,p.body);align(center,p.captions) }
    if p.note != none { block(width: 100%, above: 3pt, align(left,text(size: 8pt,p.note))) }
    p.footnotes
  })
  set math.equation(numbering: "(1)", number-align: end)
  context {
    let body = section("body")
    let title-height = measure(block(width: 100%, title-page()), width: 164mm).height
    if not valid(body) or title-height + 50pt > 240mm {
      set page(..layout, columns: 1)
      title-page()
      if valid(body) { set page(..layout, columns: 2);body }
    } else {
      place(top, scope: "parent", float: true, clearance: 12pt, block(width: 100%, title-page()))
      body
    }
    if valid(section("appendix")) {
      let app-label = [附录]
      let app = section("appendix")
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
    if not meta.is_blind and valid(section("acknowledgements")) { heading(numbering: none)[致谢];section("acknowledgements") }
    if valid(section("bibliography")) {
      field([参考文献：], size: 10.5pt, weight: "bold", sticky: true)
      set par(justify: false)
      render-bib(section("bibliography"), size: 9.5pt, leading: 5pt, entry-spacing: 5pt)
    }
  }
}
