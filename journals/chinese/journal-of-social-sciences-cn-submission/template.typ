#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let native = slots.at("bib_entries", default: ()).filter(e => e.at("target", default: none) != none).map(e => label(e.target))
  show link: l => if l.dest in native { l.body } else { l }
  let foot = counter(footnote)
  let star(_) = text("*")
  let circle(n) = if n <= 20 { str.from-unicode(9311 + n) } else if n <= 35 { str.from-unicode(12860 + n) } else if n <= 50 { str.from-unicode(12941 + n) } else { str(n) }
  
  set footnote.entry(separator: line(length: 38%, stroke: 0.4pt), gap: 3pt, clearance: 8pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 28mm, numbering: "1", number-align: center)
  set text(font: zh-serif, size: 12pt, fill: black, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 8pt, spacing: 8pt, first-line-indent: (amount: 24pt, all: true), justify: true)
  block(width: 100%, below: 12pt, sticky: true, align(center, {
    set text(font: zh-serif, size: 18pt, weight: "bold")
    meta.title
    if named and has(get("funding")) { footnote(numbering: star, get("funding")) }
  }))
  if named and has(get("funding")) { foot.update(0) }
  if has(get("subtitle")) {
    block(width: 100%, below: 12pt, sticky: true, align(center, text(font: zh-kai, size: 14pt, [——#get("subtitle")])))
  }
  if authors.len() > 0 {
    block(width: 100%, above: 12pt, below: 12pt, align(center, text(font: zh-kai, size: 13pt, authors.map(a => a.name).join([　]))))
  }
  let front(label, body, font: zh-serif) = if has(body) {
    block(width: 100%, {
      set text(font: font, size: 11pt, lang: "zh")
      set par(first-line-indent: (amount: 22pt, all: true), leading: 7pt, spacing: 7pt)
      text(font: zh-strong, weight: "bold", label)
      h(0.4em)
      body
    })
  }
  if has(slot("abstract")) or meta.keywords_list.len() > 0 {
    block(width: 100%, inset: (x: 10mm), {
      front([摘　要：], slot("abstract"), font: zh-kai)
      if meta.keywords_list.len() > 0 { front([关键词：], meta.keywords_list.join("；"), font: zh-kai) }
      front([中图分类号：], get("classification"))
      if named {
        let units = authors.map(a => {
          let affiliations = a.at("affiliation_list", default: ()).map(u => u.at("name", default: "")).filter(has)
          if affiliations.len() > 0 { [#a.name，#affiliations.join("；")] } else { [] }
        }).filter(has)
        if has(get("author_bio")) { front([作者简介：], get("author_bio"), font: zh-kai) }
        else if units.len() > 0 { front([作者简介：], units.join([；]), font: zh-kai) }
      }
    })
    v(14pt)
  }
  set heading(numbering: (..ns) => {
    let p = ns.pos()
    let n = p.last()
    if p.len() == 1 { numbering("一、", n) }
    else if p.len() == 2 { numbering("（一）", n) }
    else if p.len() == 3 { numbering("1.", n) }
    else { numbering("（1）", n) }
  }, supplement: [节])
  show heading: set par(first-line-indent: 0pt, justify: false, leading: 8pt, spacing: 8pt)
  show heading: set block(above: 12pt, below: 8pt, sticky: true)
  show heading.where(level: 1): set text(font: zh-serif, size: 14pt, weight: "regular")
  show heading.where(level: 1): h => block(width: 100%, align(center, h))
  show heading.where(level: 2): set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading.where(level: 3): set text(font: zh-serif, size: 12pt, weight: "bold")
  show heading.where(level: 4): set text(font: zh-serif, size: 12pt, weight: "regular")
  set figure(numbering: "1", gap: 5pt)
  show figure: set block(above: 8pt, below: 8pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  show figure.caption: cap => block(width: 100%, sticky: cap.position == top, align(center, cap))
  show table.cell: set text(size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set table(align: left + top, inset: (x: 3pt, y: 2pt))
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  slot("body")
  if has(slot("appendix")) {
    render-appendix(slot("appendix"))
  }
  if named and has(slot("acknowledgements")) {
    heading(numbering: none)[致谢]
    slot("acknowledgements")
  }
  if has(slot("bib_manual")) {
    heading(numbering: none)[参考文献]
    render-bib(slot("bib_manual"), size: 10.5pt, leading: 5pt, entry-spacing: 5pt)
  }
  if named { front([联系方式：], get("contact")) }
  if has(meta.at("title_en", default: "")) or has(slot("abstract-en")) {
    v(14pt)
    if has(meta.at("title_en", default: "")) {
      block(width: 100%, below: 6pt, sticky: true, align(center, text(font: latin-sans, weight: "bold", size: 12pt, lang: "en", meta.title_en)))
    }
    if authors.len() > 0 {
      let names = authors.map(a => a.at("name_en", default: "")).filter(has)
      if names.len() > 0 {
        block(width: 100%, below: 6pt, sticky: true, align(center, text(font: latin-serif, lang: "en", size: 11pt, names.join(", "))))
      }
    }
    set text(font: latin-serif, lang: "en", size: 11pt)
    set par(leading: 7pt, spacing: 7pt, first-line-indent: 22pt, justify: true)
    if has(slot("abstract-en")) { [*Abstract:* #slot("abstract-en")]; parbreak() }
    if meta.keywords_en_list.len() > 0 { [*Keywords:* #meta.keywords_en_list.join("; ")] }
  }
}
