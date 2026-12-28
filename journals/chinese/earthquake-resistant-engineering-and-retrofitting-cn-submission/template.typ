#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show: oni-academic-defaults
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]), layout: p => {
    let captions = block(width: 100%, sticky: p.above, above: if p.above {0pt} else {5pt}, below: if p.above {5pt} else {0pt}, {
      set text(font: zh-serif, size: 9pt, weight: "bold", top-edge: 9pt, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
      align(center, p.captions)
    })
    let note = if p.note != none {
      block(width: 100%, above: 3pt, below: 3pt, {
        set text(font: zh-serif, size: 9pt)
        set par(first-line-indent: 0pt, leading: 5pt, justify: false)
        align(left, p.note)
      })
    }
    if p.above { p.words; captions; align(center, p.body); note }
    else { align(center, p.body); captions; note }
    p.footnotes
  })
  let f(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(v) = v not in (none, "", [], [ ], ())
  let people = if meta.is_blind {()} else {meta.authors}
  let raw = people.map(a => a.affiliation_list).flatten().filter(u => has(u.name))
  let units = raw.dedup(key: u => u.name)
  let en-unit(u) = raw.find(x => x.name == u.name and has(x.at("name_en", default: "")))
  let names(en: false) = people.map(a => {
    let name = a.at(if en {"name_en"} else {"name"}, default: "")
    let refs = a.affiliation_list.filter(u => has(u.name) and (not en or en-unit(u) != none))
      .map(u => str(units.position(v => v.name == u.name) + 1)).dedup()
    if has(name) { [#name#if units.len() > 1 and refs.len() > 0 {super(refs.join(","))}] }
  }).filter(has).join(if en {[, ]} else {[，]})
  let addresses(en: false) = units.enumerate().filter(((i,u)) => not en or en-unit(u) != none)
    .map(((i,u)) => [#if units.len() > 1 {[#(i+1). ]}#if en {en-unit(u).name_en} else {u.name}])
    .join(if en {[; ]} else {[；]})
  let frame = (paper: "a4", margin: (x: 20mm, y: 25mm), numbering: "1", number-align: center)
  set document(title: meta.title, author: people.map(a => a.name))
  set page(..frame, columns: if has(s("body")) {2} else {1})
  set columns(gutter: 5mm)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 5.5pt, spacing: 5.5pt, justify: true)
  let row(c, fs: 10.5pt, font: zh-serif, pitch: 16pt, weight: "regular", where: left, above: 0pt, below: 0pt, sticky: false) = if has(c) {
    block(width: 100%, above: above, below: below, sticky: sticky, {
      set text(font: font, size: fs, weight: weight, top-edge: fs, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: pitch - fs, spacing: pitch - fs, justify: where == left)
      align(where, c)
    })
  }
  let first(note: none) = {
    row([#meta.title#note], fs: 16pt, font: zh-strong, pitch: 22pt, weight: "bold", below: 12pt, sticky: true)
    if has(names()) or has(addresses()) {
      row([#names()#if has(addresses()) {[（#addresses()）]}], fs: 10.5pt, below: 7pt)
    }
    if has(s("abstract")) { row([#strong[［提要］]#s("abstract")], fs: 10pt, pitch: 15pt) }
    if meta.keywords_list.len() > 0 { row([#strong[［关键词］]#meta.keywords_list.join("；")], fs: 10pt, pitch: 15pt) }
    if has(f("clc")) or has(f("document_code")) {
      row([#if has(f("clc")) {[#strong[［中图分类号］]#f("clc")　]}#if has(f("document_code")) {[#strong[［文献标识码］]#f("document_code")]}], fs: 9pt, pitch: 14pt)
    }
    row(f("title_en"), fs: 12pt, font: latin-serif, pitch: 18pt, weight: "bold", above: 10pt, below: 6pt, sticky: true)
    row(names(en: true), fs: 10pt, font: latin-serif, pitch: 15pt)
    if has(addresses(en: true)) { row([(#addresses(en: true))], fs: 9pt, font: latin-serif, pitch: 14pt, below: 5pt) }
    if has(s("abstract-en")) { row([#strong[Abstract: ]#s("abstract-en")], fs: 10pt, font: latin-serif, pitch: 15pt) }
    if meta.keywords_en_list.len() > 0 { row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")], fs: 10pt, font: latin-serif, pitch: 15pt) }
    if not meta.is_blind {
      let emails = people.map(a => a.at("email", default: "")).filter(has).dedup()
      if emails.len() > 0 { row([#strong[E-mail: ]#emails.join("; ")], fs: 9pt, font: latin-serif, pitch: 14pt) }
    }
  }
  let notes = ()
  if not meta.is_blind {
    if has(f("received")) { notes.push([#strong[［收稿日期］]#f("received")]) }
    if has(f("revised")) { notes.push([#strong[［修回日期］]#f("revised")]) }
    if has(f("funding")) { notes.push([#strong[［基金项目］]#f("funding")]) }
  }
  let first-note = if notes.len() > 0 {
    footnote(numbering: _ => [], {
      set text(font: zh-serif, size: 9pt)
      set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
      for n in notes { n; parbreak() }
    })
  }
  // Large translated front matter stays paginable rather than clipping in a float.
  context {
    if not has(s("body")) {
      first(note: first-note)
      if notes.len() > 0 { counter(footnote).update(0) }
    } else if measure(first(), width: 170mm).height > 620pt {
      set page(..frame, columns: 1)
      // Anchor the first-page source metadata at the naturally paginated title.
      first(note: first-note)
      if notes.len() > 0 { counter(footnote).update(0) }
    } else {
      place(top, scope: "parent", float: true, clearance: 8pt, first())
      if notes.len() > 0 { first-note; counter(footnote).update(0) }
    }
  }
  set footnote.entry(separator: line(length: 32%, stroke: .4pt), clearance: 6pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt, top-edge: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  set heading(numbering: "1.1")
  show heading: set text(font: zh-serif, size: 10.5pt, weight: "bold", top-edge: 10.5pt, bottom-edge: 0pt)
  show heading.where(level: 1): set text(font: zh-strong, size: 12pt, top-edge: 12pt)
  show heading.where(level: 3): set text(weight: "regular")
  show heading: set par(first-line-indent: 0pt, leading: 5.5pt, justify: false)
  show heading: set block(above: 6pt, below: 6pt, sticky: true)
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.5em))
  show figure: set block(above: 6pt, below: 6pt)
  set table(align: left + top)
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, justify: false)
  set math.equation(numbering: "(1)", number-align: end)
  if has(s("body")) { s("body") }
  if has(s("appendix")) { render-appendix(s("appendix")) }
  if not meta.is_blind and has(s("acknowledgements")) { row([#strong[致谢：]#s("acknowledgements")]) }
  let manual = s("bib_manual")
  if has(manual) or has(s("bibliography")) {
    row([参考文献（References）：], fs: 10.5pt, weight: "bold", above: 7pt, below: 5pt, sticky: true)
    render-bib(s("bibliography"), size: 9pt, leading: 5pt, hanging-indent: 2em)
  }
  if not meta.is_blind {
    if has(f("author_bio")) { row([#strong[［作者简介］]#f("author_bio")], fs: 9pt, pitch: 14pt, above: 7pt) }
    let contact = (f("correspondence"), f("contact")).filter(has).join("；")
    if has(contact) { row([#strong[［通信信息］]#contact], fs: 9pt, pitch: 14pt) }
  }
}
