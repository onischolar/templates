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
  let pitch = 16.2pt
  let lead = pitch - size
  let width = 170mm
  let gutter = width - 44 * size
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (top: 25mm, bottom: 20mm, x: 20mm), columns: 2)
  set columns(gutter: gutter)
  set text(font: face, size: size, lang: "zh", top-edge: size, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: lead, spacing: lead, justify: true)
  let row(c, fs: size, pp: pitch, font: face, weight: "regular", where: left,
      above: 0pt, below: 0pt, style: "normal") = if has(c) {
    block(width: 100%, above: above, below: below, {
      set text(font: font, size: fs, weight: weight, top-edge: fs, bottom-edge: 0pt, style: style)
      let ld = calc.max(2pt, pp - fs)
      set par(first-line-indent: 0pt, leading: ld, spacing: ld, justify: where == left)
      align(where, c)
    })
  }
  let names(en: false) = authors.filter(a => not en or has(a.at("name_en", default: ""))).map(a => {
    let raw = if en { a.name_en } else { a.name }
    let n = if not en and raw.clusters().len() == 2 and raw.match(regex("^[\u{4e00}-\u{9fff}]{2}$")) != none { raw.clusters().join("　") } else { raw }
    let ids = a.affiliation_list.map(u => units.position(v => v == u.name)).filter(i => i != none).dedup()
    [#n#if units.len() > 1 and ids.len() > 0 { super(ids.map(i => str(i + 1)).join(",")) }]
  }).join(if en { [, ] } else { [，] })
  let affiliation(en: false) = units.enumerate().map(((i, u)) => {
    let rec = records.find(x => x.name == u and has(x.at("name_en", default: "")))
    let n = if en { if rec == none { "" } else { rec.name_en } } else { u }
    if has(n) { if units.len() > 1 { [#(i + 1). #n] } else { [#n] } }
  }).filter(x => x != none).join(if en { [；] } else { [；] })
  let front = {
    if has(g("doi")) { row([DOI: #g("doi")], fs: 9pt, pp: 13pt) }
    row(meta.title, fs: 18pt, pp: 54pt, font: zh-strong, where: center, above: 14pt, below: 15pt)
    if authors.len() > 0 {
      row(names(), fs: 14pt, pp: 17pt, font: zh-kai, where: center, below: 3pt)
      if has(affiliation()) { row([（#affiliation()）], fs: 9pt, pp: 12pt, where: center, below: 8pt) }
    }
    if has(s("abstract")) { row([#text(font: zh-strong)[摘　要]　#s("abstract")], fs: 9pt, pp: 13.5pt) }
    if meta.keywords_list.len() > 0 {
      row([#text(font: zh-strong)[关键词]　#meta.keywords_list.join("；")], fs: 9pt, pp: 13.5pt)
    }
    let marks = (
      if has(g("classification")) { [#text(font: zh-strong)[中图分类号：]#g("classification")] } else { [] },
      if has(g("document_code")) { [#text(font: zh-strong)[文献标志码：]#g("document_code")] } else { [] },
    ).filter(has)
    if marks.len() > 0 { row(marks.join(h(1.5em)), fs: 9pt, pp: 13.5pt) }
    if has(g("title_en")) {
      row(g("title_en"), fs: 12pt, pp: 36pt, font: latin-serif, weight: "bold",
        where: center, above: 14pt, below: 10pt)
    }
    if authors.len() > 0 and has(names(en: true)) {
      row(names(en: true), fs: 10.5pt, pp: 13pt, font: latin-serif, where: center)
    }
    if authors.len() > 0 and has(affiliation(en: true)) {
      row([(#affiliation(en: true))], fs: 9pt, pp: 12pt, font: latin-serif, where: center, style: "italic", below: 7pt)
    }
    if has(s("abstract-en")) { row([#strong[Abstract]　#s("abstract-en")], fs: 9pt, pp: 13.5pt, font: latin-serif) }
    if meta.keywords_en_list.len() > 0 {
      row([#strong[Key words]　#meta.keywords_en_list.join("; ")], fs: 9pt, pp: 13.5pt, font: latin-serif)
    }
  }
  let notes = {
    if named and (has(g("received")) or has(g("revised"))) {
      row([#if has(g("received")) { [#text(font: zh-strong)[收稿日期：]#g("received")] }
        #if has(g("revised")) { [　#text(font: zh-strong)[修回日期：]#g("revised")] }], fs: 9pt, pp: 13pt)
    }
    if named and has(g("funding")) { row([#text(font: zh-strong)[基金项目：]#g("funding")], fs: 9pt, pp: 13pt) }
    if named and has(g("first_author")) { row([#text(font: zh-strong)[第一作者：]#g("first_author")], fs: 9pt, pp: 13pt) }
    if named and has(g("corresponding_author")) {
      row([#text(font: zh-strong)[通信作者：]#g("corresponding_author")], fs: 9pt, pp: 13pt)
    }
  }
  context {
    if measure(front, width: width).height + measure(notes, width: width).height < 662pt {
      place(top, scope: "parent", float: true, clearance: pitch, front)
      if has(notes) { place(bottom, scope: "parent", float: true, clearance: 8pt, { line(length: 25%, stroke: .4pt); notes }) }
    } else {
      set page(columns: 1)
      front
      if has(notes) { line(length: 25%, stroke: .4pt); notes }
      pagebreak(weak: true)
    }
  }
  set heading(numbering: "1.1")
  show heading: h => context {
    let fs = if h.level == 1 { 14pt } else if h.level == 2 { 12pt } else { 10.5pt }
    let font = if h.level >= 4 { zh-kai } else { zh-strong }
    let before = if h.level == 1 { 14pt } else { lead }
    let after = if h.level == 1 { 14pt } else { lead }
    let body = if h.numbering != none { [#numbering(h.numbering, ..counter(heading).at(h.location())) #h.body] } else { h.body }
    if h.level == 4 { text(font: font, size: fs, [#body　]) }
    else {
      block(width: 100%, sticky: true, above: before, below: after, {
        set text(font: font, size: fs, top-edge: fs, bottom-edge: 0pt)
        set par(first-line-indent: 0pt, leading: calc.max(2pt, pitch - fs), spacing: lead)
        body
      })
    }
  }
  set footnote(numbering: "①")
  set footnote.entry(clearance: 12pt, gap: 4pt)
  show footnote.entry: set text(size: 9pt, top-edge: 9pt, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  set figure(numbering: "1", gap: 4pt)
  set figure.caption(separator: h(.6em))
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(scope: "column"): f => { place.flush(); f }
  show figure: set block(above: pitch, below: pitch)
  show figure.caption: f => context block(width: 100%, sticky: f.position == top, align(center, {
    set text(font: face, size: 9pt, weight: if f.kind == table { "bold" } else { "regular" },
      top-edge: 9pt, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
    if f.kind == image {
      let no = numbering("1", ..f.counter.at(f.location()))
      show block.where(above: .35em): it => if it.body.func() != align {
        row([Fig.#no #it.body], fs: 9pt, pp: 13pt, font: latin-serif, where: center)
      } else { it }
      f
    } else { f }
  }))
  set table(align: left + top, inset: (x: 2pt, y: 2pt))
  show table: set text(size: 7.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  // English table caption is above the native table, with the Chinese caption.
  show figure.where(kind: table): f => context {
    let parts = f.body.fields().at("children", default: (f.body,))
    let t = parts.first()
    if f.caption == none or t.func() != table { f } else {
      let no = numbering(f.numbering, ..f.caption.counter.at(f.location()))
      let tail = parts.slice(1).join()
      let translated = {
        show block.where(above: .35em): it => if it.body.func() != align {
          row([Tab.#no #it.body], fs: 9pt, pp: 13pt, font: latin-serif, weight: "bold", where: center)
        }
        tail
      }
      let notes = {
        show block.where(above: .35em): it => if it.body.func() == align { it }
        tail
      }
      let content = { block(width: 100%, sticky: true, { f.caption; translated }); align(center, t); notes }
      if f.scope == "parent" and f.placement != none {
        place(top, scope: "parent", float: true, clearance: pitch, content)
      } else { content }
    }
  }
  show math.equation: set text(size: 10pt)
  set math.equation(numbering: "(1)", number-align: right)
  {
    s("body")
    if has(s("appendix")) {
      let app-label = [附录]
      let app = s("appendix")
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
  }
  if named and has(s("acknowledgements")) { row([致谢：#s("acknowledgements")]) }
  if has(s("bibliography")) {
    row([参考文献], font: zh-strong, fs: 10.5pt, pp: 15.75pt, above: lead, below: 5pt)
    if (has(g("reference_translation")) or has(g("reference_entries"))) and slots.bib_entries.len() > 0 {
      let manual = slots.at("bib_manual", default: none)
      if has(manual) { render-bib(manual, size: 9pt, leading: 4pt) }
      let translations = g("reference_translation").split("\n").map(x => x.split("｜")).filter(x => x.len() == 2 and has(x.last()))
      let exact = g("reference_entries").split("\n").map(x => x.split("｜")).filter(x => x.len() == 2 and has(x.last()))
      set text(size: 9pt, top-edge: 9pt, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
      for e in slots.bib_entries {
        let edit = exact.find(x => x.first() == e.key)
        let own = translations.find(x => x.first() == e.key)
        let body = {
          if edit != none { text(edit.last()) } else { e.body }
          if own != none { parbreak(); text(font: latin-serif, own.last()) }
        }
        [#block(width: 100%, grid(columns: (18pt, 1fr), align: left + top,
          if e.label == none { [#sym.bracket.l#e.index#sym.bracket.r] } else { e.label }, body))#if e.target != none { label(e.target) }]
      }
    } else { render-bib(s("bibliography"), size: 9pt, leading: 4pt, hanging-indent: 18pt) }
  }
}
