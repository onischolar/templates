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
  // The published front matter is single-column; body and references are two-column.
  show: oni-academic-defaults
  let filled(x) = x not in (none, "", [], [ ])
  let val(k) = meta.at(k, default: "")
  let section(k) = slots.at(k, default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let affiliations = authors.map(a => a.at("affiliation_list", default: ())).flatten()
  let units = affiliations.map(a => a.name).filter(filled).dedup()
  let paper = (paper: "a4", margin: (x: 24mm, y: 23mm), numbering: "1", number-align: bottom + center)
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(..paper, columns: 2)
  set columns(gutter: 6mm)
  set text(font: zh-serif, size: 10.5pt, lang: "zh")
  set par(leading: 5pt, spacing: 5pt, justify: true, first-line-indent: (amount: 2em, all: true))
  let author(a, english: false) = {
    let roman = a.at("name_en", default: "")
    if english and filled(roman) {
      let parts = roman.split(" ").filter(w => w != "")
      if a.name.match(regex("[一-龥]")) != none and parts.len() > 0 {
        (upper(parts.first()), ..parts.slice(1)).join(" ")
      } else { roman }
    } else { a.name }
    let ids = a.at("affiliation_list", default: ()).map(u => u.name).filter(n => n in units).dedup()
    if units.len() > 1 and ids.len() > 0 {
      super(ids.map(x => str(units.position(u => u == x) + 1)).join(","))
    }
  }
  let addresses(english: false) = {
    let result = ()
    for (i, unit) in units.enumerate() {
      let translated = affiliations.find(a => a.name == unit and filled(a.at("name_en", default: "")))
      let content = if english { if translated == none { none } else { translated.name_en } } else { unit }
      if filled(content) {
        result.push(if units.len() > 1 { [#(i + 1). #content] } else { content })
      }
    }
    result.join(if english { "; " } else { linebreak() })
  }
  let front-line(c, font, size, weight: "regular", style: "normal", below: 6pt, sticky: false) = block(width: 100%, above: 0pt, below: below, sticky: sticky, {
    set text(font: font, size: size, weight: weight, style: style)
    set par(first-line-indent: 0pt, justify: false, leading: 5.5pt, spacing: 5.5pt)
    c
  })
  let marker(label, content, english: false, font: none) = {
    if filled(content) {
      block(width: 100%, above: 3pt, below: 4pt, {
        set text(font: if font != none { font } else if english { latin-serif } else { zh-kai }, size: 10.5pt)
        set par(first-line-indent: 0pt, leading: 5.5pt, spacing: 5.5pt, justify: true)
        [［#text(font: if english { latin-serif } else { zh-strong }, weight: "bold", label)］　#content]
      })
    }
  }
  let notes = ()
  let dates = ()
  for (key, label) in (("received_date", "收稿日期（Received）："), ("revised_date", "修改返回日期（Revised）："), ("accepted_date", "接受日期（Accepted）："), ("online_date", "网络预发表日期（Online）：")) {
    if filled(val(key)) { dates.push([#label#val(key)]) }
  }
  if dates.len() > 0 { notes.push(dates.join(h(1em))) }
  if not meta.is_blind {
    for (key, label) in (("funding", "基金项目（Funding）"), ("funding_en", "Funding"), ("author_bio", "第一作者（First author）"), ("corresponding_info", "通信作者（Corresponding author）"), ("contact_address", "通讯地址")) {
      if filled(val(key)) { notes.push([#strong(label)：#val(key)]) }
    }
  }
  let noted = notes.len() > 0
  set footnote(numbering: n => str(calc.max(1, n - if noted { 1 } else { 0 })))
  set footnote.entry(separator: line(length: 28%, stroke: 0.5pt), clearance: 8pt, indent: 0pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 8.5pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: true)
  let front() = {
    front-line(meta.title, zh-serif, 21pt, weight: "bold", below: 14pt, sticky: true)
    if authors.len() > 0 {
      front-line(authors.map(a => author(a)).join("，"), zh-kai, 12pt, sticky: true)
      let a = addresses()
      if filled(a) { front-line(a, zh-kai, 10pt, below: 13pt) }
    }
    marker("摘　要", section("abstract"))
    if meta.keywords_list.len() > 0 { marker("关键词", meta.keywords_list.join("；")) }
    let codes = ()
    if filled(val("clc")) { codes.push([［#strong[中图分类号]］　#val("clc")]) }
    if filled(val("document_code")) { codes.push([［#strong[文献标志码]］　#val("document_code")]) }
    if codes.len() > 0 { front-line(codes.join(h(2em)), zh-serif, 10pt, below: 9pt) }
    if filled(val("title_en")) {
      front-line(val("title_en"), latin-serif, 15pt, weight: "bold", sticky: true)
      if authors.len() > 0 {
        let signatures = authors.map(a => author(a, english: true)).join(", ")
        let address = addresses(english: true)
        front-line([#signatures#if filled(address) { [ (#emph(address))] }], latin-serif, 10.5pt, sticky: true)
        if filled(val("corresponding_en")) { front-line([Corresponding author: #val("corresponding_en")], latin-serif, 10.5pt, style: "italic", below: 6pt) }
      }
    }
    marker("Abstract", section("abstract-en"), english: true)
    if meta.keywords_en_list.len() > 0 { marker("Key words", meta.keywords_en_list.join("; "), english: true) }
    marker("缩略语", section("abbreviations"), font: zh-serif)
  }
  set heading(numbering: "1.1.1")
  show heading: set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show heading.where(level: 1): set text(size: 11.5pt)
  show heading.where(level: 2): set text(font: zh-serif, size: 10.5pt)
  show heading.where(level: 3): set text(font: zh-serif, size: 10.5pt, weight: "regular")
  show heading: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  show heading: set block(above: 6pt, below: 5pt, sticky: true)
  set figure(numbering: "1")
  show figure: set block(above: 6pt, below: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  set figure.caption(separator: h(0.8em))
  show figure.caption: set text(font: zh-serif, size: 9pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: 4.5pt, spacing: 4.5pt)
  show table.cell: set text(font: zh-serif, size: 8.5pt)
  show table.cell: set par(first-line-indent: 0pt, justify: false, leading: 4pt, spacing: 4pt)
  let captions(p, keep: false) = block(width: 100%, sticky: keep, align(left, p.captions))
  let caption-note(p) = if p.note != none {
    block(width: 100%, align(left, text(font: zh-serif, size: 8.5pt, p.note)))
  }
  show: oni-figures.with(translated: (image: [Figure], table: [Table]), layout: p => {
    if p.above {
      captions(p, keep: true)
      p.body
      caption-note(p)
    } else {
      p.body
      caption-note(p)
      captions(p)
    }
    p.footnotes
  })
  set math.equation(numbering: "(1)", number-align: end)
  let declaration(label, body, english: false) = if filled(body) {
    block(width: 100%, above: 8pt, below: 5pt, {
      set text(font: if english { latin-serif } else { zh-serif }, size: 9.5pt)
      set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
      [#strong(label)　#body]
    })
  }
  context {
    let front-height = measure(block(width: 162mm, front()), width: 162mm).height
    let note-height = if noted { measure(text(size: 8.5pt, notes.join(linebreak())), width: 78mm).height } else { 0pt }
    if front-height + note-height + 30pt > 221mm {
      set page(..paper, columns: 1)
      if noted { footnote(numbering: _ => [], notes.join(linebreak())) }
      front()
      set page(..paper, columns: 2)
    } else {
      place(top, scope: "parent", float: true, clearance: 10pt, block(width: 100%, front()))
      if noted { footnote(numbering: _ => [], notes.join(linebreak())) }
    }
    section("body")
    if filled(section("appendix")) {
      render-appendix(section("appendix"))
    }
    if not meta.is_blind {
      declaration("志谢", section("acknowledgements"))
      declaration("Acknowledgements", section("acknowledgements-en"), english: true)
      declaration("作者贡献", section("author-contributions"))
      declaration("Author Contributions", section("author-contributions-en"), english: true)
    }
    declaration("数据可用性", section("data-availability"))
    declaration("Data Availability", section("data-availability-en"), english: true)
    declaration("医学伦理", section("ethical-approval"))
    declaration("Ethical Approval", section("ethical-approval-en"), english: true)
    declaration("利益冲突", val("conflict_zh"))
    declaration("Conflict of Interests", val("conflict_en"), english: true)
    if filled(section("bibliography")) {
      heading(numbering: none)[参考文献（References）]
      set par(justify: false)
      render-bib(section("bibliography"), size: 8.5pt, leading: 4.5pt, entry-spacing: 4.5pt)
    }
  }
}
