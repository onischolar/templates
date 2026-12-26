#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, d: "") = {
    let v = meta.at(k, default: d)
    if v == none or v == "" { d } else { v }
  }
  let s(k) = slots.at(k, default: [])
  let named = not meta.is_blind
  let phd = g("degree_type", d: "masters") == "doctorate"
  let degree = if phd { "박사" } else { "석사" }
  let degree-en = if phd { "Doctoral Degree" } else { "Master’s Degree" }
  let en = g("body_language", d: "ko") == "en"
  let lead = if g("line_spacing", d: "word") == "hwp" { 11pt } else { 1.65pt }
  let roman = g("heading_style", d: "chapter") == "roman"
  let authors = if named { meta.authors.map(a => a.name) } else { () }
  let author = if authors.len() > 0 { authors.first() } else { "" }
  let author-ko = if named { g("author_ko", d: author) } else { "" }
  let author-en = if named { g("author_en", d: if en { author } else { "" }) } else { "" }
  let advisor = if named { g("advisor") } else { "" }
  let advisor-en = if named { g("advisor_en") } else { "" }
  let member-list = if named { g("committee").split("\n").filter(x => x != "") } else { () }
  let member-en = if named { g("committee_en").split("\n").filter(x => x != "") } else { () }
  let n-members = if phd { 5 } else { 3 }
  let title-ko = if en { g("title_ko", d: meta.title) } else { meta.title }
  let title-en = if en { meta.title } else { g("title_en") }
  let c(body, size: 14pt, weight: "regular") = block(width: 100%, {
    set text(size: size, weight: weight)
    set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
    align(center, body)
  })
  let next() = pagebreak(weak: true)
  let page-label = if en { "en" } else { "ko" }

  set document(title: meta.title, author: authors)
  set page(paper: "a4", margin: (top: 53mm, bottom: 38mm, x: 30mm), numbering: none, header: none, footer: none)
  set text(font: ("HCR Batang",) + latin-serif, lang: "ko", region: "KR", fill: black, size: 11pt, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 1em, all: true), leading: lead, spacing: lead, justify: true)

  let cover() = {
    set par(first-line-indent: 0pt, leading: 1.65pt, spacing: 1.65pt)
    v(7mm)
    c([#g("degree_field") #degree 학위논문])
    v(35mm)
    c(title-ko, size: 22pt)
    if g("subtitle") != "" {
      v(4mm)
      c([– #g("subtitle") –], size: 16pt)
    }
    if title-en != "" {
      v(4mm)
      c(title-en, size: 16pt)
    }
    v(1fr)
    if author-ko != "" or author-en != "" {
      c([#author-ko#if author-en != "" { [ (#author-en)] }], size: 16pt)
      v(4mm)
    }
    if g("department") != "" or g("department_en") != "" {
      c([#g("department")#if g("department_en") != "" { [ (#g("department_en"))] }])
    }
    if g("major") != "" {
      c([#g("major")#if g("major_en") != "" { [ (#g("major_en"))] }])
    }
    v(5mm)
    c([한림대학교 대학원], size: 16pt)
    c([(Graduate School, Hallym University)], size: 16pt)
    v(23mm)
  }
  cover()
  pagebreak()
  // The school explicitly requires a blank leaf after the external cover.
  pagebreak()
  cover()
  next()
  if advisor != "" { c([#advisor 교수지도]) }
  c([#g("degree_field") #degree 학위논문])
  v(12mm)
  c([#author-ko 의 #degree 학위논문을 합격으로 판정함], size: 16pt)
  v(10mm)
  if g("approval_date") != "" { c(g("approval_date")) }
  v(12mm)
  align(center, block(width: 90%, {
    set text(size: 14pt)
    set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
    for i in range(n-members) {
      grid(columns: (40mm, 1fr, 18mm), column-gutter: 2mm, align: left + horizon,
        if i == 0 { [심사위원장] } else { [심사위원] },
        if i < member-list.len() { member-list.at(i) } else { [] },
        box(width: 100%, stroke: (bottom: .5pt), inset: (bottom: 4pt), []),
      )
      if i < n-members - 1 { v(12mm) }
    }
  }))
  next()
  if g("medical_approval", d: "no") == "yes" {
    set text(lang: "en", region: "US")
    c(title-en, size: 14pt)
    v(8mm)
    [The undersigned certify that they have read, and recommended to the Graduate School for acceptance, a thesis entitled “#title-en” submitted by #author-en in partial fulfillment of the requirements for the degree of #degree-en in #g("department_en").]
    v(9mm)
    for i in range(n-members) {
      align(right, block(width: 80%, {
        box(width: 100%, stroke: (bottom: .5pt), inset: (bottom: 5pt), [])
        if i < member-en.len() { member-en.at(i) }
      }))
      if i < n-members - 1 { v(8mm) }
    }
    v(1fr)
    c(g("graduation_en"))
    next()
  }

  set text(lang: page-label, region: if en { "US" } else { "KR" })
  set heading(numbering: none)
  show heading: set text(size: 16pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 12pt + lead, below: 12pt + lead, sticky: true)
  show heading.where(level: 1): it => block(width: 100%, align(center, it))
  show heading.where(level: 2): set text(size: 14pt)
  show heading.where(level: 3): set text(size: 11pt)
  show heading.where(level: 4): set text(size: 11pt, weight: "regular")
  show heading.where(level: 5): set text(size: 11pt, weight: "regular")
  show heading.where(level: 6): set text(size: 11pt, weight: "regular")
  set table(align: left + top)
  show figure.where(kind: table): set figure(supplement: if en { [Table] } else { [표] })
  show figure.where(kind: image): set figure(supplement: if en { [Figure] } else { [그림] })
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  set figure(gap: 7pt)
  show figure.caption: set text(size: 11pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt)
  show link: set text(fill: black)
  let table-kind = figure.where(kind: table)
  let image-kind = figure.where(kind: image)
  let reset-figs() = {
    counter(table-kind).update(0)
    counter(image-kind).update(0)
    counter(math.equation).update(0)
  }
  let head(body, listed: true) = heading(level: 1, numbering: none, outlined: listed, body)
  let part(t, x, listed: true) = {
    next()
    head(t, listed: listed)
    x
  }

  if named and s("acknowledgements") != [] {
    part(if en { [Acknowledgements] } else { [감사의 글] }, s("acknowledgements"), listed: false)
    next()
  }
  set page(numbering: "i", footer: context align(center, counter(page).display("i")), footer-descent: 20mm)
  counter(page).update(1)
  head(if en { [Table of Contents] } else { [목차] }, listed: false)
  outline(title: none, indent: 1em)
  context {
    if query(table-kind).len() > 0 {
      next()
      head(if en { [List of Tables] } else { [표목차] }, listed: false)
      outline(title: none, target: table-kind)
    }
    if query(image-kind).len() > 0 {
      next()
      head(if en { [List of Figures] } else { [그림목차] }, listed: false)
      outline(title: none, target: image-kind)
    }
  }
  let abs(english, body, kws) = {
    if body != [] {
      next()
      set text(lang: if english { "en" } else { "ko" }, region: if english { "US" } else { "KR" })
      c(if english { title-en } else { title-ko }, size: 16pt, weight: "bold")
      v(8mm)
      block(width: 100%, {
        set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
        if g("graduation") != "" or g("graduation_en") != "" { text(size: 10pt, if english { g("graduation_en", d: g("graduation")) } else { g("graduation") }) }
        linebreak()
        text(size: 10pt, if english { degree-en } else { degree + "학위논문" })
        linebreak()
        if english { author-en } else { author-ko }
        linebreak()
        if english { g("department_en") } else { g("department") }
        if (if english { advisor-en } else { advisor }) != "" {
          linebreak()
          if english { [Advisor Prof. #advisor-en] } else { [지도교수: #advisor] }
        }
      })
      v(2 * (11pt + lead))
      body
      if kws != "" {
        v(12pt)
        block(width: 100%, [#strong(if english { [Keywords:] } else { [주제어:] }) #kws])
      }
    }
  }
  abs(en, if en { s("abstract-en") } else { s("abstract") }, if en { g("keywords_en", d: meta.keywords) } else { meta.keywords })
  next()
  set page(numbering: "1", footer: context align(center, counter(page).display("1")))
  counter(page).update(1)
  let hn(..nums) = {
    let a = nums.pos()
    if a.len() == 0 { [] }
    else if a.len() == 1 {
      if roman { numbering("I.", a.first()) } else if en { [Chapter #a.first()] } else { [제#a.first()장] }
    } else if a.len() == 2 {
      if roman { numbering("1.", a.last()) } else if en { numbering("1.", a.last()) } else { [제#a.last()절] }
    } else {
      let fmt = if a.len() == 3 and roman { "A." } else if a.len() == 4 { "1)" } else if a.len() == 5 { "a." } else { "1." }
      numbering(fmt, a.last())
    }
  }
  set heading(numbering: hn)
  set figure(numbering: n => [#counter(heading).get().first(default: 1)-#n])
  set math.equation(supplement: if en { [Equation] } else { [식] }, numbering: n => [(#counter(heading).get().first(default: 1)-#n)])
  {
    show heading.where(level: 1): it => {
      if it.numbering != none {
        next()
        reset-figs()
      }
      block(width: 100%, above: 12pt, below: 12pt + lead, sticky: true, align(center, it))
    }
    slots.body
  }
  set heading(numbering: none)
  if slots.bibliography not in (none, [], [ ]) {
    part(if en { [References] } else { [참고문헌] }, render-bib(slots.bibliography, hanging-indent: 1em))
  }
  abs(not en, if en { s("abstract") } else { s("abstract-en") }, if en { meta.keywords } else { g("keywords_en") })
  if s("appendix") != [] {
    next()
    head(if en { [Appendix] } else { [부록] })
    counter(heading).update(0)
    reset-figs()
    set heading(numbering: "A.1", supplement: if en { [Appendix] } else { [부록] })
    set figure(numbering: n => [#numbering("A", calc.max(1, counter(heading).get().first(default: 1)))-#n])
    set math.equation(numbering: n => [(#numbering("A", calc.max(1, counter(heading).get().first(default: 1)))-#n)])
    s("appendix")
  }
  if s("biography") != [] and named { part(if en { [Author information] } else { [저자 소개] }, s("biography")) }
}
