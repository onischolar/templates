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
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let author = names.first(default: "")
  let supervisor = if named { g("supervisor") } else { "" }
  let co = if named { g("co_supervisor") } else { "" }
  let committee = if named { g("committee").split("\n").filter(x => x != "") } else { () }
  let phd = g("degree_type", d: "masters") == "doctorate"
  let degree = if phd { [الدكتوراه] } else { [الماجستير] }
  let arabic-font = ("Simplified Arabic",) + latin-serif
  let english-font = ("Times New Roman",) + latin-serif
  let next() = pagebreak(weak: true)
  let c(x, size: 14pt, bold: false) = block(width: 100%, above: 0pt, below: 0pt, {
    set text(size: size, weight: if bold { "bold" } else { "regular" }, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 7pt, spacing: 7pt, justify: false)
    align(center, x)
  })
  let abjad(n) = {
    let a = ("أ","ب","ج","د","هـ","و","ز","ح","ط","ي","ك","ل","م","ن","س","ع","ف","ص","ق","ر","ش","ت","ث","خ","ذ","ض","ظ","غ")
    if n <= 0 { [] }
    else if n <= a.len() { a.at(n - 1) }
    else { [#abjad(calc.floor((n - 1) / a.len()))#abjad(calc.rem(n - 1, a.len()) + 1)] }
  }
  set document(title: meta.title, author: names)
  set page(paper: "a4", margin: (top: 25mm, bottom: 25mm, right: 35mm, left: 25mm), numbering: none, header: none, footer: none)
  set text(font: arabic-font, lang: "ar", region: "SA", dir: rtl, size: 14pt, fill: black, top-edge: 14pt, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, leading: 12pt, spacing: 12pt, justify: true)
  // The institutional emblem belongs at top left if supplied by the candidate.
  grid(columns: (1fr, 40mm), column-gutter: 10mm, align: start + top,
    block(width: 100%, {
      set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
      [المملكة العربية السعودية #linebreak() وزارة التعليم #linebreak() جامعة تبوك]
      if g("college") != "" { linebreak(); [كلية #g("college")] }
      if g("department") != "" { linebreak(); [قسم #g("department")] }
    }),
    if named and has("emblem") {
      show figure: it => it.body
      block(width: 40mm, s("emblem"))
    } else { [] },
  )
  v(20mm)
  c(meta.title, size: 20pt, bold: true)
  if g("title_en") != "" {
    v(8mm)
    {
      set text(font: english-font, lang: "en", region: "US", dir: ltr)
      c(upper(g("title_en")), size: 20pt, bold: true)
    }
  }
  v(1fr)
  if author != "" { c(author, size: 16pt) }
  if named and g("student_id") != "" { v(6pt); c([الرقم الجامعي: #g("student_id")]) }
  v(8mm)
  if supervisor != "" { c([إشراف #supervisor], size: 16pt) }
  if co != "" { v(6pt); c([المشرف المساعد: #co]) }
  v(10mm)
  c([قدمت هذه الرسالة استكمالاً للحصول على درجة #degree #if g("program") != "" { [في تخصص #g("program")] }])
  v(1fr)
  c([#g("hijri_year") #if g("hijri_year") != "" { [هـ] } #h(8pt) #g("graduation") #if g("graduation") != "" { [م] }])
  next()

  set page(numbering: abjad, footer: none)
  // Count the preliminary sheets, retaining no visible folio on the cover / approval.
  align(center + horizon, text(size: 26pt, [بسم الله الرحمن الرحيم]))
  next()
  c([لجنة المناقشة وتوقيعات الأعضاء], size: 20pt, bold: true)
  v(18mm)
  let reviewers = calc.max(committee.len(), 2)
  block(width: 100%, {
    set par(first-line-indent: 0pt, justify: false, leading: 6pt)
    grid(columns: (1fr, 30mm, 45mm), column-gutter: 5mm, align: start + horizon,
      supervisor, [رئيساً], box(width: 100%, inset: (top: 7pt, bottom: 6pt), stroke: (bottom: .5pt), [ ]))
    v(12mm)
    for i in range(reviewers) {
      grid(columns: (1fr, 30mm, 45mm), column-gutter: 5mm, align: start + horizon,
        if i < committee.len() { committee.at(i) } else { [] },
        [عضواً],
        box(width: 100%, inset: (top: 7pt, bottom: 6pt), stroke: (bottom: .5pt), [ ]))
      v(12mm)
    }
  })
  next()

  set page(numbering: abjad, footer: context align(center, counter(page).display(abjad)))
  set heading(numbering: none)
  show heading: set text(size: 20pt, weight: "bold", top-edge: 20pt)
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 12pt, below: 12pt, sticky: true)
  show heading.where(level: 2): set text(size: 16pt, top-edge: 16pt)
  show heading.where(level: 3): set text(size: 14pt, top-edge: 14pt)
  show heading.where(level: 4): set text(size: 14pt, top-edge: 14pt)
  show heading.where(level: 5): set text(size: 14pt, top-edge: 14pt)
  show heading.where(level: 6): set text(size: 14pt, top-edge: 14pt)
  show heading.where(level: 2): set block(above: 6pt, below: 6pt, sticky: true)
  show heading.where(level: 3): set block(above: 6pt, below: 6pt, sticky: true)
  show heading.where(level: 4): set block(above: 6pt, below: 6pt, sticky: true)
  show heading.where(level: 5): set block(above: 6pt, below: 6pt, sticky: true)
  show heading.where(level: 6): set block(above: 6pt, below: 6pt, sticky: true)
  set table(align: start + top)
  set figure(numbering: "1", gap: 8pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure(supplement: [جدول])
  show figure.where(kind: image): set figure(supplement: [شكل])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set text(size: 14pt, top-edge: 14pt)
  set math.equation(numbering: "(1)", supplement: [معادلة])
  show footnote.entry: set text(size: 11pt, top-edge: 11pt)
  show footnote.entry: set par(leading: 6pt, spacing: 6pt)
  let h(x, listed: true) = {
    show heading: it => block(width: 100%, align(center, it))
    heading(level: 1, numbering: none, outlined: listed, x)
  }
  let part(x, body) = { next(); h(x); body }
  if named and has("acknowledgements") { part([الشكر والتقدير], s("acknowledgements")); next() }
  if has("abstract") {
    h([ملخص الرسالة])
    v(8pt)
    c(meta.title, size: 16pt, bold: true)
    if author != "" { v(6pt); c(author, size: 14pt) }
    v(12pt)
    s("abstract")
    if meta.keywords != "" { v(8pt); [الكلمات المفتاحية: #meta.keywords] }
    next()
  }
  if has("abstract-en") {
    set text(font: english-font, lang: "en", region: "US", dir: ltr, size: 12pt, top-edge: 12pt, bottom-edge: 0pt)
    h([Abstract])
    if g("title_en") != "" { c(g("title_en"), size: 16pt, bold: true) }
    if named and g("author_en") != "" { v(6pt); c(g("author_en"), size: 12pt) }
    v(12pt)
    s("abstract-en")
    if g("keywords_en") != "" { v(8pt); [Keywords: #g("keywords_en")] }
    next()
  }
  h([المحتويات], listed: false)
  outline(title: none, indent: 1em)
  context {
    let tab = figure.where(kind: table)
    let fig = figure.where(kind: image)
    if query(tab).len() > 0 { next(); h([قائمة الجداول], listed: false); outline(title: none, target: tab) }
    if query(fig).len() > 0 { next(); h([قائمة الأشكال], listed: false); outline(title: none, target: fig) }
  }
  next()
  set page(numbering: "1", footer: context align(center, counter(page).display("1")))
  counter(page).update(1)
  set text(font: arabic-font, lang: "ar", region: "SA", dir: rtl, size: 14pt, top-edge: 14pt, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, justify: true, leading: 12pt, spacing: 12pt)
  {
    set heading(numbering: "1.1", supplement: [فصل])
    show heading.where(level: 1): it => {
      next()
      block(width: 100%, above: 12pt, below: 12pt, sticky: true, align(center, it))
    }
    slots.body
  }
  if has("bibliography") {
    next()
    h([المراجع])
    render-bib(slots.bibliography, leading: 12pt, entry-spacing: 24pt, hanging-indent: 1em)
  }
  if has("appendix") {
    next()
    h([الملاحق])
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: [ملحق])
    s("appendix")
  }
}
