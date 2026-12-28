#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let ms = meta.lang_code == "ms"
  let t(m, e) = if ms { m } else { e }
  // The guide requires the number only, not the first-page descriptive caption, on continuation pages.
  let continuation(page, last) = if page > 0 {
    context {
      let f = query(figure.where(kind: table).before(here())).last(default: none)
      if f != none and f.caption != none {
        let n = f.caption.counter.at(f.location())
        block(width: 100%, align(center, [#f.supplement #numbering(f.numbering, ..n). #t([Sambungan], [Continued])]))
      }
    }
  }
  show: oni-academic-defaults.with(continued: continuation)
  show: oni-figures
  let g(k, d: "") = meta.at(k, default: d)
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let author = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let doctor = g("degree", d: "master") == "doctor"
  let programme = if has(g("programme")) { g("programme") } else { if doctor { t("Doktor Falsafah", "Doctor of Philosophy") } else { t("Sarjana Sains", "Master of Science") } }
  let sans = g("font_style", d: "serif") == "sans"
  let fs = if sans { 11pt } else { 12pt }
  let font = if sans { ("Arial",) + latin-sans } else { ("Times New Roman",) + latin-serif }
  let lead = fs * 1.3
  let single = fs * .15
  let pitch = fs + lead
  let next() = pagebreak(weak: true)
  let chapter = t([BAB], [CHAPTER])
  let app = t([Lampiran], [Appendix])
  set document(title: meta.title, author: if has(author) { (author,) } else { () })
  set text(font: font, size: fs, top-edge: fs, bottom-edge: 0pt, lang: if ms { "ms" } else { "en" }, region: "MY", fill: black)
  set par(first-line-indent: (amount: .5in, all: false), leading: lead, spacing: lead, justify: true)
  set page(paper: "a4", margin: (left: 4cm, right: 2.5cm, y: 2.5cm), numbering: none)
  {
    set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
    set text(size: 18pt, top-edge: 18pt, weight: "bold")
    align(center, {
      upper(meta.title)
      v(1fr)
      upper(author)
      v(.65fr)
      [UNIVERSITI SAINS MALAYSIA]
      v(.45fr)
      g("year")
    })
  }
  next()
  {
    set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
    align(center, {
      text(size: 18pt, top-edge: 18pt, weight: "bold", upper(meta.title))
      v(1fr)
      if has(author) {
        t([oleh], [by])
        v(.5fr)
        text(size: 16pt, top-edge: 16pt, weight: "bold", upper(author))
      }
      v(.8fr)
      strong(if ms { [Tesis yang dikemukakan bagi memenuhi syarat \ untuk memperoleh ijazah \ #programme] } else { [Thesis submitted in fulfilment of the requirements \ for the degree of \ #programme] })
      v(.4fr)
      strong(g("date"))
    })
  }
  next()
  counter(page).update(2)
  metadata("usm-first-prelim")
  set page(numbering: "i", number-align: bottom+center, footer-descent: 40%, footer: context align(center, if query(metadata.where(value: "usm-first-prelim")).any(m => m.location().page() == here().page()) { [ii] } else { counter(page).display("i") }))
  let front(c, listed: true) = {
    show heading: set text(size: fs, top-edge: fs, weight: "bold")
    show heading: set par(first-line-indent: 0pt, leading: single, spacing: single)
    show heading: set block(width: 100%, sticky: true, above: 0pt, below: pitch)
    show heading: set align(center)
    heading(numbering: none, level: 1, outlined: listed, c)
  }
  if has(s("acknowledgements")) and not meta.is_blind {
    front(t([PENGHARGAAN], [ACKNOWLEDGEMENT]))
    s("acknowledgements")
    next()
  }
  front(t([ISI KANDUNGAN], [TABLE OF CONTENTS]), listed: false)
  {
    set par(first-line-indent: 0pt, leading: single, spacing: 8pt, justify: false)
    show outline.entry: e => link(e.element.location(), block(width: 100%, inset: (left: (e.level - 1) * 7mm), above: if e.level == 1 { 7pt } else { 0pt }, below: 2pt, grid(columns: (1fr, auto), column-gutter: 8pt, align: (left+top, right+top), [#e.prefix() #e.body()], e.page())))
    outline(title: none, depth: 4)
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
  let section(c, b) = if has(b) { front(c); b; next() }
  section(t([SENARAI SIMBOL], [LIST OF SYMBOLS]), s("symbols"))
  section(t([SENARAI SINGKATAN], [LIST OF ABBREVIATIONS]), s("abbreviations"))
  let abs(c, malay, title, keys) = if has(c) {
    set text(lang: if malay { "ms" } else { "en" }, region: "MY")
    set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
    if has(title) {
      block(width: 100%, sticky: true, {
        set par(justify: false, first-line-indent: 0pt, leading: single)
        align(center, strong(upper(title)))
      })
      v(lead)
    }
    front(if malay { [ABSTRAK] } else { [ABSTRACT] })
    c
    if has(keys) { parbreak(); [#strong(if malay { [Kata kunci:] } else { [Keywords:] }) #keys] }
    next()
  }
  let same = if ms { s("abstract-ms") } else { s("abstract-en") }
  let primary = if has(s("abstract")) and has(same) { [#s("abstract")#parbreak()#same] } else if has(s("abstract")) { s("abstract") } else { same }
  let second = if ms { s("abstract-en") } else { s("abstract-ms") }
  let keys = meta.at("keywords_list", default: ()).join(", ")
  let keys2 = if has(g("translated_keywords")) { g("translated_keywords") } else { meta.at("keywords_en_list", default: ()).join(", ") }
  abs(if ms { primary } else { second }, true, if ms { meta.title } else { g("translated_title") }, if ms { keys } else { keys2 })
  abs(if ms { second } else { primary }, false, if ms { g("translated_title") } else { meta.title }, if ms { keys2 } else { keys })
  counter(page).update(1)
  set page(numbering: "1", number-align: bottom+center, footer: context align(center, counter(page).display("1")))
  counter(heading).update(0)
  set heading(numbering: (..ns) => {
    let nums = ns.pos()
    if nums.len() == 1 { [#chapter #nums.first()] }
    else if nums.len() <= 3 { numbering("1.1", ..nums) }
    else if nums.len() == 4 { numbering("(a)", nums.last()) }
    else if nums.len() == 5 { numbering("(i)", nums.last()) }
  }, supplement: t([Bahagian], [Section]))
  show heading.where(level: 1): set heading(supplement: none)
  show heading: set text(size: fs, top-edge: fs, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
  show heading: set block(width: 100%, sticky: true, above: pitch, below: lead)
  show heading.where(level: 4): set text(style: "italic")
  show heading.where(level: 5): set heading(outlined: false)
  show heading.where(level: 1): set block(above: 0pt, below: pitch)
  show heading.where(level: 1): h => block(width: 100%, sticky: true, align(center, {
    if h.numbering != none { context counter(heading).display(h.numbering); linebreak() }
    upper(h.body)
  }))
  set figure(numbering: n => [#counter(heading).get().first().#n], gap: single)
  show figure.where(kind: table): set figure(supplement: t([Jadual], [Table]))
  show figure.where(kind: image): set figure(supplement: t([Rajah], [Figure]))
  show figure.caption: set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
  show figure: set block(above: pitch, below: pitch)
  set table(align: left+top)
  show table.cell: set text(size: fs - 1pt, top-edge: fs - 1pt)
  show table.cell: set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
  show footnote.entry: set text(size: fs - 2pt, top-edge: fs - 2pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: single, spacing: single)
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
    for (i, (h, pre, body)) in chapters(s("body")).enumerate() {
      if h != none {
        if i > 0 { next() }
        reset()
        pre.join()
        h
      }
      body.join()
    }
  }
  if has(s("bibliography")) or has(s("bib_manual")) {
    next()
    front(t([RUJUKAN], [REFERENCES]))
    set par(first-line-indent: 0pt, leading: single, spacing: lead)
    if has(s("bibliography")) { render-bib(s("bibliography"), size: fs, leading: single, entry-spacing: lead, hanging-indent: .5in) } else { s("bib_manual") }
  }
  if has(s("appendix")) {
    next()
    set page(footer: [])
    v(1fr)
    front(t([LAMPIRAN], [APPENDICES]))
    v(1fr)
    next()
    set page(footer: context align(center, counter(page).display("1")))
    counter(heading).update(0)
    set heading(numbering: (..ns) => if ns.pos().len() == 1 { [#app #numbering("A", ns.pos().first())] } else { numbering("A.1", ..ns.pos()) }, supplement: app)
    show heading.where(level: 1): h => block(width: 100%, sticky: true, align(center, context [#counter(heading).display(h.numbering) #h.body]))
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
  if has(s("publications")) and not meta.is_blind { next(); front(t([SENARAI PENERBITAN], [LIST OF PUBLICATIONS])); s("publications") }
}
