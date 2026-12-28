#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  set document(title: meta.title, author: authors.map(a=>a.name))
  set page(paper: "a4", margin: 25mm)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  let lead = 5pt
  set par(first-line-indent: (amount: 2em, all: true), leading: lead, spacing: lead, justify: true)
  let centerline(c, size: 12pt, bold: false, en: false, below: 10pt) = if has(c) {
    block(width: 100%, sticky: true, below: below, {
      set text(font: if en { latin-serif } else if bold { zh-strong } else { zh-serif }, size: size, lang: if en { "en" } else { "zh" }, weight: if bold { "bold" } else { "regular" })
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
      align(center, c)
    })
  }
  let field(label, c, en: false, size: 10.5pt) = if has(c) {
    block(width: 100%, {
      set text(font: if en { latin-serif } else { zh-serif }, lang: if en { "en" } else { "zh" }, size: size)
      set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: true)
      [#strong(label)#c]
    })
  }
  set page(numbering: "1", number-align: bottom + center)
  counter(page).update(1)
  set footnote(numbering: n=>if n<=20{str.from-unicode(0x2460 + n - 1)}else{[（#n）]})
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 8pt, gap: 4pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
  centerline(meta.title, size: 18pt, bold: true)
  if authors.len()>0{centerline(authors.map(a=>a.name).join("　"),size:12pt,below:6pt)}
  if has(get("subtitle")) { centerline([——#get("subtitle")], size: 14pt) }
  field([内容摘要：], s("abstract"))
  if meta.keywords_list.len() > 0 { field([关键词：], meta.keywords_list.join("；")) }
  let hnum(..args) = {
    let ns = args.pos()
    let n = ns.last()
    if ns.len() == 1 { numbering("一、", n) }
    else if ns.len() == 2 { numbering("（一）", n) }
    else if ns.len() == 3 { numbering("1.", n) }
    else { numbering("（1）", n) }
  }
  set heading(numbering: hnum, supplement: [节])
  show heading: set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 1): set align(center)
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(above: lead, below: lead, sticky: true)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:p=>{
    if p.above{p.captions;v(2pt);p.body}
    else{p.body;p.captions}
    if p.note!=none{p.note}
    p.footnotes
  })
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: left + top, inset: (x: 4pt, top:3pt,bottom:6pt))
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  s("body")
  if has(s("appendix")) {
    let app-label = [附录]
    let app = s("appendix")
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }
    let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(numbering: app-item-number)
    show figure.where(kind: table): set figure(numbering: app-item-number)
    show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    app
  }
  if has(s("bib_manual")) { footnote(s("bib_manual")) }
  if named and has(s("acknowledgements")) { field([致谢：],s("acknowledgements")) }
  if has(get("title_en")) { centerline(get("title_en"), size: 14pt, en: true, bold: true, below: 6pt) }
  let en-auth=authors.map(a=>a.at("name_en",default:"")).filter(has)
  if en-auth.len()>0{centerline(en-auth.join(", "),en:true,below:5pt)}
  field([Abstract: ], s("abstract-en"), en: true)
  if meta.keywords_en_list.len() > 0 { field([Key words: ], meta.keywords_en_list.join("; "), en: true) }
  if named {
    for a in authors {
      let units=a.affiliation_list.map(u=>u.name).filter(has)
      let en-units=a.affiliation_list.map(u=>u.at("name_en",default:"")).filter(has)
      if units.len()>0{field([作者单位：],[#a.name　#units.join("；")])}
      if en-units.len()>0{field([Affiliation: ],en-units.join("; "),en:true)}
      if has(a.at("email",default:"")){field([电子邮箱：],a.email)}
    }
    field([作者简介：],get("author_info"))
    field([通信地址：],get("contact"))
    field([联系电话：],get("phone"))
    field([电子邮箱：],get("correspondence_en"))
    field([基金项目：],get("funding"))
  }
}
