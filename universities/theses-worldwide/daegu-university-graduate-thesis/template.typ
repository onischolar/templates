#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, d: "") = {
    let v = meta.at(k, default: d)
    if v == none or v == "" { d } else { v }
  }
  let s(k) = slots.at(k, default: [])
  let has(k) = s(k) not in (none, [], [ ])
  let en = g("body_language", d: "ko") == "en"
  let phd = g("degree_type", d: "masters") == "doctorate"
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let author = names.first(default: "")
  let author-ko = if named { g("author_ko", d: author) } else { "" }
  let author-en = if named { g("author_en", d: author) } else { "" }
  let advisor = if named { g("advisor") } else { "" }
  let advisor-en = if named { g("advisor_en", d: advisor) } else { "" }
  let committee = if named { g("committee").split("\n").filter(x => x != "") } else { () }
  let name = if en { author-en } else { author-ko }
  let adviser = if en { advisor-en } else { advisor }
  let school = if en { [Graduate School of Daegu University] } else { [대구대학교 대학원] }
  let dept = if en { g("department_en") } else { g("department") }
  let degree = if phd { "박사" } else { "석사" }
  let degree-en = if phd { "Doctoral Dissertation" } else { "Master’s Thesis" }
  let title = meta.title
  let fs = if g("body_size", d: "11") == "10" { 10pt } else { 11pt }
  let lead = fs * if g("line_spacing", d: "180") == "160" { .6 } else { .8 }
  let next() = pagebreak(weak: true)
  let c(x, size: 13pt, bold: false) = block(width: 100%, above: 0pt, below: 0pt, {
    set text(size: size, weight: if bold { "bold" } else { "regular" })
    set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
    align(center, x)
  })
  let titles() = {
    c(title, size: 22pt)
    if g("subtitle") != "" { v(4mm); c(g("subtitle"), size: 13pt) }
  }
  let info() = {
    if dept != "" { c(dept); v(10mm) }
    if name != "" { c(name, size: 15pt); v(10mm) }
    if adviser != "" { c(if en { [Supervisor: #adviser] } else { [지도교수 #adviser] }) }
  }
  set document(title: meta.title, author: names)
  set page(width: 190mm, height: 260mm, margin: (top: 30mm, bottom: 25mm, x: 25mm), numbering: none, header: none, footer: none)
  set text(font: if en { latin-serif } else { ("신명조",) + latin-serif }, lang: if en { "en" } else { "ko" }, region: if en { "US" } else { "KR" }, size: fs, fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 1em, all: true), leading: lead, spacing: lead, justify: true)

  c(if en { [#degree-en in #g("degree_field")] } else { [#g("degree_field") #degree 학위논문] })
  v(20mm)
  titles()
  v(20mm)
  info()
  v(1fr)
  c(g("graduation"))
  v(15mm)
  c(school, size: 17pt)
  next()

  set page(margin: (top: 35mm, bottom: 15mm, x: 25mm))
  titles()
  v(9mm)
  c(if en { [Submitted in partial fulfillment of the #lower(degree-en) requirements in #g("degree_field")] } else { [이 논문을 #g("degree_field") #degree 학위논문으로 제출함.] })
  v(8mm)
  info()
  v(1fr)
  c(if en { [Confirming the #lower(degree-en) of #name] } else { [#name 의 #g("degree_field") #degree 학위논문을 인준함.] })
  v(8mm)
  c(g("graduation"))
  v(8mm)
  block(width: 100%, {
    set text(size: 13pt)
    set par(first-line-indent: 0pt, leading: 2pt, justify: false)
    for i in range(if phd { 5 } else { 3 }) {
      grid(columns: (44mm, 1fr, if en { 23mm } else { 10mm }), column-gutter: 3mm, align: left + horizon,
        if en { if i == 0 { [Chair of Committee] } else { [Committee Member] } } else { if i == 0 { [심사위원장] } else { [심사위원] } },
        box(width: 100%, inset: (top: 4pt, bottom: 5pt), stroke: (bottom: .5pt), if i < committee.len() { committee.at(i) } else { [] }),
        if en { [(Signature)] } else { [(인)] })
      v(3mm)
    }
  })
  v(8mm)
  c(school, size: 15pt)
  next()

  set page(margin: (top: 30mm, bottom: 15mm, x: 25mm), numbering: "i", footer: context align(center, counter(page).display("i")))
  counter(page).update(1)
  set heading(numbering: none)
  show heading: set text(size: 13pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: fs + lead, below: lead, sticky: true)
  show heading.where(level: 2): set text(size: 12pt, weight: "regular")
  show heading.where(level: 3): set text(size: 11pt, weight: "regular")
  show heading.where(level: 4): set text(size: 11pt, weight: "regular")
  show heading.where(level: 5): set text(size: 11pt, weight: "regular")
  show heading.where(level: 6): set text(size: 11pt, weight: "regular")
  show footnote.entry: set text(size: fs - 1pt)
  set figure(numbering: "1", gap: 7pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure(supplement: if en { [Table] } else { [표] })
  show figure.where(kind: image): set figure(supplement: if en { [Fig.] } else { [그림] })
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  set table(align: left + top)
  set math.equation(numbering: "(1)", supplement: if en { [Equation] } else { [식] })
  let h(x, listed: true) = {
    show heading: set text(size: 15pt, weight: "bold")
    show heading: it => block(width: 100%, align(center, it))
    heading(level: 1, numbering: none, outlined: listed, x)
  }
  let part(x, body) = { next(); h(x); body }
  h(if en { [Table of Contents] } else { [목차] }, listed: false)
  {
    show outline.entry.where(level: 1): set text(size: 13pt, weight: "bold")
    show outline.entry.where(level: 2): set text(size: 12pt)
    show outline.entry.where(level: 3): set text(size: 11pt)
    outline(title: none, indent: 1em)
  }
  context {
    let tab = figure.where(kind: table)
    let fig = figure.where(kind: image)
    if query(tab).len() > 0 { next(); h(if en { [List of Tables] } else { [표 목차] }, listed: false); outline(title: none,target: tab) }
    if query(fig).len() > 0 { next(); h(if en { [List of Figures] } else { [그림 목차] }, listed: false); outline(title: none,target: fig) }
  }
  let summary = if en { "abstract-en" } else { "abstract" }
  if has(summary) { part(if en { [Summary] } else { [요약] }, s(summary)) }
  next()
  set page(numbering: "1", footer: context align(center, counter(page).display("1")))
  counter(page).update(1)
  let hn(..ns) = {
    let a = ns.pos()
    numbering(if a.len() == 1 { "I." } else if a.len() == 2 { "1." } else if a.len() == 3 { "1)" } else if a.len() == 4 { "(1)" } else if a.len() == 5 { "a." } else { "(a)" }, a.last(default: 1))
  }
  {
    set heading(numbering: hn, supplement: if en { [Section] } else { [절] })
    slots.body
  }
  if has("bibliography") { part(if en { [References] } else { [참고문헌] }, render-bib(slots.bibliography, hanging-indent: 1em)) }
  let other = if en { "abstract" } else { "abstract-en" }
  if has(other) {
    next()
    set text(size: 10pt, lang: if en { "ko" } else { "en" })
    v(5mm)
    let tt = if en { g("title_ko") } else { g("title_en") }
    c(if en { oni-passage("ko", tt) } else { tt }, size: 13pt)
    if g("subtitle") != "" { v(5mm); c(g("subtitle"), size: 11pt) }
    v(15mm)
    c(if en { oni-passage("ko", author-ko) } else { author-en }, size: 13pt)
    v(10mm)
    if en { c(oni-passage("ko", [대구대학교 대학원 #g("department")]), size: 9pt) }
    else {
      c(g("department_en"), size: 9pt)
      c([Graduate School, Daegu University], size: 9pt)
      c([Gyeongbuk Korea], size: 9pt)
    }
    v(10mm)
    c(if en { oni-passage("ko", [지도교수 #advisor]) } else { [Supervised by prof. #advisor-en] }, size: 10pt)
    v(10mm)
    {
      show heading: it => block(width: 100%, align(left, it))
      heading(level: 1, numbering: none, outlined: true, if en { oni-passage("ko", [(초록)]) } else { [(Abstract)] })
    }
    if en { oni-passage("ko", s(other)) } else { s(other) }
  }
  if has("appendix") {
    next()
    h(if en { [Appendix] } else { [부록] })
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: if en { [Appendix] } else { [부록] })
    s("appendix")
  }
}
