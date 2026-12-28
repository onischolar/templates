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
  let authors = names.join(" · ")
  let authors-en = if named { meta.authors.map(a => a.at("name_en", default: a.name)).join(" · ") } else { "" }
  let doctoral = g("degree_type", d: "masters") == "doctorate"
  let degree = if doctoral { "박사" } else { "석사" }
  let advisor = if named { g("advisor") } else { "" }
  let advisor-en = if named { g("advisor_en") } else { "" }
  let members = if named { g("committee").split("\n").map(str.trim).filter(x => x != "") } else { () }
  let count = g("committee_count", d: "auto")
  let n = if count == "auto" { calc.max(if doctoral { 5 } else { 3 }, members.len()) } else { int(count) }
  let fs = float(g("body_size", d: "11")) * 1pt
  let lead = fs * (float(g("line_spacing", d: "1.5")) - 1)
  let next() = pagebreak(weak: true)
  let school = [경희대학교 대학원]
  let date = g("conferral_date")
  set document(title: meta.title, author: names)
  set page(width: 19cm, height: 26cm, margin: (x: 2cm, y: 3cm), numbering: none, header: none, footer: none)
  set text(font: latin-serif, lang: "ko", region: "KR", size: fs, top-edge: 1em, bottom-edge: 0pt, fill: black)
  set par(leading: lead, spacing: lead, first-line-indent: (amount: 1em, all: true), justify: true)
  let centered(c, z: 18pt) = block(width: 100%, {
    set text(size: z, weight: "bold")
    set par(first-line-indent: 0pt, justify: false, leading: 4pt, spacing: 4pt)
    align(center, c)
  })
  let title() = {
    centered(meta.title, z: 24pt)
    if g("subtitle") != "" { v(4pt); centered([– #g("subtitle") –], z: 18pt) }
    if g("title_en") != "" { v(3pt); centered(g("title_en"), z: 18pt) }
  }
  let bottom() = {
    centered(school, z: 24pt)
    if g("department") != "" { centered(g("department"), z: 24pt) }
    v(13mm)
    if named and names.len() > 0 { centered(authors, z: 24pt) }
    v(8mm)
    centered(date)
  }
  centered([#degree#("학위논문")])
  v(1fr)
  title()
  v(1fr)
  if advisor != "" { centered([지도교수 #advisor]) }
  v(1fr)
  bottom()
  next()
  // Electronic submission uses one title page, and approved names are entered
  // without simulating signatures or timestamps.
  v(2cm)
  title()
  v(1fr)
  if advisor != "" { centered([지도교수 #advisor]) }
  v(9mm)
  centered([이 논문을 #degree 학위논문으로 제출함], z: 14pt)
  v(1fr)
  bottom()
  next()
  if named and "approval" in slots { s("approval") } else {
    v(2cm)
    if g("approval_method", d: "electronic") == "hand" {
      centered([#if named and names.len() > 0 { [#authors#("의 ")] }#g("degree_field") #degree#("학위")], z: 24pt)
      centered([논문을 인준함], z: 24pt)
    } else {
      centered([#if named and names.len() > 0 { [#authors#("의 ")] }#g("degree_field") #degree], z: 24pt)
      centered([#degree#("학위 논문을 인준함")], z: 24pt)
    }
    v(1fr)
    align(center, block(width: 100%, {
      set text(size: 18pt, weight: "bold")
      set par(first-line-indent: 0pt, leading: 3pt, justify: false)
      grid(columns: (auto, 1fr), column-gutter: 7mm, row-gutter: 6mm, align: left + top,
        ..range(n).map(i => (
          if i == 0 { [주심교수] } else { [부심교수] },
          block(width: 100%, {
            members.at(i, default: "")
            line(length: 100%, stroke: .5pt)
          }),
        )).flatten(),
      )
    }))
    v(1fr)
    centered(school, z: 24pt)
    v(9mm)
    centered(date)
  }
  next()
  set page(margin: (x: 2cm, y: 2.5cm), numbering: "i",
    footer-descent: 45%, footer: context align(center, text(size: 10pt, counter(page).display("i"))))
  counter(page).update(1)
  set heading(numbering: (..ns) => {
    let a = ns.pos()
    if a.len() == 1 { [#numbering("I", a.first()).] }
    else if a.len() == 2 { [#a.last().] }
    else { a.map(str).join(".") + "." }
  })
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: lead, below: lead, sticky: true)
  show heading: set text(weight: "bold")
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 2): set text(size: 12pt)
  show heading.where(level: 3): set text(size: fs)
  show heading.where(level: 1): it => align(center, it)
  set figure(gap: 6pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: image): set figure(supplement: [Fig.], numbering: "1")
  show figure.where(kind: table): set figure(supplement: [Table], numbering: "1")
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set par(leading: lead, first-line-indent: 0pt, justify: false)
  set table(align: left + top)
  set math.equation(supplement: [식], numbering: "(1)")
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3pt)
  show link: set text(fill: black)
  let part(t, c, new: true) = {
    if new { next() }
    align(center, heading(numbering: none, t))
    c
  }
  context if query(heading.where(outlined: true)).len() > 0 {
    { show heading: set text(size: 16pt); align(center, heading(numbering: none, outlined: false, [〈목 차〉])) }
    outline(title: none, indent: 1em)
  }
  context {
    let tables = figure.where(kind: table)
    let figures = figure.where(kind: image)
    if query(tables).any(f => f.outlined) or query(figures).any(f => f.outlined) {
      next()
      if query(tables).any(f => f.outlined) { show heading: set text(size: 16pt); part([List of Table], outline(title: none, target: tables), new: false) }
      if query(figures).any(f => f.outlined) {
        v(2 * lead)
        show heading: set text(size: 16pt)
        part([List of Figure], outline(title: none, target: figures), new: false)
      }
    }
  }
  if "abstract" in slots or "abstract-en" in slots {
    next()
    {
      set text(lang: "en", region: "US")
      { show heading: set text(size: 16pt); align(center, heading(numbering: none, [Abstract])) }
      align(center, text(size: 11pt, weight: "bold", g("title_en", d: meta.title)))
      v(2 * lead)
      align(right, {
        set par(first-line-indent: 0pt, justify: false)
        if authors-en != "" { [by #authors-en]; linebreak() }
        if g("degree_en") != "" { g("degree_en"); linebreak() }
        [Graduate School of Kyung Hee University]
        if advisor-en != "" { linebreak(); [Advised by #advisor-en] }
      })
      v(2 * lead)
      if "abstract-en" in slots { s("abstract-en") } else { s("abstract") }
      if g("keywords_en") != "" { v(lead); [Key words]; linebreak(); g("keywords_en") }
      else if meta.keywords.len() > 0 { v(lead); [Key words]; linebreak(); meta.keywords }
    }
  }
  next()
  set page(numbering: "1", footer: context align(center, text(size: 10pt, counter(page).display("1"))))
  counter(page).update(1)
  slots.body
  if slots.bibliography not in (none, [], [ ]) {
    next()
    heading(level: 1, [참고 문헌])
    render-bib(slots.bibliography)
  }
  if "appendix" in slots {
    part([부록], {
      counter(heading).update(0)
      set heading(numbering: "A.1", supplement: [부록])
      s("appendix")
    })
  }
  if "index" in slots { part([색인], s("index")) }
  if named and "acknowledgements" in slots { part([감사의 글], s("acknowledgements")) }
}
