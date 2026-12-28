#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let meta=if meta.is_blind{
    let result=meta
    for (field,anonymous) in (
      ("ethics","anonymous_ethics"),
      ("consent","anonymous_consent"),
    ){
      result.insert(field,meta.at(anonymous,default:""))
    }
    result
  }else{meta}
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
  show: oni-figures.with(translated: (image: [Figure], table: [Table]))
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let good(v) = v not in (none, "", [], [ ])
  let signed = not meta.is_blind
  let authors = if signed { meta.authors } else { () }
  let affiliations = authors.map(a => a.affiliation_list).flatten()
  let units = affiliations.map(u => u.name).filter(good).dedup()
  let byline(en: false) = authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a => {
    let ids = a.affiliation_list.map(u => u.name).filter(n => n in units).dedup().map(n => str(units.position(x => x == n) + 1))
    let name = if en and good(a.at("name_en", default: "")) { a.name_en } else { a.name }
    [#name#if units.len() > 1 and ids.len() > 0 { super(ids.join(",")) }#if a.at("corresponding", default: false) { super(text("*")) }]
  }).join(if en { ", " } else { [　] })
  let addresses(en: false) = units.enumerate().map(((i,u)) => {
    let x = affiliations.find(r => r.name == u and good(r.at("name_en", default: "")))
    [#if units.len() > 1 [#(i + 1). ]#if en and x != none { x.name_en } else { u }]
  }).join(linebreak())
  set document(title: meta.title, author: authors.map(a => a.name))
  let frame = (paper: "a4", margin: (x: 23mm, top: 29mm, bottom: 25mm), numbering: none,
    header: context {
      set text(font: zh-serif, size: 9pt)
      if counter(page).get().first() == 1 {
        grid(columns: (1fr, auto, 1fr), align: (left, center, right), [], [南京医科大学学报（自然科学版）#linebreak()#text(font: latin-serif)[Journal of Nanjing Medical University (Natural Sciences)]], counter(page).display("1"))
      } else if calc.odd(counter(page).get().first()) {
        grid(columns: (1fr, auto), align: (left, right),
          if authors.len() > 0 { [#authors.first().name 等：#meta.title] } else { meta.title },
          counter(page).display("1"))
      } else {
        grid(columns: (auto, 1fr), align: (left, center), counter(page).display("1"), [南京医科大学学报（自然科学版）])
      }
      line(length: 100%, stroke: .55pt)
    })
  set page(..frame, columns: 2)
  set columns(gutter: 6mm)
  set text(font: zh-serif, lang: "zh", size: 10.5pt, top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6pt, spacing: 6pt, justify: true)
  let row(c, size: 10.5pt, font: zh-serif, pos: left, weight: "regular", above: 0pt, below: 5.25pt, sticky: false) = block(width: 100%, above: above, below: below, sticky: sticky, {
    set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: pos == left)
    align(pos, c)
  })
  let front = {
    
    if good(m("section")) { row([·#m("section")·], font: zh-kai, size: 11pt, below: 8pt) }
    row(meta.title, size: 18pt, font: zh-strong, pos: left, below: 9pt, sticky: true)
    if authors.len() > 0 { row(byline(), size: 11pt, font: zh-serif, pos: left, below: 6pt, sticky: true) }
    if units.len() > 0 { row(addresses(), size: 9.5pt, font: zh-serif, pos: left, below: 8pt) }
    if good(s("abstract")) { row([#text(font: zh-strong)[［摘 要］]#s("abstract")], size: 9pt) }
    if meta.keywords_list.len() > 0 { row([#text(font: zh-strong)[［关键词］]#meta.keywords_list.join("；")], size: 9pt) }
    let ids = ()
    for (k, label) in (("classification", "中图分类号"), ("document_type", "文献标志码"), ("article_id", "文章编号")) {
      if good(m(k)) { ids.push([［#label］#m(k)]) }
    }
    if ids.len() > 0 { row(ids.join(h(1em)), size: 9pt) }
    if good(m("doi")) { row([doi：#m("doi")], size: 9pt) }
    if good(m("title_en")) or good(s("abstract-en")) or meta.keywords_en_list.len() > 0 or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {
      if good(m("title_en")) { row(m("title_en"), size: 13pt, font: latin-serif, weight: "bold", pos: left, above: 5pt, below: 9pt, sticky: true) }
      if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) { row(byline(en: true), size: 11pt, font: latin-serif, pos: left, below: 6pt, sticky: true) }
      if units.len() > 0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) { row(text(style:"italic",addresses(en:true)), size: 10pt, font: latin-serif, weight: "regular", pos: left, below: 8pt) }
      if good(s("abstract-en")) { row([*［Abstract］* #s("abstract-en")], size: 9pt, font: latin-serif) }
      if meta.keywords_en_list.len() > 0 { row([*［Key words］* #meta.keywords_en_list.join("; ")], size: 9pt, font: latin-serif) }
    }
  }
  let first-notes = {
    if signed {
      let notes = ()
      if good(m("funding")) { notes.push([［基金项目］#m("funding")]) }
      let contacts = authors.filter(a => a.at("corresponding", default: false) and good(a.at("email", default: "")))
      if contacts.len() == 0 { contacts = authors.filter(a => good(a.at("email", default: ""))) }
      let contact-lines = ()
      if good(m("corresponding_info")) { contact-lines.push(m("corresponding_info")) }
      if contacts.len() > 0 { contact-lines += contacts.map(a => [#a.name，E-mail：#a.email]) }
      if contact-lines.len() > 0 { notes.push([通信作者（Corresponding author）：#contact-lines.join("；")]) }
      if good(m("orcid")) { notes.push([ORCID：#m("orcid")]) }
      if notes.len() > 0 {
        row(line(length: 25%, stroke: .45pt), below: 4pt)
        for nt in notes { row(nt, size: 9pt, below: 3pt) }
      }
    }
  }
  let body = s("body")
  context {
    let front-height = measure(front, width: 160mm).height
    let note-height = measure(first-notes, width: 160mm).height
    if not good(body) {
      set page(..frame, columns: 1)
      front
      first-notes
    } else if front-height + note-height > 600pt {
      set page(..frame, columns: 1)
      if note-height > 0pt and note-height < 170pt {
        place(bottom, float: true, clearance: 7pt, first-notes)
        front
      } else {
        front
        first-notes
      }
    } else {
      place(top, scope: "parent", float: true, clearance: 8pt, front)
      if note-height > 0pt { place(bottom, scope: "parent", float: true, clearance: 7pt, first-notes) }
    }
  }
  let first = if body == none { none } else { body.at("children", default: (body,)).find(v => v.func() == heading and v.depth == 1) }
  let intro = first != none and first.body in ([引言], [前言], [绪论], [Introduction])
  set heading(numbering: (..ns) => {
    let n = ns.pos()
    if intro and n.len() == 1 and n.first() == 1 { [] }
    else { numbering("1.1.1", ..(if intro { (n.first() - 1,) + n.slice(1) } else { n })) }
  }, supplement: [节])
  show heading.where(level: 1): it => if intro and it.body == first.body { [] } else { it }
  show heading: set text(font: zh-serif, size: 10.5pt)
  show heading.where(level: 1): set text(font: zh-strong, size: 12pt)
  show heading.where(level: 2): set text(font: zh-strong)
  show heading.where(level: 3): set text(font: zh-serif)
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 6pt, below: 5.25pt, sticky: true)
  set figure(numbering: "1", gap: 6pt)
  show figure.where(kind: table): set figure(supplement: [表], gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  set figure.caption(separator: h(.5em))
  show figure.caption: set text(font: zh-serif, size: 9pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
  show figure.caption: set align(center)
  show figure: set block(above: 6pt, below: 6pt)
  set table(align: left + top)
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  body
  if good(s("appendix")) { render-appendix(s("appendix")) }
  if signed and good(s("acknowledgements")) { row([致谢：#s("acknowledgements")]) }
  for (k, label, en) in (("ethics", "伦理声明", false), ("consent", "知情同意", false), ("conflict", "利益冲突声明", false), ("conflict_en", "Conflict of Interests", true), ("contributions", "作者贡献声明", false), ("contributions_en", "Author's Contributions", true)) {
    if good(m(k)) and (signed or k not in ("contributions", "contributions_en", "conflict", "conflict_en")) {
      row(text(weight:"bold",label), font: if en {latin-serif} else {zh-serif}, size: 10pt, above: 4pt, below: 2pt, sticky: true)
      row(m(k), font: if en {latin-serif} else {zh-serif}, size: 10pt)
    }
  }
  if good(s("bibliography")) {
    row([［参考文献］], font: zh-strong, pos: left, above: 6pt, sticky: true)
    render-bib(s("bibliography"), size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt)
  }
  if signed {
    let dates = ()
    for (k, label) in (("received_date", "收稿"), ("revised_date", "修回"), ("accepted_date", "录用")) {
      if good(m(k)) { dates.push([#label：#m(k)]) }
    }
    if dates.len() > 0 { row([（#dates.join("；")）], size: 9pt, pos: right) }
  }
}
