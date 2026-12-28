#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let all-units = authors.map(units).flatten()
  let unit-names = all-units.map(u => u.name).dedup()
  let author-line(en: false) = authors.filter(a => has(a.at(if en { "name_en" } else { "name" }, default: ""))).map(a => {
    let key = if en { "name_en" } else { "name" }
    let indexes = units(a).map(u => unit-names.position(x => x == u.name) + 1).dedup()
    [#a.at(key)#if indexes.len() > 0 { super(indexes.map(str).join(if en { ", " } else { "，" })) }]
  }).join(if en { [, ] } else { [，] })
  let addresses(en: false) = {
    let out = ()
    for (i, name) in unit-names.enumerate() {
      let unit = if en { all-units.find(u => u.name == name and has(u.at("name_en", default: ""))) } else { none }
      let value = if en { if unit != none { unit.name_en } else { "" } } else { name }
      if has(value) { out.push([#(i + 1).#value]) }
    }
    out.join(if en { [; ] } else { [；] })
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (top: 25.4mm, bottom: 25.4mm, left: 31.75mm, right: 31.75mm), numbering: "1", number-align: center + bottom)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: 9.5pt, spacing: 9.5pt, justify: true)
  let center-row(content, font: zh-kai, size: 14pt, gap: 10pt, language: "zh", sticky: false) = if has(content) {
    block(width: 100%, below: gap, sticky: sticky, {
      set text(font: font, size: size, lang: language)
      set par(first-line-indent: 0pt, leading: 0.2 * size, spacing: 0.2 * size, justify: false)
      align(center, content)
    })
  }
  let info(label, value, font: zh-serif, size: 10.5pt, language: "zh", pitch: 20pt) = if has(value) {
    block(width: 100%, below: pitch - size, {
      set text(font: font, size: size, lang: language)
      set par(first-line-indent: (amount: 21pt, all: true), leading: pitch - size, spacing: pitch - size, justify: true)
      [#text(font: if language == "zh" { zh-strong } else { latin-serif }, weight: "bold", label)#value]
    })
  }
  let title-block() = {
    center-row(meta.title, size: 18pt, gap: 10pt, sticky: true)
    if has(get("subtitle")) { center-row([——#get("subtitle")], size: 14pt, gap: 12pt) }
  }
  // The editor removes the independent author-information first page before review.
  if named and (authors.len() > 0 or has(get("author_bio")) or has(get("funding"))) {
    title-block()
    if authors.len() > 0 {
      center-row(author-line(), size: 14pt, gap: 6pt, sticky: true)
      let addr = addresses()
      if has(addr) { center-row([(#addr)], size: 10.5pt, gap: 14pt) }
      let en-authors = author-line(en: true)
      if has(en-authors) {
        center-row(en-authors, font: latin-serif, size: 10.5pt, language: "en", gap: 5pt, sticky: true)
        let en-addr = addresses(en: true)
        if has(en-addr) { center-row([(#en-addr)], font: latin-serif, size: 9pt, language: "en", gap: 12pt) }
      }
    }
    info([作者简介：], get("author_bio"), size: 9pt, pitch: 15pt)
    info([基金项目：], get("funding"), size: 9pt, pitch: 15pt)
    if has(slot("acknowledgements")) { info([致谢：], slot("acknowledgements"), size: 9pt, pitch: 15pt) }
    pagebreak()
  }
  title-block()
  info([摘　　要：], slot("abstract"), font: zh-kai)
  if meta.keywords_list.len() > 0 { info([关键词：], meta.keywords_list.join("；"), font: zh-kai) }
  let classifications = (
    if has(get("classification")) { [*中图分类号：*#get("classification")] },
    if has(get("document_code")) { [*文献标识码：*#get("document_code")] },
  ).filter(has)
  if classifications.len() > 0 {
    block(width: 100%, below: 9.5pt, {
      set par(first-line-indent: (amount: 21pt, all: true), leading: 9.5pt, spacing: 9.5pt, justify: false)
      classifications.join([　　])
    })
  }
  v(5pt)
  let number(..ns) = {
    let n = ns.pos()
    if n.len() == 1 { [#numbering("一", n.first())、] }
    else if n.len() == 2 { [(#numbering("一", n.last()))] }
    else if n.len() == 3 { [#n.last().] }
    else { [(#n.last())] }
  }
  set heading(numbering: number, supplement: [节])
  show heading: set text(font: zh-kai, size: 10.5pt, weight: "regular")
  show heading: set par(first-line-indent: 0pt, leading: 9.5pt, spacing: 9.5pt, justify: false)
  show heading: set block(above: 9.5pt, below: 9.5pt, sticky: true)
  show heading.where(level: 1): set text(font: zh-kai, size: 14pt, weight: "regular")
  show heading.where(level: 1): set par(first-line-indent: 0pt, leading: 2.8pt, spacing: 2.8pt, justify: false)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): h => context {
    if h.numbering != none and h.body.has("text") and h.body.text.match(regex("^[一-龥]{2}$")) != none {
      [#numbering(h.numbering, ..counter(heading).get())#h.body.text.clusters().join("　　")]
    } else { h }
  }
  show heading.where(level: 2): h => block(width: 100%, above: 9.5pt, below: 9.5pt, sticky: true, pad(left: 21pt, h))
  show heading.where(level: 3): h => block(width: 100%, above: 9.5pt, below: 9.5pt, sticky: true, pad(left: 21pt, h))
  show: oni-figures.with(layout: p => {
    if p.above { p.captions }
    p.body
    if not p.above { p.captions }
    if p.note != none {
      block(width: 100%, above: 3pt, {
        set text(font: zh-serif, size: 7.5pt)
        set par(first-line-indent: (amount: 15pt, all: true), leading: 7.5pt, spacing: 7.5pt, justify: false)
        align(left, p.note)
      })
    }
    p.footnotes
  })
  set figure(numbering: "1", gap: 3pt)
  show figure: set block(above: 5pt, below: 5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  set figure.caption(separator: [　　])
  show figure.caption: set text(font: zh-strong, size: 7.5pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 3.75pt, spacing: 3.75pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  show table.cell: set text(font: zh-serif, size: 7.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt, justify: false)
  set table(align: center + top, inset: (x: 3pt, y: 2pt))
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  show footnote.entry: set text(font: zh-serif, size: 7.5pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 7.5pt, spacing: 7.5pt)
  slot("body")
  let render-appendix(doc) = {
    counter(heading).update(0)
    set heading(supplement: [附录], numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      content
    }
    if cuts.len() == 0 {
      heading(numbering: none)[附录 A]
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        let stop = cuts.at(i + 1, default: nodes.len())
        nodes.at(start)
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
      }
    }
  }
  if has(slot("appendix")) { render-appendix(slot("appendix")) }
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    block(width: 100%, above: 10pt, below: 3pt, sticky: true, text(font: zh-strong, size: 10.5pt, weight: "bold")[参考文献：])
    render-bib(slot("bibliography"), size: 9pt, leading: 1.8pt, entry-spacing: 1.8pt, hanging-indent: 18pt)
  }
  if has(meta.at("title_en", default: "")) or has(slot("abstract-en")) {
    v(12pt)
    center-row([#meta.at("title_en", default: "")#if has(get("subtitle_en")) { [: #linebreak()#get("subtitle_en")] }], font: latin-serif, size: 12pt, language: "en", gap: 8pt, sticky: true)
    info([Abstract: ], slot("abstract-en"), font: latin-serif, language: "en", pitch: 12.6pt)
    if meta.keywords_en_list.len() > 0 { info([Keywords: ], meta.keywords_en_list.join("; "), font: latin-serif, language: "en", pitch: 12.6pt) }
  }
}
