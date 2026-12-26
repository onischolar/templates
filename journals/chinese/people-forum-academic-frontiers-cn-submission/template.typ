#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(layout: p => {
    let c = block(width: 100%, sticky: p.above, above: if p.above {0pt} else {4pt}, below: if p.above {5pt} else {0pt}, {
      set text(font: zh-strong, size: 10.5pt, top-edge: 10.5pt, bottom-edge: 0pt, weight: "bold")
      set par(first-line-indent: 0pt, leading: 5.5pt, justify: false)
      align(center, p.captions)
    })
    if p.above { p.words; c; align(center, p.body) } else { align(center, p.body); c }
    if p.note != none {
      block(width: 100%, above: 3pt, below: 3pt, {
        set text(font: zh-serif, size: 9pt)
        set par(first-line-indent: 0pt, leading: 5pt, justify: false)
        align(left, p.note)
      })
    }
    p.footnotes
  })
  let s(k) = slots.at(k, default: none)
  let f(k) = meta.at(k, default: "")
  let has(v) = v not in (none, "", [], [ ], ())
  let people = if meta.is_blind {()} else {meta.authors}
  let units = people.map(a => a.affiliation_list).flatten()
  let cn = people.map(a => a.name).filter(has).join("　")
  let cn-units = units.map(a => a.name).filter(has).dedup()
  let en = people.map(a => a.at("name_en", default: "")).filter(has).join(", ")
  let en-units = units.map(a => a.at("name_en", default: "")).filter(has).dedup()
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: (x: 28mm, y: 26mm), numbering: "1", number-align: center)
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 12pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 8pt, spacing: 8pt, justify: true)
  let row(c, font: zh-serif, size: 11pt, pitch: 18pt, where: left, above: 0pt, below: 0pt, bold: false, sticky: false) = if has(c) {
    block(width: 100%, sticky: sticky, above: above, below: below, {
      set text(font: font, size: size, weight: if bold {"bold"} else {"regular"}, top-edge: size, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: pitch - size, spacing: pitch - size, justify: where == left)
      align(where, c)
    })
  }
  row(meta.title, font: zh-strong, size: 22pt, pitch: 30pt, where: center, above: 8pt, below: 12pt, bold: true, sticky: true)
  row(cn, font: zh-kai, size: 14pt, pitch: 20pt, where: center, below: 8pt)
  if has(s("abstract")) { row([#text(font: zh-strong, weight: "bold")[【摘要】]#s("abstract")], pitch: 18pt) }
  if meta.keywords_list.len() > 0 { row([#text(font: zh-strong, weight: "bold")[【关键词】]#meta.keywords_list.join("　")], below: 4pt) }
  if has(f("clc")) or has(f("document_code")) {
    row([#if has(f("clc")) {[#text(font: zh-strong, weight: "bold")[【中图分类号】]#f("clc")　]}#if has(f("document_code")) {[#text(font: zh-strong, weight: "bold")[【文献标识码】]#f("document_code")]}], below: 4pt)
  }
  if not meta.is_blind and has(f("author_bio")) {
    row([#text(font: zh-strong, weight: "bold")[【作者简介】]#f("author_bio")], size: 10.5pt, pitch: 17pt, above: 5pt)
  }
  v(12pt, weak: true)
  // Current manuscripts use short prose section headings; no editorial sequence is imposed.
  set heading(numbering: none, supplement: [节])
  show heading: set text(font: zh-strong, size: 12pt, weight: "bold", top-edge: 12pt, bottom-edge: 0pt)
  show heading.where(level: 1): set text(size: 14pt, top-edge: 14pt)
  show heading: set block(above: 10pt, below: 8pt, sticky: true)
  show heading: set par(first-line-indent: 0pt, leading: 8pt, justify: false)
  show quote.where(block: true): it => block(width: 100%, {
    set text(font: zh-kai)
    set par(first-line-indent: (amount: 2em, all: true))
    pad(left: 2em, it.body)
  })
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  set figure.caption(separator: h(.5em))
  show figure: set block(above: 8pt, below: 8pt)
  set table(align: left + top)
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5.5pt, justify: false)
  set math.equation(numbering: "(1)", number-align: end)

  // Endnotes are visible content with template-owned semantic anchors.
  let note-counter = counter("academic-frontiers-endnote")
  let note-label(n) = label("academic-frontiers-note-" + str(n))
  let marker(n) = numbering("①", n)
  let make-note(f) = {
    note-counter.step()
    context {
      let n = note-counter.get().first()
      super(link(note-label(n), marker(n)))
      [#metadata((number: n, body: f.body)) <academic-frontiers-endnote-data>]
    }
  }
  let contains-note(c) = {
    if c.func() == footnote { true }
    else if c.has("children") { c.children.any(contains-note) }
    else if c.has("body") { contains-note(c.body) }
    else { false }
  }
  let as-endnotes(c) = {
    if c.func() == footnote { make-note(c) }
    else if c.func() == [].func() { c.children.map(as-endnotes).join() }
    else if not contains-note(c) { c }
    else if c.func() == par { par(as-endnotes(c.body)) }
    else if c.func() == strong { strong(as-endnotes(c.body)) }
    else if c.func() == emph { emph(as-endnotes(c.body)) }
    else if c.func() == link { link(c.dest, as-endnotes(c.body)) }
    else if c.func() == quote { quote(block: c.block, as-endnotes(c.body)) }
    else if c.func() == list { list(..c.children.map(as-endnotes), tight: c.tight) }
    else if c.func() == enum { enum(..c.children.map(as-endnotes), tight: c.tight) }
    else if c.func() == list.item { list.item(as-endnotes(c.body)) }
    else if c.func() == enum.item {
      if c.at("number", default: none) == none { enum.item(as-endnotes(c.body)) }
      else { enum.item(c.number, as-endnotes(c.body)) }
    } else { c }
  }
  {
    show footnote: make-note
    show table.cell: c => if contains-note(c.body) { as-endnotes(c.body) } else { c }
    if has(s("body")) { as-endnotes(s("body")) }
    if has(s("appendix")) { heading(numbering: none)[附录]; as-endnotes(s("appendix")) }
    if not meta.is_blind and has(s("acknowledgements")) {
      row([#strong[致谢：]#as-endnotes(s("acknowledgements"))], above: 8pt)
    }
  }
  if not meta.is_blind and has(f("funding")) {
    row([（#f("funding")）], size: 10.5pt, pitch: 17pt, above: 8pt)
  }
  context {
    let notes = query(<academic-frontiers-endnote-data>)
    if notes.len() > 0 {
      row([注释], font: zh-strong, size: 12pt, pitch: 18pt, bold: true, above: 10pt, below: 6pt, sticky: true)
      set text(font: zh-serif, size: 10.5pt, top-edge: 10.5pt, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, hanging-indent: 1.5em, leading: 6pt, spacing: 6pt)
      for n in notes {
        [#metadata(none)#note-label(n.value.number)#link(n.location(), marker(n.value.number)) #n.value.body]
        parbreak()
      }
    }
  }
  let manual = s("bib_manual")
  let refs = slots.at("bib_entries", default: ())
  let selected-style = str(f("style"))
  let note-only = selected-style.contains("综合性期刊文献引证技术规范（注释）") or selected-style.contains("%E7%BB%BC%E5%90%88%E6%80%A7%E6%9C%9F%E5%88%8A%E6%96%87%E7%8C%AE%E5%BC%95%E8%AF%81%E6%8A%80%E6%9C%AF%E8%A7%84%E8%8C%83%EF%BC%88%E6%B3%A8%E9%87%8A%EF%BC%89")
  if has(manual) or (not note-only and refs.len() > 0) {
    row([参考文献], font: zh-strong, size: 12pt, pitch: 18pt, bold: true, above: 10pt, below: 6pt, sticky: true)
    if has(manual) { render-bib(manual, size: 10.5pt, leading: 6pt) }
    if slots.at("bib_entries",default:()).any(e=>e.label!=none){
      render-bib(oni-bib-default(entries:slots.bib_entries, mode: "hanging", hanging-indent: 0pt), size: 10.5pt, leading: 6pt)
    }else{
      if not note-only and refs.len() > 0 {
        let ordered = refs.filter(e => e.lang == "zh").sorted(key: e => e.order) + refs.filter(e => e.lang != "zh").sorted(key: e => e.order)
        render-bib(oni-bib-default(entries: ordered.map(e => (..e, label: none)), mode: "hanging", hanging-indent: 0pt), size: 10.5pt, leading: 6pt)
      }
    }
  }
  row(f("title_en"), font: latin-serif, size: 14pt, pitch: 20pt, where: center, above: 14pt, below: 6pt, bold: true, sticky: true)
  row(en, font: latin-serif, size: 11pt, pitch: 16pt, where: center)
  if en-units.len() > 0 { row(en-units.join("; "), font: latin-serif, size: 10pt, pitch: 16pt, where: center) }
  if has(s("abstract-en")) { row([#strong[Abstract: ]#s("abstract-en")], font: latin-serif, size: 11pt, pitch: 17pt) }
  if meta.keywords_en_list.len() > 0 { row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")], font: latin-serif, size: 11pt, pitch: 17pt) }
  if not meta.is_blind {
    if cn-units.len() > 0 { row([#strong[作者单位：]#cn-units.join("；")], size: 10.5pt, pitch: 16pt, above: 10pt) }
    let contact = (f("correspondence"), f("contact"), people.map(a => a.at("email", default: "")).filter(has).dedup().join("；")).filter(has).join("；")
    if has(contact) { row([#strong[联系方式：]#contact], size: 10.5pt, pitch: 16pt) }
  }
}
