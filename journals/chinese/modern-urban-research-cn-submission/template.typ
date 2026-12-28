#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(continued: (i, last) => if i == 0 { none } else { block({ [（续）]; v(4pt) }) }, repeat-caption: true)
  let has(x) = x not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let part(k) = slots.at(k, default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 26mm, numbering: none)
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 12pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 7pt, spacing: 7pt, justify: true)
  set footnote.entry(separator: [], clearance: 0pt, gap: 0pt)
  show footnote.entry: _ => []
  set footnote(numbering: "1")
  let row(c, size: 11pt, face: zh-serif, weight: "regular", centered: false) = block(width: 100%, {
    set text(font: face, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: not centered)
    align(if centered { center } else { left }, c)
  })
  let en-title = get("title_en")
  if authors.len() > 0 {
    row([作者信息], size: 18pt, face: zh-strong, weight: "bold", centered: true)
    row(meta.title, size: 15pt, weight: "bold", centered: true)
    if has(en-title) { row(en-title, face: latin-serif, size: 13pt, centered: true) }
    for a in authors {
      row([姓名：#a.name #if has(a.at("name_en", default: "")) { [（#a.name_en）] }])
      let units = a.at("affiliation_list", default: ()).map(u => u.name).filter(has)
      if units.len() > 0 { row([单位：#units.join("；")]) }
      if has(a.at("email", default: "")) { row([电子邮件：#a.email]) }
    }
    if has(get("author_bio")) { row([作者职务职称：#get("author_bio")]) }
    if has(get("contact")) { row([通讯地址、邮编及电话：#get("contact")]) }
    if has(get("funding")) { row([基金项目：#get("funding")]) }
    if has(part("acknowledgements")) { row([致谢：#part("acknowledgements")]) }
    pagebreak(weak: true)
  }
  counter(page).update(1)
  set page(numbering: "1", number-align: center + bottom)
  row(meta.title, size: 18pt, face: zh-strong, weight: "bold", centered: true)
  if has(part("abstract")) { row([#text(font: zh-strong, weight: "bold")[摘要：]#part("abstract")]) }
  if meta.keywords_list.len() > 0 { row([#text(font: zh-strong, weight: "bold")[关键词：]#meta.keywords_list.join("；")]) }
  if has(get("clc")) { row([中图分类号：#get("clc")], size: 10.5pt) }
  if has(en-title) { row(en-title, size: 15pt, face: latin-serif, weight: "bold", centered: true) }
  if has(part("abstract-en")) { row([#strong[Abstract:] #part("abstract-en")], face: latin-serif) }
  if meta.keywords_en_list.len() > 0 { row([#strong[Key words:] #meta.keywords_en_list.join("; ")], face: latin-serif) }
  set heading(numbering: "1.1.1")
  show heading: set text(font: zh-strong, weight: "bold", size: 12pt)
  show heading.where(level: 1): set text(size: 14pt)
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 7pt, below: 7pt, sticky: true)
  show figure: set block(above: 7pt, below: 7pt)
  set figure(numbering: "1", gap: 4pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(1em))
  show figure.caption: c => block(width: 100%, sticky: c.position == top, {
    set text(font: zh-strong, weight: "bold", size: 10.5pt)
    set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
    align(center, c)
    if c.position == top { v(4pt) }
  })
  set table(align: center + top)
  show table.cell: set text(size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  part("body")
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
  if has(part("appendix")) { render-appendix(part("appendix")) }
  context {
    let notes = query(footnote)
    if notes.len() > 0 or has(part("notes")) {
      heading(numbering: none)[注释]
      set text(size: 10.5pt)
      set par(first-line-indent: 0pt, hanging-indent: 1.5em, leading: 5pt, spacing: 5pt)
      for f in notes {
        let n = counter(footnote).at(f.location()).first()
        [#n. #f.body]
        parbreak()
      }
      if has(part("notes")) { part("notes") }
    }
  }
  let entries = slots.at("bib_entries", default: ())
  let manual = part("bib_manual")
  if entries.len() > 0 or has(manual) {
    heading(numbering: none)[参考文献]
    set par(first-line-indent: 0pt, justify: false)
    set text(size: 10.5pt)
    if has(manual) { render-bib(manual, leading: 5pt, entry-spacing: 5pt) }
    if slots.at("bib_entries",default:()).any(e=>e.label!=none){
      oni-bib-default(mode: "hanging",entries:slots.bib_entries, hanging-indent: 2em, leading: 5pt, entry-spacing: 5pt)
    }else{
      let ordered = entries.sorted(key: e => e.order)
      let numbered = ordered.enumerate().map(((i, e)) => e + (label: [\[#(i + 1)\]]))
      if numbered.len() > 0 { oni-bib-default(mode: "hanging", entries: numbered, hanging-indent: 2em, leading: 5pt, entry-spacing: 5pt) }
    }
  }
}
