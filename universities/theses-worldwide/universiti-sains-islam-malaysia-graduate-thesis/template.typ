#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let ms = false
  let t(m, e) = if ms { m } else { e }
  let continuation(page, last) = if page > 0 {
    context {
      let f = query(figure.where(kind: table).before(here())).last(default: none)
      if f != none and f.caption != none {
        let n = f.caption.counter.at(f.location())
        block(width: 100%, align(center, [#f.supplement #numbering(f.numbering, ..n), continued]))
      }
    }
  }
  show: oni-academic-defaults.with(continued: continuation)
  show: oni-figures
  let g(k, d: "") = meta.at(k, default: d)
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let p(k) = if meta.is_blind { "" } else { g(k) }
  let author = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let doctor = g("degree", d: "master") == "doctor"
  let programme = if has(g("programme")) { g("programme") } else { if doctor { t("Doktor Falsafah", "Doctor of Philosophy") } else { t("Sarjana Sains", "Master of Science") } }
  let fs = 12pt
  let single = 1.8pt
  let lead = 15.6pt
  let pitch = fs + lead
  let chapter = t([BAB], [CHAPTER])
  let app = t([Lampiran], [Appendix])
  let next() = pagebreak(weak: true)
  let first-marker = metadata("usim-chapter-opening")
  let firstpage() = query(metadata.where(value: "usim-chapter-opening")).any(m => m.location().page() == here().page())
  set document(title: meta.title, author: if has(author) { (author,) } else { () })
  set text(font: ("Times New Roman",) + latin-serif, size: fs, top-edge: fs, bottom-edge: 0pt, lang: if ms { "ms" } else { "en" }, region: "MY", fill: black, hyphenate: false)
  set par(first-line-indent: (amount: 12.7mm, all: false), leading: lead, spacing: lead, justify: true)
  set page(paper: "a4", margin: (left: 40mm, right: 25mm, top: 60mm, bottom: 40mm), numbering: none)
  {
    set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
    align(center, {
      text(size: 14pt, top-edge: 14pt, weight: "bold", upper(meta.title))
      v(1fr)
      author
      v(1fr)
      [Thesis submitted in #if g("fulfilment", d: "partial") == "partial" { [partial ] }fulfilment of the requirements for the degree of]
      parbreak()
      upper(programme)
      v(1fr)
      [UNIVERSITI SAINS ISLAM MALAYSIA]
      v(1fr)
      g("date")
    })
  }
  next()
  counter(page).update(2)
  metadata("usim-first-prelim")
  set page(margin: (left: 38mm, right: 25mm, top: 30mm, bottom: 25mm), numbering: "i", number-align: bottom+center, footer: context align(center, if query(metadata.where(value: "usim-first-prelim")).any(m => m.location().page() == here().page()) { [ii] } else { counter(page).display("i") }))
  let front(c, listed: true) = {
    show heading: set text(size: 12pt, top-edge: 12pt, weight: "bold")
    show heading: set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
    show heading: set block(width: 100%, sticky: true, above: 0pt, below: 2 * (fs + single))
    show heading: set align(center)
    heading(numbering: none, level: 1, outlined: listed, c)
  }
  {
    front([AUTHOR DECLARATION])
    set par(first-line-indent: 0pt, leading: single, spacing: single, justify: true)
    if has(s("declaration")) and not meta.is_blind { s("declaration") }
    else { t([Saya akui karya ini ialah hasil kerja saya sendiri kecuali nukilan dan ringkasan yang tiap-tiap satunya telah saya jelaskan sumbernya.], [I hereby declare that the work in this thesis is my own except for quotations and summaries which have been duly acknowledged.]) }
    v(15mm)
    grid(columns: (1fr, 1fr), align: left+top, [Date: #g("declaration_date")], [Signature: #line(length: 32mm) \ Name: #author \ Matric No: #p("student_id") #if has(p("address")) { linebreak(); [Address: #p("address")] }])
    }
  next()
  if has(s("acknowledgements")) and not meta.is_blind {
    front(t([PENGHARGAAN], [ACKNOWLEDGEMENT]))
    set par(first-line-indent: 0pt, leading: single, spacing: single, justify: true)
    s("acknowledgements")
    next()
  }
  let abs(c, lang, title) = if has(c) {
    set text(lang: lang, region: if lang == "ar" { "SA" } else { "MY" })
    set par(first-line-indent: 0pt, leading: single, spacing: single, justify: true)
    if lang == "ar" {
      set text(font: ("Traditional Arabic",) + latin-serif, size: 16pt, top-edge: 16pt, bottom-edge: 0pt, dir: rtl)
      set par(first-line-indent: 0pt, leading: 2.4pt, spacing: 2.4pt, justify: true)
      show heading: h => block(width: 100%, sticky: true, align(center, strong(title)))
      heading(numbering: none, level: 1, outlined: true, [AL-MULAKHKHAS])
      v(12pt)
      c
    } else {
      front(title)
      c
      if lang == "en" {
        let keys = meta.at("keywords_list", default: ()).join(", ")
        if has(keys) { parbreak(); [#strong([Keywords:]) #keys] }
      }
    }
    next()
  }
  let mainabs = if has(s("abstract")) and has(s("abstract-en")) { [#s("abstract")#parbreak()#s("abstract-en")] } else if has(s("abstract")) { s("abstract") } else { s("abstract-en") }
  abs(s("abstract-ms"), "ms", [ABSTRAK])
  abs(mainabs, "en", [ABSTRACT])
  abs(s("abstract-ar"), "ar", [الملخص])
  front(t([KANDUNGAN], [TABLE OF CONTENTS]), listed: false)
  {
    set par(first-line-indent: 0pt, leading: single, spacing: 8pt, justify: false)
    show outline.entry: e => link(e.element.location(), block(width: 100%, inset: (left: (e.level - 1) * 7mm), above: if e.level == 1 { 6pt } else { 0pt }, below: 2pt, grid(columns: (1fr, auto), column-gutter: 8pt, align: (left+top, right+top), if e.level == 1 { strong([#if e.element.supplement == app { [APPENDIX ] }#e.prefix() #upper(e.body())]) } else { [#e.prefix() #e.body()] }, e.page())))
    outline(title: none, depth: 3)
  }
  next()
  let listing(c, target) = context if query(target).len() >= 3 {
    front(c)
    set par(first-line-indent: 0pt, leading: single, spacing: 8pt)
    outline(title: none, target: target)
    next()
  }
  listing([LIST OF TABLES], figure.where(kind: table))
  listing([LIST OF FIGURES], figure.where(kind: image))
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
  let prelim-slot(c, b) = if has(b) {
    front(c)
    set par(first-line-indent: 0pt, leading: single, spacing: single)
    b
    next()
  }
  prelim-slot([LIST OF CASES], s("cases"))
  prelim-slot([LIST OF STATUTES], s("statutes"))
  if has(s("appendix")) { context {
    front([LIST OF APPENDICES])
    set par(first-line-indent: 0pt, leading: single, spacing: 8pt)
    for (i, (h, pre, b)) in chapters(s("appendix")).enumerate() {
      let m = query(metadata.where(value: "usim-appendix-" + str(i))).first(default: none)
      if m != none {
        link(m.location(), grid(columns: (auto, 1fr, auto), align: left+top, column-gutter: 8pt, [Appendix #str(i + 1)], if h == none { [] } else { h.body }, str(counter(page).at(m.location()).first())))
      }
    }
    next()
  } }

  prelim-slot([LIST OF UNITS OF MEASUREMENT], s("units"))
  prelim-slot([LIST OF SYMBOLS], s("symbols"))
  prelim-slot([LIST OF EQUATIONS], s("equations"))
  prelim-slot([TRANSLITERATIONS], s("transliterations"))
  prelim-slot([LIST OF ABBREVIATIONS], s("abbreviations"))
  counter(page).update(1)
  set page(numbering: "1", number-align: bottom+center, footer: context align(center, counter(page).display("1")))
  counter(heading).update(0)
  set heading(numbering: (..ns) => {
    let nums = ns.pos()
    if nums.len() == 1 { [#chapter #numbering("1", nums.first())] }
    else if nums.len() <= 3 { numbering("1.1", ..nums) }
    else if nums.len() == 4 { numbering("(a)", nums.last()) }
    else if nums.len() == 5 { numbering("(i)", nums.last()) }
  }, supplement: t([Bahagian], [Section]))
  show heading.where(level: 1): set heading(supplement: none)
  show heading: set text(size: 12pt, top-edge: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
  show heading: set block(width: 100%, sticky: true, above: pitch, below: pitch)
  show heading.where(level: 4): set heading(outlined: false)
  show heading.where(level: 5): set heading(outlined: false)
  show heading.where(level: 5): set text(style: "italic")
  show heading.where(level: 1): set block(above: 0pt, below: pitch)
  show heading.where(level: 1): h => block(width: 100%, sticky: true, align(center, {
    v(10mm)
    if h.numbering != none { context counter(heading).display(h.numbering); v(pitch) }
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
  set footnote.entry(separator: line(length: 40mm))
  show footnote.entry: set text(size: 10pt, top-edge: 10pt)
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
    set heading(numbering: "1.1", supplement: app)
    show heading.where(level: 1): set heading(supplement: app)
    show heading.where(level: 1): h => block(width: 100%, sticky: true, align(center, {
      [APPENDIX #context counter(heading).display(h.numbering)]
      linebreak()
      h.body
    }))
    set figure(numbering: n => [Appendix #numbering("1", counter(heading).get().first()).#n])
    set math.equation(numbering: n => [(Appendix #numbering("1", counter(heading).get().first()).#n)])
    for (i, (h, pre, b)) in chapters(s("appendix")).enumerate() {
      if i > 0 { next() }
      reset()
      metadata("usim-appendix-" + str(i))
      pre.join()
      if h == none { heading(level: 1, []) } else { h }
      b.join()
    }
  }
}
