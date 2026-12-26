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
  let en = g("body_language", d: "ko") == "en"
  let phd = g("degree_type", d: "masters") == "doctorate"
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let author = names.first(default: "")
  let author-ko = if named { g("author_ko", d: author) } else { "" }
  let author-en = if named { g("author_en", d: author) } else { "" }
  let advisor = if named { g("advisor") } else { "" }
  let advisor-en = if named { g("advisor_en", d: advisor) } else { "" }
  let co = if named { g("co_advisor") } else { "" }
  let co-en = if named { g("co_advisor_en") } else { "" }
  let members = if named { g("committee").split("\n").filter(x => x != "") } else { () }
  let ko-title = if en { g("title_ko") } else { meta.title }
  let en-title = if en { meta.title } else { g("title_en") }
  let degree = if phd { "박사" } else { "석사" }
  let degree-en = if phd { "Dissertation" } else { "Thesis" }
  let school = if en { [Graduate School, Myongji University] } else { [명지대학교 대학원] }
  let department = if en { g("department_en") } else { g("department") }
  let date = g("graduation")
  let fs = if en { 12pt } else { 11pt }
  let next() = pagebreak(weak: true)
  let c(x, size: 18pt, bold: false) = block(width: 100%, above: 0pt, below: 0pt, {
    set text(size: size, weight: if bold { "bold" } else { "regular" })
    set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
    align(center, x)
  })
  let titles() = {
    c(meta.title, size: 24pt)
    if g("subtitle") != "" { v(5mm); c([#text("-") #g("subtitle") #text("-")], size: 17pt) }
    let other = if en { ko-title } else { en-title }
    if other != "" {
      v(5mm)
      c(if en { oni-passage("ko", other) } else { other }, size: 17pt)
    }
  }
  let schoolinfo() = {
    c(school)
    if department != "" { v(5mm); c(department) }
    if author != "" { v(5mm); c(if en { author-en } else { author-ko }) }
  }
  set document(title: meta.title, author: names)
  set page(paper: "a4", margin: (top: 35mm, bottom: 25mm, left: 30mm, right: 25mm), header: none, footer: none, numbering: none)
  set text(font: if en { ("Times New Roman",) + latin-serif } else { latin-serif }, lang: if en { "en" } else { "ko" }, region: if en { "US" } else { "KR" }, size: fs, fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 3 * .25em, all: true), leading: fs, spacing: fs, justify: true)

  c(if en { degree-en } else { [#degree 학위 논문] }, size: 14pt)
  v(15mm)
  titles()
  v(1fr)
  schoolinfo()
  v(15mm)
  if (if en { advisor-en } else { advisor }) != "" { c(if en { [#degree-en Advisor #advisor-en] } else { [지도교수 #advisor] }) }
  if (if en { co-en } else { co }) != "" { c(if en { co-en } else { co }) }
  v(15mm)
  c([#date])
  next()
  titles()
  v(1fr)
  c(if en {
    [Submitted in partial fulfillment of the requirements for the degree of #if phd { [Ph.D. in] } else { [Master of] } #g("degree_field")]
  } else { [이 논문을 #degree 학위 논문으로 제출함.] })
  v(15mm)
  c([#date], size: 16pt)
  v(15mm)
  schoolinfo()
  next()
  titles()
  v(5mm)
  schoolinfo()
  v(5mm)
  c(if en {
    [We hereby recommend that the #lower(degree-en) by the above candidate for the degree of #if phd { [Ph.D. in] } else { [Master of] } #g("degree_field") be accepted.]
  } else { [상기자의 #g("degree_field") #degree 학위논문을 인준함.] })
  v(5mm)
  block(width: 100%, above: 0pt, below: 0pt, {
    set text(size: if en { 12pt } else { 14pt })
    set par(first-line-indent: 0pt, justify: false)
    for i in range(if phd { 5 } else { 3 }) {
      grid(columns: (if en { 60mm } else { 43mm }, 1fr, if en { 23mm } else { 10mm }), column-gutter: 4mm, align: left + horizon,
        if en { if i == 0 { [Chair, Evaluation Committee] } else { [Member, Evaluation Committee] } } else { if i == 0 { [심사위원장] } else { [심사위원] } },
        box(width: 100%, inset: (top: 4pt, bottom: 5pt), stroke: (bottom: .5pt), if i < members.len() { members.at(i) } else { [] }),
        if en { [(Signature)] } else { [(인)] })
      v(4mm)
    }
  })
  v(1fr)
  c([#date], size: 16pt)
  next()

  set page(numbering: "i", footer: context align(center, counter(page).display("i")), footer-descent: 10mm)
  counter(page).update(1)
  show heading: set text(size: 16pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: fs, below: fs, sticky: true)
  show heading.where(level: 1): it => block(width: 100%, above: 2 * fs, below: 3 * fs, sticky: true, align(center, it))
  show heading.where(level: 2): set text(size: 14pt)
  show heading.where(level: 3): set text(size: fs)
  show heading.where(level: 4): set text(size: fs)
  show heading.where(level: 5): set text(size: fs)
  show heading.where(level: 6): set text(size: fs)
  show footnote.entry: set text(size: if en { 10pt } else { 9pt })
  set heading(numbering: none)
  set table(align: left + top)
  set figure(numbering: n => [#numbering("I", counter(heading).get().first(default: 1))-#n], gap: 7pt)
  show figure.where(kind: table): set figure(supplement: if en { [Table] } else { [표] })
  show figure.where(kind: image): set figure(supplement: if en { [Figure] } else { [그림] })
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  set figure.caption(separator: [ ])
  set math.equation(supplement: if en { [Equation] } else { [식] }, numbering: n => [(#numbering("I", counter(heading).get().first(default: 1))-#n)])
  let reset() = {
    counter(figure.where(kind: table)).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(math.equation).update(0)
  }
  let h(x, listed: true) = heading(level: 1, numbering: none, outlined: listed, x)
  let part(x, body) = { next(); h(x); body }
  let abstract(english) = {
    let k = if english { "abstract-en" } else { "abstract" }
    if has(k) {
      next()
      let title = if english { en-title } else { ko-title }
      let name = if english { author-en } else { author-ko }
      let info = if english {
        [#name #linebreak() #g("department_en") #linebreak() Graduate School, Myongji University #linebreak() #if advisor-en != "" { [Directed by Professor #advisor-en] } #if co-en != "" { linebreak(); co-en }]
      } else {
        oni-passage("ko", [#name #linebreak() 명지대학교 대학원 #g("department") #linebreak() #if advisor != "" { [지도교수 #advisor] } #if co != "" { linebreak(); co }])
      }
      set text(font: if english { ("Times New Roman",) + latin-serif } else { latin-serif }, lang: if english { "en" } else { "ko" }, size: if english { 12pt } else { 11pt })
      {
        show heading: it => c(if english { title } else { oni-passage("ko", title) }, size: 14pt)
        h(if english { [Abstract] } else { if en { [Korean Abstract] } else { [국문초록] } })
      }
      v(12pt)
      block(width: 100%, align(right, block(width: 82mm, {
        set text(size: 12pt)
        set par(first-line-indent: 0pt, justify: false, leading: 4pt, spacing: 4pt)
        align(left, info)
      })))
      v(12pt)
      if english { s(k) } else { oni-passage("ko", s(k)) }
      let kws = if english { g("keywords_en", d: if en { meta.keywords } else { "" }) } else { meta.keywords }
      if kws != "" {
        v(1fr)
        if english { [Keywords: #kws] } else { oni-passage("ko", [주제어(키워드): #kws]) }
      }
    }
  }
  if named and has("acknowledgements") { part(if en { [Acknowledgements] } else { [감사의 글] }, s("acknowledgements")); next() }
  h(if en { [Table of Contents] } else { [목 차] }, listed: false)
  outline(title: none, indent: 1em)
  context {
    let fig = figure.where(kind: image)
    let tab = figure.where(kind: table)
    if query(fig).len() > 0 { next(); h(if en { [List of Figures] } else { [그림목차] }); outline(title: none, target: fig) }
    if query(tab).len() > 0 { next(); h(if en { [List of Tables] } else { [표목차] }); outline(title: none, target: tab) }
  }
  abstract(en)
  next()
  set page(numbering: "1", footer: context align(center, counter(page).display("1")))
  counter(page).update(1)
  let hn(..ns) = {
    let a = ns.pos()
    if a.len() == 1 { if en { [Chapter #a.first().] } else { [제#a.first()장] } }
    else { numbering(if a.len() == 2 { "1." } else if a.len() == 3 { if en { "A." } else { "가." } } else if a.len() == 4 { "1)" } else if a.len() == 5 { "a." } else { "(1)" }, a.last(default: 1)) }
  }
  {
    set heading(numbering: hn, supplement: if en { [Section] } else { [절] })
    show heading.where(level: 1): it => { next(); reset(); it }
    slots.body
  }
  if has("bibliography") or has("bib_manual") {
    next()
    h(if en { [References] } else { [참고문헌] })
    let entries = slots.at("bib_entries", default: ())
    if entries.len() > 0 {
      if has("bib_manual") { s("bib_manual"); parbreak() }
      for (label, group) in (
        (if en { [Korean sources] } else { [1. 국내문헌] }, entries.filter(e => e.lang == "ko")),
        (if en { [Other sources] } else { [2. 외국문헌] }, entries.filter(e => e.lang != "ko"))
      ) {
        if group.len() > 0 {
          heading(level: 2, numbering: none, outlined: false, label)
          oni-bib-default(mode: "hanging", entries: group.sorted(key: e => e.at("order", default: e.index)), hanging-indent: 1em, leading: fs, entry-spacing: fs)
        }
      }
    } else if has("bibliography") { render-bib(slots.bibliography, hanging-indent: 1em) }
    else { s("bib_manual") }
  }
  if has("appendix") {
    next()
    h(if en { [Appendices] } else { [부록] })
    counter(heading).update(0)
    reset()
    set heading(numbering: "A.1", supplement: if en { [Appendix] } else { [부록] })
    set figure(numbering: n => [#numbering("A", calc.max(1, counter(heading).get().first(default: 1)))-#n])
    set math.equation(numbering: n => [(#numbering("A", calc.max(1, counter(heading).get().first(default: 1)))-#n)])
    s("appendix")
  }
  abstract(not en)
}
