#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, d: "") = {
    let x = meta.at(k, default: d)
    if x == none or x == "" { d } else { x }
  }
  let s(k) = slots.at(k, default: [])
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let enames = if named { meta.authors.map(a => a.at("name_en", default: a.name)) } else { () }
  let author = names.join(" · ")
  let author-en = enames.join(" · ")
  let doctor = g("degree_type", d: "masters") == "doctorate"
  let degree = if doctor { "박사" } else { "석사" }
  let degree-name = g("degree_name", d: degree)
  let department = g("department")
  let advisor = if named { g("advisor") } else { "" }
  let members = if named { g("committee").split("\n").map(str.trim).filter(x => x != "") } else { () }
  let count = calc.max(if doctor { 5 } else { 3 }, members.len())
  let fs = float(g("body_size", d: "11")) * 1pt
  let lead = fs * (float(g("line_spacing", d: "1.5")) - 1)
  let next() = pagebreak(weak: true)
  let center-text(c, size: 16pt) = align(center, {
    set text(size: size, weight: "regular")
    set par(first-line-indent: 0pt, justify: false)
    c
  })
  let part(t, c) = {
    next()
    align(center, heading(numbering: none, t))
    c
  }
  set document(title: meta.title, author: names)
  set page(width: 182mm, height: 257mm, margin: 3cm, header: none, footer: none)
  set text(font: latin-serif, lang: "ko", region: "KR", size: fs, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: lead, spacing: lead, first-line-indent: (amount: 1em, all: true), justify: true)
  set heading(numbering: (..n) => {
    let a = n.pos()
    if a.len() == 1 { [#a.first()장.] } else { a.map(str).join(".") }
  })
  show heading: set par(first-line-indent: 0pt)
  show heading: set block(above: lead, below: lead, sticky: true)
  show heading: set text(weight: "bold")
  show heading.where(level: 1): set text(size: 16pt)
  show heading.where(level: 2): set text(size: 13pt)
  show heading.where(level: 3): set text(size: 12pt)
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(leading: 4pt, first-line-indent: 0pt)
  set figure(gap: 6pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: image): set figure(supplement: [그림], numbering: "1")
  show figure.where(kind: table): set figure(supplement: [표], numbering: "1")
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: 4pt)
  set table(align: left + top)
  set math.equation(supplement: [식], numbering: "(1)")
  show link: set text(fill: black)

  // Cover, submission title page, approval page. Dates deliberately independent.
  center-text([#degree 학위논문])
  v(3cm)
  center-text(meta.title, size: 21pt)
  if g("subtitle") != "" { center-text(g("subtitle")) }
  v(1fr)
  center-text([고려대학교 대학원], size: 18pt)
  v(0.5cm)
  center-text(department)
  v(0.5cm)
  center-text(author)
  v(3cm)
  center-text(g("conferral_date"), size: 14pt)
  next()
  center-text([#advisor 교수 지도])
  v(0.5cm)
  center-text([#degree 학위논문])
  v(2.5cm)
  center-text(meta.title, size: 21pt)
  if g("subtitle") != "" { center-text(g("subtitle")) }
  v(1fr)
  center-text([이 논문을 #degree-name 학위 논문으로 제출함])
  v(1fr)
  center-text(g("submission_date"), size: 14pt)
  v(1fr)
  center-text([고려대학교 대학원], size: 18pt)
  v(0.5cm)
  center-text(department)
  v(1cm)
  center-text(if named and author != "" { [#author (인)] } else { author })
  next()
  v(1cm)
  center-text([#if names.len() > 0 { [#author#("의 ")] }#degree-name 학위논문 심사를 완료함])
  v(2.5cm)
  center-text(g("approval_date"), size: 14pt)
  v(2cm)
  align(center, {
    set text(size: 16pt)
    set par(first-line-indent: 0pt)
    grid(columns: (auto, 1fr, auto), row-gutter: 1cm, column-gutter: 0.5cm, align: left + top,
      ..range(count).map(i => (
        if i == 0 { [위원장] } else { [위 원] },
        members.at(i, default: ""),
        [(인)],
      )).flatten(),
    )
  })
  next()

  set page(margin: (x: 2cm, y: 3cm), numbering: "i", footer: auto, number-align: center + bottom, footer-descent: 40%)
  counter(page).update(1)
  if "abstract" in slots {
    center-text(meta.title, size: 16pt)
    v(8pt)
    center-text(author, size: 12pt)
    center-text(department, size: 12pt)
    center-text([지도교수: #advisor], size: 12pt)
    v(16pt)
    align(center, heading(numbering: none, [초록]))
    s("abstract")
    if meta.keywords.len() > 0 { v(1fr); [*주제어:* #meta.keywords] }
  }
  if "abstract-en" in slots {
    next()
    {
      set text(lang: "en", region: "US")
      center-text(g("title_en"), size: 16pt)
      v(8pt)
      center-text([#if names.len() > 0 { [by #author-en] }], size: 12pt)
      center-text(g("department_en"), size: 12pt)
      center-text([#if named and g("advisor_en") != "" { [under the supervision of Professor #g("advisor_en")] }], size: 12pt)
      v(16pt)
      align(center, heading(numbering: none, [Abstract]))
      s("abstract-en")
      let kw = g("keywords_en")
      if kw != "" { v(1fr); [*Keywords:* #kw] }
    }
  }
  if named and "dedication" in slots { next(); v(1fr); align(center, s("dedication")); v(1fr) }
  if named and "preface" in slots { part([서문], s("preface")) }
  if named and "acknowledgements" in slots { part([사사], s("acknowledgements")) }
  if "abstract" in slots {
    next()
    align(center, heading(numbering: none, [목차]))
    v(8pt)
    outline(title: none, indent: 1em)
  }
  let list-page(t, k) = context {
    let target = figure.where(kind: k)
    if query(target).any(f => f.outlined) { part(t, outline(title: none, target: target)) }
  }
  list-page([표 목차], table)
  list-page([그림 목차], image)
  if "symbols" in slots { part([기호 설명], s("symbols")) }
  next()
  set page(numbering: "1")
  counter(page).update(1)
  {
    show heading.where(level: 1): it => { next(); align(center, it) }
    slots.body
  }
  if slots.bibliography not in (none, [], [ ]) { part([참고문헌], render-bib(slots.bibliography)) }
  if "appendix" in slots {
    next()
    align(center, heading(numbering: none, [부록]))
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: [부록])
    s("appendix")
  }
  if "index" in slots { part([색인], s("index")) }
}
