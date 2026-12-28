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
  let value(key) = meta.at(key, default: "")
  let part(key) = slots.at(key, default: none)
  let has(key) = part(key) not in (none, [])
  let authors = if meta.is_blind { () } else { meta.authors }
  let lead = 8pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 27mm, y: 25mm), numbering: "1")
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 12pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), justify: true, leading: lead, spacing: lead)
  let front(content, font: zh-serif, size: 11pt, weight: "regular", gap: 6pt, sticky: false) = block(width: 100%, above: gap, below: gap, sticky: sticky, {
    set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: true)
    content
  })
  align(left, front(meta.title, font: zh-sans, size: 18pt, weight: "bold", gap: 10pt, sticky: true))
  if authors.len() > 0 {
    front({
      for a in authors {
        [#text(size: 12pt, a.name)]
        let units = a.affiliation_list.map(u => u.name).dedup()
        if units.len() > 0 { [（#units.join("；")）] }
        parbreak()
      }
    }, size: 10.5pt, gap: 10pt, sticky: true)
  }
  if has("abstract") { front([#text(font: zh-sans)[［摘　要］] #part("abstract")], font: zh-kai, size: 10.5pt) }
  if meta.keywords_list.len() > 0 { front([#text(font: zh-sans)[［关键词］] #meta.keywords_list.join("；")], font: zh-kai, size: 10.5pt) }
  if not meta.is_blind and value("funding") != "" { front([#text(font: zh-sans)[［基金项目］] #value("funding")], font: zh-kai, size: 10.5pt) }
  set heading(numbering: (..args) => {
    let ns = args.pos()
    let n = ns.last()
    if ns.len() == 1 { [#numbering("一", n)、] }
    else if ns.len() == 2 { [（#numbering("一", n)）] }
    else if ns.len() == 3 { numbering("1.", n) }
    else { [(#n)] }
  })
  show heading: set text(font: zh-serif, size: 12pt, weight: "regular")
  show heading.where(level: 1): set text(font: zh-sans, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: lead, justify: false)
  show heading: set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 1, body: [结语]): set heading(numbering: none)
  show heading.where(level: 1, body: [结语]): set align(center)
  set footnote(numbering: "①")
  set footnote.entry(separator: line(length: 30%, stroke: .4pt), indent: 0pt, gap: 3pt, clearance: 8pt)
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, justify: false)
  set figure(numbering: "1", gap: 6pt)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 10pt)
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, justify: false)
  set table(align: left + top)
  show table: set text(size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  part("body")
  if has("appendix") {
    render-appendix(part("appendix"))
  }
  if not meta.is_blind and has("acknowledgements") { front([#strong[致谢：]#part("acknowledgements")]) }
  if has("notes") {
    heading(numbering: none)[注释]
    set text(size: 10pt)
    part("notes")
  }
  if has("bibliography") or has("bib_manual") {
    heading(numbering: none)[参考文献]
    if has("bibliography") { render-bib(part("bibliography"), size: 10pt, leading: 5pt, entry-spacing: 5pt) }
    else { render-bib(part("bib_manual"), size: 10pt, leading: 5pt, entry-spacing: 5pt) }
  }
  if not meta.is_blind {
    if value("author_bio") != "" { front([#text(font: zh-sans)[［作者简介］] #value("author_bio")], size: 10.5pt, gap: 8pt) }
    if value("contact") != "" { front([#text(font: zh-sans)[［联系信息］] #value("contact")], size: 10.5pt) }
  }
}
