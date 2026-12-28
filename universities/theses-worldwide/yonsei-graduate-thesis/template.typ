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
  let author = names.join(" · ")
  let doctoral = g("degree_type", d: "masters") == "doctorate"
  let degree = if doctoral { "박사" } else { "석사" }
  let dept = g("department")
  let date = if g("year") != "" { g("year") + "년 " + g("month", d: "2") + "월" } else { "" }
  let committees = if named { g("committee").split("\n").map(str.trim).filter(x => x != "") } else { () }
  let fs = float(g("body_size", d: "10")) * 1pt
  let step = float(g("line_spacing", d: "1.6")) * fs
  let leading = step - fs
  let next() = pagebreak(weak: true)
  let center-text(c, size: 16pt, weight: "bold") = align(center, {
    set text(size: size, weight: weight)
    set par(first-line-indent: 0pt, justify: false)
    c
  })
  let title-line(c, size: 22pt) = center-text(c, size: size)
  let part(t, c) = {
    next()
    { show heading: set text(size: 13pt); align(center, heading(numbering: none, t)) }
    c
  }
  set document(title: meta.title, author: names)
  set page(paper: "a4", margin: (x: 3.5cm, y: 5.3cm), header: none, footer: none)
  set text(font: latin-serif, lang: "ko", region: "KR", size: fs, top-edge: 1em, bottom-edge: 0pt, fill: black)
  show regex("[\\p{Hangul}][\\p{Hangul}\\p{M}]*"): it => text(font:("신명조",)+latin-serif,it)
  set par(leading: leading, spacing: leading, first-line-indent: (amount: 2em, all: true), justify: true)
  show heading: set par(first-line-indent: 0pt)
  show heading: set block(above: leading, below: leading, sticky: true)
  show heading: set text(weight: "bold")
  show heading.where(level: 1): set text(size: 16pt)
  show heading.where(level: 2): set text(size: 13pt)
  show heading.where(level: 3): set text(size: fs)
  show heading.where(level: 4): set text(size: fs)
  set heading(numbering: (..n) => {
    let a = n.pos()
    if a.len() == 1 { [제#a.first()장] } else { a.map(str).join(".") }
  })
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(leading: 4pt, first-line-indent: 0pt)
  set figure(gap: 6pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: image): set figure(supplement: [그림], numbering: "1")
  show figure.where(kind: table): set figure(supplement: [표], numbering: "1")
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  show figure.caption: set text(size: fs)
  set table(align: left + top)
  set math.equation(supplement: [식], numbering: "(1)")
  show link: set text(fill: black)

  // Cover: top title at 8.1 cm; bottom group ending 6.1 cm above foot.
  v(2.8cm)
  title-line(meta.title)
  v(1fr)
  center-text([연세대학교 대학원], size: 22pt)
  v(0.8cm)
  center-text(dept, size: 22pt)
  v(0.8cm)
  center-text(author, size: 22pt)
  v(0.8cm)
  next()
  // Submission page: 6.1 cm top; graduation month, not submission month.
  v(0.8cm)
  title-line(meta.title)
  v(1.4cm)
  center-text([지도교수 #if named { g("advisor") }])
  v(1fr)
  center-text([이 논문을 #degree 학위논문으로 제출함])
  v(1fr)
  center-text(date)
  v(1fr)
  center-text([연세대학교 대학원])
  v(0.8cm)
  center-text(dept)
  v(0.8cm)
  center-text(author)
  next()
  // Approval page: online thesis contains names, never actual signatures.
  title-line(meta.title, size: 16pt)
  v(0.5cm)
  center-text([#if names.len() > 0 { [#author#("의 ")] }#degree 학위논문으로 인준함])
  v(1.6cm)
  align(center, {
    set text(size: 16pt)
    set par(first-line-indent: 0pt)
    grid(
      columns: (auto, 6.5cm),
      row-gutter: 0.85cm,
      column-gutter: 0.5cm,
      align: left + bottom,
      ..range(if doctoral { 5 } else { 3 }).map(i => (
        if i == 0 { [심사위원장] } else { [심사위원] },
        block(width: 100%, stroke: (bottom: 0.5pt), inset: (bottom: 2pt), committees.at(i, default: "")),
      )).flatten(),
    )
  })
  v(1fr)
  center-text([연세대학교 대학원])
  center-text(dept)
  v(1.5cm)
  center-text(date)
  next()

  set page(numbering: "i", number-align: center + bottom, footer: auto, footer-descent: 40%)
  counter(page).update(1)
  if named and "acknowledgements" in slots {
    align(center, heading(numbering: none, outlined: false, [감사의 글]))
    s("acknowledgements")
    next()
  }
  if "abstract" in slots {
    align(center, text(size: 16pt, weight: "regular", [차 례]))
    v(8pt)
    outline(title: none, indent: 1em)
  }
  let list-page(t, k) = context {
    let target = figure.where(kind: k)
    if query(target).any(f => f.outlined) {
      part(t, outline(title: none, target: target))
    }
  }
  list-page([그림 차례], image)
  list-page([표 차례], table)
  if "symbols" in slots { part([약기호표], s("symbols")) }
  if "abstract" in slots {
    next()
    { show heading: set text(size: 13pt); heading(numbering: none, [국 문 요 약]) }
    center-text(meta.title, size: 13pt)
    s("abstract")
    if meta.keywords.len() > 0 {
      v(1fr)
      line(length: 100%, stroke: 0.5pt)
      [핵심되는 말: #meta.keywords]
    }
  }
  next()
  set page(numbering: "1")
  counter(page).update(1)
  {
    show heading.where(level: 1): it => {
      next()
      it
    }
    slots.body
  }
  if slots.bibliography not in (none, [], [ ]) {
    part([참고 문헌], render-bib(slots.bibliography))
  }
  if "appendix" in slots {
    next()
    align(center, heading(numbering: none, [부록]))
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: [부록])
    s("appendix")
  }
  if "abstract-en" in slots {
    next()
    {
      show heading: it => text(size: 13pt, weight: "bold", [Abstract])
      heading(numbering: none, [영문 요약])
    }
    if g("title_en") != "" { center-text(g("title_en"), size: 13pt) }
    s("abstract-en")
    let kw = meta.at("keywords_en", default: "")
    if kw.len() > 0 {
      v(1fr)
      line(length: 100%, stroke: 0.5pt)
      [Keywords: #kw]
    }
  }
}
