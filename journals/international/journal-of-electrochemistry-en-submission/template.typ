#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let oni-export-notice(en,zh,tw) = {
    let lang=meta.at("lang",default:"en-US")
    let code=meta.at("lang_code",default:"en")
    text(style:"italic", if lang in ("zh-TW","zh-HK","zh-Hant"){tw}else if code=="zh"{zh}else{en})
  }
  show: oni-academic-defaults
  show: oni-figures.with(layout: p => {
    let captions = block(width: 100%, sticky: p.above,
      above: if p.above { 0pt } else { 4pt },
      below: if p.above { 4pt } else { 0pt }, {
        set text(font: latin-serif, size: 10pt, top-edge: 10pt)
        set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: true)
        align(left, p.captions)
      })
    if p.above { p.words; captions; align(center, p.body) }
    else { align(center, p.body); captions }
    if p.note != none {
      block(width: 100%, above: 2pt, align(left, text(size: 10pt, p.note)))
    }
    p.footnotes
  })
  let has(v) = v not in (none, "", [], [ ], ())
  let f(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let article-type = meta.at("article_type", default: "article")
  let authors = if meta.is_blind { () } else { meta.authors }
  let name(a) = if has(a.at("name_en", default: "")) { a.name_en } else { a.name }
  let raw = authors.map(a => a.affiliation_list).flatten().filter(u => has(u.name))
  let units = raw.dedup(key: u => u.name)
  let unit-name(u) = if has(u.at("name_en", default: "")) { u.name_en } else { u.name }
  let idx(u) = numbering("a", units.position(x => x.name == u.name) + 1)
  let ids(a) = a.affiliation_list.filter(u => has(u.name)).map(idx).dedup()
  let corr(a) = a.at("corresponding", default: false)
  let contact = authors.filter(corr).map(a => a.at("email", default: "")).filter(has).dedup()
  set document(title: meta.title, author: authors.map(name))
  set page(paper: "a4", margin: (x: 31.8mm, y: 25.4mm), numbering: "1", number-align: center + bottom)
  set text(font: latin-serif, size: 10pt, lang: "en", top-edge: 10pt, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, leading: 2pt, spacing: 6pt, justify: true)
  let row(c, size: 10pt, bold: false, font: latin-serif, a: left, gap: 4pt, sticky: false, justify: false) = if has(c) {
    block(width: 100%, above: gap, below: gap, sticky: sticky, {
      set text(font: font, size: size, weight: if bold { "bold" } else { "regular" }, top-edge: size)
      set par(first-line-indent: 0pt, leading: 2pt, spacing: 4pt, justify: justify)
      align(a, c)
    })
  }
  if has(s("body")) or has(s("abstract")) or authors.len() > 0 {
    row(upper(article-type), size: 11pt, gap: 2pt, sticky: true)
  }
  row(meta.title, size: 16pt, bold: true, sticky: true, gap: 4pt)
  if authors.len() > 0 {
    let names = authors.map(a => [#name(a)#if ids(a).len() > 0 or corr(a) { super((ids(a) + if corr(a) { ("*",) } else { () }).join(",")) }])
    row(names.join(", "), size: 11pt, sticky: true)
  }
  if article-type == "review" and has(s("frontispiece")) {
    set figure(numbering: none)
    s("frontispiece")
    pagebreak(weak: true)
  }
  if not meta.is_blind and has(f("dedication")) { row(f("dedication"), bold: true) }
  if units.len() > 0 {
    line(length: 100%, stroke: .5pt)
    for u in units {
      row([#idx(u) #h(1em)#unit-name(u)], gap: 2pt)
    }
  }
  if not meta.is_blind {
    let email = (contact.join("; "), f("correspondence")).filter(has).dedup().join("; ")
    if has(email) { row([E-mail: #email], gap: 2pt) }
    if has(f("equal_contribution")) { row(f("equal_contribution"), gap: 2pt) }
  }
  if has(f("supporting_info")) { row([Supporting information is provided with this manuscript.], gap: 2pt) }
  if has(s("abstract")) { row([#strong[Abstract: ]#s("abstract")], gap: 5pt, justify: true) }
  if meta.keywords_list.len() > 0 { row([#strong[Keywords: ]#meta.keywords_list.join("; ")], gap: 5pt) }
  set heading(numbering: if article-type in ("review", "perspective") { "1.1." } else { none })
  show heading: set text(font: latin-serif, weight: "bold", size: 11pt)
  show heading.where(level: 2): set text(size: 10pt, weight: "bold")
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)): set text(size: 10pt, weight: "regular")
  show heading: set par(first-line-indent: 0pt, leading: 2pt, spacing: 6pt, justify: false)
  show heading: set block(above: 8pt, below: 4pt, sticky: true)
  set figure(numbering: "1", gap: 4pt)
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.where(kind: table): set figure(supplement: [Table])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [. ])
  show figure: set block(above: 6pt, below: 6pt)
  set table(align: left + top)
  show table.cell: set text(font: latin-serif, size: 10pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [Eq.], number-align: right)
  s("body")
  if has(s("appendix")) { heading(numbering: none)[Appendix]; s("appendix") }
  let declarations = (
    ("Supporting Information", f("supporting_info")),
    ("Acknowledgements", if meta.is_blind { none } else { (s("acknowledgements"), f("funding")).filter(has).join(linebreak()) }),
    ("Conflicts of Interest", f("conflict")),
    ("Data Availability", f("data_availability")),
    ("Author Contributions", if meta.is_blind { none } else { f("author_contributions") }),
    ("Ethics Approval", f("ethics")),
    ("Consent to Participate", f("consent_participate")),
    ("Consent to Publish", f("consent_publish")),
  ).filter(pair => has(pair.last()))
  if declarations.len() > 0 {
    heading(numbering: none)[Statements & Declarations]
    for (label, content) in declarations {
      row(label, size: 11pt, bold: true, sticky: true)
      row(content, gap: 1pt, justify: true)
    }
  }
  if has(s("bib_manual")) or has(s("bibliography")) {
    heading(numbering: none)[References]
    render-bib(s("bibliography"), size: 10pt, leading: 2pt, hanging-indent: 1.5em)
  }
  if has(s("graphical-abstract")) {
    pagebreak(weak: true)
    heading(numbering: none)[Entry for the Table of Contents]
    set figure(numbering: none)
    s("graphical-abstract")
  }
  if (f("title_zh"), s("abstract-zh"), f("keywords_zh")).any(has) or (not meta.is_blind and (f("authors_zh"),f("affiliations_zh")).any(has)) {
    pagebreak(weak: true)
    set text(font: zh-serif, lang: "zh")
    row(f("title_zh"), font: zh-strong, size: 16pt, bold: true, sticky: true)
    if not meta.is_blind {
      row(f("authors_zh"), font: zh-serif, size: 10pt)
      row(f("affiliations_zh"), font: zh-serif, size: 10pt)
    }
    if has(s("abstract-zh")) { row([#strong[摘要：]#s("abstract-zh")], font: zh-serif, justify: true) }
    if has(f("keywords_zh")) { row([#strong[关键词：]#f("keywords_zh")], font: zh-serif) }
  }
  if article-type!="review" and has(s("frontispiece")) {block(width:100%,oni-export-notice("Frontispiece is a Review article component. Select “Review” to export it.","卷首图用于综述稿，请选择“综述”导出。","卷首圖用於綜述稿，請選擇「綜述」匯出。"))}
}
