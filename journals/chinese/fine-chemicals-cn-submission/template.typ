#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(t) = t not in (none, "", [], [ ])
  let f(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let affiliations(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let affiliations-flat = authors.map(affiliations).flatten()
  let affiliations-names = affiliations-flat.map(u => u.name).dedup()
  let authorline(en: false) = {
    authors.filter(a => has(a.at(if en { "name_en" } else { "name" }, default: ""))).map(a => {
      let name = if en { a.name_en } else { a.name }
      let indices = affiliations(a).map(u => str(affiliations-names.position(x => x == u.name) + 1)).dedup()
      let contact = a.at("corresponding", default: false) == true or f("correspondence").starts-with(a.name + "：") or f("correspondence").starts-with(a.name + ":")
      let digits = if affiliations-names.len() > 1 { indices.join(",") } else { "" }
      [#name#if digits != "" or contact { super(digits + (if contact { "*" } else { "" })) }]
    }).join(if en { [, ] } else { [，] })
  }
  let affiliationline(en: false) = {
    affiliations-names.enumerate().map(((i, n)) => {
      let u = affiliations-flat.find(a => a.name == n and has(a.at("name_en", default: "")))
      let v = if en { if u != none { u.name_en } } else { n }
      if has(v) { [#if affiliations-names.len() > 1 { [#(i + 1). ] }#v] }
    }).filter(has).join(if en { [; ] } else { [；] })
  }
  let lead = 1.05pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 20mm, top: 28mm, bottom: 17mm), columns: 2, numbering: "1", number-align: bottom + center,
    header: context {
      set text(font: zh-serif, size: 9pt)
      let n = counter(page).get().first()
      if n == 1 or calc.even(n) {
        align(center, [精 细 化 工　#text(font: latin-serif)[FINE CHEMICALS]])
      } else {
        align(center, meta.title)
      }
      line(length: 100%, stroke: 0.5pt)
    },
  )
  set columns(gutter: 21.2pt)
  set text(font: zh-serif, size: 10pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 20pt, all: true), justify: true, leading: lead, spacing: lead)
  let centerline(t, size: 10pt, family: zh-serif, en: false, weight: "regular", below: 5pt) = if has(t) {
    block(width: 100%, below: below, {
      set text(font: family, size: size, lang: if en { "en" } else { "zh" }, weight: weight)
      set par(first-line-indent: 0pt, justify: false, leading: size * 0.25, spacing: size * 0.25)
      align(center, t)
    })
  }
  let abstractline(label, value, en: false, below: 2pt) = if has(value) {
    block(width: 100%, inset: (x: 8mm), below: below, {
      set text(font: if en { latin-serif } else { zh-serif }, size: 9pt, lang: if en { "en" } else { "zh" })
      set par(first-line-indent: 0pt, justify: true, leading: 1.4pt, spacing: 1.4pt)
      [#text(weight: "bold", label)#value]
    })
  }
  let front = {
    if has(f("section_name")) {
      align(left, block(fill: luma(230), inset: (x: 4pt, y: 2pt), text(font: zh-sans, size: 9pt, f("section_name"))))
    }
    if named and has(f("submission_id")) { align(right, text(size: 9pt)[稿件编号：#f("submission_id")]) }
    centerline(meta.title, size: 20pt, family: zh-strong, weight: "bold", below: 14pt)
    centerline(authorline(), size: 12pt, family: zh-kai, below: 8pt)
    let u = affiliationline()
    if has(u) { centerline([（#u）], size: 9pt, below: 12pt) }
    abstractline([摘要：], s("abstract"))
    if meta.keywords_list.len() > 0 { abstractline([关键词：], meta.keywords_list.join("；")) }
    let items = (
      if has(f("classification")) { [中图分类号：#f("classification")] },
      if has(f("document_code")) { [文献标识码：#f("document_code")] },
      if has(f("article_number")) { [文章编号：#f("article_number")] },
    ).filter(has)
    if items.len() > 0 { abstractline([], items.join([　]), below: 10pt) }
    if has(f("title_en")) or has(s("abstract-en")) {
      centerline(f("title_en"), size: 14pt, family: latin-serif, en: true, weight: "bold", below: 8pt)
      centerline(authorline(en: true), size: 10pt, family: latin-serif, en: true, below: 5pt)
      let v = affiliationline(en: true)
      if has(v) { centerline([(#v)], size: 9pt, family: latin-serif, en: true, below: 12pt) }
      abstractline([Abstract: ], s("abstract-en"), en: true)
      if meta.keywords_en_list.len() > 0 { abstractline([Key words: ], meta.keywords_en_list.join("; "), en: true) }
    }
  }
  let mails = authors.filter(a => has(a.at("email", default: ""))).map(a => [#a.name：#a.email]).join([；])
  let notes = (
    if named and has(f("received")) { [收稿日期：#f("received")] },
    if named and has(f("accepted")) { [定用日期：#f("accepted")] },
    if has(f("doi")) { [DOI：#f("doi")] },
    if named and has(f("funding")) { [基金项目：#f("funding")] },
    if named and has(f("first_author_bio")) { [作者简介：#f("first_author_bio")] },
    if named and has(f("correspondence")) { [联系人：#f("correspondence")] },
    if named and not has(f("correspondence")) and has(mails) { [E-mail：#mails] },
  ).filter(has)
  let footer = if notes.len() > 0 {
    block(width: 100%, {
      set text(font: zh-serif, size: 7.5pt)
      set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
      line(length: 30%, stroke: 0.5pt)
      notes.join(linebreak())
    })
  } else { [] }
  context {
    if oni-exceeds-page(front + footer, share: 0.86) {
      set page(columns: 1)
      if notes.len() > 0 { place(bottom, float: true, clearance: 6pt, footer) }
      front
    } else {
      place(top, scope: "parent", float: true, clearance: 8pt, front)
      if notes.len() > 0 { place(bottom, scope: "parent", float: true, clearance: 6pt, footer) }
    }
  }
  set heading(numbering: "1.1", supplement: [节])
  show heading: set par(first-line-indent: 0pt, justify: false, leading: lead, spacing: lead)
  show heading: set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 1): set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading.where(level: 1): set block(above: 5pt, below: 5pt, sticky: true)
  show heading.where(level: 2): set text(font: zh-strong, size: 10pt, weight: "bold")
  show heading.where(level: 3): set text(font: zh-kai, size: 10pt, weight: "regular")
  show heading.where(level: 4): set text(font: zh-kai, size: 10pt, weight: "regular")
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]), layout: p => {
    if p.above { p.captions }
    p.body
    if p.note != none and not p.above {
      block(width: 100%, above: 2pt, {
        set text(font: zh-serif, size: 8pt)
        set par(first-line-indent: 0pt, justify: false, leading: 2pt, spacing: 2pt)
        align(center, p.note)
      })
    }
    if not p.above { p.captions }
    if p.note != none and p.above {
      block(width: 100%, above: 2pt, {
        set text(font: zh-serif, size: 8pt)
        set par(first-line-indent: 0pt, justify: false, leading: 2pt, spacing: 2pt)
        align(left, p.note)
      })
    }
    p.footnotes
  })
  set figure(numbering: "1", gap: 3pt)
  show figure: set block(above: 6pt, below: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(size: 9pt, font: zh-serif, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: 2pt, spacing: 2pt)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: center + top, inset: (x: 3pt, y: 2pt))
  show table.cell: set text(size: 8pt, font: zh-serif)
  show table.cell: set par(first-line-indent: 0pt, justify: false, leading: 2pt, spacing: 2pt)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  {
    show heading.where(level: 1, numbering: "1.1"): h => context {
      let after = query(selector(heading).after(h.location(), inclusive: false))
      if h.body in ([引言], [前言]) and not (after.len() > 0 and after.first().level > 1) {
        counter(heading).update(0)
      } else { h }
    }
    s("body")
  }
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
  if has(s("appendix")) { render-appendix(s("appendix")) }
  if named and has(s("acknowledgements")) {
    heading(numbering: none)[致谢]
    s("acknowledgements")
  }
  if has(s("bibliography")) or has(s("bib_manual")) {
    block(width: 100%, above: 6pt, below: 3pt, sticky: true, text(font: zh-strong, weight: "bold", size: 10pt)[参考文献：])
    render-bib(s("bibliography"), size: 7.5pt, leading: 2pt, entry-spacing: 2pt, hanging-indent: 16pt)
  }
}
