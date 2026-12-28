#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:), slots: (:)) = {
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6.csl")
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: [])
  let has(k) = s(k) not in (none, [])
  let authors = if meta.is_blind { () } else { meta.authors }
  let size = 10.5pt
  let pitch = 18.5pt
  let lead = pitch - size
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(width: 595.28pt, height: 807.87pt, margin: (left: 65pt, right: 80pt, top: 78pt, bottom: 68pt),
    header: block(width: 100%, {
      align(center, text(font: zh-serif, size: 10pt)[戏曲艺术])
      v(1pt)
      line(length: 100%, stroke: .4pt)
    }),
    footer: context align(if calc.odd(here().page()) { right } else { left },
      text(font: latin-serif, size: 10pt)[· #counter(page).get().first() ·]))
  set text(font: zh-serif, size: size, lang: "zh", top-edge: size, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: lead, spacing: lead, justify: true)
  let section(..n) = {
    let p = n.pos()
    let k = p.last()
    if p.len() == 1 { [#numbering("一", k)、] }
    else if p.len() == 2 { [（#numbering("一", k)）] }
    else if p.len() == 3 { [#k. ] }
    else { [（#k）] }
  }
  set heading(numbering: section)
  show heading: hd => context {
    let n = if hd.numbering == none { [] } else { numbering(hd.numbering,..counter(heading).at(hd.location())) }
    block(width: 100%, sticky: true, above: pitch, below: lead, {
      set par(first-line-indent: 0pt, justify: false, leading: lead, spacing: lead)
      align(if hd.level == 1 { center } else { left },
        text(font: zh-sans, weight: if hd.level == 1 { "bold" } else { "regular" },
          size: if hd.level == 1 { 12pt } else { size }, [#n#hd.body]))
    })
  }
  let cite-targets = slots.bib_entries.filter(e => e.at("target", default: none) != none).map(e => label(e.target))
  show link: l => if not other-style and (l.dest in cite-targets) { l.body } else { l }
  let bio = if authors.len() == 0 { "" } else if g("author_bio") != "" { g("author_bio") } else {
    authors.map(a => [#a.name#if a.affiliation_list.len() > 0 {
      [，#a.affiliation_list.map(u => u.name).dedup().join("；")]
    }]).join("；")
  }
  let fund = not meta.is_blind and g("funding") != ""
  let has-bio = bio not in ("", [], none)
  let ack = not meta.is_blind and has("acknowledgements")
  let title-notes = (
    if fund { [基金项目：#g("funding")] },
    if ack { [致谢：#s("acknowledgements")] },
  ).filter(x => x != none)
  let meta-notes = int(title-notes.len() > 0) + int(has-bio)
  let circ(n) = if n <= 20 { numbering("①", n) } else { str(n) }
  set footnote.entry(separator: line(length: 17%, stroke: .4pt), gap: 3pt, clearance: 9pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt, top-edge: 9pt, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  let title = [#meta.title#if g("subtitle") != "" { [#linebreak()——#g("subtitle")] }]
  block(width: 100%, sticky: true, above: 18pt, below: 16pt,
    align(center, text(font: zh-serif, weight: "bold", size: 20pt, [#title#if title-notes.len() > 0 { footnote(numbering: _ => [\*], title-notes.join(linebreak())) }])))
  if authors.len() > 0 {
    block(width: 100%, sticky: true, above: 7pt, below: 16pt,
      align(center, {
        text(font: zh-serif, size: 12pt, authors.map(a => a.name).join("　"))
        if has-bio { footnote(numbering: _ => [\*\*], [作者简介：#bio]) }
    }))
  }
  let abstract-row(name, c) = if c not in (none, [], "") {
    block(width: 100%, above: 0pt, below: 0pt, {
      set text(font: zh-kai, size: size, top-edge: size, bottom-edge: 0pt)
      set par(first-line-indent: (amount: 2em, all: true), leading: lead, spacing: lead, justify: true)
      [#text(font: zh-sans, weight: "bold")[#name：]#c]
    })
  }
  if has("abstract") { abstract-row("摘　要", s("abstract")) }
  if meta.keywords_list.len() > 0 { abstract-row("关键词", meta.keywords_list.join("　")) }
  if has("abstract") or meta.keywords_list.len() > 0 { v(lead) }
  show quote.where(block: true): q => block(width: 100%, inset: (left: 4em),
    text(font: zh-kai, size: size, q.body))
  set figure(numbering: "1", gap: 4pt)
  set figure.caption(separator: h(.8em))
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure: set block(above: lead, below: lead)
  show figure.caption: set text(font: zh-serif, size: 9pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  set table(align: (x,y) => if y == 0 { center } else { left + top }, inset: 3pt)
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  set math.equation(numbering: "(1)", number-align: right, supplement: [式])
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
  let manual-bib = slots.at("bib_manual", default:none)
  if other-style and (slots.bib_entries.len() > 0 or manual-bib not in (none, [], [ ], "")) {
    parbreak()
    slots.at("bibliography", default: none)
  } else if not other-style and manual-bib not in (none, [], [ ], "") {
    let bib-lang = meta.at("lang", default: "zh-CN")
    let review-note = if bib-lang in ("zh-TW", "zh-HK", "zh-Hant") { [手錄文獻只在完整核對稿中顯示，不屬於正式投稿正文；該刊依注釋體例排引文。] }
      else if bib-lang.starts-with("zh") { [手录文献只在完整核对稿中显示，不属于正式投稿正文；该刊依注释体例排引文。] }
      else { [Handwritten references are shown only in the complete checking copy, not in the note-style submission.] }
    block(width: 100%, above: 6pt, below: 6pt, review-note)
    if meta.at("output_part", default: "complete") == "complete" { slots.at("bib_manual", default: none) }
  }
}
