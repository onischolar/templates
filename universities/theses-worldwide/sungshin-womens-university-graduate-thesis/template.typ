#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, d: "") = {
    let x = meta.at(k, default: d)
    if x == none or x == "" { d } else { x }
  }
  let s(k) = slots.at(k, default: [])
  let has(k) = s(k) not in (none, [], [ ])
  let en = g("body_language", d: "ko") == "en"
  let phd = g("degree_type", d: "masters") == "doctorate"
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let author = names.first(default: "")
  let ko-name = if named { g("author_ko", d: author) } else { "" }
  let en-name = if named { g("author_en", d: author) } else { "" }
  let advisor = if named { g("advisor") } else { "" }
  let advisor-en = if named { g("advisor_en", d: advisor) } else { "" }
  let committee = if named { g("committee").split("\n").filter(x => x != "") } else { () }
  let degree = if phd { "박사" } else { "석사" }
  let degree-en = if phd { "Doctoral Dissertation" } else { "Master’s Thesis" }
  let ko-title = if en { g("title_ko") } else { meta.title }
  let en-title = if en { meta.title } else { g("title_en") }
  let school = [성신여자대학교 #g("school_name", d: "대학원")]
  let school-en = [The #g("school_en", d: "Graduate School") of Sungshin Women’s University]
  let major = if phd or g("school_name") != "" { g("major") } else { "" }
  let next() = pagebreak(weak: true)
  let c(x, size: 17pt, weight: "regular") = block(width: 100%, {
    set text(size: size, weight: weight)
    set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
    align(center, x)
  })
  let titles() = {
    c(if en { en-title } else { ko-title }, size: 22pt)
    if g("subtitle") != "" { v(5mm); c([- #g("subtitle") -], size: 17pt) }
  }
  let ko-info() = {
    c(school)
    if g("department") != "" {
      v(5mm)
      c([#g("department") #major])
    }
    if ko-name != "" {
      v(5mm)
      c(ko-name)
    }
  }
  set document(title: meta.title, author: names)
  set page(paper: "a4", margin: (x: 35mm, y: 45mm), header: none, footer: none, numbering: none)
  set text(font: latin-serif, lang: if en { "en" } else { "ko" }, region: if en { "US" } else { "KR" }, size: 11pt, top-edge: 1em, bottom-edge: 0pt, fill: black)
  set par(first-line-indent: (amount: 10pt, all: true), leading: 11pt, spacing: 11pt, justify: true)
  let cover() = {
    if en {
      v(15mm)
      titles()
      v(1fr)
      c(en-name)
      v(1fr)
      c(g("department_en"))
      v(5mm)
      c(school-en)
    } else {
      if advisor != "" { c([#advisor 교수 지도]); v(5mm) }
      c([#degree 학위 청구논문])
      v(20mm)
      titles()
      v(1fr)
      if g("graduation") != "" { c([#g("graduation")]); v(35mm) }
      ko-info()
    }
  }
  cover()
  pagebreak()
  pagebreak()
  cover()
  next()
  titles()
  if en {
    v(1fr)
    c([A #if phd { [Dissertation] } else { [Master’s Thesis] } Submitted to the #school-en in partial fulfillment of the requirements for the degree of #if phd { [Doctor of] } else { [Master of] } #g("degree_field")], size: 15pt)
    v(1fr)
    c(en-name)
    c(g("submission_date"))
  } else {
    v(20mm)
    if advisor != "" { c([#advisor 교수 지도]) }
    v(20mm)
    c([이 논문을 #degree 학위논문으로 제출함])
    v(1fr)
    c(g("submission_date"))
    v(30mm)
    ko-info()
  }
  next()
  if en {
    c([This is to certify that we have examined the #degree-en of #en-name Submitted to #g("department_en")], size: 14pt)
    v(12mm)
    align(left, text(size: 14pt, [Approved as to style and content:]))
  } else {
    c([인 준 서], size: 22pt)
    v(25mm)
    c([#ko-name 의 #degree 학위 논문으로 인준함])
    v(12mm)
    c(g("approval_date"))
  }
  v(8mm)
  block(width: 100%, {
    set text(size: if en { 13pt } else { 15pt })
    set par(first-line-indent: 0pt, leading: 3pt, justify: false)
    let n = if phd { if en { 6 } else { 5 } } else { 3 }
    for i in range(n) {
      let role = if en { if i == 0 { [Thesis Advisor] } else if i == 1 { [Committee Chairman] } else { [Committee Member] } } else { if i == 0 { [심사위원장] } else { [심사위원] } }
      grid(columns: (if en { 42mm } else { 35mm }, 1fr, if en { 20mm } else { 37mm }), column-gutter: 3mm, align: left + horizon,
        role,
        box(width: 100%, inset: (top: 4pt, bottom: 5pt), stroke: (bottom: .5pt), if i < committee.len() { committee.at(i) } else if i == 0 and en { advisor-en } else { [] }),
        if en { [signature] } else { [(서명 또는 인)] })
      if i + 1 < n { v(if en and i == 0 { 15mm } else { 10mm }) }
    }
  })
  v(1fr)
  c(if en { school-en } else { school }, size: if en { 16pt } else { 17pt })
  next()

  set page(numbering: "i", footer: context align(center, move(dy: -10mm, [#text("-") #counter(page).display("i") #text("-")])))
  counter(page).update(1)
  set text(tracking: 0.03em)
  show heading: set text(size: 15pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 11pt, below: 11pt, sticky: true)
  show heading.where(level: 2): set text(size: 13pt)
  show heading.where(level: 3): set text(size: 11pt)
  show heading.where(level: 4): set text(size: 11pt)
  show heading.where(level: 5): set text(size: 11pt)
  show heading.where(level: 6): set text(size: 11pt)
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(leading: 5pt, first-line-indent: 0pt)
  set heading(numbering: none)
  set table(align: left + top)
  set figure(numbering: "1", gap: 7pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure(supplement: if en { [Table] } else { [표] })
  show figure.where(kind: image): set figure(supplement: if en { [Figure] } else { [그림] })
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set text(size: 11pt)
  set math.equation(numbering: "(1)", supplement: if en { [Equation] } else { [식] })
  let sect(x, listed: true) = {
    show heading: set text(size: 16pt)
    show heading: it => block(width: 100%, align(center, it))
    heading(level: 1, numbering: none, outlined: listed, x)
  }
  let part(x, body) = { next(); sect(x); v(11pt); body }
  if has("abstract") {
    part(if en { [Overview] } else { [논문개요] }, s("abstract"))
    next()
  }
  sect(if en { [Contents] } else { [목 차] }, listed: false)
  v(11pt)
  outline(title: none, indent: 1em)
  context {
    let tab = figure.where(kind: table)
    let fig = figure.where(kind: image)
    if query(fig).len() > 0 { next(); sect(if en { [List of Figures] } else { [그림목차] }, listed: false); outline(title: none, target: fig) }
    if query(tab).len() > 0 { next(); sect(if en { [List of Tables] } else { [표목차] }, listed: false); outline(title: none, target: tab) }
  }
  next()
  set page(numbering: "1", footer: context align(center, move(dy: -10mm, [#text("-") #counter(page).display("1") #text("-")])))
  counter(page).update(1)
  let hn(..ns) = {
    let a = ns.pos()
    numbering(if a.len() == 1 { "I." } else if a.len() == 2 { "1." } else if a.len() == 3 { "1)" } else if a.len() == 4 { "①" } else if a.len() == 5 { "a." } else { "(1)" }, a.last(default: 1))
  }
  {
    set heading(numbering: hn, supplement: if en { [Section] } else { [절] })
    slots.body
  }
  if has("bibliography") { part(if en { [References] } else { [참고문헌] }, render-bib(slots.bibliography, hanging-indent: 1em)) }
  if has("abstract-en") {
    next()
    set text(lang: if en { "ko" } else { "en" })
    sect(if en { [국문초록] } else { [ABSTRACT] })
    v(22pt)
    c(if en { oni-passage("ko", ko-title) } else { en-title }, size: 14pt)
    v(11pt)
    block(width: 100%, align(right, block(width: 75mm, {
      set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
      if en { oni-passage("ko", [#ko-name #linebreak() #g("department") #linebreak() #school]) } else { [#en-name #linebreak() #g("department_en") #linebreak() Graduate School of #linebreak() Sungshin Women’s University] }
    })))
    v(11pt)
    if en { oni-passage("ko", s("abstract-en")) } else { s("abstract-en") }
  }
  if has("appendix") {
    next()
    sect(if en { [Appendix] } else { [부록] })
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: if en { [Appendix] } else { [부록] })
    s("appendix")
  }
  // The prescribed rear flyleaf belongs to the physical thesis; no printed folio.
  pagebreak()
  set page(numbering: none, footer: none)
  box(width: 1pt, height: 1pt)
}
