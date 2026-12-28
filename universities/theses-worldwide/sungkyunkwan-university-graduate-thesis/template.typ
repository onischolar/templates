#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, d: "") = {
    let x = meta.at(k, default: d)
    if x == "" or x == none { d } else { x }
  }
  let s(k) = slots.at(k, default: [])
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let enames = if named { meta.authors.map(a => a.at("name_en", default: a.name)) } else { () }
  let author = if named { g("author_hanja", d: names.join(" · ")) } else { "" }
  let doctor = g("degree_type", d: "masters") == "doctorate"
  let kind = if doctor { "博士" } else { "碩士" }
  let field = g("degree_field")
  let degree = field + " " + kind
  let advisor = if named { g("advisor") } else { "" }
  let department = g("department")
  let major = if doctor { g("major") } else { "" }
  let members = if named and meta.at("printed_approval", default: false) {
    g("committee").split("\n").map(str.trim).filter(x => x != "")
  } else { () }
  let n = calc.max(if doctor { 5 } else { 3 }, members.len())
  let next() = pagebreak(weak: true)
  set document(title: meta.title, author: names)
  set page(paper: "a4", margin: (top: 4cm, bottom: 3.5cm, x: 3.5cm), header: none, footer: none)
  set text(font: ("신명조",)+latin-serif, lang: "ko", region: "KR", size: 11pt, top-edge: 1em, bottom-edge: 0pt, fill: black)
  set par(leading: 11pt, spacing: 11pt, first-line-indent: (amount: 1.5em, all: true), justify: true)
  let textline(c, size: 16pt, alignment: center) = align(alignment, {
    set text(size: size)
    set par(first-line-indent: 0pt, justify: false, leading: 4pt, spacing: 4pt)
    c
  })
  let heading-block(t, c) = {
    next()
    align(center, heading(numbering: none, t))
    c
  }
  let cover-data() = {
    textline([成均館大學校 一般大學院], size: 16pt)
    v(8pt)
    textline(department, size: 14pt)
    if major != "" { v(4pt); textline(major, size: 14pt) }
    v(12pt)
    textline(author, size: 16pt)
  }
  let cover-top() = {
    textline([#kind 學位 請求論文], size: 14pt, alignment: left)
    textline([指導敎授 #advisor], size: 14pt, alignment: left)
  }
  let cover-title(inner: false) = {
    pad(x: 5mm, textline(meta.title, size: 22pt))
    if g("subtitle") != "" { textline(g("subtitle"), size: 16pt) }
    if inner and g("title_en") != "" { v(8pt); textline(g("title_en"), size: 16pt) }
  }
  cover-top()
  v(25mm)
  cover-title()
  v(1fr)
  cover-data()
  next()
  cover-top()
  v(25mm)
  cover-title(inner: true)
  v(1fr)
  cover-data()
  next()

  set page(margin: (top: 3cm, bottom: 3.5cm, x: 2.7cm))
  cover-top()
  v(3cm)
  cover-title(inner: true)
  v(1fr)
  textline([이 論文을 #degree 學位請求論文으로 提出합니다.])
  v(15mm)
  textline(g("submission_date"), size: 14pt)
  v(1fr)
  cover-data()
  next()

  set page(margin: (top: 6cm, bottom: 2.5cm, x: 4cm))
  textline([이 論文을 #if author not in (none, "") { [#author 의 ] }#degree 學位論文으로 認定함])
  v(2cm)
  align(right, textline(g("approval_date"), size: 14pt, alignment: right))
  v(1fr)
  align(right, block(width: 7.2cm, {
    set text(size: 14pt)
    set par(first-line-indent: 0pt, justify: false, leading: 4pt)
    for i in range(n) {
      grid(columns: (auto, 1fr), column-gutter: 5mm, align: left + top,
        if i == 0 { [審査委員長] } else { [審査委員] },
        members.at(i, default: ""),
      )
      line(length: 100%, stroke: 0.6pt)
      if i + 1 < n { v(10mm) }
    }
  }))
  next()
  set page(margin: (x: 3cm, y: 5.3cm), numbering: "i", footer: auto,
    number-align: center + bottom, footer-descent: 40%)
  counter(page).update(1)
  set heading(numbering: (..ns) => {
    let a = ns.pos()
    if a.len() == 1 { [제#a.first()장] }
    else if a.len() == 2 { [제#a.last()절] }
    else if a.len() == 3 { [#a.last().] }
    else if a.len() == 4 { numbering("a.", a.last()) }
    else { numbering("1)", a.last()) }
  })
  show heading: set par(first-line-indent: 0pt)
  show heading: set block(above: 11pt, below: 11pt, sticky: true)
  show heading: set text(weight: "bold")
  show heading.where(level: 1): set text(size: 16pt)
  show heading.where(level: 2): set text(size: 14pt)
  show heading.where(level: 3): set text(size: 11pt)
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt)
  set figure(gap: 6pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: image): set figure(supplement: [그림], numbering: "1")
  show figure.where(kind: table): set figure(supplement: [표], numbering: "1")
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  set table(align: left + top)
  set math.equation(supplement: [식], numbering: "(1)")
  show link: set text(fill: black)

  if "abstract" in slots {
    align(center, heading(numbering: none, outlined: false, [목차]))
    outline(title: none, indent: 1em)
    let list-page(t, kind) = context {
      let target = figure.where(kind: kind)
      if query(target).any(f => f.outlined) {
        heading-block(t, outline(title: none, target: target))
      }
    }
    list-page([표 목차], table)
    list-page([그림 목차], image)
    next()
    align(center, heading(numbering: none, [논문요약]))
    textline(meta.title, size: 16pt)
    v(8pt)
    align(right, {
      set par(first-line-indent: 0pt, justify: false)
      if names.len() > 0 { names.join(" · "); linebreak() }
      if department != "" { department; linebreak() }
      [성균관대학교 일반대학원]
    })
    v(22pt)
    s("abstract")
    if meta.keywords.len() > 0 { v(11pt); [주제어: #meta.keywords] }
  }
  next()
  set page(numbering: "1")
  counter(page).update(1)
  {
    show heading.where(level: 1): it => { next(); align(center, it) }
    slots.body
  }
  if slots.bibliography not in (none, [], [ ]) {
    heading-block([참고문헌], render-bib(slots.bibliography))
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
      set text(font:latin-serif,lang: "en", region: "US")
      {
        show heading.where(level: 1): set text(size: 14pt)
        align(center, heading(numbering: none, [Abstract]))
      }
      textline(g("title_en"), size: 16pt)
      v(8pt)
      align(right, {
        set par(first-line-indent: 0pt, justify: false)
        enames.join(" · ") + linebreak()
        if g("department_en") != "" { g("department_en"); linebreak() }
        if doctor and g("major_en") != "" { g("major_en"); linebreak() }
        [The Graduate School#linebreak()Sungkyunkwan University]
      })
      v(22pt)
      s("abstract-en")
      if g("keywords_en") != "" { v(11pt); [Keywords: #g("keywords_en")] }
    }
  }
}
