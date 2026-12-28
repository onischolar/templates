#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let ms = meta.lang_code == "ms"
  let t(m, e) = if ms { m } else { e }
  show: oni-academic-defaults.with(continued: (none, block(width: 100%, align(left, t([…sambungan], […continued]))), block(width: 100%, align(left, t([…sambungan], […continued])))))
  show: oni-figures
  let g(k, d: "") = meta.at(k, default: d)
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let p(k) = if meta.is_blind { "" } else { g(k) }
  let author = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let doctor = g("degree", d: "master") == "doctor"
  let partial = g("award_mode", d: "full") == "partial"
  let programme = if has(g("programme")) { g("programme") } else { if doctor { t("Doktor Falsafah", "Doctor of Philosophy") } else { t("Sarjana Sains", "Master of Science") } }
  let translated-degree = if has(g("programme_ms")) { g("programme_ms") } else { if doctor { "Doktor Falsafah" } else { "Sarjana" } }
  let fs = 12pt
  let single = 1.8pt
  let lead = 8.7pt
  let pitch = fs + lead
  let chapter = t([BAB], [CHAPTER])
  let app = t([Lampiran], [Appendix])
  let next() = pagebreak(weak: true)
  let first-marker = metadata("ukm-chapter-opening")
  let firstpage() = query(metadata.where(value: "ukm-chapter-opening")).any(m => m.location().page() == here().page())
  set document(title: meta.title, author: if has(author) { (author,) } else { () })
  set text(font: ("Times New Roman",) + latin-serif, size: fs, top-edge: fs, bottom-edge: 0pt, lang: if ms { "ms" } else { "en" }, region: "MY", fill: black, hyphenate: false)
  set par(first-line-indent: (amount: 12.7mm, all: false), leading: lead, spacing: lead, justify: true)
  set page(paper: "a4", margin: (left: 38mm, right: 25mm, top: 30mm, bottom: 40mm), numbering: none)
  let title-page(title, malay, deg, faculty) = {
    set text(size: fs, top-edge: fs, weight: "bold", lang: if malay { "ms" } else { "en" })
    set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
    align(center, {
      v(30mm)
      upper(title)
      v(1fr)
      upper(author)
      v(1fr)
      if malay {
        [TESIS YANG DIKEMUKAKAN #if partial { [UNTUK MEMENUHI SEBAHAGIAN DARIPADA SYARAT] } else { [UNTUK] } MEMPEROLEH IJAZAH \ #upper(deg)]
      } else {
        [THESIS SUBMITTED IN #if partial { [PARTIAL] } FULFILMENT OF THE REQUIREMENTS FOR THE DEGREE OF \ #upper(deg)]
      }
      v(1fr)
      if has(faculty) { upper(faculty); linebreak() }
      [UNIVERSITI KEBANGSAAN MALAYSIA]
      linebreak()
      upper(g("campus", d: "Bangi"))
      v(2 * single + fs)
      g("year")
    })
  }
  title-page(meta.title, ms, programme, g("faculty"))
  let two-covers = not ms and has(g("translated_title"))
  if two-covers {
    next()
    title-page(g("translated_title"), true, translated-degree, g("faculty_ms", d: g("faculty")))
  }
  next()
  counter(page).update(if two-covers { 3 } else { 2 })
  metadata("ukm-first-prelim")
  set page(margin: (left: 38mm, right: 25mm, top: 30mm, bottom: 25mm), numbering: "i", number-align: top+right, header-ascent: 50%, header: context align(right, if query(metadata.where(value: "ukm-first-prelim")).any(m => m.location().page() == here().page()) { if two-covers { [iii] } else { [ii] } } else { counter(page).display("i") }))
  let front(c, listed: true) = {
    show heading: set text(size: 11pt, top-edge: 11pt, weight: "bold")
    show heading: set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
    show heading: set block(width: 100%, sticky: true, above: 0pt, below: 2 * (fs + single))
    show heading: set align(center)
    heading(numbering: none, level: 1, outlined: listed, c)
  }
  {
    v(.8fr)
    front(t([PENGAKUAN], [DECLARATION]))
    set par(first-line-indent: 0pt, leading: single, spacing: single, justify: true)
    if has(s("declaration")) and not meta.is_blind { s("declaration") }
    else { t([Saya akui karya ini ialah hasil kerja saya sendiri kecuali nukilan dan ringkasan yang tiap-tiap satunya telah saya jelaskan sumbernya.], [I hereby declare that the work in this thesis is my own except for quotations and summaries which have been duly acknowledged.]) }
    v(15mm)
    grid(columns: (1fr, 1fr), align: (left+top, right+top), g("date"), [#upper(author) #if has(p("student_id")) { linebreak(); p("student_id") }])
    v(1fr)
  }
  next()
  if has(s("acknowledgements")) and not meta.is_blind {
    front(t([PENGHARGAAN], [ACKNOWLEDGEMENT]))
    set par(first-line-indent: 0pt, leading: single, spacing: single, justify: true)
    s("acknowledgements")
    next()
  }
  let abs(c, malay, title, keys) = if has(c) {
    set text(lang: if malay { "ms" } else { "en" }, region: "MY")
    set par(first-line-indent: 0pt, leading: single, spacing: single, justify: true)
    if has(title) {
      block(width: 100%, sticky: true, align(center, strong(upper(title))))
      v(single)
    }
    front(if malay { [ABSTRAK] } else { [ABSTRACT] })
    c
    if has(keys) { parbreak(); [#strong(if malay { [Kata kunci:] } else { [Keywords:] }) #keys] }
    next()
  }
  let same = if ms { s("abstract-ms") } else { s("abstract-en") }
  let primary = if has(s("abstract")) and has(same) { [#s("abstract")#parbreak()#same] } else if has(s("abstract")) { s("abstract") } else { same }
  let other = if ms { s("abstract-en") } else { s("abstract-ms") }
  let keys = meta.at("keywords_list", default: ()).join(", ")
  let translated-keys = if has(g("translated_keywords")) { g("translated_keywords") } else { meta.at("keywords_en_list", default: ()).join(", ") }
  abs(if ms { primary } else { other }, true, "", if ms { keys } else { translated-keys })
  abs(if ms { other } else { primary }, false, if ms { g("translated_title") } else { "" }, if ms { translated-keys } else { keys })
  front(t([KANDUNGAN], [TABLE OF CONTENTS]), listed: false)
  {
    set par(first-line-indent: 0pt, leading: single, spacing: 8pt, justify: false)
    show outline.entry: e => link(e.element.location(), block(width: 100%, inset: (left: (e.level - 1) * 7mm), above: if e.level == 1 { 6pt } else { 0pt }, below: 2pt, grid(columns: (1fr, auto), column-gutter: 8pt, align: (left+top, right+top), if e.level == 1 { strong([#e.prefix() #upper(e.body())]) } else { [#e.prefix() #e.body()] }, e.page())))
    outline(title: none, depth: 3)
  }
  next()
  let listing(c, target) = context if query(target).len() > 0 {
    front(c)
    set par(first-line-indent: 0pt, leading: single, spacing: 8pt)
    outline(title: none, target: target)
    next()
  }
  listing(t([SENARAI JADUAL], [LIST OF TABLES]), figure.where(kind: table))
  listing(t([SENARAI ILUSTRASI], [LIST OF ILLUSTRATIONS]), figure.where(kind: image))
  let prelim-slot(c, b) = if has(b) {
    front(c)
    set par(first-line-indent: 0pt, leading: single, spacing: single)
    b
    next()
  }
  prelim-slot(t([SENARAI SIMBOL], [LIST OF SYMBOLS]), s("symbols"))
  prelim-slot(t([SENARAI SINGKATAN], [LIST OF ABBREVIATIONS]), s("abbreviations"))
  prelim-slot(t([SENARAI TATANAMA], [NOMENCLATURE]), s("nomenclature"))
  prelim-slot(t([SENARAI ISTILAH], [GLOSSARY]), s("glossary"))
  prelim-slot(t([SENARAI KES], [LIST OF CASES]), s("cases"))
  prelim-slot(t([SENARAI STATUT], [LIST OF STATUTES]), s("statutes"))
  counter(page).update(1)
  set page(numbering: "1", number-align: top+right, header: context if not firstpage() { align(right, counter(page).display("1")) })
  counter(heading).update(0)
  set heading(numbering: (..ns) => {
    let nums = ns.pos()
    if nums.len() == 1 { [#chapter #numbering("I", nums.first())] }
    else if nums.len() <= 3 { numbering("1.1", ..nums) }
    else if nums.len() == 4 { numbering("(a)", nums.last()) }
    else if nums.len() == 5 { numbering("(i)", nums.last()) }
  }, supplement: t([Bahagian], [Section]))
  show heading.where(level: 1): set heading(supplement: none)
  show heading: set text(size: 11pt, top-edge: 11pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
  show heading: set block(width: 100%, sticky: true, above: pitch, below: pitch)
  show heading.where(level: 4): set heading(outlined: false)
  show heading.where(level: 5): set heading(outlined: false)
  show heading.where(level: 5): set text(style: "italic")
  show heading.where(level: 1): set block(above: 0pt, below: 2 * pitch - 11pt)
  show heading.where(level: 1): h => block(width: 100%, sticky: true, align(center, {
    v(20mm)
    if h.numbering != none { context counter(heading).display(h.numbering); v(2 * pitch - 11pt) }
    upper(h.body)
  }))
  set figure(numbering: n => [#counter(heading).get().first().#n], gap: 5pt)
  show figure.where(kind: table): set figure(supplement: t([Jadual], [Table]))
  show figure.where(kind: image): set figure(supplement: t([Rajah], [Figure]))
  show figure.caption: set text(size: 10pt, top-edge: 10pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt, justify: false)
  show figure: set block(above: pitch, below: pitch)
  show table.cell: set text(size: 10pt, top-edge: 10pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt, justify: false)
  set table(align: left+top)
  show footnote.entry: set text(size: 10pt, top-edge: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt)
  set math.equation(numbering: n => [(#counter(heading).get().first().#n)])
  let reset() = {
    counter(figure.where(kind: table)).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(math.equation).update(0)
  }
  let chapters(b) = {
    let out = ()
    let h = none
    let pre = ()
    let rest = ()
    let blank(x) = x in ([], [ ]) or x.func() == parbreak
    for x in b.at("children", default: (b,)) {
      if x.func() == heading and x.fields().at("depth", default: x.fields().at("level", default: 1)) == 1 {
        let last = rest.enumerate().filter(q => not blank(q.last())).last(default: none)
        let marks = if last != none and last.last().func() == (context []).func() { rest.slice(last.first()) } else { () }
        if marks.len() > 0 { rest = rest.slice(0, last.first()) }
        if h != none or rest.any(x => not blank(x)) { out.push((h, pre, rest)) }
        h = x
        pre = marks
        rest = ()
      } else { rest.push(x) }
    }
    if h != none or rest.len() > 0 { out.push((h, pre, rest)) }
    out
  }
  if has(s("body")) {
    for (i, (h, pre, b)) in chapters(s("body")).enumerate() {
      if h != none {
        if i > 0 { next() }
        first-marker
        reset()
        pre.join()
        h
      }
      b.join()
    }
  }
  if has(s("bibliography")) or has(s("bib_manual")) {
    next()
    front(t([RUJUKAN], [REFERENCES]))
    set par(first-line-indent: 0pt, leading: single, spacing: 8pt, justify: false)
    if has(s("bibliography")) { render-bib(s("bibliography"), size: fs, leading: single, entry-spacing: 8pt, hanging-indent: .5in) } else { s("bib_manual") }
  }
  if has(s("appendix")) {
    next()
    counter(heading).update(0)
    set heading(numbering: (..ns) => if ns.pos().len() == 1 { [#upper(app) #numbering("A", ns.pos().first())] } else { numbering("A.1", ..ns.pos()) }, supplement: app)
    show heading.where(level: 1): h => block(width: 100%, sticky: true, align(center, {
      context counter(heading).display(h.numbering)
      linebreak()
      h.body
    }))
    set figure(numbering: n => [#numbering("A", counter(heading).get().first()).#n])
    set math.equation(numbering: n => [(#numbering("A", counter(heading).get().first()).#n)])
    for (i, (h, pre, b)) in chapters(s("appendix")).enumerate() {
      if i > 0 { next() }
      reset()
      pre.join()
      if h == none { heading(level: 1, []) } else { h }
      b.join()
    }
  }
}
