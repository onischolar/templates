#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:), slots: (:)) = {
  let other-style=meta.at("style",default:none) not in (none,"","https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E5%9B%BD%E9%99%85%E6%94%BF%E6%B2%BB%E7%A0%94%E7%A9%B6/%E5%9B%BD%E9%99%85%E6%94%BF%E6%B2%BB%E7%A0%94%E7%A9%B6.csl")
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let v(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: [])
  let has(k) = s(k) not in (none, [])
  let authors = if meta.is_blind { () } else { meta.authors }
  let body-size = 12pt
  let lead = 9.6pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 27mm, y: 28mm), numbering: "1", header: none)
  set text(font: zh-serif, size: body-size, lang: "zh", top-edge: body-size, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: lead, spacing: lead, justify: true)
  let note-info = not meta.is_blind and (authors.len() > 0 or v("funding") != "" or v("author_bio") != "" or v("contact") != "" or has("acknowledgements"))
  set footnote.entry(separator: line(length: 36%, stroke: .4pt), indent: 0pt, gap: 3pt, clearance: 10pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt, top-edge: 9pt, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
  let cite-targets = slots.at("bib_entries", default: ()).filter(e => e.at("target", default: none) != none).map(e => label(e.target))
  show link: l => if not other-style and (l.dest in cite-targets) { l.body } else { l }
  let nfmt(..args) = {
    let vals = args.pos()
    let n = vals.last()
    if vals.len() == 1 { [#numbering("一", n)　] }
    else if vals.len() == 2 { [（#numbering("一", n)）] }
    else if vals.len() == 3 { [#n. ] }
    else { [（#n）] }
  }
  set heading(numbering: nfmt)
  show heading: set text(font: zh-sans, size: body-size, weight: "regular")
  show heading.where(level: 1): set text(size: 14pt, weight: "bold")
  show heading.where(level: 1): set align(center)
  show heading: set block(above: lead, below: lead, sticky: true)
  show heading: set par(first-line-indent: 0pt, leading: lead, justify: false)
  let single(c, font: zh-serif, size: body-size, weight: "regular", where: left, gap: lead) = block(width: 100%, above: gap, below: gap, align(where, {
    set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: where == left)
    c
  }))
  let info = {
    if authors.len() > 0 {
      authors.map(a => [#a.name#if a.affiliation_list.len() > 0 { [，#a.affiliation_list.map(u => u.name).dedup().join("；")] }#if a.at("email", default: "") not in (none, "") { [，#a.email] }]).join("；")
      [。]
    }
    if v("author_bio") != "" { [#v("author_bio") ] }
    if v("contact") != "" { [#v("contact") ] }
    if v("funding") != "" { [#v("funding") ] }
    if has("acknowledgements") { s("acknowledgements") }
  }
  single([#meta.title#if note-info { footnote(numbering: _ => "*", info) }], font: zh-serif, size: 26pt, weight: "bold", gap: 14pt)
  counter(footnote).update(0)
  if authors.len() > 0 { single(authors.map(a => a.name).join("　"), font: zh-kai, size: 14pt, gap: 8pt) }
  if has("abstract") or meta.keywords_list.len() > 0 {
    block(width: 100%, inset: (x: 4mm), above: 12pt, below: 12pt, {
      set text(font: zh-fangsong, size: 10.5pt, top-edge: 10.5pt, bottom-edge: 0pt)
      set par(first-line-indent: 2em, leading: 7pt, spacing: 7pt)
      if has("abstract") { [#text(font: zh-sans, weight: "bold")[内容提要：]#s("abstract")]; parbreak() }
      if meta.keywords_list.len() > 0 { [#text(font: zh-sans, weight: "bold")[关键词：]#meta.keywords_list.join("　")] }
    })
  }
  set figure(numbering: "1", gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: top)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(0.75em))
  show figure.caption: set text(size: 10.5pt)
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, justify: false)
  show table: set text(size: 10.5pt)
  set table(align: left + top, stroke: .4pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  s("body")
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
  if has("appendix") { render-appendix(s("appendix")) }
  let manual=slots.at("bib_manual",default:none)
  let bibliography=slots.at("bibliography",default:none)
  let show-bib=bibliography not in (none,[],[ ]) and (manual not in (none,[],[ ]) or other-style)
  if show-bib {parbreak();bibliography}
  if v("title_en") != "" or has("abstract-en") or meta.keywords_en_list.len() > 0 {
    if v("title_en") != "" { single(v("title_en"), font: latin-serif, size: 14pt, weight: "bold", gap: 12pt) }
    let en-authors = authors.map(a => a.at("name_en", default: "")).filter(n => n not in (none, ""))
    if en-authors.len() > 0 { single(en-authors.join(", "), font: latin-serif, size: 12pt) }
    if has("abstract-en") { single([#strong[Abstract: ]#s("abstract-en")], font: latin-serif, size: 11pt) }
    if meta.keywords_en_list.len() > 0 { single([#strong[Keywords: ]#meta.keywords_en_list.join("; ")], font: latin-serif, size: 11pt) }
  }
}
