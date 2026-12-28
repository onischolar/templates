#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let all-units = authors.map(units).flatten()
  let unit-names = all-units.map(u => u.name).dedup()
  let author-zh(a) = if a.name.match(regex("^[一-龥]{2}$")) != none {
    a.name.clusters().join("　")
  } else { a.name }
  let author-en(a) = {
    let s = a.at("name_en", default: "")
    let parts = s.split(" ").filter(has)
    if parts.len() == 2 { [#upper(parts.first()) #parts.last()] } else { s }
  }
  let unit-index(a) = units(a).map(u => unit-names.position(x => x == u.name) + 1).dedup()
  let show-index = unit-names.len() > 1 or (unit-names.len() == 1 and authors.len() > 1)
  let en-authors = authors.filter(a => has(a.at("name_en", default: ""))).map(a => {
    let indexes = unit-index(a)
    [#author-en(a)#if show-index and indexes.len() > 0 { super([\[#indexes.map(i => numbering("a", i)).join(",")\]]) }]
  })
  let en-units = ()
  for (i, name) in unit-names.enumerate() {
    let u = all-units.find(x => x.name == name and has(x.at("name_en", default: "")))
    if u != none { en-units.push(if show-index { [#numbering("a", i + 1). #u.name_en] } else { [#u.name_en] }) }
  }
  let star(_) = text("*")
  let fn-counter = counter(footnote)
  set footnote.entry(separator: line(length: 30%, stroke: 0.5pt), clearance: 7pt, gap: 2pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt, top-edge: 1em, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt, justify: true)
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (top: 25.4mm, bottom: 25.4mm, left: 31.75mm, right: 31.75mm), numbering: "1", number-align: center + bottom)
  set text(font: zh-serif, size: 12pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 24pt, all: true), leading: 2.4pt, spacing: 2.4pt, justify: true)
  let identity = if has(get("author_info")) { get("author_info") } else {
    authors.map(a => {
      let addr = units(a).map(u => u.name)
      [#a.name#if addr.len() > 0 { [，#addr.join("；")] }#if has(a.at("email", default: "")) { [，#a.email] }]
    }).join([；])
  }
  let foot-text = if named {
    let items = ()
    if has(identity) { items.push([作者信息：#identity。]) }
    if has(get("correspondence")) { items.push([通信作者：#get("correspondence")。]) }
    if has(get("funding")) { items.push([基金项目：#get("funding")。]) }
    if has(slot("acknowledgements")) { items.push([致谢：#slot("acknowledgements")]) }
    items.join([ ])
  } else { [] }
  let center-row(body, size: 12pt, lang: "zh", font: zh-serif, weight: "regular", gap: 4pt) = if has(body) {
    block(width: 100%, below: gap, sticky: true, {
      set text(font: font, size: size, lang: lang, weight: weight)
      set par(first-line-indent: 0pt, leading: size * 0.2, spacing: size * 0.2, justify: false)
      align(center, body)
    })
  }
  center-row([#meta.title#if has(foot-text) { footnote(numbering: star, foot-text) }], size: 16pt, gap: 8pt)
  if has(foot-text) { fn-counter.update(0) }
  if has(get("subtitle")) {
    block(width: 100%, below: 8pt, sticky: true, {
      set text(size: 16pt)
      set par(first-line-indent: 0pt, justify: false)
      align(right, get("subtitle"))
    })
  }
  if authors.len() > 0 { center-row(authors.map(author-zh).join([　]), gap: 8pt) }
  let front(label, body) = if has(body) {
    block(width: 100%, {
      set par(first-line-indent: (amount: 24pt, all: true), leading: 2.4pt, spacing: 2.4pt)
      [#text(weight: "bold", label)#body]
    })
  }
  front([〔摘　要〕], slot("abstract"))
  if meta.keywords_list.len() > 0 { front([关键词：], meta.keywords_list.join("　")) }
  front([JEL分类号：], get("jel"))
  set heading(numbering: (..ns) => {
    let n = ns.pos()
    if n.len() == 1 { numbering("一、", n.last()) }
    else if n.len() == 2 { numbering("（一）", n.last()) }
    else if n.len() == 3 { numbering("1、", n.last()) }
    else { numbering("（1）", n.last()) }
  }, supplement: [节])
  show heading: set text(font: zh-serif, size: 12pt, weight: "regular")
  show heading: set par(first-line-indent: 0pt, leading: 2.4pt, spacing: 2.4pt, justify: false)
  show heading: set block(above: 2.4pt, below: 2.4pt, sticky: true)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): h => block(width: 100%, sticky: true, pad(left: 24pt, h))
  show heading.where(level: 3): h => block(width: 100%, sticky: true, pad(left: 24pt, h))
  show heading.where(level: 4): h => block(width: 100%, sticky: true, pad(left: 24pt, h))
  show: oni-figures.with(layout: p => {
    if p.above {
      p.captions
      if p.kind == table { v(4.5pt) }
    }
    p.body
    if not p.above { p.captions }
    if p.note != none {
      block(width: 100%, {
        set text(font: zh-serif, size: 10.5pt)
        set par(first-line-indent: 0pt, leading: 2.1pt, spacing: 2.1pt, justify: false)
        align(left, p.note)
      })
    }
    p.footnotes
  })
  set figure(numbering: "1", gap: 3pt)
  show figure: set block(above: 2.4pt, below: 2.4pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 12pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 2.4pt, spacing: 2.4pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: center + top, inset: (x: 4pt, y: 2pt))
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 2.1pt, spacing: 2.1pt, justify: false)
  set math.equation(numbering: "（1）", supplement: [式], number-align: right)
  show ref: r => {
    if r.element != none and r.element.func() == math.equation and r.supplement == auto and r.element.numbering != none {
      let n = counter(math.equation).at(r.element.location()).first()
      link(r.target, [式#numbering(r.element.numbering, n)])
    } else { r }
  }
  slot("body")
  if has(slot("appendix")) {
    let app = slot("appendix")
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { [附录 #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    counter(heading).update(0)
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none)[附录 A]
      counter(heading).update(1)
    }
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    {
      show figure.where(kind: image): set figure(supplement: [附图])
      show figure.where(kind: table): set figure(supplement: [附表])
      set math.equation(numbering: "（附1）", supplement: [式])
      app
    }
  }
  let refs = slots.at("bib_entries", default: ())
  let manual = slot("bib_manual")
  if refs.len() > 0 or has(manual) {
    block(width: 100%, above: 8pt, below: 3pt, sticky: true, text(size: 12pt, weight: "bold")[参考文献])
    set text(font: zh-serif, size: 9pt)
    set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt)
    if has(manual) { manual }
    if slots.at("bib_entries",default:()).any(e=>e.label!=none){
      oni-bib-default(mode: "hanging",entries:slots.bib_entries, hanging-indent: 0pt, leading: 1.8pt, entry-spacing: 1.8pt)
    }else{
      let ordered = refs.filter(e => e.lang == "zh").sorted(key: e => e.order) + refs.filter(e => e.lang != "zh").sorted(key: e => e.order)
      if ordered.len() > 0 { oni-bib-default(mode: "hanging", entries: ordered, hanging-indent: 0pt, leading: 1.8pt, entry-spacing: 1.8pt) }
    }
  }
  if has(meta.at("title_en", default: "")) or has(slot("abstract-en")) {
    v(12pt)
    center-row([#meta.at("title_en", default: "")#if has(get("subtitle_en")) { [: #get("subtitle_en")] }], size: 14pt, font: latin-serif, lang: "en", weight: "bold")
    if en-authors.len() > 0 { center-row(en-authors.join([　]), font: latin-serif, lang: "en") }
    if en-units.len() > 0 { center-row([( #en-units.join([; ]) )], size: 10.5pt, font: latin-serif, lang: "en") }
    set text(font: latin-serif, lang: "en", size: 12pt)
    set par(first-line-indent: (amount: 24pt, all: true), leading: 2.4pt, spacing: 2.4pt, justify: true)
    if has(slot("abstract-en")) { [*Summary:* #slot("abstract-en")]; parbreak() }
    if meta.keywords_en_list.len() > 0 { [*Keywords:* #meta.keywords_en_list.join("; ")]; parbreak() }
    if has(get("jel")) { [*JEL Classification:* #get("jel").split(" ").filter(has).join("; ")] }
  }
}
