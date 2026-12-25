#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:), slots: (:)) = {
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6.csl")
  show: oni-academic-defaults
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
    let n = if hd.numbering == none { [] } else { section(..counter(heading).at(hd.location())) }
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
  let restart(n) = context {
    let all = query(footnote)
    let mark = all.at(n - 1, default: none)
    if mark == none { circ(n) }
    else {
      let p = mark.location().page()
      let idx = all.slice(0,n).filter(x => x.location().page() == p).len()
      let private = all.slice(0, calc.min(meta-notes, n)).filter(x => x.location().page() == p).len()
      circ(calc.max(1, idx - private))
    }
  }
  set footnote(numbering: restart)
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
  if has("appendix") { heading(numbering: none)[附录]; s("appendix") }
  if other-style and slots.bib_entries.len() > 0 {
    parbreak()
    slots.at("bibliography", default: none)
  }
}
