#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let present(x) = x not in (none, "", [], [ ])
  let get(key) = meta.at(key, default: "")
  let slot(key) = slots.at(key, default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let raw-units = authors.map(a => a.at("affiliation_list", default: ())).flatten()
  let units = raw-units.map(u => u.name).filter(present).dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 25mm, y: 24mm), numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6pt, spacing: 6pt, justify: true)
  let author(a, en: false) = {
    let name = a.at("name_en", default: "")
    if en and present(name) { name } else { a.name }
    let memberships = a.at("affiliation_list", default: ()).map(u => u.name).filter(n => n in units).dedup()
    if units.len() > 1 and memberships.len() > 0 {
      super(memberships.map(n => str(units.position(v => n == v) + 1)).join(","))
    }
    if a.at("corresponding", default: false) { super([\*]) }
  }
  let unit-list(en: false) = {
    let rows = ()
    for (i, n) in units.enumerate() {
      let tr = raw-units.find(u => u.name == n and present(u.at("name_en", default: "")))
      let content = if en { if tr != none { tr.name_en } else { none } } else { n }
      if present(content) {
        rows.push(if units.len() > 1 { [#(i+1). #content] } else { content })
      }
    }
    rows.join(linebreak())
  }
  let centered(body, family: zh-serif, size: 12pt, weight: "regular", gap: 5pt, sticky: true) = block(width:100%, above:0pt, below:gap, sticky:sticky, {
    set text(font: family, size: size, weight: weight)
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
    align(center, body)
  })
  let brief(label, content, en: false) = block(width:100%, above:0pt, below:5pt, {
    set text(font: if en { latin-serif } else { zh-serif }, size: 11pt)
    set par(first-line-indent:0pt, leading:5.5pt, spacing:5.5pt, justify:true)
    text(font: if en { latin-serif } else { zh-strong }, weight: "bold", label)
    content
  })
  let notes = ()
  if present(get("received_date")) { notes.push([收稿日期：#get("received_date")]) }
  if not meta.is_blind {
    if present(get("funding")) { notes.push([基金项目：#get("funding")]) }
    if present(get("author_bio")) { notes.push([作者简介：#get("author_bio")]) }
    if present(get("corresponding_info")) { notes.push([\*通信作者：#get("corresponding_info")]) }
  }
  let note-exists = notes.len() > 0
  set footnote(numbering: n => str(calc.max(1, n - if note-exists { 1 } else { 0 })))
  set footnote.entry(separator: line(length: 30%, stroke: .5pt), indent: 0pt, clearance: 8pt, gap: 4pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  centered(meta.title, family: zh-strong, size: 18pt, weight: "bold", gap: 10pt)
  if authors.len() > 0 {
    centered(authors.map(a => author(a)).join("，"), gap: 4pt)
    if units.len() > 0 { centered([（#unit-list()）], size: 10.5pt, gap: 9pt, sticky: false) }
  }
  if note-exists { footnote(numbering: _ => [], notes.join(linebreak())) }
  if present(slot("abstract")) { brief("摘　要：", slot("abstract")) }
  if meta.keywords_list.len() > 0 { brief("关键词：", meta.keywords_list.join("；")) }
  if present(get("ethics")) { brief("伦理审批：", get("ethics")) }
  set heading(numbering: "1.1.1")
  show heading: set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading.where(level: 1): set text(size: 13pt)
  show heading.where(level: 3): set text(font: zh-serif, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
  show heading: set block(above: 8pt, below: 6pt, sticky: true)
  set figure(numbering: "1")
  show figure: set block(above: 6pt, below: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.5em))
  show figure.caption: set text(font: zh-serif, size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5.5pt, spacing: 5.5pt, justify: false)
  show figure.caption: set align(center)
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5.5pt, spacing: 5.5pt, justify: false)
  set math.equation(numbering: "(1)", number-align: end)
  show math.equation.where(block: true): set block(above: 6pt, below: 6pt)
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
  if present(slot("appendix")) { render-appendix(slot("appendix")) }
  if not meta.is_blind and present(slot("acknowledgements")) {
    heading(numbering: none)[致谢]
    slot("acknowledgements")
  }
  if present(slot("bibliography")) {
    heading(numbering: none)[参考文献]
    set par(justify: false)
    render-bib(slot("bibliography"), size: 10.5pt, leading: 5.5pt, entry-spacing: 5.5pt)
  }
  if present(get("title_en")) {
    centered(get("title_en"), family: latin-serif, size: 14pt, weight: "bold", gap: 7pt)
    if authors.len() > 0 {
      centered(authors.map(a => author(a, en: true)).join(", "), family: latin-serif, size: 11pt)
      let au = unit-list(en: true)
      if present(au) { centered([(#au)], family: latin-serif, size: 10.5pt, sticky: false) }
    }
  }
  if present(slot("abstract-en")) { brief("Abstract: ", slot("abstract-en"), en: true) }
  if meta.keywords_en_list.len() > 0 { brief("Key words: ", meta.keywords_en_list.join("; "), en: true) }
}
