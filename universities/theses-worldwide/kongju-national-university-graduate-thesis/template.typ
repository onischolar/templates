#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, d: "") = {
    let v = meta.at(k, default: d)
    if v == none or v == "" { d } else { v }
  }
  let slot(k) = slots.at(k, default: [])
  let present(k) = slot(k) not in (none, [], [ ])
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let author = names.first(default: "")
  let ko-name = if named { get("author_ko", d: author) } else { "" }
  let en-name = if named { get("author_en", d: author) } else { "" }
  let advisor = if named { get("advisor") } else { "" }
  let advisor-en = if named { get("advisor_en", d: advisor) } else { "" }
  let committee = if named { get("committee").split("\n").filter(t => t != "") } else { () }
  let en = get("body_language", d: "ko") == "en"
  let phd = get("degree_type", d: "masters") == "doctorate"
  let degree = if phd { "박사" } else { "석사" }
  let degree-en = if phd { "Doctoral" } else { "Master’s" }
  let major = get("degree_field")
  let ko-title = if en { get("title_ko") } else { meta.title }
  let en-title = if en { meta.title } else { get("title_en") }
  let school = [국 립 공 주 대 학 교 대 학 원]
  let school-en = [The Graduate School of Kongju National University]
  let fs = if get("body_size", d: "11") == "10" { 10pt } else { 11pt }
  let lead = fs * .75
  let next() = pagebreak(weak: true)
  let cent(x, n: 17pt, bold: false) = block(width: 100%, {
    set text(size: n, weight: if bold { "bold" } else { "regular" })
    set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
    align(center, x)
  })
  let titles() = {
    cent(if en { en-title } else { ko-title }, n: 20pt, bold: true)
    if get("subtitle") != "" { cent(get("subtitle"), n: 14pt) }
    if not en and en-title != "" {
      v(10mm)
      cent(en-title, n: 11pt)
    }
  }
  let schoolinfo() = {
    cent(if en { school-en } else { school }, n: 17pt)
    if get(if en { "department_en" } else { "department" }) != "" {
      v(10mm)
      cent(get(if en { "department_en" } else { "department" }), n: 17pt)
    }
    if author != "" {
      v(10mm)
      cent(if en { en-name } else { ko-name }, n: 17pt)
    }
  }
  let sign(n: 17pt, gap: 7mm) = block(width: 100%, {
    set text(size: n)
    set par(first-line-indent: 0pt, justify: false, leading: 2pt)
    for i in range(if phd { 5 } else { 3 }) {
      grid(columns: (36mm, 1fr, 14mm), column-gutter: 3mm, align: left + horizon,
        if en { if i == 0 { [Chair] } else { [Examiner] } } else { if i == 0 { [심사위원장] } else { [심사 위 원] } },
        box(width: 100%, inset: (top: 5pt, bottom: 6pt), stroke: (bottom: .5pt), if i < committee.len() { committee.at(i) } else { [] }),
        if en { [(Seal)] } else { [(인)] },
      )
      v(gap)
    }
  })
  set document(title: meta.title, author: names)
  set page(width: 182mm, height: 257mm, margin: (top: 30mm, bottom: 30mm, x: 20mm), numbering: none, header: none, footer: none)
  set text(font: if en { ("Times New Roman",) + latin-serif } else { ("신명조",) + latin-serif }, lang: if en { "en" } else { "ko" }, region: if en { "US" } else { "KR" }, size: fs, fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 1em, all: true), leading: lead, spacing: lead, justify: true)
  cent(if en { [#degree-en Thesis] } else { [#degree 학위논문] }, n: 16pt)
  v(20mm)
  titles()
  v(1fr)
  if en {
    cent(get("graduation_en", d: get("graduation")), n: 16pt)
    v(40mm)
    schoolinfo()
  } else {
    schoolinfo()
    if get("graduation") != "" {
      v(10mm)
      cent(get("graduation"), n: 16pt)
    }
  }
  next()
  if en {
    set page(margin: (top: 30mm, bottom: 20mm, x: 20mm))
    cent(en-title, n: 17pt, bold: true)
    if get("subtitle") != "" { cent(get("subtitle"), n: 12pt) }
    if advisor-en != "" { cent([#advisor-en], n: 12pt) }
    v(6mm)
    cent([Submitting a #lower(degree-en) thesis of #major], n: 13pt)
    cent(get("submission_date", d: get("graduation_en", d: get("graduation"))), n: 13pt)
    v(5mm)
    cent(school-en, n: 14pt)
    cent(get("department_en"), n: 13pt)
    cent(en-name, n: 13pt)
    v(8mm)
    cent([Confirming the #lower(degree-en) thesis written by #en-name], n: 13pt)
    cent(get("approval_date"), n: 13pt)
    v(5mm)
    sign(n: 12pt, gap: 4mm)
    next()
  } else {
    cent([#degree 학위논문], n: 16pt)
    v(20mm)
    titles()
    if advisor != "" {
      v(7mm)
      cent([지도교수 #advisor], n: 15pt)
    }
    v(7mm)
    cent([이 논문을 #major #degree 학위 청구논문으로 제출함], n: 17pt)
    cent(get("submission_date", d: get("graduation")), n: 15pt)
    v(1fr)
    schoolinfo()
    next()
    v(20mm)
    if not phd { cent([#degree 학위논문], n: 16pt) }
    cent([#ko-name 의 #major #degree 학위 청구논문을 인준함], n: 20pt)
    v(30mm)
    cent(get("approval_date"), n: 15pt)
    v(12mm)
    sign()
    v(1fr)
    cent(school, n: 20pt)
    next()
  }
  set page(margin: (top: 25mm, bottom: 30mm, left: 27mm, right: 15mm), numbering: "i", footer: context align(center, counter(page).display("i")))
  counter(page).update(1)
  set heading(numbering: none)
  show heading: set text(size: 15pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: fs + lead, below: lead, sticky: true)
  show heading.where(level: 2): set text(size: 13pt)
  show heading.where(level: 3): set text(size: 12pt)
  show heading.where(level: 4): set text(size: 11pt)
  show heading.where(level: 5): set text(size: fs)
  show heading.where(level: 6): set text(size: fs)
  show footnote.entry: set text(size: 10pt)
  set figure(numbering: "1", gap: 7pt)
  show figure.where(kind: table): set figure(supplement: if en { [Table] } else { [표] })
  show figure.where(kind: image): set figure(supplement: if en { [Figure] } else { [그림] })
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  set figure.caption(separator: [. ])
  show figure.caption: set text(size: fs)
  set table(align: left + top)
  set math.equation(numbering: "(1)", supplement: if en { [Equation] } else { [식] })
  let head(x, listed: true) = heading(level: 1, numbering: none, outlined: listed, x)
  let part(x, body) = { next(); head(x); body }
  head(if en { [Contents] } else { [목 차] }, listed: false)
  show outline.entry.where(level: 1): set text(size: 15pt, weight: "bold")
  show outline.entry.where(level: 2): set text(size: 13pt)
  show outline.entry.where(level: 3): set text(size: 12pt)
  outline(title: none, indent: 1em)
  context {
    let tab = figure.where(kind: table)
    let fig = figure.where(kind: image)
    if query(tab).len() > 0 {
      next()
      head(if en { [List of Tables] } else { [표 목 차] }, listed: false)
      outline(title: none, target: tab)
    }
    if query(fig).len() > 0 {
      next()
      head(if en { [List of Figures] } else { [그림 목 차] }, listed: false)
      outline(title: none, target: fig)
    }
  }
  next()
  set page(numbering: "1", footer: context align(center, counter(page).display("1")))
  counter(page).update(1)
  let numbering-rule(..ns) = {
    let a = ns.pos()
    numbering(if a.len() == 1 { "I." } else if a.len() == 2 { "1." } else if a.len() == 3 { "1)" } else if a.len() == 4 { "(1)" } else if a.len() == 5 { "①" } else { "a." }, a.last(default: 1))
  }
  {
    set heading(numbering: numbering-rule, supplement: if en { [Section] } else { [절] })
    slots.body
  }
  if present("bibliography") or present("bib_manual") {
    next()
    head(if en { [References] } else { [참고문헌] })
    let entries = slots.at("bib_entries", default: ())
    if entries.len() > 0 {
      if present("bib_manual") { slot("bib_manual"); parbreak() }
      for group in (entries.filter(e => e.lang == "ko"), entries.filter(e => e.lang != "ko")) {
        if group.len() > 0 {
          oni-bib-default(mode: "hanging", entries: group.sorted(key: e => e.at("order", default: e.index)), hanging-indent: 1em, leading: lead, entry-spacing: lead)
        }
      }
    } else if present("bibliography") { render-bib(slots.bibliography, hanging-indent: 1em) }
    else { slot("bib_manual") }
  }
  let foreign-abstract() = {
    next()
    set text(font: ("Times New Roman",) + latin-serif, lang: "en", region: "US")
    v(10mm)
    cent([ABSTRACT], n: 14pt)
    v(3 * (fs + lead))
    cent(en-title, n: 14pt)
    v(2 * (fs + lead))
    cent(en-name, n: 11pt)
    v(2 * (fs + lead))
    cent(emph(get("graduation_en", d: get("graduation"))), n: 12pt)
    cent([Graduate School of Kongju National University], n: 12pt)
    cent([Gong Ju, Korea], n: 12pt)
    v(2 * (fs + lead))
    if advisor-en != "" { cent([(Supervised by Professor #advisor-en)], n: 11pt) }
    v(4 * (fs + lead))
    slot("abstract-en")
  }
  let korean-abstract() = {
    next()
    set text(font: ("신명조",) + latin-serif, lang: "ko", region: "KR")
    v(10mm)
    cent([국 문 초 록], n: 13pt)
    v(10mm)
    cent(ko-title, n: 15pt)
    v(10mm)
    cent(ko-name, n: 13pt)
    v(10mm)
    cent([국립공주대학교 대학원 #get("department")], n: 13pt)
    v(20mm)
    slot("abstract")
  }
  if en {
    if present("abstract-en") { foreign-abstract() }
    if present("abstract") { korean-abstract() }
  } else {
    if present("abstract") { korean-abstract() }
    if present("abstract-en") { foreign-abstract() }
  }
  if present("appendix") {
    part(if en { [Appendix] } else { [부록] }, {
      counter(heading).update(0)
      set heading(numbering: "A.1", supplement: if en { [Appendix] } else { [부록] })
      slot("appendix")
    })
  }
  if named and present("acknowledgements") { part(if en { [Acknowledgements] } else { [감사의 말씀] }, slot("acknowledgements")) }
}
