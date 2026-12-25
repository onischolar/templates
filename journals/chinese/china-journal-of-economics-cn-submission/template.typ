#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(continued: (i, last) => if i > 0 { block({ [（续）]; v(4pt) }) }, repeat-caption: true)
  show: oni-figures
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let yes(x) = x not in (none, "", [])
  let signed = not meta.is_blind
  let authors = if signed { meta.authors } else { () }
  let online = s("body") in (none, [], [ ]) and yes(s("appendix"))
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: bottom + center)
  set text(font: zh-fangsong, size: 10.5pt, top-edge: 10.5pt, bottom-edge: 0pt, lang: "zh")
  set par(first-line-indent: (amount: 2em, all: true), leading: 4.5pt, spacing: 4.5pt, justify: true)
  set footnote(numbering: n => context {
    let same = query(footnote).filter(f => f.location().page() == here().page())
    let base = if same.len() > 0 { counter(footnote).at(same.first().location()).first() } else { n }
    numbering("1", calc.max(n - base + 1, 1))
  })
  set footnote.entry(separator: line(length: 43mm, stroke: .5pt), gap: 3pt, clearance: 7pt)
  show footnote.entry: set text(font: zh-fangsong, size: 9pt, top-edge: 9pt, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  let front(c, font: zh-fangsong, size: 10.5pt, weight: "regular", pos: left, above: 4.5pt, below: 4.5pt, sticky: false) = if yes(c) {
    block(width: 100%, above: above, below: below, sticky: sticky, {
      set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: pos == left)
      align(pos, c)
    })
  }
  let author-names = authors.map(a => {
    if yes(m("corresponding")) and a.name == m("corresponding") { [#a.name#super("*")] } else { a.name }
  }).join([，])
  let author-details = authors.map(a => {
    let u = a.at("affiliation", default: "")
    let e = a.at("email", default: "")
    let info = (u, e).filter(yes).join("，")
    if yes(info) { [#a.name：#info] }
  }).filter(yes)
  let foot = author-details
  if signed and yes(m("author_bio")) { foot.push(m("author_bio")) }
  if signed and yes(m("funding")) { foot.push(m("funding")) }
  if signed and yes(s("acknowledgements")) { foot.push(s("acknowledgements")) }
  if signed and yes(m("corresponding")) { foot.push([通讯作者：#m("corresponding")]) }
  front(meta.title, font: zh-kai, size: 18pt, weight: "bold", pos: center, below: 10pt, sticky: true)
  if online {
    if authors.len() > 0 { front(author-names, pos: center, size: 12pt) }
    front([在线附录], font: zh-kai, pos: center, size: 16pt)
  } else {
    if authors.len() > 0 { front([#author-names#if foot.len() > 0 { footnote(foot.join([；])) }], pos: center, size: 12pt) }
    if yes(s("abstract")) { front([#strong[摘要：]#s("abstract")]) }
    if meta.keywords_list.len() > 0 { front([#strong[关键词：]#meta.keywords_list.join("；")]) }
  }
  let heading-numbering(..v) = {
    let ns = v.pos()
    let first = str(calc.max(ns.first() - 1, 0))
    (first, ..ns.slice(1).map(str)).join(".")
  }
  set heading(numbering: heading-numbering)
  show heading.where(level: 1): set text(font: zh-kai, size: 14pt)
  show heading.where(level: 1): it => block(width: 100%, above: 15pt, below: 15pt, sticky: true, it)
  show heading.where(level: 2): set text(font: zh-fangsong, size: 10.5pt)
  show heading.where(level: 2): it => block(width: 100%, above: 7.5pt, below: 7.5pt, sticky: true, it)
  show heading.where(level: 3): set text(font: zh-fangsong, size: 10.5pt)
  show heading.where(level: 3): it => block(width: 100%, above: 4.5pt, below: 4.5pt, sticky: true, it)
  show heading.where(level: 4): it => [#if it.numbering != none { context counter(heading).display(it.numbering); h(.5em) }#it.body #h(.5em)]
  show heading.where(level: 5): it => [#if it.numbering != none { context counter(heading).display(it.numbering); h(.5em) }#it.body #h(.5em)]
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: 6pt, below: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.5em))
  show figure.caption: c => block(width: 100%, sticky: c.position == top, {
    set text(font: zh-fangsong, size: 10.5pt)
    set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt)
    align(center, c)
    if c.position == top { v(4pt) }
  })
  set table(align: center + top)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt)
  set math.equation(numbering: "(1)", supplement: [式])
  let bib() = {
    let manual = s("bib_manual")
    let all = slots.at("bib_entries", default: ())
    if yes(manual) or all.len() > 0 {
      front([参考文献], font: zh-kai, size: 14pt, sticky: true)
      set text(font: zh-fangsong, size: 10.5pt)
      if yes(manual) { manual }
      if all.len() > 0 {
        let ordered = all.filter(e => e.lang == "zh") + all.filter(e => e.lang == "en") + all.filter(e => e.lang not in ("zh", "en"))
        let numbered = ordered.enumerate().map(((i, e)) => { let copy = e; copy.insert("label", text("[" + str(i + 1) + "]")); copy })
        oni-bib-default(mode: "hanging", entries: numbered, hanging-indent: 2em, leading: 4.5pt, entry-spacing: 4.5pt)
      }
    }
  }
  if not online {
    if yes(s("body")) { oni-run-in-headings(s("body"), levels: (4, 5)) }
    if yes(s("notes")) { s("notes") }
    bib()
    if yes(m("title_en")) or yes(s("abstract-en")) or meta.keywords_en_list.len() > 0 {
      front(m("title_en"), font: latin-serif, size: 14pt, weight: "bold", pos: center, above: 12pt, sticky: true)
      if signed {
        let names = authors.map(a => a.at("name_en", default: "")).filter(yes)
        if names.len() > 0 { front(names.join(", "), font: latin-serif, size: 11pt, pos: center) }
        let ens = authors.map(a => a.at("affiliation_list", default: ()).map(u => u.at("name_en", default: "")).filter(yes)).flatten().dedup()
        if ens.len() > 0 { front(ens.join("; "), font: latin-serif, size: 10.5pt, pos: center) }
      }
      if yes(s("abstract-en")) { front([#strong[Abstract:] #s("abstract-en")], font: latin-serif) }
      if meta.keywords_en_list.len() > 0 { front([#strong[Keywords:] #meta.keywords_en_list.join("; ")], font: latin-serif) }
    }
    if yes(m("jel")) { front([#strong[JEL Classification:] #m("jel")], font: latin-serif) }
  }
  if yes(s("appendix")) {
    if not online {
      pagebreak(weak: true)
      front([在线附录], font: zh-kai, weight: "bold", pos: center, size: 16pt)
    }
    counter(heading).update(0)
    set heading(numbering: (..v) => {
      let ns = v.pos()
      if ns.len() == 1 { [附录#numbering("I", ns.first())] } else { numbering("I.1", ..ns) }
    })
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): it => {
      if m("appendix_numbering") == "section" {
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
      }
      it
    }
    set figure(numbering: if m("appendix_numbering") == "section" { n => [#numbering("I", calc.max(1, counter(heading).get().first()))#n] } else { n => [A#n] })
    if online {
      let level1s = s("appendix").at("children", default: ()).filter(c => c.func() == heading and c.at("depth", default: 1) == 1)
      if level1s.len() > 1 { outline(title: [目录], depth: 1) }
      pagebreak(weak: true)
    }
    oni-run-in-headings(s("appendix"), levels: (4, 5))
    if online { bib() }
  }
}
