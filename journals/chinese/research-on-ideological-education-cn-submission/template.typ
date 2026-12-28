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
      show math.equation.where(block: true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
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
  let present(x) = x not in (none, "", [], [ ])
  let data(key) = meta.at(key, default: "")
  let sec(key) = slots.at(key, default: none)
  let people = if meta.is_blind { () } else { meta.authors }
  let all-units = people.map(a => a.at("affiliation_list", default: ())).flatten()
  let unique-units = all-units.map(u => u.name).filter(present).dedup()
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: (x: 25mm, y: 25mm), numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6pt, spacing: 6pt, justify: true)
  let signature(a, en: false) = {
    let english = a.at("name_en", default: "")
    if en and present(english) { english } else { a.name }
    let own = a.at("affiliation_list", default: ()).map(u => u.name).filter(n => n in unique-units).dedup()
    if unique-units.len() > 1 and own.len() > 0 {
      super(own.map(n => str(unique-units.position(v => v == n) + 1)).join(","))
    }
    if a.at("corresponding", default: false) { super([\*]) }
  }
  let affiliations(en: false) = {
    let lines = ()
    for (i,n) in unique-units.enumerate() {
      let a = all-units.find(u => u.name == n and present(u.at("name_en", default: "")))
      let value = if en { if a != none { a.name_en } else { none } } else { n }
      if present(value) {
        lines.push(if unique-units.len() > 1 { [#(i+1). #value] } else { value })
      }
    }
    lines.join(linebreak())
  }
  let aligned(body, font: zh-serif, size: 12pt, weight: "regular", gap: 6pt, sticky: true) = block(width:100%, above: 0pt, below: gap, sticky: sticky, {
    set text(font: font, size: size, weight: weight)
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
    align(center, body)
  })
  let label-line(label, body, en: false, size: 11pt) = block(width: 100%, above: 0pt, below: 5pt, {
    set text(font: if en { latin-serif } else { zh-serif }, size: size)
    set par(first-line-indent: 0pt, leading: 5.5pt, spacing: 5.5pt, justify: true)
    text(font: if en { latin-serif } else { zh-strong }, weight: "bold", label)
    body
  })
  aligned(meta.title, font: zh-strong, size: 18pt, weight: "bold", gap: 12pt)
  if people.len() > 0 {
    aligned(people.map(a => signature(a)).join("　"), size: 12pt)
    if unique-units.len() > 0 { aligned([（#affiliations()）], size: 10.5pt, gap: 10pt, sticky: false) }
  }
  if present(sec("abstract")) { label-line("摘　要：", sec("abstract")) }
  if meta.keywords_list.len() > 0 { label-line("关键词：", meta.keywords_list.join("；")) }
  if not meta.is_blind {
    for (key, label) in (("funding", "基金项目："), ("author_bio", "作者简介："), ("corresponding_info", "通信作者："), ("contact_address", "通信地址："), ("author_contributions", "作者贡献：")) {
      if present(data(key)) { label-line(label, data(key), size: 10.5pt) }
    }
  }
  set heading(numbering: (..nums) => {
    let n = nums.pos()
    if n.len() == 1 { numbering("一、", n.first()) }
    else if n.len() == 2 { numbering("（一）", n.last()) }
    else if n.len() == 3 { numbering("1.", n.last()) }
    else if n.len() == 4 { numbering("(1)", n.last()) }
    else { numbering("1.1.1", ..n) }
  })
  show heading: set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading.where(level: 1): set text(size: 14pt)
  show heading: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
  show heading: set block(above: 9pt, below: 6pt, sticky: true)
  set figure(numbering: "1")
  show figure: set block(above: 6pt, below: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.5em))
  show figure.caption: set text(font: zh-serif, size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5.5pt, spacing: 5.5pt, justify: false)
  show figure.caption: set align(center)
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5.5pt, spacing: 5.5pt, justify: false)
  set math.equation(numbering: "(1)", number-align: end)
  show math.equation.where(block: true): set block(above: 6pt, below: 6pt)
  set footnote(numbering: "①")
  set footnote.entry(separator: line(length: 35%, stroke: .5pt), indent: 0pt, clearance: 8pt, gap: 4pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  sec("body")
  if present(sec("appendix")) {
    render-appendix(sec("appendix"))
  }
  if not meta.is_blind and present(sec("acknowledgements")) {
    heading(numbering: none)[致谢]
    sec("acknowledgements")
  }
  if present(sec("bibliography")) {
    heading(numbering: none)[参考文献：]
    set block(above: 3pt, below: 3pt)
    set par(justify: false)
    render-bib(sec("bibliography"), size: 10.5pt, leading: 5.5pt, entry-spacing: 5.5pt)
  }
  if present(data("title_en")) {
    aligned(data("title_en"), font: latin-serif, size: 14pt, weight: "bold")
    if people.len() > 0 {
      aligned(people.map(a => signature(a, en: true)).join(", "), font: latin-serif, size: 11pt)
      let en-units = affiliations(en: true)
      if present(en-units) { aligned(en-units, font: latin-serif, size: 10.5pt) }
    }
  }
  if present(sec("abstract-en")) { label-line("Abstract: ", sec("abstract-en"), en: true) }
  if meta.keywords_en_list.len() > 0 { label-line("Key words: ", meta.keywords_en_list.join("; "), en: true) }
}
