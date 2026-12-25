#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:), slots: (:)) = {
  let other-style=meta.at("style",default:none) not in (none,"","https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E4%B8%AD%E5%9B%BD%E7%A4%BE%E4%BC%9A%E7%A7%91%E5%AD%A6/%E4%B8%AD%E5%9B%BD%E7%A4%BE%E4%BC%9A%E7%A7%91%E5%AD%A6.csl")
  show: oni-academic-defaults
  let val(k) = meta.at(k, default: "")
  let part(k) = slots.at(k, default: none)
  let has(k) = part(k) not in (none, [])
  let people = if meta.is_blind { () } else { meta.authors }
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: (x: 31.75mm, y: 25.4mm), numbering: "1")
  set text(font: zh-serif, size: 12pt, lang: "zh")
  set par(first-line-indent: (amount: 2em, all: true), leading: 6pt, spacing: 6pt, justify: true)
  let mark(n) = context {
    let notes = query(footnote)
    let this = notes.at(n - 1, default: none)
    if this == none { numbering("①", n) }
    else {
      let page = this.location().page()
      numbering("①", notes.slice(0, n).filter(g => g.location().page() == page).len())
    }
  }
  set footnote(numbering: mark)
  set footnote.entry(separator: line(length: 30%, stroke: .4pt), indent: 0pt, gap: 3pt, clearance: 8pt)
  show footnote.entry: set text(font: zh-serif, size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: true)
  let targets = slots.at("bib_entries", default: ()).filter(e => e.at("target", default: none) != none).map(e => label(e.target))
  show link: l => if not other-style and (l.dest in targets) { l.body } else { l }
  let centered(c, size: 12pt, font: zh-serif, weight: "regular") = block(width: 100%, above: 6pt, below: 6pt, sticky: true, align(center, {
    set text(font: font, size: size, weight: weight)
    set par(first-line-indent: 0pt, leading: 6pt, justify: false)
    c
  }))
  let front(c) = block(width: 100%, above: 6pt, below: 6pt, {
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: true)
    c
  })
  centered(meta.title, size: 18pt, weight: "bold")
  if val("title_en") != "" { centered(val("title_en"), font: latin-serif) }
  if people.len() > 0 {
    centered(people.map(a => a.name).join("　"))
    let all-units = people.map(a => a.affiliation_list.map(u => u.name)).flatten().filter(u => u != "").dedup()
    if all-units.len() > 0 { centered([( #all-units.join("；") )]) }
  }
  if has("abstract") { front([#strong[摘要：]#part("abstract")]) }
  if meta.keywords_list.len() > 0 { front([#strong[关键词：]#meta.keywords_list.join("；")]) }
  if has("abstract-en") { front([#strong[Abstract: ]#part("abstract-en")]) }
  if meta.keywords_en_list.len() > 0 { front([#strong[Keywords: ]#meta.keywords_en_list.join("; ")]) }
  if val("clc") != "" { front([#strong[中图分类号：]#val("clc")]) }
  let body = part("body")
  let heads = if body == none { () } else { body.fields().at("children", default: (body,)).filter(c => c.func() == heading) }
  let first = heads.at(0, default: none)
  let intro = first != none and first.body in ([引言], [前言])
  set heading(numbering: (..args) => {
    let ns = args.pos()
    let n = ns.last()
    if ns.len() == 1 {
      if intro and n == 1 { [] }
      else { [#numbering("一", if intro { n - 1 } else { n })、] }
    }
    else if ns.len() == 2 { numbering("1.", n) }
    else if ns.len() == 3 { [(#n)] }
    else { numbering("a.", n) }
  })
  show heading.where(body: [结语]): set heading(numbering: none)
  show heading.where(body: [结论]): set heading(numbering: none)
  show heading: set text(font: zh-serif, size: 12pt, weight: "bold")
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set text(weight: "regular")
  show heading: set block(above: 6pt, below: 6pt, sticky: true)
  show heading: set par(first-line-indent: 0pt, leading: 6pt, justify: false)
  set figure(numbering: "1", gap: 6pt)
  show figure.caption: set text(font: zh-serif, size: 10pt)
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  set table(align: left + top)
  show table: set text(size: 10pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  body
  if has("appendix") {
    heading(numbering: none)[附录]
    part("appendix")
  }
  let manual=slots.at("bib_manual",default:none)
  let bibliography=slots.at("bibliography",default:none)
  let show-bib=bibliography not in (none,[],[ ]) and (manual not in (none,[],[ ]) or other-style)
  if show-bib {parbreak();bibliography}
  if not meta.is_blind {
    if val("author_bio") != "" { front([#strong[作者简介：]#val("author_bio")]) }
    if val("funding") != "" { front([#strong[基金项目：]#val("funding")]) }
    if has("acknowledgements") { front([#strong[致谢：]#part("acknowledgements")]) }
    let emails = people.map(a => a.at("email", default: "")).filter(e => e != "").dedup()
    if val("contact") != "" or emails.len() > 0 {
      pagebreak()
      centered([联系方式], size: 14pt, weight: "bold")
      if val("contact") != "" { front(val("contact")) }
      if emails.len() > 0 { front([电子邮箱：#emails.join("；")]) }
    }
  }
}
