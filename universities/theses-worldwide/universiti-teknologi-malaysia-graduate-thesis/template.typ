#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(continued: (none, if meta.lang_code == "ms" { "(sambungan)" } else { "continued" }, if meta.lang_code == "ms" { "(sambungan)" } else { "continued" }), repeat-caption: true)
  show: oni-figures
  let get(k, d: "") = meta.at(k, default: d)
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let ms = meta.lang_code == "ms"
  let t(m, e) = if ms { m } else { e }
  let fs = 12pt
  let single = 1.8pt
  let lead = 8.7pt
  let pitch = fs + lead
  let university = "Universiti Teknologi Malaysia"
  let candidate = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let private(k) = if meta.is_blind { "" } else { get(k) }
  let degree = get("degree", d: "master")
  let doctor = degree in ("doctoral", "doctoral-mixed")
  let mixed = degree in ("master-mixed", "doctoral-mixed")
  let programme = if has(get("programme")) { get("programme") } else { if doctor { t("DOKTOR FALSAFAH", "DOCTOR OF PHILOSOPHY") } else { t("SARJANA", "MASTER’S DEGREE") } }
  let kind = if mixed { t("Disertasi", "Dissertation") } else { t("Tesis", "Thesis") }
  let chapter = t("BAB", "CHAPTER")
  let appendix = t("Lampiran", "Appendix")
  let leftmargin = 3.25cm
  let rightmargin = 3.25cm
  let vertical = 2.5cm
  let blankfield(c) = if has(c) { c } else { line(length: 65%, stroke: .45pt) }
  let next() = pagebreak(weak: true)
  set document(title: meta.title, author: if has(candidate) { (candidate,) } else { () })
  set text(font: ("Times New Roman",) + latin-serif, size: fs, lang: if ms { "ms" } else { "en" }, region: "MY", top-edge: fs, bottom-edge: 0pt, fill: black)
  set par(justify: true, leading: lead, spacing: lead, first-line-indent: (amount: .5in, all: false))
  set page(paper: "a4", margin: (left: leftmargin, right: rightmargin, y: vertical), numbering: none)
  let award = if ms {
    [#kind dikemukakan bagi memenuhi #if mixed { [sebahagian daripada] } syarat penganugerahan ijazah #programme]
  } else {
    [#kind submitted in #if mixed { [partial] } fulfilment of the requirements for the degree of #programme]
  }
  if not meta.is_blind {
    set par(first-line-indent: 0pt, leading: single, spacing: 8pt, justify: false)
    align(center, strong([UNIVERSITI TEKNOLOGI MALAYSIA]))
    align(center, strong(t([PERAKUAN TESIS], [DECLARATION OF THESIS])))
    v(10mm)
    grid(columns: (auto, 1fr), align: left+top, column-gutter: 8pt, row-gutter: 8pt,
      t([Nama penuh:], [Author’s full name:]), candidate,
      t([No. Matrik:], [Student’s matric no.:]), private("student_id"),
      t([Tajuk tesis:], [Thesis title:]), upper(meta.title))
    v(6mm)
    t([Klasifikasi tesis:], [Thesis classification:])
    for (key, label) in (("open", t([AKSES TERBUKA], [OPEN ACCESS])), ("restricted", t([TERHAD], [RESTRICTED])), ("confidential", t([SULIT], [CONFIDENTIAL]))) {
      [#if get("access", d: "open") == key { [☒] } else { [☐] } #label]
      parbreak()
    }
    v(12mm)
    t([Tandatangan pelajar:], [Student signature:])
    v(12mm)
    line(length: 55%, stroke: .5pt)
    v(10mm)
    t([Diluluskan oleh penyelia:], [Approved by supervisor:])
    v(12mm)
    line(length: 55%, stroke: .5pt)
    private("advisor")
    next()
    align(center, strong(t([PERAKUAN PENYELIA], [DECLARATION BY SUPERVISOR])))
    v(35mm)
    t([Saya mengesahkan bahawa tesis ini mencukupi dari segi skop dan kualiti untuk penganugerahan ijazah #programme.], [I certify that I have read this thesis and consider it sufficient in scope and quality for the award of #programme.])
    v(22mm)
    line(length: 60%, stroke: .5pt)
    parbreak()
    private("advisor")
    next()
    if has(s("approval")) {
      align(center, strong(t([PENGESAHAN PEPERIKSAAN], [CERTIFICATION OF EXAMINATION])))
      s("approval")
      next()
    }
  }
  {
    set par(justify: false, first-line-indent: 0pt, leading: single, spacing: single)
    set text(size: fs, top-edge: fs)
    align(center, {
      strong(upper(meta.title))
      v(1fr)
      upper(candidate)
      v(1fr)
      { award }
      v(.65fr)
      if has(get("school")) { get("school"); linebreak() }
      if has(get("faculty")) { { get("faculty") }; linebreak() }
      { university }
      v(.5fr)
      if has(get("date")) { upper(get("date")) }
    })
  }
  next()
  set page(numbering: "i", number-align: bottom+center, footer-descent: 30%)
  counter(page).update(3)
  let front(c, listed: true) = {
    set par(first-line-indent: 0pt, leading: single, spacing: single)
    show heading: set text(size: fs, weight: "bold")
    show heading: set align(center)
    show heading: set block(width: 100%, above: 0pt, below: pitch, sticky: true)
    heading(level: 1, numbering: none, outlined: listed, c)
  }
  let declaration() = {
    front({ t([PERAKUAN], [DECLARATION]) })
    set par(first-line-indent: 0pt, leading: single, spacing: 8pt)
    if has(s("declaration")) and not meta.is_blind { s("declaration") }
    else {
      if ms { [Saya mengaku bahawa #kind ini merupakan hasil penyelidikan saya sendiri kecuali yang dinyatakan dalam rujukan. Karya ini tidak diterima atau dikemukakan bagi mana-mana ijazah lain.] }
      else { [I declare that this #kind entitled “#meta.title” is the result of my own research except as cited in the references. The #kind has not been accepted for any degree and is not concurrently submitted in candidature of any other degree.] }
    }
    v(18mm)
    grid(columns: (auto, 1fr), align: left+top, column-gutter: 8pt, row-gutter: 10pt,
      t([Tandatangan:], [Signature:]), line(length: 85%, stroke: .45pt),
      t([Nama:], [Name:]), candidate,
      t([Tarikh:], [Date:]), blankfield(private("defense_date")))
    next()
  }
  { declaration() }
  let section(label, content, private-section: false) = if has(content) and (not private-section or not meta.is_blind) {
    front(label)
    content
    next()
  }
  { section(t([DEDIKASI], [DEDICATION]), s("dedication"), private-section: true) }
  { section(t([PENGHARGAAN], [ACKNOWLEDGEMENT]), s("acknowledgements"), private-section: true) }
  let abstract(c, malay, title, keywords) = if has(c) {
    set text(lang: if malay { "ms" } else { "en" }, region: "MY")
    front(if malay { [ABSTRAK] } else { [ABSTRACT] })
    set par(first-line-indent: { .5in }, leading: lead, spacing: lead)
    c
    if has(keywords) {
      parbreak()
      [#strong(if malay { [Kata kunci:] } else { [Keywords:] }) #keywords]
    }
    next()
  }
  let same-language = if ms { s("abstract-ms") } else { s("abstract-en") }
  let primary = if has(s("abstract")) and has(same-language) { [#s("abstract")#parbreak()#same-language] } else if has(s("abstract")) { s("abstract") } else { same-language }
  let secondary = if ms { s("abstract-en") } else { s("abstract-ms") }
  let keywords = meta.at("keywords_list", default: ()).join(", ")
  let foreign-keys = if has(get("translated_keywords")) { get("translated_keywords") } else { meta.at("keywords_en_list", default: ()).join(", ") }
  abstract(primary, ms, meta.title, keywords)
  abstract(secondary, not ms, get("translated_title"), foreign-keys)


  front(t([ISI KANDUNGAN], [TABLE OF CONTENTS]), listed: false)
  {
    set par(first-line-indent: 0pt, leading: single, spacing: 7pt, justify: false)
    show outline.entry: e => link(e.element.location(), block(width: 100%, inset: (left: (e.level - 1)*8mm), above: if e.level == 1 { 6pt } else { 0pt }, below: 2pt, grid(columns: (1fr, auto), column-gutter: 8pt, align: (left+top, right+top), [#e.prefix() #e.body()], e.page())))
    outline(title: none, depth: 4)
  }
  next()
  let listing(label, target) = context if query(target).len() > 0 {
    front(label)
    set par(first-line-indent: 0pt, leading: single, spacing: 7pt)
    outline(title: none, target: target)
    next()
  }
  {
    listing(t([SENARAI JADUAL], [LIST OF TABLES]), figure.where(kind: table))
    listing(t([SENARAI RAJAH], [LIST OF FIGURES]), figure.where(kind: image))
  }
  section(t([SENARAI SINGKATAN], [LIST OF ABBREVIATIONS]), s("abbreviations"))
  section(t([SENARAI SIMBOL], [LIST OF SYMBOLS]), s("symbols"))
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) { pagebreak(to: "odd", weak: true) }
  set page(numbering: "1", number-align: bottom+center)
  counter(page).update(1)
  counter(heading).update(0)
  set heading(numbering: (..ns) => if ns.pos().len() == 1 { [#chapter #ns.pos().first()] } else { numbering("1.1", ..ns.pos()) }, supplement: t([Bahagian], [Section]))
  show heading.where(level: 1): set heading(supplement: none)
  show heading: set text(size: fs, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(width: 100%, sticky: true, above: 2 * pitch, below: lead)
  show heading.where(level: 1): set block(above: 0pt, below: { 3 * pitch })
  show heading.where(level: 1): h => block(width: 100%, sticky: true, align(center, {
    if h.numbering != none {
      context [#counter(heading).display(h.numbering)#linebreak()#v(2 * pitch)#upper(h.body)]
    } else { upper(h.body) }
  }))
  show figure.where(kind: table): set figure(supplement: t([Jadual], [Table]))
  show figure.where(kind: image): set figure(supplement: t([Rajah], [Figure]))
  set figure(numbering: n => [#counter(heading).get().first().#n])
  set figure(gap: 5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
  show figure: set block(above: pitch, below: pitch)
  show table.cell: set text(size: 11pt, top-edge: 11pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
  set table(align: left+top)
  show footnote.entry: set text(size: 10pt, top-edge: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: single, spacing: single)
  set math.equation(numbering: n => [(#counter(heading).get().first().#n)])
  let sections(b) = {
    let out = ()
    let h = none
    let pre = ()
    let rest = ()
    let blank(e) = e in ([], [ ]) or e.func() == parbreak
    for x in b.at("children", default: (b,)) {
      if x.func() == heading and x.fields().at("depth", default: x.fields().at("level", default: 1)) == 1 {
        let last = rest.enumerate().filter(q => not blank(q.last())).last(default: none)
        let markers = if last != none and last.last().func() == (context []).func() { rest.slice(last.first()) } else { () }
        if markers.len() > 0 { rest = rest.slice(0, last.first()) }
        if h != none or rest.any(x => not blank(x)) { out.push((h, pre, rest)) }
        h = x
        pre = markers
        rest = ()
      } else { rest.push(x) }
    }
    if h != none or rest.len() > 0 { out.push((h, pre, rest)) }
    out
  }
  let reset() = {
    {
      counter(figure.where(kind: table)).update(0)
      counter(figure.where(kind: image)).update(0)
    }
    counter(math.equation).update(0)
  }
  if has(s("body")) {
    for (i, (h, pre, body)) in sections(s("body")).enumerate() {
      if h != none {
        if i > 0 { { pagebreak(to: "odd", weak: true) } }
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
    if has(s("bibliography")) { render-bib(s("bibliography"), size: fs, leading: single, entry-spacing: lead, hanging-indent: .5in) } else if has(s("bib_manual")) { s("bib_manual") }
  }
  if has(s("appendix")) {
    next()
    counter(heading).update(0)
    set heading(numbering: (..ns) => if ns.pos().len() == 1 { [#appendix #numbering("A", ns.pos().first())] } else { numbering("A.1", ..ns.pos()) }, supplement: appendix)
    show heading.where(level: 1): h => block(width: 100%, sticky: true, align(center, context [#counter(heading).display(h.numbering) #h.body]))
    set figure(numbering: n => [#numbering("A", counter(heading).get().first()).#n])
    set math.equation(numbering: n => [(#numbering("A", counter(heading).get().first()).#n)])
    for (i, (h, pre, body)) in sections(s("appendix")).enumerate() {
      if i > 0 { next() }
      reset()
      pre.join()
      if h == none { heading(level: 1, []) } else { h }
      body.join()
    }
  }
  if has(s("publications")) and not meta.is_blind { next(); front(t([SENARAI PENERBITAN], [LIST OF PUBLICATIONS])); s("publications") }
}
