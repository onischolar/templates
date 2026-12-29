#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let ms = meta.lang_code == "ms"
  let t(m, e) = if ms { m } else { e }
  show: oni-academic-defaults.with(continued: (none, t("(Sambungan)", "(Continued)"), t("(Sambungan)", "(Continued)")), repeat-caption: true)
  show: oni-figures
  let g(k, d: "") = meta.at(k, default: d)
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let p(k) = if meta.is_blind { "" } else { g(k) }
  let author = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let doctor = g("degree", d: "master") == "doctor"
  let programme = if has(g("programme")) { g("programme") } else { if doctor { t("Doktor Falsafah", "Doctor of Philosophy") } else { t("Sarjana Sains", "Master of Science") } }
  let fs = 11pt
  let single = fs * .15
  let lead = fs * .725
  let pitch = fs + lead
  let chapter = t([BAB], [CHAPTER])
  let app = t([Lampiran], [Appendix])
  let next() = pagebreak(weak: true)
  let first-marker = metadata("ums-chapter-opening")
  let firstpage() = query(metadata.where(value: "ums-chapter-opening")).any(m => m.location().page() == here().page())
  set document(title: meta.title, author: if has(author) { (author,) } else { () })
  set text(font: ("Tahoma",) + latin-sans, size: fs, top-edge: fs, bottom-edge: 0pt, lang: if ms { "ms" } else { "en" }, region: "MY", fill: black, hyphenate: false)
  set par(first-line-indent: (amount: 12.7mm, all: false), leading: lead, spacing: lead, justify: true)
  set page(paper: "a4", margin: (left: 38mm, right: 28mm, top: 60mm, bottom: 60mm), numbering: none)
  metadata("ums-title-page")
  align(center, {
    set par(first-line-indent: 0pt, leading: 2.7pt, spacing: 2.7pt, justify: false)
    set text(size: 18pt, top-edge: 18pt, weight: "bold")
    upper(meta.title)
    v(1fr)
    upper(author)
    v(1fr)
    text(size: 18pt, top-edge: 18pt, if ms { [TESIS INI DISERAHKAN UNTUK MEMENUHI KEPERLUAN PENGIJAZAHAN \ IJAZAH #upper(programme)] } else { [THESIS SUBMITTED IN FULFILMENT OF THE REQUIREMENTS FOR THE DEGREE OF \ #upper(programme)] })
    v(1fr)
    if has(g("faculty")) { upper(g("faculty")); linebreak() }
    [UNIVERSITI MALAYSIA SABAH]
    linebreak()
    g("year")
  })
  next()
  counter(page).update(2)
  metadata("ums-first-prelim")
  set page(margin: (left: 38mm, right: 28mm, y: 28mm), numbering: "i", number-align: bottom+center, footer: context align(center, if query(metadata.where(value: "ums-first-prelim")).any(m => m.location().page() == here().page()) { [ii] } else { counter(page).display("i") }))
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
  let front(c, listed: true) = {
    show heading: set text(size: 14pt, top-edge: 14pt, weight: "bold")
    show heading: set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
    show heading: set block(width: 100%, sticky: true, above: 0pt, below: 2 * (fs + single))
    show heading: set align(center)
    heading(numbering: none, level: 1, outlined: listed, c)
  }
  {
    front(t([PENGAKUAN], [DECLARATION]))
    set par(first-line-indent: 0pt, leading: single, spacing: single, justify: true)
    if has(s("declaration")) and not meta.is_blind { s("declaration") }
    else { t([Saya akui karya ini ialah hasil kerja saya sendiri kecuali nukilan dan ringkasan yang tiap-tiap satunya telah saya jelaskan sumbernya.], [I hereby declare that the work in this thesis is my own except for quotations and summaries which have been duly acknowledged.]) }
    v(15mm)
    grid(columns: (1fr, 1fr), align: (left+top, right+top), g("date"), [#upper(author) #if has(p("student_id")) { linebreak(); p("student_id") }])
    }
  next()
  if not meta.is_blind and (has(s("approval")) or has(p("advisor")) or has(p("student_id"))) {
    front(t([PENGESAHAN], [CERTIFICATION]))
    set par(first-line-indent: 0pt, leading: single, spacing: 7pt)
    let fields = ((t([NAMA], [NAME]), author), (t([NO. MATRIK], [STUDENT ID]), p("student_id")), (t([TAJUK], [TITLE]), meta.title), (t([IJAZAH], [DEGREE]), programme), (t([BIDANG], [FIELD]), g("field")), (t([TARIKH VIVA], [VIVA DATE]), g("defense_date")))
    grid(columns: (34mm, 4mm, 1fr), align: left+top, row-gutter: 8pt, ..fields.filter(pair => has(pair.last())).map(pair => (strong(pair.first()), [:], par(justify: false, first-line-indent: 0pt, pair.last()))).flatten())
    if has(s("approval")) { parbreak(); s("approval") }
    if has(p("advisor")) { v(18mm); align(right, [#line(length: 45mm) \ #p("advisor")]) }
    next()
  }
  if has(s("acknowledgements")) and not meta.is_blind {
    front(t([PENGHARGAAN], [ACKNOWLEDGEMENT]))
    set par(first-line-indent: 0pt, leading: single, spacing: single, justify: true)
    s("acknowledgements")
    next()
  }
  let abs(c, malay, title, keys) = if has(c) {
    set text(lang: if malay { "ms" } else { "en" }, region: "MY")
    set par(first-line-indent: 0pt, leading: single, spacing: single, justify: true)
    front(if malay { [ABSTRAK] } else { [ABSTRACT] })
    if has(title) {
      block(width: 100%, sticky: true, align(center, strong(upper(title))))
      v(single)
    }
    c
    if has(keys) { parbreak(); [#strong(if malay { [Kata kunci:] } else { [Keywords:] }) #keys] }
    next()
  }
  let same = if ms { s("abstract-ms") } else { s("abstract-en") }
  let primary = if has(s("abstract")) and has(same) { [#s("abstract")#parbreak()#same] } else if has(s("abstract")) { s("abstract") } else { same }
  let other = if ms { s("abstract-en") } else { s("abstract-ms") }
  let keys = meta.at("keywords_list", default: ()).join(", ")
  let translated-keys = if has(g("translated_keywords")) { g("translated_keywords") } else { meta.at("keywords_en_list", default: ()).join(", ") }
  abs(primary, ms, "", keys)
  abs(other, not ms, g("translated_title"), translated-keys)
  front(t([SENARAI KANDUNGAN], [TABLE OF CONTENTS]))
  {
    set par(first-line-indent: 0pt, leading: single, spacing: 8pt, justify: false)
    show outline.entry: e => link(e.element.location(), block(width: 100%, inset: (left: (e.level - 1) * 7mm), above: if e.level == 1 { 6pt } else { 0pt }, below: 2pt, grid(columns: (1fr, auto), column-gutter: 8pt, align: (left+top, right+top), if e.level == 1 { strong([#e.prefix() #upper(e.body())]) } else { [#e.prefix() #e.body()] }, e.page())))
    context {
      let loc = query(metadata.where(value: "ums-title-page")).first().location()
      link(loc, block(width: 100%, below: 2pt, grid(columns: (1fr, auto), align: (left+top, right+top), strong(t([TAJUK], [TITLE])), [i])))
    }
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
  listing(t([SENARAI RAJAH], [LIST OF FIGURES]), figure.where(kind: image))
  let prelim-slot(c, b) = if has(b) {
    front(c)
    set par(first-line-indent: 0pt, leading: single, spacing: single)
    b
    next()
  }
  prelim-slot(t([SENARAI SIMBOL], [LIST OF SYMBOLS]), s("symbols"))
  prelim-slot(t([SENARAI SINGKATAN], [LIST OF ABBREVIATIONS]), s("abbreviations"))
  prelim-slot(t([SENARAI ISTILAH], [GLOSSARY]), s("glossary"))
  if has(s("appendix")) {
    context {
      front(t([SENARAI LAMPIRAN], [LIST OF APPENDICES]))
      set par(first-line-indent: 0pt, leading: single, spacing: 8pt)
      for (i, (h, pre, b)) in chapters(s("appendix")).enumerate() {
        let m = query(metadata.where(value: "ums-appendix-" + str(i))).first(default: none)
        if m != none {
          let loc = m.location()
          link(loc, grid(columns: (auto, 1fr, auto), column-gutter: 8pt, align: left+top, [#app #numbering("A", i + 1)], if h == none { [] } else { h.body }, str(counter(page).at(loc).first())))
        }
      }
      next()
    }
  }
  counter(page).update(1)
  set page(numbering: "1", number-align: bottom+center, footer: context if not firstpage() { align(center, counter(page).display("1")) })
  counter(heading).update(0)
  set heading(numbering: (..ns) => {
    let nums = ns.pos()
    if nums.len() == 1 { [#chapter #numbering("1", nums.first())] }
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
  show heading.where(level: 1): set text(size: 14pt, top-edge: 14pt)
  show heading.where(level: 1): set block(above: 0pt, below: pitch)
  show heading.where(level: 1): h => block(width: 100%, sticky: true, align(center, {
    v(28mm)
    if h.numbering != none { context counter(heading).display(h.numbering); v(pitch) }
    upper(h.body)
  }))
  set figure(numbering: n => [#counter(heading).get().first().#n], gap: 5pt)
  show figure.where(kind: table): set figure(supplement: t([Jadual], [Table]))
  show figure.where(kind: image): set figure(supplement: t([Rajah], [Figure]))
  show figure.caption: set text(size: 11pt, top-edge: 11pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt, justify: false)
  show figure.caption: set block(width: 100%)
  show figure.caption.where(kind: table): set align(center)
  show figure.caption.where(kind: image): set align(left)
  show figure: set block(above: pitch, below: pitch)
  show table.cell: set text(size: 10pt, top-edge: 10pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt, justify: false)
  set table(align: left+top)
  show footnote.entry: set text(size: 9pt, top-edge: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt)
  set math.equation(numbering: n => [(#counter(heading).get().first().#n)])
  let reset() = {
    counter(figure.where(kind: table)).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(math.equation).update(0)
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
      metadata("ums-appendix-" + str(i))
      pre.join()
      if h == none { heading(level: 1, []) } else { h }
      b.join()
    }
  }
}
