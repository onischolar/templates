#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 28mm, y: 26mm), numbering: "1", number-align: center)
  set text(font: zh-serif, size: 12pt, fill: black, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 8pt, spacing: 8pt, first-line-indent: (amount: 24pt, all: true), justify: true)
  let front(label, body, font: zh-serif, lang: "zh") = if has(body) {
    block(width: 100%, {
      set text(font: font, size: 11pt, lang: lang, fill: black)
      set par(first-line-indent: 0pt, leading: 7pt, spacing: 7pt)
      strong(label)
      h(0.3em)
      body
    })
  }
  block(width: 100%, above: 0pt, below: 12pt, align(center, text(font: zh-strong, size: 18pt, weight: "bold", meta.title)))
  if authors.len() > 0 {
    block(width: 100%, below: 9pt, align(center, text(font: zh-serif, size: 13pt, authors.map(a => a.name).join([　]))))
    let units = authors.map(a => a.at("affiliation_list", default: ()).map(u => u.at("name", default: "")).filter(has)).flatten().dedup()
    if units.len() > 0 {
      block(width: 100%, below: 8pt, align(center, text(size: 10.5pt, units.join("；"))))
    }
  }
  front([摘要：], slot("abstract"))
  if meta.keywords_list.len() > 0 { front([关键词：], meta.keywords_list.join("；")) }
  if named and has(get("funding")) {
    front([基金项目：], get("funding"))
  }
  v(10pt)
  set heading(numbering: (..ns) => {
    let n = ns.pos().last()
    let l = ns.pos().len()
    if l == 1 { numbering("一、", n) }
    else if l == 2 { numbering("（一）", n) }
    else if l == 3 { numbering("1.", n) }
    else { numbering("（1）", n) }
  }, supplement: [节])
  show heading: set text(font: zh-strong, size: 12pt, weight: "bold", hyphenate: false)
  show heading: set par(first-line-indent: 0pt, justify: false, leading: 8pt, spacing: 8pt)
  show heading: set block(above: 12pt, below: 8pt, sticky: true)
  set figure(numbering: "1", gap: 5pt)
  show figure: set block(above: 8pt, below: 8pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  show figure.caption: cap => block(width: 100%, sticky: cap.position == top, align(center, cap))
  show table.cell: set text(size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  set table(align: left + top, inset: (x: 3pt, y: 2pt))
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  set footnote(numbering: "1")
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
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
  if named and has(slot("acknowledgements")) {
    heading(numbering: none)[致谢]
    slot("acknowledgements")
  }
  let entries = slots.at("bib_entries", default: ())
  if has(slot("bib_manual")) or entries.len() > 0 {
    heading(numbering: none)[参考文献]
    set text(font: zh-serif, size: 10.5pt)
    set par(first-line-indent: 0pt, hanging-indent: 0pt, leading: 6pt, spacing: 6pt)
    if has(slot("bib_manual")) {
      render-bib(slot("bib_manual"), size: 10.5pt, leading: 6pt, entry-spacing: 6pt)
    }
    let chinese(e) = e.at("lang", default: "") == "zh"
    let ordered = if entries.any(e=>e.label!=none){entries}else{entries.filter(chinese).sorted(key: e => e.order) + entries.filter(e => not chinese(e)).sorted(key: e => e.order)}
    for e in ordered {
      let line = par(if e.label==none{e.body}else{[#e.label #e.body]})
      if e.at("target", default: none) != none { [#line#label(e.target)] } else { line }
    }
  } else if has(slot("bibliography")) {
    heading(numbering: none)[参考文献]
    render-bib(slot("bibliography"), size: 10.5pt, leading: 6pt, entry-spacing: 6pt)
  }
  if named {
    front([作者简介：], get("author_bio"))
    front([联系方式：], get("contact"))
  }
  if has(meta.at("title_en", default: "")) or has(slot("abstract-en")) {
    v(12pt)
    if has(meta.at("title_en", default: "")) {
      block(width: 100%, below: 8pt, align(center, text(font: latin-serif, size: 15pt, weight: "bold", lang: "en", meta.title_en)))
    }
    if authors.len() > 0 {
      let names = authors.map(a => a.at("name_en", default: "")).filter(has)
      if names.len() > 0 {
        block(width: 100%, below: 6pt, align(center, text(font: latin-serif, lang: "en", size: 11pt, names.join(", "))))
      }
    }
    front([Abstract:], slot("abstract-en"), font: latin-serif, lang: "en")
    if meta.at("keywords_en_list", default: ()).len() > 0 {
      front([Keywords:], meta.keywords_en_list.join("; "), font: latin-serif, lang: "en")
    }
  }
}
