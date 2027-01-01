#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let s(k) = slots.at(k, default: none)
  let p(k) = meta.at(k, default: "")
  let has(x) = x not in (none, "", [], [ ], ())
  let line(c, size: 12pt, weight: "regular", font: zh-serif, pos: left, after: 8pt) = if has(c) {
    block(width: 100%, below: after, {
      set text(size: size, font: font, weight: weight, top-edge: size, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: calc.max(20.7pt - size, 3pt), spacing: 8.7pt, justify: false)
      align(pos, c)
    })
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: center + bottom)
  set text(font: zh-serif, size: 12pt, lang: meta.lang_code, top-edge: 12pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 8.7pt, spacing: 8.7pt, justify: true)
  set footnote(numbering: page-footnotes("①"))
  show footnote.entry: set text(size: 10.5pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 7pt, spacing: 5pt)
  line(meta.title, size: 18pt, weight: "bold", font: zh-strong, pos: center, after: 14pt)
  let all-units = authors.map(a => a.at("affiliation_list", default: ())).flatten()
  let units = all-units.map(u => u.name).filter(has).dedup()
  let name-line(en: false) = authors.map(a => {
    let n = if en { a.at("name_en", default: "") } else { a.name }
    let ids = a.at("affiliation_list", default: ()).map(u => u.name).filter(u => u in units).dedup().map(u => str(units.position(x => x == u) + 1))
    if has(n) { [#n#if units.len() > 1 and ids.len() > 0 { super(ids.join(",")) }] }
  }).filter(has).join(if en { ", " } else { "，" })
  line(name-line(), pos: center)
  for (i, u) in units.enumerate() {
    line([#if units.len() > 1 { [#(i+1). ] }#u], pos: center, size: 10.5pt)
  }
  if has(s("abstract")) { line([#strong[摘 要：]#s("abstract")]) }
  if meta.keywords_list.len() > 0 { line([#strong[关键词：]#meta.keywords_list.join("；")]) }
  line(p("title_en"), size: 15pt, font: latin-serif, weight: "bold", pos: center)
  line(name-line(en: true), font: latin-serif, pos: center)
  for u in units {
    let entry = all-units.find(x => x.name == u and has(x.at("name_en", default: "")))
    if entry != none { line(entry.name_en, font: latin-serif, pos: center, size: 10.5pt) }
  }
  if has(s("abstract-en")) { line([#strong[Abstract: ]#s("abstract-en")], font: latin-serif) }
  if meta.keywords_en_list.len() > 0 { line([#strong[Keywords: ]#meta.keywords_en_list.join("; ")], font: latin-serif) }
  if named {
    if has(p("funding")) { line([#strong[基金项目：]#p("funding")], size: 10.5pt) }
    if has(p("author_profile")) { line([#strong[作者简介：]#p("author_profile")], size: 10.5pt) }
    for a in authors {
      let fields = (a.at("address", default: ""), a.at("email", default: ""), a.at("phone", default: "")).filter(has)
      if fields.len() > 0 { line([#a.name：#fields.join("；")], size: 10.5pt) }
    }
    if has(p("contact")) { line([#strong[联系信息：]#p("contact")], size: 10.5pt) }
  }
  v(12pt)
  set heading(numbering: none)
  show heading: set text(font: zh-strong, weight: "bold", size: 12pt)
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 3): set text(weight: "regular")
  show heading: set par(first-line-indent: 0pt, leading: 8.7pt, spacing: 8.7pt, justify: false)
  show heading: set block(above: 12pt, below: 8pt, sticky: true)
  set figure(gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [图], numbering: "1")
  show figure.where(kind: table): set figure(supplement: [表], numbering: "1")
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, justify: false)
  set table(align: left + top, inset: (x: 5pt, y: 4pt))
  if has(s("body")) { s("body") }
  let appendix(doc) = {
    counter(heading).update(0)
    set heading(supplement: [附录], numbering: (..nums) => {
      let n = nums.pos()
      if n.len() == 1 { "附录 " + numbering("A", n.first()) }
      else { numbering("A.1", ..n) }
    })
    let nodes = doc.at("children", default: (doc,))
    let starts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).at("depth", default: 1) == 1)
    let part(items, letter) = {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      let n(i) = letter + str(i)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: n)
      set math.equation(numbering: i => "(" + n(i) + ")", supplement: [式])
      items
    }
    if starts.len() == 0 {
      heading(numbering: none)[附录 A]
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in starts.enumerate() {
        let stop = starts.at(i+1, default: nodes.len())
        nodes.at(start)
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start+1, stop)).join(), numbering("A", i+1))
      }
    }
  }
  if has(s("appendix")) { appendix(s("appendix")) }
  if named and has(s("acknowledgements")) {
    heading(numbering: none)[致谢]
    s("acknowledgements")
  }
  if has(s("bibliography")) or has(s("bib_manual")) {
    heading(numbering: none)[参考文献]
    if has(s("bibliography")) { render-bib(s("bibliography"), size: 11pt, leading: 7pt, entry-spacing: 7pt, hanging-indent: 2em) }
    else { s("bib_manual") }
  }
}
