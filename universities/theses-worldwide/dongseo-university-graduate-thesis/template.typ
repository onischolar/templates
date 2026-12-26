#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align: left)
  let g(k, d: "") = {
    let v = meta.at(k, default: d)
    if v == none or v == "" { d } else { v }
  }
  let s(k) = slots.at(k, default: [])
  let phd = g("degree_type", d: "masters") == "doctorate"
  let degree = if phd { "박사" } else { "석사" }
  let en = g("body_language", d: "ko") == "en"
  let sci = g("discipline", d: "science") == "science"
  let fs = if g("body_size", d: "11") == "10" { 10pt } else { 11pt }
  let lead = fs * .8
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let author = if names.len() > 0 { names.first() } else { "" }
  let cover-author = if named { g("author_ko", d: author) } else { "" }
  let advisor = if named { g("advisor") } else { "" }
  let author-en = if named { g("author_en", d: if en { author } else { "" }) } else { "" }
  let advisor-en = if named { g("advisor_en") } else { "" }
  let members = if named { g("committee").split("\n").filter(x => x != "") } else { () }
  let date = g("graduation")
  let title-ko = if en { g("title_ko", d: meta.title) } else { meta.title }
  let title-en = if en { meta.title } else { g("title_en") }
  let center-line(x, size: 15pt, weight: "regular") = block(width: 100%, {
    set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
    set text(size: size, weight: weight)
    align(center, x)
  })
  let next() = pagebreak(weak: true)
  let titles() = {
    center-line(title-ko, size: 19pt)
    if g("subtitle") != "" {
      v(3mm)
      center-line(g("subtitle"), size: 13pt)
    }
    if title-en != "" {
      v(10mm)
      center-line(title-en, size: 13pt)
    }
  }
  let school-info() = {
    center-line([동서대학교 대학원])
    if g("department") != "" {
      v(8mm)
      center-line(g("department"))
    }
    if cover-author != "" {
      v(8mm)
      center-line(cover-author)
    }
  }

  set document(title: meta.title, author: names)
  set page(width: 182mm, height: 257mm, margin: (top: 40mm, bottom: 40mm, x: 20mm), numbering: none, header: none, footer: none)
  set text(font: if en { ("Times New Roman",) + latin-serif } else { ("신명조",) + latin-serif }, lang: "ko", region: "KR", fill: black, size: fs, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 1em, all: true), leading: lead, spacing: lead, justify: true)
  let cover() = {
    set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
    center-line([#degree 학위논문], size: 13pt)
    v(15mm)
    titles()
    v(1fr)
    center-line(date)
    v(8mm)
    school-info()
  }
  cover()
  pagebreak()
  // Current 2026 instructions require one blank leaf after the cover.
  pagebreak()
  cover()
  next()
  v(10mm)
  titles()
  v(15mm)
  if advisor != "" { center-line([지도교수 #advisor], size: 14pt) }
  v(15mm)
  center-line([이 논문을 #g("degree_field") #degree 학위논문으로 제출함], size: 14pt)
  v(1fr)
  center-line(date)
  v(15mm)
  school-info()
  next()
  center-line([#cover-author 의 #g("degree_field") #degree 학위논문을 인준함], size: 19pt)
  v(25mm)
  align(center, block(width: 100%, {
    set text(size: 15pt)
    set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
    let n = if phd { 5 } else { 3 }
    for i in range(n) {
      grid(columns: (40mm, 1fr, 10mm), align: left + horizon, column-gutter: 4mm,
        if i == 0 { [심 사 위 원 장] } else { [심 사 위 원] },
        box(width: 100%, inset: (bottom: 4pt), stroke: (bottom: .5pt), align(left, if i < members.len() { members.at(i) } else if i == 1 { advisor } else { [] })),
        [(인)],
      )
      if i < n - 1 { v(11mm) }
    }
  }))
  v(1fr)
  center-line(date)
  v(15mm)
  center-line([동서대학교 대학원])
  next()

  set page(margin: 30mm, numbering: "i", footer: context align(center, move(dy: -5mm, [#text("-") #counter(page).display("i") #text("-")])), footer-descent: 15mm)
  counter(page).update(1)
  set text(lang: if en { "en" } else { "ko" }, region: if en { "US" } else { "KR" })
  set heading(numbering: none)
  show heading: set text(size: 14pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: fs + lead, below: lead, sticky: true)
  show heading.where(level: 1): it => block(width: 100%, align(center, it))
  show heading.where(level: 2): set text(size: 14pt)
  show heading.where(level: 3): set text(size: 12pt)
  show heading.where(level: 4): set text(size: 12pt)
  show heading.where(level: 5): set text(size: 11pt)
  show heading.where(level: 6): set text(size: 11pt)
  set table(align: left + top)
  set figure(numbering: "1", gap: 7pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure(supplement: if en { [Table] } else { [표] })
  show figure.where(kind: image): set figure(supplement: if en { [Figure] } else { [그림] })
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show: oni-figures.with(
    translated: if en { none } else { (image: [Fig.], table: [Table]) },
    layout: p => {
      if p.above {
        block(width: 100%, sticky: true, below: 7pt, align(left, p.captions))
      }
      p.body
      if not p.above {
        block(width: 100%, above: 7pt, align(center, p.captions))
      }
      if p.note != none { p.note }
      p.footnotes
    },
  )
  show figure.caption: set text(size: fs)
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  set math.equation(numbering: "(1)", supplement: if en { [Equation] } else { [식] })
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt)
  show link: set text(fill: black)
  let h(t, list: true) = heading(level: 1, numbering: none, outlined: list, t)
  let part(t, body) = {
    next()
    h(t)
    body
  }
  let tab-target = figure.where(kind: table)
  let img-target = figure.where(kind: image)
  h(if en { [Table of Contents] } else { [목 차] }, list: false)
  v(10mm)
  outline(title: none, indent: 1em)
  context {
    if query(tab-target).len() > 0 {
      next()
      h(if en { [List of Tables] } else { [표 목 차] })
      v(10mm)
      outline(title: none, target: tab-target)
    }
    if query(img-target).len() > 0 {
      next()
      h(if en { [List of Figures] } else { [그 림 목 차] })
      v(10mm)
      outline(title: none, target: img-target)
    }
  }
  if s("symbols") != [] { part(if en { [Symbols and Terms] } else { [용어 및 기호 설명] }, s("symbols")) }
  if s("abstract") != [] {
    next()
    set text(lang: "ko", region: "KR")
    h([국 문 요 약])
    v(20mm)
    center-line(title-ko, size: 14pt)
    v(15mm)
    s("abstract")
    if meta.keywords != "" {
      v(10mm)
      [주제어: #meta.keywords]
    }
  }
  next()
  set page(numbering: "1", footer: context align(center, move(dy: -5mm, [#text("-") #counter(page).display("1") #text("-")])))
  counter(page).update(1)
  let humanities(..nums) = {
    let a = nums.pos()
    numbering(if a.len() == 1 { "I." } else if a.len() == 2 { "1." } else if a.len() == 3 { "1)" } else if a.len() == 4 { "(1)" } else { "①" }, a.last(default: 1))
  }
  {
    set heading(numbering: if sci { "1.1." } else { humanities }, supplement: if en { [Section] } else { [절] })
    show heading.where(level: 1): set text(size: 17pt)
    show heading.where(level: 1): it => {
      next()
      block(width: 100%, above: fs + lead, below: fs + lead, sticky: true, align(center, it))
    }
    slots.body
  }
  if slots.bibliography not in (none, [], [ ]) {
    part(if en { [References] } else { [참 고 문 헌] }, render-bib(slots.bibliography, hanging-indent: 1em))
  }
  if s("appendix") != [] {
    part(if en { [Appendix] } else { [부 록] }, {
      set heading(numbering: "A.1", supplement: if en { [Appendix] } else { [부록] })
      counter(heading).update(0)
      s("appendix")
    })
  }
  if s("abstract-en") != [] {
    next()
    set text(font: ("Times New Roman",) + latin-serif, lang: "en", region: "US")
    h([ABSTRACT])
    v(20mm)
    center-line(title-en, size: 14pt)
    v(15mm)
    if author-en != "" { center-line([by #author-en], size: 11pt) }
    v(8mm)
    if g("department_en") != "" { center-line(g("department_en"), size: 11pt) }
    center-line([Graduate School], size: 11pt)
    center-line([Dongseo University], size: 11pt)
    if advisor-en != "" {
      v(8mm)
      center-line([Advisor: #advisor-en], size: 11pt)
    }
    v(15mm)
    s("abstract-en")
    if g("keywords_en") != "" {
      v(10mm)
      [Keywords: #g("keywords_en")]
    }
  }
  if named and s("acknowledgements") != [] { part(if en { [Acknowledgements] } else { [감사의 글] }, s("acknowledgements")) }
}
