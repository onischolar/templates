#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, d: "") = {
    let v = meta.at(k, default: d)
    if v == none or v == "" { d } else { v }
  }
  let s(k) = slots.at(k, default: [])
  let has(k) = s(k) not in (none, [], [ ])
  let phd = g("degree_type", d: "masters") == "doctorate"
  let degree = if phd { "박사" } else { "석사" }
  let en = g("body_language", d: "ko") == "en"
  let sans = g("font_choice", d: "serif") == "sans"
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let author = names.first(default: "")
  let ko-name = if named { g("author_ko", d: author) } else { "" }
  let en-name = if named { g("author_en", d: author) } else { "" }
  let advisor = if named { g("advisor") } else { "" }
  let advisor-en = if named { g("advisor_en", d: advisor) } else { "" }
  let co = if named { g("co_advisor") } else { "" }
  let co-en = if named { g("co_advisor_en") } else { "" }
  let members = if named { g("committee").split("\n").filter(x => x != "") } else { () }
  let ko-title = if en { g("title_ko", d: meta.title) } else { meta.title }
  let en-title = if en { meta.title } else { g("title_en") }
  let school = [조선대학교 대학원]
  let fs = 10.5pt
  let lead = fs * .8
  let next() = pagebreak(weak: true)
  let c(x, size: 14pt, weight: "regular") = block(width: 100%, above: 0pt, below: 0pt, {
    set text(size: size, weight: weight)
    set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
    align(center, oni-passage("ko", x, kind: if sans { "sans" } else { "serif" }))
  })
  let title(secondary: false) = {
    c(ko-title, size: 23pt)
    if g("subtitle") != "" {
      v(5mm)
      c([#text("-") #g("subtitle") #text("-")])
    }
    if secondary and en-title != "" {
      v(10mm)
      c(en-title)
    }
  }
  let schoolinfo() = {
    c(school, size: 20pt)
    if g("department") != "" { v(10mm); c(g("department"), size: 17pt) }
    if ko-name != "" { v(10mm); c(ko-name, size: 20pt) }
  }
  set document(title: meta.title, author: names)
  // The full current writing manual specifies 182 x 257 mm, not the 188 mm typographical error in a slide.
  set page(width: 182mm, height: 257mm, margin: (top: 25mm, bottom: 25mm, x: 22mm), numbering: none, header: none, footer: none)
  set text(font: if sans { ("Gulim",) + latin-sans } else { ("신명조",) + latin-serif }, lang: "ko", region: "KR", size: fs, top-edge: 1em, bottom-edge: 0pt, fill: black)
  set par(first-line-indent: (amount: 2em, all: true), leading: lead, spacing: lead, justify: true)
  block(width: 100%, align(left, text(size: 14pt, oni-passage("ko", [#g("graduation") #linebreak() #degree 학위 논문]))))
  v(22mm)
  title()
  v(1fr)
  schoolinfo()
  pagebreak()
  pagebreak()
  set page(margin: (top: 35mm, bottom: 30mm, x: 20mm))
  v(25mm)
  title(secondary: true)
  v(1fr)
  c(g("graduation_date", d: g("graduation")))
  v(20mm)
  schoolinfo()
  next()
  v(25mm)
  title()
  v(10mm)
  if advisor != "" { c([지도교수 #advisor], size: 16pt) }
  if co != "" { v(7mm); c([공동지도교수 #co], size: 16pt) }
  v(1fr)
  c([이 논문을 #g("degree_field") #degree 학위신청 논문으로 제출함], size: 16pt)
  v(10mm)
  c(g("submission_date"))
  v(20mm)
  schoolinfo()
  next()
  v(25mm)
  c([#ko-name 의 #degree 학위논문을 인준함], size: 23pt)
  v(20mm)
  block(width: 100%, {
    set text(size: 16pt)
    set par(first-line-indent: 0pt, leading: 2pt, justify: false)
    for i in range(if phd { 5 } else { 3 }) {
      grid(columns: (28mm, 1fr, 9mm), column-gutter: 3mm, align: left + horizon,
        oni-passage("ko", if i == 0 { [위원장] } else { [위 원] }),
        box(width: 100%, inset: (top: 4pt, bottom: 6pt), stroke: (bottom: .5pt), align(left, if i < members.len() { oni-passage("ko", members.at(i)) } else { [] })),
        oni-passage("ko", [(인)]))
      v(7mm)
    }
  })
  v(1fr)
  c(g("approval_date"))
  v(20mm)
  c(school, size: 20pt)
  next()

  set page(margin: (top: 23mm, bottom: 20mm, x: 20mm), numbering: "i", footer: context align(center, [#text("-") #counter(page).display("i") #text("-")]))
  counter(page).update(1)
  set text(font: if en { ("Times New Roman",) + latin-serif } else if sans { ("Gulim",) + latin-sans } else { ("신명조",) + latin-serif }, lang: if en { "en" } else { "ko" }, region: if en { "US" } else { "KR" })
  show heading: set text(size: 16pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: fs + lead, below: lead, sticky: true)
  show heading.where(level: 2): set text(size: 14pt)
  show heading.where(level: 3): set text(size: 13pt)
  show heading.where(level: 4): set text(size: 12pt)
  show heading.where(level: 5): set text(size: 10.5pt)
  show heading.where(level: 6): set text(size: 10.5pt)
  show footnote.entry: set text(size: 9pt)
  set heading(numbering: none)
  set table(align: left + top)
  set figure(numbering: "1", gap: 7pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure(supplement: if en { [Table] } else { [표] })
  show figure.where(kind: image): set figure(supplement: if en { [Figure] } else { [그림] })
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  set math.equation(numbering: "(1)", supplement: if en { [Equation] } else { [식] })
  let h(x, listed: true) = {
    show heading: it => block(width: 100%, align(center, it))
    heading(level: 1, numbering: none, outlined: listed, x)
  }
  let part(x, body) = { next(); h(x); body }
  h(if en { [Table of Contents] } else { [목차] }, listed: false)
  show outline.entry.where(level: 1): set text(size: 16pt, weight: "bold")
  show outline.entry.where(level: 2): set text(size: 14pt, weight: "bold")
  show outline.entry.where(level: 3): set text(size: 13pt, weight: "bold")
  show outline.entry.where(level: 4): set text(size: 12pt, weight: "bold")
  outline(title: none, indent: 1em)
  context {
    let tab = figure.where(kind: table)
    let fig = figure.where(kind: image)
    if query(tab).len() > 0 { next(); h(if en { [List of Tables] } else { [표목차] }, listed: false); outline(title: none, target: tab) }
    if query(fig).len() > 0 { next(); h(if en { [List of Figures] } else { [그림목차] }, listed: false); outline(title: none, target: fig) }
  }
  if has("symbols") { part(if en { [List of Symbols] } else { [기호설명] }, s("symbols")) }
  let abstract(english) = {
    let k = if english { "abstract-en" } else { "abstract" }
    if has(k) {
      next()
      set text(font: if english { ("Times New Roman",) + latin-serif } else { latin-serif }, lang: if english { "en" } else { "ko" })
      h(if english { [ABSTRACT] } else { oni-passage("ko", [국문초록]) })
      v(10mm)
      block(width: 100%, align(center, text(size: 14pt, if english { en-title } else { oni-passage("ko", ko-title) })))
      if g("subtitle") != "" { block(width: 100%, align(center, text(size: 12pt, g("subtitle")))) }
      v(10mm)
      block(width: 100%, align(right, {
        set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
        if english {
          en-name
          if advisor-en != "" { linebreak(); [Advisor : Prof. #advisor-en] }
          if co-en != "" { linebreak(); [Co-Advisor : #co-en] }
          linebreak()
          g("department_en")
          linebreak()
          [Graduate School of Chosun University]
        } else {
          oni-passage("ko", [#ko-name #linebreak() 지도교수 #advisor #linebreak() #g("department") #linebreak() #school])
        }
      }))
      v(12mm)
      if english { s(k) } else { oni-passage("ko", s(k)) }
    }
  }
  abstract(not en)
  abstract(en)
  next()
  set page(numbering: "1", footer: context align(center, [#text("-") #counter(page).display("1") #text("-")]))
  counter(page).update(1)
  let num(..ns) = {
    let a = ns.pos()
    if en { numbering(if a.len() == 1 { "I." } else if a.len() == 2 { "A." } else if a.len() == 3 { "1." } else if a.len() == 4 { "a." } else if a.len() == 5 { "(1)" } else { "①" }, a.last(default: 1)) }
    else if a.len() == 1 { [제#a.first()장] }
    else if a.len() == 2 { [제#a.last()절] }
    else { numbering(if a.len() == 3 { "1." } else if a.len() == 4 { "가." } else if a.len() == 5 { "(1)" } else { "①" }, a.last(default: 1)) }
  }
  {
    set heading(numbering: num, supplement: if en { [Section] } else { [절] })
    show heading.where(level: 1): it => block(width: 100%, above: fs + lead, below: fs + lead, sticky: true, align(center, it))
    slots.body
  }
  if has("bibliography") or has("bib_manual") {
    next()
    h(if en { [References] } else { [참고문헌] })
    let entries = slots.at("bib_entries", default: ())
    if entries.len() > 0 {
      if has("bib_manual") { s("bib_manual"); parbreak() }
      for (label, group) in (
        (if en { [Korean sources] } else { [국내문헌] }, entries.filter(e => e.lang == "ko")),
        (if en { [Other sources] } else { [외국문헌] }, entries.filter(e => e.lang != "ko")),
      ) {
        if group.len() > 0 {
          heading(level: 2, numbering: none, outlined: false, label)
          oni-bib-default(mode: "hanging", entries: group.sorted(key: e => e.at("order", default: e.index)), hanging-indent: 1em, leading: lead, entry-spacing: lead)
        }
      }
    } else if has("bibliography") { render-bib(slots.bibliography, hanging-indent: 1em) }
    else { s("bib_manual") }
  }
  if has("appendix") {
    next()
    h(if en { [Appendix] } else { [부록] })
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: if en { [Appendix] } else { [부록] })
    s("appendix")
  }
  if has("index") { part(if en { [Index] } else { [색인] }, s("index")) }
}
