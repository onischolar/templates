#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-caption-en-above
  let val(k) = meta.at(k, default: "")
  let part(k) = slots.at(k, default: [])
  let present(k) = part(k) not in (none, [])
  let writers = if meta.is_blind { () } else { meta.authors }
  let institutions = writers.map(a => a.affiliation_list).flatten()
  let org-names = institutions.map(a => a.name).dedup()
  let english(n) = institutions.find(a => a.name == n and a.at("name_en", default: "") != "")
  let correspondents = writers.filter(a => a.at("corresponding", default: false))
  set document(title: meta.title, author: writers.map(a => a.name))
  set page(paper: "a4", margin: (x: 25mm, y: 25mm), numbering: "1")
  set text(font: zh-serif, size: 11pt, lang: "zh", top-edge: 11pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), justify: true, leading: 5.5pt, spacing: 5.5pt)
  let screen(body, size: 10pt, font: zh-serif, weight: "regular", position: center, before: 5pt, after: 5pt) = block(width: 100%, above: before, below: after, align(position, {
    set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: .5em, spacing: .5em, justify: position == left)
    body
  }))
  if not meta.is_blind {
    if val("cover_letter") != "" {
      screen([投稿函], size: 16pt, font: zh-sans, weight: "bold", after: 10pt)
      val("cover_letter")
      pagebreak()
    }
    if val("author_info") != "" {
      screen([作者信息], size: 16pt, font: zh-sans, weight: "bold", after: 10pt)
      val("author_info")
      pagebreak()
    }
  }
  let byline(en: false) = writers.filter(a => not en or a.at("name_en", default: "") != "").map(a => [
    #if en { a.name_en } else { a.name }
    #if org-names.len() > 1 and a.affiliation_list.len() > 0 {
      super(a.affiliation_list.map(u => str(org-names.position(n => n == u.name) + 1)).dedup().join(","))
    }
    #if a.at("corresponding", default: false) { super(text("*")) }
  ]).join(h(1.25em))
  let units(en: false) = org-names.enumerate().filter(((i,n)) => not en or english(n) != none).map(((i,n)) => [
    #if org-names.len() > 1 { [#(i+1). ] }
    #if en { english(n).name_en } else { n }
  ]).join(if en { [; ] } else { [；] })
  let combined-email = correspondents.map(a => a.at("email", default: "")).filter(m => m != "").join("; ")
  let note = not meta.is_blind and (
    val("funding") != "" or val("corresponding_bio") != "" or val("author_bio") != "" or val("received_date") != "" or val("doi") != "" or combined-email not in (none, "")
  )
  set footnote.entry(separator: line(length: 30%, stroke: .4pt), indent: 0pt, clearance: 10pt, gap: 2.5pt)
  show footnote.entry: set text(size: 8pt, top-edge: 8pt, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  let note-content = {
    for (key, label) in (("doi", "doi: "), ("received_date", "收稿日期："), ("funding", "基金项目："), ("author_bio", "第一作者简介：")) {
      if val(key) != "" { [#label#val(key)]; parbreak() }
    }
    if combined-email not in (none, "") or val("corresponding_bio") != "" {
      [#text("*") 通信作者（Corresponding author），#if combined-email not in (none, "") { [E-mail: #combined-email] }#if val("corresponding_bio") != "" { [ #val("corresponding_bio")] }]
    }
  }
  screen([
    #meta.title
    #if note { footnote(numbering: _ => "", note-content) }
  ], size: 18pt, font: zh-sans, weight: "bold", before: 9pt, after: 10pt)
  if note { counter(footnote).update(0) }
  if writers.len() > 0 { screen(byline(), size: 12pt, font: zh-kai) }
  if org-names.len() > 0 { screen([（#units()）], size: 9pt) }
  if present("abstract") {
    screen([#strong[摘　要：]#part("abstract")], size: 10pt, position: left, before: 7pt, after: 4pt)
  }
  if meta.keywords_list.len() > 0 {
    screen([#strong[关键词：]#meta.keywords_list.join("；")], size: 10pt, position: left, before: 3pt, after: 3pt)
  }
  if val("classification") != "" or val("document_code") != "" {
    screen([
      #if val("classification") != "" { [#strong[中图分类号：]#val("classification")] }
      #if val("classification") != "" and val("document_code") != "" { h(2em) }
      #if val("document_code") != "" { [#strong[文献标志码：]#val("document_code")] }
    ], size: 9pt, position: left)
  }
  if val("title_en") != "" {
    screen(val("title_en"), font: latin-serif, weight: "bold", size: 14pt, before: 12pt, after: 8pt)
  }
  if writers.any(a => a.at("name_en", default: "") != "") {
    screen(byline(en: true), font: latin-serif, size: 11pt)
  }
  if org-names.any(n => english(n) != none) {
    screen([(#units(en: true))], font: latin-serif, size: 9pt)
  }
  if present("abstract-en") {
    screen([#strong[Abstract: ]#part("abstract-en")], font: latin-serif, size: 10pt, position: left, before: 7pt, after: 4pt)
  }
  if meta.keywords_en_list.len() > 0 {
    screen([#strong[Key words: ]#meta.keywords_en_list.join("; ")], font: latin-serif, size: 10pt, position: left, after: 9pt)
  }
  let body = part("body")
  let heads = body.fields().at("children", default: (body,)).filter(c => c.func() == heading)
  let first-heading = heads.at(0, default: none)
  let second-heading = heads.at(1, default: none)
  let unnumbered-intro = first-heading != none and first-heading.body == [引言] and (second-heading == none or second-heading.at("depth", default: 1) == 1)
  set heading(numbering: (..args) => {
    let n = args.pos()
    if unnumbered-intro {
      if n.len() == 1 and n.first() == 1 { return [] }
      n.at(0) -= 1
    }
    numbering("1.1", ..n)
  })
  show heading: set text(font: zh-sans, size: 11pt, weight: "bold")
  show heading.where(level: 1): set text(size: 12pt)
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 8pt, below: 5.5pt, sticky: true)
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(font: zh-sans, size: 9pt, weight: "bold")
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, justify: false)
  set table(align: left + top)
  show table: set text(size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  body
  if present("appendix") {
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
  if not meta.is_blind and present("acknowledgements") {
    heading(numbering: none)[致谢]
    part("acknowledgements")
  }
  if present("bibliography") or present("bib_manual") {
    heading(numbering: none)[参考文献]
    if present("bibliography") { render-bib(part("bibliography"), size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt) }
    else { render-bib(part("bib_manual"), size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt) }
  }
}
