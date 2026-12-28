#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let spread-label(label, width) = {
  let glyphs = label.clusters()
  if glyphs.len() < 2 {
    box(width: width, align(center, label))
  } else {
    box(width: width, glyphs.join(h(1fr)))
  }
}

#let title-measure(title, size, full) = {
  let glyphs = title.clusters()
  if glyphs.len() == 0 { return full }
  let han = glyphs.filter(glyph => glyph >= "一" and glyph <= "龿").len()
  if han * 2 < glyphs.len() { return full }
  let natural = glyphs.len() * size
  if natural <= full { return full }
  calc.min(full, natural / calc.ceil(natural / full) + size)
}

#let cover-row(label, value, size: 14pt, label-width: 5em, rule-width: 14em, rule-gap: 5pt) = {
  block(spacing: 0.85em)[
    #set text(size: size)
    #set par(first-line-indent: 0pt, justify: false)
    #text(font: zh-sans)[#spread-label(label, label-width)]
    #h(0.9em)
    #box(
      width: rule-width,
      baseline: rule-gap,
      stroke: (bottom: 0.7pt + luma(20)),
      inset: (bottom: rule-gap, x: 2pt),
      align(center, if value == "" { sym.zws } else { value })
    )
  ]
}

// A bare appendix still needs a semantic title. Its visible label is already the numbering.
#let oni-bare-app-cn = [附录#metadata("oni-bare-appendix")]
#let oni-bare-app-en = [Appendix#metadata("oni-bare-appendix")]
#let oni-is-bare-app(body) = body == oni-bare-app-cn or body == oni-bare-app-en
#let oni-app-visible(body) = if oni-is-bare-app(body) { [] } else { body }
#let oni-app-outline(it) = if it.element.func() == heading and oni-is-bare-app(it.element.body) {
  show link: set text(fill: black)
  link(it.element.location(), it.indented(it.prefix(), [#text(" ")#box(width:1fr,it.fill) #text("\u{2060}")#it.page()]))
} else { it }
#let oni-app-label(it, gap: 0pt) = { context numbering(it.numbering, ..counter(heading).at(it.location())); if gap > 0pt { v(gap) } }
#let oni-template(meta: (:), slots: (:)) = {
  let title = meta.at("title", default: "")
  let title-en = meta.at("title_en", default: "")
  let blind = meta.at("is_blind", default: false)
  let twoside = meta.at("twoside", default: false)
  let author = if blind { "" } else { meta.at("author", default: "") }
  let student-id = meta.at("student_id", default: "")
  let university = meta.at("university", default: "")
  let school = meta.at("school", default: "")
  let major = meta.at("major", default: "")
  let degree = meta.at("degree", default: "")
  let supervisor = meta.at("supervisor", default: "")
  let date = meta.at("date", default: "")
  let abstract = slots.at("abstract", default: meta.at("abstract", default: ""))
  let keywords = meta.at("keywords", default: "")
  let abstract-en = slots.at("abstract-en", default: meta.at("abstract_en", default: ""))
  let keywords-en = meta.at("keywords_en", default: "")
  let want-toc = meta.at("toc", default: true)

  let body-size = 12pt // 小四
  let small-size = 9pt // 小五: 图表题除外的辅文 — 页眉、页码、脚注
  let caption-size = 10.5pt // 五号: 图题、表题
  let h3-size = 12pt // 小四黑体
  let h2-size = 14pt // 四号黑体
  let h1-size = 16pt // 三号黑体
  let cover-school-size = 20pt // 小二黑体
  let cover-title-size = 22pt // 二号黑体
  let cover-field-size = 14pt // 四号

  let pitch = 20pt
  let leading = pitch - 0.8 * body-size

  set document(
    title: if title == "" { none } else { title },
    author: if author == "" { () } else { (author,) }
  )
  set text(
    font: zh-serif,
    size: body-size,
    lang: meta.at("lang_code", default: "zh"),
    top-edge: 0.8em,
    bottom-edge: 0pt,
    cjk-latin-spacing: auto
  )
  set par(justify: true, leading: leading, spacing: leading, first-line-indent: (amount: 2em, all: true))
  set list(indent: 2em, body-indent: 0.5em)
  set enum(indent: 2em, body-indent: 0.5em)
  let entry-spacing = leading + 0.6 * body-size
  show heading: set text(font: zh-sans, weight: "regular")
  show heading: set par(first-line-indent: 0pt, justify: false, leading: 0.45em)
  show heading: set text(hyphenate: true)
  show heading.where(level: 2): set text(size: h2-size)
  show heading.where(level: 3): set text(size: h3-size)
  show heading.where(level: 2): set block(above: 0.9 * pitch, below: 0.4 * pitch)
  show heading.where(level: 3): set block(above: 0.7 * pitch, below: 0.3 * pitch)

  show link: set text(fill: rgb("#1a4fa0"))
  show raw: set text(font: mono-stack, size: 0.88 * body-size)
  show raw.where(block: true): set par(justify: false, leading: 0.5em)
  show raw.where(block: true): set block(spacing: pitch)
  show raw.where(block: true): oni-raw-block

  show emph: set text(font: zh-kai)
  show strong: set text(font: zh-strong)

  show quote.where(block: true): it => block(width: 100%, inset: (x: 2em), spacing: pitch)[
    #set text(font: zh-kai)
    #it.body
    #if it.attribution != none [
      #v(0.3 * pitch)
      #align(right)[#text(size: caption-size)[—— #it.attribution]]
    ]
  ]

  show figure.where(kind: table): set figure.caption(position: top)
  show figure: set block(spacing: pitch)
  set figure(gap: 0.5 * pitch)
  show figure.caption: set text(font: zh-sans, size: caption-size)
  show figure.caption: set par(leading: 0.45em)

  show math.equation.where(block: true): set block(spacing: pitch)

  set table(
    stroke: (x, y) => (
      top: if y == 0 { 0.9pt + luma(20) },
      bottom: if y == 0 { 0.5pt + luma(20) },
      left: 0pt,
      right: 0pt
    ),
    inset: (x: 0.7em, y: 0.42em),
    align: (x, y) => if x == 0 { left + horizon } else { center + horizon }
  )
  show table: it => align(center, block(stroke: (bottom: 0.9pt + luma(20)), inset: (bottom: 0pt), it))
  show table: set text(size: caption-size)

  set footnote.entry(
    separator: line(length: 33%, stroke: 0.5pt + luma(120)),
    clearance: 0.9 * pitch,
    gap: 0.4 * pitch,
    indent: 1.2em
  )
  show footnote.entry: set text(size: small-size)
  show footnote.entry: set par(leading: 0.4em, first-line-indent: 0pt)

  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): set text(font: zh-sans, size: h1-size, weight: "regular")
  show heading.where(level: 1): set block(above: 0.6 * pitch, below: 1.4 * pitch)
  show outline.entry.where(level: 1): set text(font: zh-sans)
  show outline.entry: oni-app-outline

  let cover-margin = 32mm
  let cover-measure = 210mm - 2 * cover-margin
  set page(paper: "a4")
  if not blind and meta.at("cover_pdf", default: "") != "" {
    oni-embed-pdf-pages(meta.cover_pdf, pages: range(1,calc.max(1,calc.floor(meta.at("cover_pages", default: 1)))+1))
  } else {
    page(margin: (x: cover-margin, top: 3cm, bottom: 3cm), numbering: none, header: none, footer: none)[
      #set par(first-line-indent: 0pt, justify: false, leading: 0.55em, linebreaks: "optimized")
      #set text(hyphenate: true)
      #set align(center)
      #if not blind and university != "" [
        #text(font: zh-sans, size: cover-school-size)[#university]
        #v(0.7em)
      ]
      #text(font: zh-sans, size: h1-size)[#if degree == "" { "学位论文" } else { degree + "学位论文" }]
      #v(1.2fr)
      #if title != "" [
        #block(width: title-measure(title, cover-title-size, cover-measure))[
          #text(font: zh-sans, size: cover-title-size)[#title]
        ]
      ]
      #if title-en != "" [
        #v(1em)
        #block(width: title-measure(title-en, cover-field-size, cover-measure))[
          #text(size: cover-field-size, lang: "en")[#title-en]
        ]
      ]
      #v(1.3fr)
      #if not blind [
        #cover-row("学　院", school, size: cover-field-size)
        #cover-row("专　业", major, size: cover-field-size)
        #cover-row("姓　名", author, size: cover-field-size)
        #cover-row("学　号", student-id, size: cover-field-size)
        #cover-row("指导教师", supervisor, size: cover-field-size)
      ]
      #v(1.5fr)
      #text(size: cover-field-size)[#if date == "" { sym.zws } else { date }]
    ]
  }
  if not blind and meta.at("statement_pdf", default: "") != "" {
    oni-embed-pdf-pages(meta.statement_pdf, pages: range(1,calc.max(1,calc.floor(meta.at("statement_pages", default: 1)))+1))
  }

  let blank-page(p)=twoside and query(<gb-thesis-tail>).any(q=>q.location().page()==p - 1) and query(<gb-thesis-start>).any(q=>q.location().page()==p + 1) and not query(<gb-thesis-start>).any(q=>q.location().page()==p)
  set page(
    paper: "a4",
    margin: if twoside {
      (inside: 3cm, outside: 2.5cm, top: 3cm, bottom: 2.7cm)
    } else { (left: 3cm, right: 2.5cm, top: 3cm, bottom: 2.7cm) },
    numbering: "I",
    number-align: center,
    header: none,
    footer: context {
      if blank-page(here().page()) {return}
      set align(center)
      set text(font: zh-serif, size: small-size)
      counter(page).display()
    }
  )
  counter(page).update(1)

  let summary-page(heading-text, body-text, keyword-label, keyword-text) = {
    heading(level: 1, numbering: none, outlined: true, heading-text)
    block(width: 100%)[
      #set par(first-line-indent: (amount: 2em, all: true), justify: true)
      #body-text
    ]
    if keyword-text != "" {
      v(0.8 * pitch)
      block(width: 100%)[
        #set par(first-line-indent: (amount: 2em, all: true), justify: true)
        #text(font: zh-sans)[#keyword-label]#keyword-text
      ]
    }
  }

  if abstract != "" {
    summary-page([摘　要], abstract, "关键词：", keywords)
    pagebreak(weak: true)
  }
  if abstract-en != "" {
    summary-page([Abstract], abstract-en, "Keywords: ", keywords-en)
    pagebreak(weak: true)
  }
  if want-toc {
    block(width: 100%)[
      #set par(first-line-indent: 0pt, justify: false, leading: leading, spacing: leading)
      #align(center)[#text(font: zh-sans, size: h1-size)[目　录]]
      #v(1.4 * pitch)
      #outline(title: none, depth: 3)
    ]
    pagebreak(weak: true)
  }

  for list in ((option: "list_of_figures", kind: image, title: [插图目录]), (option: "list_of_tables", kind: table, title: [表格目录])) {
    if meta.at(list.option, default: false) {
      outline(title: list.title, target: figure.where(kind: list.kind))
      pagebreak(weak: true)
    }
  }
  let chapter-break() = {
    if twoside {
      [#metadata(none)<gb-thesis-tail>]
      pagebreak(weak:true,to:"odd")
      [#metadata(none)<gb-thesis-start>]
    } else { pagebreak(weak:true) }
  }
  chapter-break()
  counter(heading).update(0)
  set page(numbering: "1", header: context {
    let p = here().page()
    if blank-page(p) {return}
    let chapters = query(heading.where(level: 1, outlined: true)).filter(h => h.location().page() <= p)
    if chapters.len() > 0 { align(center, text(size: small-size, oni-app-visible(chapters.last().body))) }
  })
  counter(page).update(1)
  oni-chapter-numbering(chapter-break: chapter-break, slots.at("body", default: []))
  let section(title, content) = {
    chapter-break()
    heading(numbering: none, title)
    content
  }
  if slots.at("bibliography", default: none) != none {
    section([参考文献], render-bib(slots.bibliography, size: 10.5pt, entry-spacing: entry-spacing))
  }
  if "appendix" in slots {
    chapter-break()
    show heading.where(level:1):set heading(numbering:n=>[附录 #numbering("A",n)])
    show heading.where(level:1):it=>if oni-is-bare-app(it.body){oni-app-label(it,gap:17.6pt)}else{it}
    let ap = slots.appendix
    let seq = if ap.func() == [].func() { ap.children } else { (ap,) }
    let first = seq.position(x => x.func() == heading and x.at("depth", default: 1) == 1 and x.at("outlined", default:true))
    if first == none {
      oni-chapter-numbering(appendix:true, chapter-break:chapter-break, heading(depth:1,oni-bare-app-cn) + ap)
    } else {
      let prefix = seq.slice(0,first)
      if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
      oni-chapter-numbering(appendix:true, chapter-break:chapter-break, seq.at(first) + prefix.join() + seq.slice(first+1).join())
    }
  }
  if not blind and "acknowledgements" in slots { section([致谢], slots.acknowledgements) }
  if not blind and "publications" in slots { section([攻读学位期间的研究成果], slots.publications) }
}
