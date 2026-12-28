#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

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
  let has(x) = x not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let people = authors.map(a => {
    let u = a.at("affiliation_list", default: ()).filter(u => has(u.name)).map(u => u.name)
    let em = a.at("email", default: "")
    [#a.name#if u.len() > 0 { [，#u.join("；")] }#if has(em) { [，#em] }]
  }).join([#linebreak()])
  let lead = 5.25pt
  let pitch = 15.75pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: center + bottom)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  let center-row(body, size: 15pt, font: zh-strong, lang: "zh", weight: "bold", gap: 8pt) = if has(body) {
    block(width: 100%, below: gap, {
      set text(font: font, size: size, lang: lang, weight: weight)
      set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt, justify: false)
      align(center, body)
    })
  }
  let field(label, body, font: zh-serif, lang: "zh") = if has(body) {
    block(width: 100%, {
      set text(font: font, lang: lang)
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
      [#text(weight: "bold", label)#body]
    })
  }
  if named and (authors.len() > 0 or has(get("author_bio")) or has(get("contact")) or has(get("correspondence"))) {
    center-row(meta.title)
    field([作者：], people)
    field([作者简介：], get("author_bio"))
    field([联系方式：], get("contact"))
    field([通信作者：], get("correspondence"))
    pagebreak()
  }
  center-row(meta.title)
  center-row(meta.at("title_en", default: ""), size: 13pt, font: latin-serif, lang: "en")
  field([【摘要】], slot("abstract"))
  if meta.keywords_list.len() > 0 { field([【关键词】], meta.keywords_list.join("　")) }
  field([Abstract: ], slot("abstract-en"), font: latin-serif, lang: "en")
  if meta.keywords_en_list.len() > 0 {
    field([Keywords: ], meta.keywords_en_list.join("; "), font: latin-serif, lang: "en")
  }
  if named { field([基金项目：], get("funding")) }
  v(10pt)
  let fc = counter(footnote)
  
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 6pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: true)
  let hnum(..ns) = {
    let n = ns.pos()
    if n.len() == 1 { numbering("一、", n.last()) }
    else if n.len() == 2 { numbering("（一）", n.last()) }
    else if n.len() == 3 { numbering("1.", n.last()) }
    else { numbering("（1）", n.last()) }
  }
  set heading(numbering: hnum, supplement: [节])
  show heading: set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show heading.where(level: 1): set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading.where(level: 1): set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 1): it => block(width: 100%, sticky: true, align(center, it))
  show heading.where(level: 2): set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading.where(level: 2): set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 2): it => pad(left: 21pt, it)
  show heading.where(level: 3): set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading.where(level: 3): set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 3): it => pad(left: 21pt, it)
  show heading.where(level: 4): it => [#counter(heading).display(hnum)#it.body。]
  show heading.where(level: 5): it => [#counter(heading).display(hnum)#it.body。]
  show quote.where(block: true): it => block(width: 100%, inset: (left: 21pt), {
    set text(font: zh-kai, size: 10.5pt)
    set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
    it.body
  })
  show: oni-figures.with(layout: p => {
    if p.above { p.captions }
    p.body
    if not p.above { p.captions }
    if p.note != none {
      block(width: 100%, {
        set text(font: zh-serif, size: 10.5pt)
        set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
        align(left, p.note)
      })
    }
    p.footnotes
  })
  set figure(numbering: "1", gap: 3pt)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: center + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  if has(slot("body")) { oni-run-in-headings(slot("body"), levels: (4, 5)) }
  if has(slot("appendix")) {
    render-appendix(oni-run-in-headings(slot("appendix"), levels: (4, 5)))
  }
  if named and has(slot("acknowledgements")) { field([致谢：], slot("acknowledgements")) }
  let refs = slots.at("bib_entries", default: ())
  let manual = slot("bib_manual")
  if refs.len() > 0 or has(manual) {
    block(width: 100%, above: 10pt, below: 5pt, sticky: true, text(font: zh-strong, weight: "bold")[参考文献])
    if has(manual) { manual }
    if slots.at("bib_entries",default:()).any(e=>e.label!=none){
      oni-bib-default(mode: "hanging",entries:slots.bib_entries, leading: lead, entry-spacing: lead, hanging-indent: 21pt)
    }else{
      let ordered = refs.filter(e => e.lang == "zh").sorted(key: e => e.order) + refs.filter(e => e.lang != "zh").sorted(key: e => e.order)
      if ordered.len() > 0 {
        oni-bib-default(mode: "hanging", entries: ordered, leading: lead, entry-spacing: lead, hanging-indent: 21pt)
      }
    }
  }
}
