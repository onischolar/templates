#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, default: "") = {
    let value = meta.at(k, default: default)
    if value in (none, "") { default } else { value }
  }
  let body(s) = slots.at(s, default: [])
  let has(s) = body(s) not in (none, [], [ ])
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let author = names.first(default: "")
  let ar = get("body_language", default: "ar") == "ar"
  let phd = get("degree_type", default: "masters") == "doctorate"
  let font = ("Times New Roman",) + latin-serif
  let local(lang, data) = {
    set text(font: font, lang: if lang { "ar" } else { "en" }, region: if lang { "SA" } else { "US" }, dir: if lang { rtl } else { ltr })
    data
  }
  let named-get(k) = if named { get(k) } else { "" }
  let alternate = get("title_other")
  let title(lang) = if lang == ar { meta.title } else { alternate }
  let person(lang) = if lang == ar { author } else if lang { named-get("author_ar") } else { named-get("author_en") }
  let degree(lang) = if lang { if phd { [الدكتوراه] } else { [الماجستير] } } else { get("degree_name_en", default: if phd { "Doctor of Philosophy" } else { "Master of Science" }) }
  let school(k, lang) = get(if lang { k } else { k + "_en" })
  let supervisor(lang) = named-get(if lang { "supervisor" } else { "supervisor_en" })
  let co(lang) = named-get(if lang { "co_supervisor" } else { "co_supervisor_en" })
  let next() = pagebreak(weak: true)
  let folio(n) = {
    let chars = ("أ", "ب", "ج", "د", "هـ", "و", "ز", "ح", "ط", "ي", "ك", "ل", "م", "ن", "س", "ع", "ف", "ص", "ق", "ر", "ش", "ت", "ث", "خ", "ذ", "ض", "ظ", "غ")
    if n <= chars.len() { chars.at(calc.max(n - 1, 0)) }
    else { [#folio(calc.floor((n - 1) / chars.len()))#folio(calc.rem(n - 1, chars.len()) + 1)] }
  }
  let ct(data, size: 14pt, bold: false) = block(width: 100%, above: 0pt, below: 0pt, {
    set text(size: size, top-edge: size, bottom-edge: 0pt, weight: if bold { "bold" } else { "regular" })
    set par(leading: 6pt, spacing: 6pt, first-line-indent: 0pt, justify: false)
    align(center, data)
  })
  let institution(lang) = local(lang, {
    grid(columns: (1fr, 36mm), column-gutter: 12mm, align: start + top,
      block(width: 100%, {
        set par(leading: 4pt, spacing: 4pt, first-line-indent: 0pt, justify: false)
        if lang { [المملكة العربية السعودية #linebreak() وزارة التعليم #linebreak() جامعة جازان] }
        else { [Kingdom of Saudi Arabia #linebreak() Ministry of Education #linebreak() Jazan University] }
        linebreak()
        [#if lang { [كلية:] } else { [Faculty:] } #school("college", lang)]
        linebreak()
        [#if lang { [قسم:] } else { [Department:] } #school("department", lang)]
      }),
      if named and has("emblem") {
        show figure: it => it.body
        block(width: 36mm, body("emblem"))
      } else { [] },
    )
  })
  let date(lang) = local(lang, ct([#get("date_hijri") #if get("date_hijri") != "" { if lang { [هـ] } else { [H.] } } #linebreak() #get("date_gregorian") #if get("date_gregorian") != "" { if lang { [م] } else { [A.D.] } }]))
  let cover(lang) = local(lang, {
    institution(lang)
    v(1fr)
    ct(title(lang), size: 20pt, bold: true)
    v(1fr)
    if lang { ct([قدمت هذه الرسالة استكمالاً لمتطلبات الحصول على درجة #degree(lang) #if school("program", lang) != "" { [في #school("program", lang)] }], bold: true) }
    else { ct([A Thesis Submitted in Partial Fulfillment of the Requirements for the Degree of #degree(lang) #if school("program", lang) != "" { [in #school("program", lang)] }], bold: true) }
    v(11mm)
    if person(lang) != "" { ct(if lang { [إعداد] } else { [By] }, bold: true); v(4pt); ct(person(lang)) }
    if named-get("student_id") != "" { v(5pt); ct(named-get("student_id")) }
    v(10mm)
    if supervisor(lang) != "" or co(lang) != "" {
      ct(if lang { [إشراف] } else { [Supervisor(s)] }, bold: true)
      v(4pt)
      ct(supervisor(lang))
      if co(lang) != "" { v(4pt); ct(co(lang)) }
    }
    v(1fr)
    date(lang)
  })
  set document(title: meta.title, author: names)
  set page(paper: "a4", margin: (top: 25mm, bottom: 25mm, left: if ar { 25mm } else { 35mm }, right: if ar { 35mm } else { 25mm }), numbering: none, header: none, footer: none)
  set text(font: font, lang: if ar { "ar" } else { "en" }, region: if ar { "SA" } else { "US" }, dir: if ar { rtl } else { ltr }, size: 14pt, fill: black, top-edge: 14pt, bottom-edge: 0pt)
  let lead = if ar { 7pt } else { 7pt }
  set par(leading: lead, spacing: lead + 5pt, first-line-indent: 0pt, justify: true)
  cover(ar)
  next()
  local(ar, align(center + horizon, {
    ct([بسم الله الرحمن الرحيم], size: 28pt, bold: true)
    if not ar { v(8pt); ct([In the Name of Allah, the Most Beneficent, the Most Merciful], size: 17pt, bold: true) }
  }))
  next()
  counter(page).update(1)
  let prelim-number = if ar { folio } else { "i" }
  set page(numbering: prelim-number, header: none, footer: none)
  institution(ar)
  v(8mm)
  ct(meta.title, size: 20pt, bold: true)
  v(7mm)
  if author != "" { ct(author, size: 14pt) }
  v(12mm)
  {
    show heading: it => ct(it, bold: true)
    heading(level: 1, numbering: none, outlined: true, if ar { [إجازة الرسالة] } else { [Examination Committee Approval] })
  }
  v(6mm)
  ct(if ar { [تمت الموافقة على قبول هذه الرسالة استكمالاً لمتطلبات درجة #degree(ar) #school("program", ar)] } else { [This Thesis has been approved and accepted in partial fulfillment of the requirements for the Degree of #degree(ar) #school("program", ar)] })
  v(7mm)
  ct(if ar { [لجنة المناقشة والحكم على الرسالة] } else { [Examination and Decision Making Committee] }, bold: true)
  v(5mm)
  let roles = if ar { ([المشرف الرئيس], [المشرف المساعد], [المناقش الخارجي], [المناقش الداخلي]) } else { ([Advisor], [Co-Advisor], [External Examiner], [Internal Examiner]) }
  let members = if named { get("committee").split("\n").filter(s => s != "").map(s => s.split("|")) } else { () }
  let row(i) = {
    let member = members.at(i, default: ())
    let name = member.at(0, default: if i == 0 { supervisor(ar) } else if i == 1 { co(ar) } else { "" })
    (roles.at(i, default: if ar { [عضو] } else { [Member] }), name, member.at(1, default: ""), member.at(2, default: ""), box(width: 100%, height: 7mm))
  }
  let headers = if ar { ([أعضاء اللجنة], [الاسم], [المرتبة العلمية], [التخصص], [التوقيع]) } else { ([Committee Members], [Name], [Academic Degree], [Specialization], [Signature]) }
  block(width: 100%, {
    set text(size: 10.5pt, top-edge: 10.5pt)
    set par(leading: 3pt, spacing: 3pt, justify: false)
    table(columns: (1.05fr, 1.5fr, 1fr, 1fr, 1fr), align: center + horizon, inset: 3pt, stroke: .6pt, table.header(..headers.map(x => strong(x))), ..range(calc.max(4,members.len())).map(row).flatten())
  })
  v(7mm)
  ct(get("approval_date"))
  next()
  set page(header: context align(center, counter(page).display(prelim-number)), footer: none)
  set heading(numbering: none)
  show heading: set text(weight: "bold", size: 20pt, top-edge: 20pt)
  show heading: set par(justify: false, first-line-indent: 0pt)
  show heading: set block(above: 12pt, below: 6pt, sticky: true)
  show heading.where(level: 2): set text(size: 17pt, top-edge: 17pt)
  show heading.where(level: 3): set text(size: 15pt, top-edge: 15pt)
  show heading.where(level: 4): set text(size: 14pt, top-edge: 14pt)
  show heading.where(level: 5): set text(size: 14pt, top-edge: 14pt)
  show heading.where(level: 6): set text(size: 14pt, top-edge: 14pt)
  let h(t, listed: true) = {
    show heading: it => block(width: 100%, align(center, it))
    heading(level: 1, numbering: none, outlined: listed, t)
  }
  let front(t, key) = {
    if named and has(key) { v(15mm); h(t); v(6mm); body(key); next() }
  }
  front(if ar { [الإهداء] } else { [Dedication] }, "dedication")
  front(if ar { [الشكر والتقدير] } else { [Acknowledgement] }, "acknowledgements")
  let summary(lang, key) = if has(key) {
    local(lang, {
      set par(leading: if lang { 7pt } else { 3pt }, spacing: 12pt, justify: true)
      if title(lang) != "" { ct(title(lang), size: 18pt, bold: true) }
      if person(lang) != "" { v(7pt); ct(person(lang)) }
      v(10pt)
      h(if lang { [الملخص] } else { [Abstract] })
      v(6pt)
      body(key)
    })
    next()
  }
  if ar { summary(true,"abstract"); summary(false,"abstract-en") }
  else { summary(false,"abstract"); summary(true,"abstract-en") }
  h(if ar { [فهرس المحتويات] } else { [TABLE OF CONTENTS] }, listed: false)
  outline(title: none, indent: 1em)
  context {
    let tables = figure.where(kind: table)
    let figures = figure.where(kind: image)
    if query(tables).len() > 0 { next(); h(if ar { [قائمة الجداول] } else { [LIST OF TABLES] }, listed: false); outline(title: none, target: tables) }
    if query(figures).len() > 0 { next(); h(if ar { [قائمة الأشكال] } else { [LIST OF FIGURES] }, listed: false); outline(title: none, target: figures) }
  }
  next()
  counter(page).update(1)
  set page(numbering: "1", header: context {
    let this = here().page()
    let starts = query(heading.where(level: 1)).any(h => h.location().page() == this)
    if not starts { align(center, counter(page).display("1")) }
  }, footer: none)
  set table(align: start + top)
  set figure(numbering: n => [#counter(heading).get().first().#n], gap: 8pt)
  show figure.where(kind: table): set figure(supplement: if ar { [جدول] } else { [Table] })
  show figure.where(kind: image): set figure(supplement: if ar { [شكل] } else { [Figure] })
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set text(size: 12pt, top-edge: 12pt)
  set math.equation(numbering: n => [(#counter(heading).get().first().#n)], supplement: if ar { [معادلة] } else { [Equation] })
  show footnote.entry: set text(size: 12pt, top-edge: 12pt)
  show footnote.entry: set par(leading: 6pt, spacing: 6pt)
  {
    set heading(numbering: "1.1", supplement: if ar { [فصل] } else { [Chapter] })
    show heading.where(level: 1): it => {
      next()
      counter(figure.where(kind: table)).update(0)
      counter(figure.where(kind: image)).update(0)
      counter(math.equation).update(0)
      block(width: 100%, above: 12pt, below: if ar { 6pt } else { 30mm }, sticky: true, align(center,it))
    }
    slots.body
  }
  if has("bibliography") { next(); h(if ar { [قائمة المراجع] } else { [REFERENCES] }); render-bib(slots.bibliography, leading: 5pt, entry-spacing: if ar { 14pt } else { 21pt }, hanging-indent: 1em) }
  if has("appendix") {
    next()
    h(if ar { [الملاحق] } else { [APPENDICES] })
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: if ar { [ملحق] } else { [Appendix] })
    set figure(numbering: n => [#numbering("A", counter(heading).get().first()).#n])
    set math.equation(numbering: n => [(#numbering("A", counter(heading).get().first()).#n)])
    show heading.where(level: 1): it => {
      counter(figure.where(kind: table)).update(0)
      counter(figure.where(kind: image)).update(0)
      counter(math.equation).update(0)
      it
    }
    body("appendix")
  }
  if alternate != "" {
    next()
    set page(numbering: none, header: none, footer: none, margin: (top: 25mm, bottom: 25mm, left: if ar { 35mm } else { 25mm }, right: if ar { 25mm } else { 35mm }))
    cover(not ar)
  }
}
