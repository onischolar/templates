#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let records = authors.map(a => a.affiliation_list).flatten()
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: [])
  let has(x) = x not in (none, "", [])
  let units = records.map(u => u.name).filter(has).dedup()
  let face = zh-serif
  let size = 10.5pt
  let pitch = 28.6pt
  let lead = pitch - size
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(width: 210mm, height: 285mm, margin: (x: 56.7pt, top: 73.7pt, bottom: 39.7pt))
  set text(font: face, size: size, lang: "zh", top-edge: size, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: lead, spacing: lead, justify: true)
  let row(c, fs: size, pp: pitch, font: face, weight: "regular", where: left,
      above: 0pt, below: 0pt, indent: 0pt) = if has(c) {
    block(width: 100%, above: above, below: below, {
      set text(font: font, size: fs, weight: weight, top-edge: fs, bottom-edge: 0pt)
      let ld = calc.max(2pt, pp - fs)
      set par(first-line-indent: indent, leading: ld, spacing: ld, justify: where == left)
      align(where, c)
    })
  }
  let corr(a) = a.at("corresponding", default: false) == true or g("corresponding_author") == a.name
  let is-corr = authors.any(corr)
  let names(en: false) = authors.filter(a => not en or has(a.at("name_en", default: ""))).map(a => {
    let n = if en { a.name_en } else { a.name }
    let ids = a.affiliation_list.map(u => units.position(v => v == u.name)).filter(i => i != none).dedup()
    [#n#if units.len() > 1 and ids.len() > 0 { super(ids.map(i => str(i + 1)).join(",")) }#if corr(a) { super("*") }]
  }).join(if en { [, ] } else { [，] })
  let affiliation(en: false) = units.enumerate().map(((i, u)) => {
    let rec = records.find(x => x.name == u and has(x.at("name_en", default: "")))
    let n = if en { if rec == none { "" } else { rec.name_en } } else { u }
    if has(n) { if units.len() > 1 { [#(i + 1). #n] } else { [#n] } }
  }).filter(x => x != none).join(if en { [; ] } else { [；] })
  row(meta.title, fs: 18pt, pp: 28.6pt, font: zh-strong, where: center, below: 18pt)
  if authors.len() > 0 {
    row(names(), fs: 12pt, pp: 22pt, font: zh-fangsong, where: center, below: 5pt)
    if has(affiliation()) { row([（#affiliation()）], fs: 9pt, pp: 28.6pt, where: center, below: 15pt) }
  }
  if has(s("abstract")) {
    row([#text(font: zh-strong, weight: "bold")[摘要：]#s("abstract")], font: zh-kai,
      fs: 9pt, pp: 28.6pt, indent: 2em)
  }
  if meta.keywords_list.len() > 0 {
    row([#text(font: zh-strong, weight: "bold")[关键词：]#meta.keywords_list.join("；")],
      font: zh-kai, fs: 9pt, pp: 28.6pt, indent: 2em, above: 9pt)
  }
  if has(g("classification")) {
    row([#text(font: zh-strong, weight: "bold")[中图分类号：]#g("classification")], fs: 9pt, pp: 28.6pt, indent: 2em)
  }
  if named {
    if has(g("funding")) {
      row([#text(font: zh-strong, weight: "bold")[基金项目：]#g("funding")], fs: 9pt, pp: 14pt, above: 10pt)
    }
    if has(g("author_bio")) {
      row([#text(font: zh-strong, weight: "bold")[#if is-corr { [\*通讯作者：] } else { [作者简介：] }]#g("author_bio")],
        fs: 9pt, pp: 14pt)
    }
    if has(g("received")) { row([收稿日期：#g("received")], fs: 9pt, pp: 14pt) }
  }
  let hnum(..n) = {
    let a = n.pos()
    ((a.first() - 1,) + a.slice(1)).map(str).join(".")
  }
  set heading(numbering: hnum)
  show heading: h => context block(width: 100%, sticky: true,
    above: if h.level == 1 { 28.6pt } else { 11pt }, below: 9.9pt, {
      let fs = if h.level == 1 { 12pt } else { 10.5pt }
      set text(font: if h.level >= 3 { zh-kai } else { zh-strong },
        size: fs, weight: if h.level <= 2 { "bold" } else { "regular" }, top-edge: fs, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: pitch - fs, spacing: lead)
      if h.numbering != none { [#hnum(..counter(heading).at(h.location())) #h.body] } else { h.body }
    })
  set footnote(numbering: "①")
  set footnote.entry(clearance: 13pt, gap: 4pt)
  show footnote.entry: set text(size: 9pt, top-edge: 9pt, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  set figure(numbering: "1", gap: 4pt)
  set figure.caption(separator: h(.6em))
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure: set block(above: 14.3pt, below: 14.3pt)
  show figure.caption: f => block(width: 100%, sticky: f.position == top, align(center, {
    set text(font: zh-strong, size: 9pt, weight: "bold", top-edge: 9pt, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
    f
  }))
  // The official Word example has a complete 0.5pt grid.
  set table(align: left + top, stroke: .5pt, inset: (x: 2pt, y: 3pt))
  show table: set text(size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  // Both caption languages, when supplied, precede the table. Notes remain below.
  show figure.where(kind: table): f => {
    let parts = f.body.fields().at("children", default: (f.body,))
    let t = parts.first()
    if f.caption == none or t.func() != table { f } else {
      let tail = parts.slice(1).join()
      let translated = {
        show block.where(above: .35em): it => if it.body.func() != align {
          row(it.body, fs: 9pt, pp: 14pt, font: latin-serif, where: center)
        }
        tail
      }
      let notes = {
        show block.where(above: .35em): it => if it.body.func() == align { it }
        tail
      }
      block(width: 100%, sticky: true, { f.caption; translated })
      align(center, t)
      notes
    }
  }
  show math.equation: set text(size: 10pt)
  set math.equation(numbering: "(1)", number-align: right)
  s("body")
  if named and has(g("appendix_contact")) { row([补充资料索取邮箱：#g("appendix_contact")]) }
  if named and has(s("acknowledgements")) { row([致谢：#s("acknowledgements")]) }
  if has(s("bibliography")) {
    row([参考文献], font: zh-strong, fs: 12pt, pp: 19pt, weight: "bold", where: center, above: 28.6pt)
    if has(g("reference_translation")) and slots.bib_entries.len() > 0 {
      let manual = slots.at("bib_manual", default: none)
      if has(manual) { render-bib(manual, size: 9pt, leading: 5.3pt) }
      let translations = g("reference_translation").split("\n").map(x => x.split("｜"))
        .filter(x => x.len() == 2 and has(x.last()))
      set text(size: 9pt, top-edge: 9pt, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: 5.3pt, spacing: 5.3pt)
      for e in slots.bib_entries {
        let own = translations.find(x => x.first() == e.key)
        let body = { e.body; if own != none { parbreak(); text(font: latin-serif, own.last()) } }
        [#block(width: 100%, grid(columns: (21pt, 1fr), align: left + top,
          if e.label == none { [#sym.bracket.l#e.index#sym.bracket.r] } else { e.label }, body))#if e.target != none { label(e.target) }]
      }
    } else { render-bib(s("bibliography"), size: 9pt, leading: 5.3pt, hanging-indent: 21pt) }
  }
  if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len() > 0 {
    row(g("title_en"), fs: 14pt, pp: 16.1pt, font: latin-serif, weight: "bold", where: center, above: 22pt, below: 16pt)
    if authors.len() > 0 and has(names(en: true)) { row(names(en: true), fs: 10.5pt, pp: 20pt, font: latin-serif, where: center) }
    if authors.len() > 0 and has(affiliation(en: true)) { row([(#affiliation(en: true))], fs: 9pt, pp: 14.3pt, font: latin-serif, where: center) }
    if has(s("abstract-en")) { row([#strong[Abstract:] #s("abstract-en")], fs: 9pt, pp: 12pt, font: latin-serif, above: 13pt) }
    if meta.keywords_en_list.len() > 0 {
      row([#strong[Key words:] #meta.keywords_en_list.join("; ")], fs: 9pt, pp: 13pt, font: latin-serif)
    }
  }
  if has(s("abstract-en-translation")) {
    row([英文摘要的中文翻译], fs: 10.5pt, where: center, above: 15pt)
    row(s("abstract-en-translation"), fs: 9pt, pp: 28.6pt, indent: 2em)
  }
  if named and has(g("received")) { row([Received Date: #g("received")], fs: 9pt, pp: 13pt, font: latin-serif, above: 12pt) }
  if named and has(g("funding_en")) { row([Funded Project: #g("funding_en")], fs: 9pt, pp: 13pt, font: latin-serif) }
  if named and is-corr { row([\*Corresponding author], fs: 9pt, pp: 13pt, font: latin-serif) }
}
