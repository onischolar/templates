#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(layout: p => {
    p.words
    if p.above {
      p.captions
      p.body
    } else {
      p.body
      p.captions
    }
    if p.note != none {
      block(width: 100%, above: 3pt, text(font: zh-serif, size: 7.5pt, p.note))
    }
    p.footnotes
  })
  let value(k) = meta.at(k, default: "")
  let part(k) = slots.at(k, default: none)
  let has(k) = part(k) not in (none, [])
  let authors = if meta.is_blind { () } else { meta.authors }
  let units = authors.map(a => a.affiliation_list).flatten()
  let org-names = units.map(u => u.name).dedup()
  let english-unit(n) = units.find(u => u.name == n and u.at("name_en", default: "") != "")
  let lead = 5.8pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: (x: 31.75mm, y: 25.4mm), header: context {
    if counter(page).get().first() > 1 {
      align(right, text(font: latin-serif, size: 10pt, counter(page).display("1")))
    }
  })
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), justify: true, leading: lead, spacing: lead)
  let front(c, font: zh-serif, size: 10.5pt, weight: "regular", position: left, gap: 4pt, sticky: false) = block(width: 100%, above: gap, below: gap, sticky: sticky, align(position, {
    set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: position == left)
    c
  }))
  let byline(en: false) = authors.filter(a => not en or a.at("name_en", default: "") != "").map(a => [
    #if en { a.name_en } else { a.name }
    #if org-names.len() > 1 and a.affiliation_list.len() > 0 { super(a.affiliation_list.map(u => str(org-names.position(n => n == u.name) + 1)).dedup().join(",")) }
  ]).join(if en { [, ] } else { [，] })
  let affiliation-line(en: false) = org-names.enumerate().filter(((i,n)) => not en or english-unit(n) != none).map(((i,n)) => [
    #if org-names.len() > 1 { [#(i+1). ] }
    #if en { english-unit(n).name_en } else { n }
  ]).join(if en { [; ] } else { [；] })
  let emails = authors.filter(a => a.at("corresponding", default: false)).map(a => a.at("email", default: "")).filter(e => e not in ("", none)).join("; ")
  let notes = {
    if value("received_date") != "" or value("revised_date") != "" {
      if value("received_date") != "" { [#strong[收稿日期：]#value("received_date")　] }
      if value("revised_date") != "" { [#strong[修订日期：]#value("revised_date")] }
      parbreak()
    }
    if value("funding") != "" { [#strong[基金项目：]#value("funding")]; parbreak() }
    if value("corresponding_bio") != "" or emails not in ("", none) {
      [#strong[通讯作者：]#value("corresponding_bio")]
      if emails not in ("", none) { [　E-mail: #emails] }
      parbreak()
    }
    if value("contact_address") != "" { [#strong[通信地址：]#value("contact_address")]; parbreak() }
    if value("contact_phone") != "" { [#strong[联系电话：]#value("contact_phone")] }
  }
  let has-note = not meta.is_blind and (("received_date", "revised_date", "funding", "corresponding_bio", "contact_address", "contact_phone").any(k => value(k) != "") or emails not in ("", none))
  set footnote.entry(separator: line(length: 30%, stroke: .4pt), indent: 0pt, clearance: 8pt, gap: 3pt)
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  show footnote.entry: set par.line(numbering: none)
  front([#meta.title#if has-note { footnote(numbering: _ => "", notes) }], font: zh-sans, size: 18pt, position: center, gap: 12pt, sticky: true)
  if has-note { counter(footnote).update(0) }
  if authors.len() > 0 { front(byline(), font: zh-fangsong, size: 14pt, position: center, gap: 6pt, sticky: true) }
  if org-names.len() > 0 { front([（#affiliation-line()）], size: 7.5pt, position: center, sticky: true) }
  if has("abstract") { front([#text(font: zh-sans, weight: "bold")[摘　要：]#part("abstract")], gap: 10pt) }
  if meta.keywords_list.len() > 0 { front([#text(font: zh-sans, weight: "bold")[关 键 词：]#meta.keywords_list.join("；")], size: 9pt) }
  if ("classification", "document_code", "doi").any(k => value(k) != "") {
    front([
      #if value("classification") != "" { [#text(font: zh-sans, weight: "bold")[中图分类号：]#value("classification")　] }
      #if value("document_code") != "" { [文献标志码：#value("document_code")　] }
      #if value("doi") != "" { [Doi：#value("doi")] }
    ], size: 9pt)
  }
  set heading(numbering: "1.1")
  show heading: set text(font: zh-serif, size: 10.5pt)
  show heading.where(level: 1): set text(font: zh-serif, size: 14pt, weight: "bold")
  show heading.where(level: 2): set text(font: zh-sans)
  show heading.where(level: 3): set text(font: zh-kai)
  show heading: set block(above: 8pt, below: lead, sticky: true)
  show heading: set par(first-line-indent: 0pt, justify: false)
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure.caption(position: bottom, separator: h(1em))
  show figure.where(kind: table): set figure.caption(position: top, separator: [. #h(.5em)])
  show figure.caption: set text(font: zh-serif, size: 9pt)
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, justify: false)
  show figure.caption: set par.line(numbering: none)
  show figure.where(kind: image): set par.line(numbering: none)
  show figure.where(kind: table): set par.line(numbering: none)
  set table(align: left + top)
  show table: set text(size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, justify: false, leading: 4.5pt)
  show table.cell: set par.line(numbering: none)
  set math.equation(numbering: "(1)", supplement: [式])
  {
    set par.line(numbering: n => text(font: latin-serif, size: 8pt, str(n)), number-margin: left, number-align: right, number-clearance: 12pt, numbering-scope: "document")
    part("body")
    if has("appendix") {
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
    if not meta.is_blind and has("acknowledgements") {
      block(sticky: true, [#strong[致　谢：]#part("acknowledgements")])
    }
  }
  if has("bibliography") or has("bib_manual") {
    heading(numbering: none)[参 考 文 献：]
    if has("bibliography") {
      render-bib(part("bibliography"), size: 10.5pt, leading: 5pt, entry-spacing: 5pt)
    } else {
      render-bib(part("bib_manual"), size: 10.5pt, leading: 5pt, entry-spacing: 5pt)
    }
  }
  if value("title_en") != "" { front(value("title_en"), font: latin-serif, size: 12pt, weight: "bold", position: center, gap: 9pt, sticky: true) }
  if authors.any(a => a.at("name_en", default: "") != "") { front(byline(en: true), font: latin-serif, size: 10.5pt, position: center, sticky: true) }
  if org-names.any(n => english-unit(n) != none) { front([(#affiliation-line(en: true))], font: latin-serif, size: 9pt, position: center, sticky: true) }
  if has("abstract-en") { front([#strong[Abstract: ]#part("abstract-en")], font: latin-serif, size: 10.5pt) }
  if meta.keywords_en_list.len() > 0 { front([#strong[Key words: ]#meta.keywords_en_list.join("; ")], font: latin-serif) }
}
