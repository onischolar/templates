#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let all-units = authors.map(units).flatten()
  let unique-units = all-units.map(u => u.name).dedup()
  let name(a, en: false) = a.at(if en {"name_en"} else {"name"}, default: "")
  let author-line(en: false) = authors.filter(a => has(name(a, en: en))).map(a => {
    let nums = units(a).map(u => unique-units.position(n => n == u.name) + 1).dedup()
    [#name(a, en: en)#if unique-units.len() > 1 and nums.len() > 0 { super(nums.map(str).join(",")) }]
  }).join(if en { [, ] } else { [，] })
  let addresses(en: false) = {
    let out = ()
    for (i, n) in unique-units.enumerate() {
      let e = all-units.find(u => u.name == n and has(u.at("name_en", default: "")))
      let value = if en { if e != none { e.name_en } } else { n }
      if has(value) {
        out.push(if unique-units.len() > 1 { [#(i + 1). #value] } else { [#value] })
      }
    }
    out.join(if en { [; ] } else { [；] })
  }
  let corresponding = authors.filter(a => a.at("corresponding", default: false))
  if corresponding.len() == 0 and authors.len() > 0 { corresponding = (authors.first(),) }
  let contact(en: false) = corresponding.filter(a => has(name(a, en: en))).map(a => {
    [#name(a, en: en)#if has(a.at("email", default: "")) {if en { [, E-mail: #a.email] } else { [，E-mail：#a.email] }}]
  }).join(if en { [; ] } else { [；] })
  let margin = 25mm
  let lead = 3pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: margin, columns: 2, numbering: "1", number-align: center + bottom)
  set columns(gutter: 5mm)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  let row(body, size: 9pt, font: zh-serif, lang: "zh", weight: "regular", gap: 2pt, justify: false) = if has(body) {
    block(width: 100%, below: gap, {
      set text(size: size, font: font, lang: lang, weight: weight)
      set par(first-line-indent: 0pt, leading: 2.5pt, spacing: 2.5pt, justify: justify)
      align(left, body)
    })
  }
  let zh-abstract = slot("abstract")
  let en-abstract = slot("abstract-en")
  let front = {
    row(meta.title, size: 18pt, font: zh-strong, weight: "bold", gap: 4pt)
    if authors.len() > 0 {
      row(author-line(), size: 12pt, font: zh-kai)
      let addr = addresses()
      if has(addr) { row([作者单位：#addr]) }
      let corr = contact()
      if has(corr) { row([*通信作者：*#corr], gap: 10.5pt) }
    }
    if has(zh-abstract) {
      row({
        show regex("(^|[。；])\s*(目的|方法|结果|结论)[：: ]*"): it => {
          let m = it.text.match(regex("^(.*?)(目的|方法|结果|结论)[：: ]*$"))
          if m == none { it } else { m.captures.at(0); text(font: zh-strong, weight: "bold", m.captures.at(1)); h(0.9em) }
        }
        [#text(font: zh-strong, weight: "bold")[【摘要】]#zh-abstract]
      }, font: zh-fangsong, justify: true)
    }
    if meta.keywords_list.len() > 0 {
      row([#text(font: zh-strong, weight: "bold")[【关键词】]#meta.keywords_list.join("；")], gap: 10.5pt)
    }
    if has(meta.at("title_en", default: "")) or has(en-abstract) {
      row(meta.at("title_en", default: ""), size: 14pt, font: latin-serif, lang: "en", weight: "bold")
      let en = author-line(en: true)
      let addr = addresses(en: true)
      if has(en) or has(addr) {
        row([#text(size: 10.5pt, en)#if has(addr) { [ #emph[(#addr)]] }], font: latin-serif, lang: "en")
      }
      let corr = contact(en: true)
      if has(corr) {
        let label = if corresponding.len() == 1 { [Corresponding author:] } else { [Corresponding authors:] }
        row([*#label* #corr], font: latin-serif, lang: "en", gap: 10.5pt)
      }
      if has(en-abstract) {
        row({
          show regex("(^|[.!;])\s*(Objective|Methods|Results|Conclusions|Conclusion)[：: ]*"): it => {
            let m = it.text.match(regex("^(.*?)(Objective|Methods|Results|Conclusions|Conclusion)[：: ]*$"))
            if m == none { it } else { m.captures.at(0); strong(m.captures.at(1)); h(0.8em) }
          }
          [*【Abstract】*#en-abstract]
        }, font: latin-serif, lang: "en", justify: true)
      }
      if meta.keywords_en_list.len() > 0 {
        row([*【Keywords】*#meta.keywords_en_list.join("; ")], font: latin-serif, lang: "en", gap: 10.5pt)
      }
    }
  }
  let notes = if named {
    (
      if has(get("funding")) { [#text(font: zh-strong, weight: "bold")[基金项目：]#get("funding")] },
      if has(get("author_bio")) { [#text(font: zh-strong, weight: "bold")[第一作者：]#get("author_bio")] },
    ).filter(has)
  } else { () }
  let notes-block = {
    if notes.len() > 0 {
      line(length: 33%, stroke: 0.35pt)
      for item in notes { row(item, size: 7.5pt, gap: 2pt, justify: true) }
    }
  }
  context {
    if oni-exceeds-page(front, columns: 1, share: 0.6) {
      set page(columns: 1)
      if notes.len() > 0 {
        place(bottom, float: true, clearance: 5pt, block(width: 50%, notes-block))
      }
      front
    } else {
      place(top, scope: "parent", float: true, clearance: 4pt, front)
      if notes.len() > 0 {
        place(bottom, float: true, clearance: 5pt, notes-block)
      }
    }
  }
  set heading(numbering: "1.1.1", supplement: [节])
  let num(it) = if it.numbering != none { counter(heading).display(it.numbering) }
  show heading.where(level: 1): set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show heading.where(level: 1): set par(first-line-indent: 0pt, justify: false, leading: lead)
  show heading.where(level: 1): set block(above: 13.5pt, below: 13.5pt, sticky: true)
  show heading.where(level: 1): it => {
    let txt = it.body.at("text", default: "")
    [#num(it)#if it.numbering != none [　]#if txt.clusters().len() == 2 { txt.clusters().join("　") } else { it.body }]
  }
  show heading.where(level: 2): it => text(font: zh-kai, weight: "regular", [#h(-21pt)#num(it)　#it.body　])
  show heading.where(level: 3): it => text(font: zh-serif, weight: "regular", [#h(-21pt)#num(it)　#it.body　])
  show heading.where(level: 4): it => text(font: zh-serif, weight: "regular", [#h(-21pt)#num(it)　#it.body　])
  show heading.where(level: 5): it => text(font: zh-serif, weight: "regular", [#h(-21pt)#num(it)　#it.body　])
  show: oni-figures.with(translated: (image: strong[Fig.], table: strong[Tbl.]), layout: p => {
    {
      show regex("(Fig\\.|Tbl\\.) ?[0-9]+"): strong
      p.captions
    }
    if p.kind == image and p.note != none {
      block(width: 100%, sticky: true, align(center, text(size: 7.5pt, p.note)))
    }
    if p.kind == table and p.above { v(3pt) }
    p.body
    if p.kind == table and p.note != none {
      block(width: 100%, align(left, text(size: 7.5pt, [　　#p.note])))
    }
    p.footnotes
  })
  set figure(numbering: "1", gap: 2pt)
  show figure: set block(above: 4pt, below: 4pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: top)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 9pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption: it => {
    if it.numbering != none {
      text(font: zh-strong, weight: "bold", [#it.supplement #it.counter.display(it.numbering)])
      it.separator
    }
    it.body
  }
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: left + top, inset: (x: 3pt, y: 2pt))
  show table.cell: set text(font: zh-serif, size: 7.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  oni-run-in-headings(slot("body"), levels: (2,3,4,5))
  let render-appendix(doc, lab: "附录", formula-label: [式], flow: x => x, heading-style: none) = {
    counter(heading).update(0)
    set heading(supplement: lab, numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { lab + " " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    show heading.where(level: 1): h => if heading-style == none { h } else { context {
      let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
      heading-style(if n == [] { h.body } else { [#n #h.body] })
    }}
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      show math.equation.where(block: true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: formula-label)
      flow(content)
    }
    if cuts.len() == 0 {
      heading(numbering: none)[#lab A]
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
  if has(slot("appendix")) {
    render-appendix(slot("appendix"),flow:x=>oni-run-in-headings(x,levels:(2,3,4,5)))
  }
  if named and has(slot("acknowledgements")) {
    block(width: 100%, {
      set par(first-line-indent: 0pt)
      [#strong[致谢]　#text(font: zh-kai, slot("acknowledgements"))]
    })
  }
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    block(width: 100%, above: 13.5pt, below: 13.5pt, sticky: true, text(font: zh-strong, size: 10.5pt, weight: "bold")[参考文献])
    render-bib(slot("bibliography"), size: 7.5pt, leading: 2pt, entry-spacing: 2pt, hanging-indent: 15pt)
  }
}
