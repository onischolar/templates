#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let good(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let song = zh-serif
  let size = 10.5pt
  let lead = 4.5pt
  let pitch = size + lead
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 24mm, top: 23mm, bottom: 23mm),
    columns: 2, footer: context align(center, counter(page).display("1")),
    numbering: none)
  set columns(gutter: 12pt)
  set text(font: song, size: size, top-edge: size, bottom-edge: 0pt, lang: "zh")
  set par(first-line-indent: (amount: 2em, all: true), leading: lead, spacing: lead, justify: true)
  let row(c, fs: size, face: song, weight: "regular", gap: 5pt, where: left) = if good(c) {
    block(width: 100%, above: gap, below: gap, {
      set text(font: face, size: fs, weight: weight, top-edge: fs, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: where == left)
      align(where, c)
    })
  }
  let af(a, en: false) = a.affiliation_list.map(u => {
    let n = if en { u.at("name_en", default: "") } else { u.name }
    if good(n) { n } else { none }
  }).filter(x => x != none).dedup()
  let en-name(a) = {
    let n = a.at("name_en", default: "")
    if good(n) { n } else { a.name }
  }
  place(top, scope: "parent", float: true, clearance: 20pt, block(width: 100%, {
    row(meta.title, fs: 20pt, face: song, weight: "bold", gap: 7pt)
    line(length: 100%, stroke: 1pt)
    if authors.len() > 0 {
      row(authors.map(a => a.name).join("　"), face: zh-strong, weight: "bold")
      let all = authors.map(a => af(a)).flatten().dedup()
      if all.len() > 0 { row(all.join("；"), fs: 9pt) }
    }
    if good(s("abstract")) {
      row([#text(font: zh-strong, weight: "bold")[【摘要】]#s("abstract")], fs: 9pt)
    }
    if meta.keywords_list.len() > 0 {
      row([#text(font: zh-strong, weight: "bold")[【关键词】]#meta.keywords_list.join("；")], fs: 9pt)
    }
    if good(get("title_en")) { row(get("title_en"), fs: 13pt, face: latin-serif, weight: "bold") }
    if authors.len() > 0 and good(get("title_en")) {
      row(authors.map(en-name).join("; "), fs: 10pt, face: latin-serif)
      let units = authors.map(a => af(a, en: true)).flatten().dedup()
      if units.len() > 0 { row(units.join("; "), fs: 9pt, face: latin-serif) }
    }
    if good(s("abstract-en")) {
      row([*Abstract:* #s("abstract-en")], fs: 9pt, face: latin-serif)
    }
    if meta.keywords_en_list.len() > 0 {
      row([*Keywords:* #meta.keywords_en_list.join("; ")], fs: 9pt, face: latin-serif)
    }
    line(length: 100%, stroke: .5pt)
  }))
  let hnum(..n) = {
    let a = n.pos()
    if a.len() == 1 { [#numbering("一", a.last())、] }
    else if a.len() == 2 { [（#numbering("一", a.last())）] }
    else if a.len() == 3 { [#a.last(). ] }
    else { [(#a.last()) ] }
  }
  set heading(numbering: hnum)
  show heading: h => context block(width: 100%, sticky: true, above: lead, below: lead, {
    set text(font: song, size: size, weight: "bold")
    set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
    align(if h.level == 1 { center } else { left }, [
      #if h.numbering != none { hnum(..counter(heading).at(h.location())) }
      #h.body
    ])
  })
  set footnote(numbering: "①")
  set footnote.entry(separator: line(length: 100%, stroke: .5pt), clearance: pitch, gap: 4pt, indent: 0pt)
  show footnote.entry: set text(font: song, size: 8pt, top-edge: 8pt, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  set figure(numbering: "1", gap: 5pt)
  set figure.caption(separator: h(.6em))
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure: set block(above: pitch, below: pitch)
  show figure.caption: c => block(width: 100%, sticky: c.position == top,
    align(left, {
      set text(font: song, size: 8.5pt)
      set par(first-line-indent: 0pt, justify: false, leading: 4pt)
      c
    }))
  set table(align: left + top)
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  s("body")
  if good(s("appendix")) {
    heading(numbering: none)[附录]
    set heading(numbering: none)
    s("appendix")
  }
  if good(s("bibliography")) {
    row([参考文献：], fs: 9pt, face: zh-strong, weight: "bold")
    render-bib(s("bibliography"), size: 8.5pt, leading: 3.5pt, entry-spacing: 3.5pt)
  }
  if named {
    if good(s("acknowledgements")) { row([致谢：#s("acknowledgements")], fs: 9pt) }
    if good(get("funding")) { row([基金项目：#get("funding")], fs: 9pt) }
    if good(get("author_bio")) { row([作者简介：#get("author_bio")], fs: 9pt) }
    if good(get("contact")) { row([联系方式：#get("contact")], fs: 9pt) }
    for a in authors {
      if good(a.at("email", default: "")) { row([#a.name：#a.email], fs: 9pt) }
    }
  }
}
