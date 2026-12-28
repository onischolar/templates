#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let ms = meta.lang_code == "ms"
  let t(m, e) = if ms { m } else { e }
  let g(k, d: "") = meta.at(k, default: d)
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let p(k) = if meta.is_blind { "" } else { g(k) }
  let author = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let doctor = g("degree", d: "master") == "doctor"
  let partial = g("award_mode", d: "full") == "partial"
  let programme = if has(g("programme")) { g("programme") } else if doctor { t("Doktor Falsafah", "Doctor of Philosophy") } else { t("Sarjana Sains", "Master of Science") }
  let fs = 12pt
  let single = 1.8pt
  let next() = pagebreak(weak: true)
  let chapter = t([BAB], [CHAPTER])
  let app = t([Lampiran], [Appendix])
  set document(title: meta.title, author: if has(author) { (author,) } else { () })
  set text(font: ("Times New Roman",) + latin-serif, size: fs, top-edge: fs, bottom-edge: 0pt, lang: if ms { "ms" } else { "en" }, region: "MY", fill: black)
  set page(paper: "a4", margin: (left: 35mm, right: 25mm, y: 25mm), numbering: none)
  let field(c, value) = if has(value) { [#c: #value]; parbreak() }
  let signature(c, name, id, date) = {
    v(12mm)
    line(length: 59mm)
    c
    parbreak()
    if has(name) { name; parbreak() }
    if has(id) { id; parbreak() }
    field(t([Tarikh], [Date]), date)
  }
  let school = [UNIVERSITI MALAYSIA PAHANG AL-SULTAN ABDULLAH]
  let lead = 8.7pt
  let pitch = fs + lead
  let continuation(page, last) = if page > 0 {
    context {
      let f = query(figure.where(kind: table).before(here())).last(default: none)
      if f != none and f.caption != none {
        let n = f.caption.counter.at(f.location())
        block(width: 100%, align(center, [#f.supplement #numbering(f.numbering, ..n), #t([sambungan], [continued])]))
      }
    }
  }
  show: oni-academic-defaults.with(continued: continuation)
  show: oni-figures
  set par(first-line-indent: (amount: 12.7mm, all: true), leading: lead, spacing: lead, justify: true)
  {
    set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
    align(center, {
      upper(meta.title)
      v(1fr)
      upper(author)
      v(1fr)
      upper(programme)
      parbreak()
      school
    })
  }
  next()
  if not meta.is_blind {
    {
    set par(first-line-indent: 0pt, leading: single, spacing: 5pt, justify: false)
    align(center, strong(school))
    align(center, strong(t([PENGAKUAN TESIS], [DECLARATION OF THESIS AND COPYRIGHT])))
    field(t([Nama penuh], [Author's full name]), author)
    field(t([Tajuk], [Title]), meta.title)
    field(t([Tarikh lahir], [Date of birth]), p("birth"))
    field(t([Sesi akademik], [Academic session]), g("session"))

    if has(s("declaration")) { s("declaration"); parbreak() }
    let category = g("classification")
    t([Saya mengaku bahawa tesis ini dikelaskan seperti berikut:], [I declare that this thesis is classified as:])
    for (id, name) in (("confidential", t([SULIT — Mengandungi maklumat sulit di bawah Akta Rahsia Rasmi], [CONFIDENTIAL — Contains confidential information under the Official Secret Act 1997])), ("restricted", t([TERHAD — Maklumat terhad oleh organisasi tempat penyelidikan dijalankan], [RESTRICTED — Contains restricted information as specified by the organization where research was done])), ("open", t([AKSES TERBUKA — Teks penuh dalam talian], [OPEN ACCESS — Full text online]))) {
      parbreak()
      [#if category == id { [☒] } else { [☐] } #name]
    }
    field(t([Tempoh sekatan], [Embargo period]), g("embargo"))
    t([Selepas tempoh embargo tamat, tesis boleh diakses melalui UMPSA-IR. Saya mengakui bahawa tesis adalah hak milik Universiti Malaysia Pahang Al-Sultan Abdullah. Perpustakaan berhak membuat salinan untuk penyelidikan dan pertukaran akademik.], [After the embargo period expires, the thesis will be made available via UMPSA-IR. I acknowledge that this thesis is the property of Universiti Malaysia Pahang Al-Sultan Abdullah. The Library has the right to make copies for research only and for academic exchange.])
    if has(s("copyright")) { parbreak(); s("copyright"); parbreak() }
    v(4mm)
    t([Disahkan oleh:], [Certified by:])
    grid(columns: (1fr, 1fr), gutter: 8mm, align: left+top,
      signature(t([Tandatangan pelajar], [Student's signature]), author, p("personal_id"), p("signed_date")),
      signature(t([Tandatangan penyelia], [Supervisor's signature]), p("advisor"), "", p("supervisor_date")))
    }
    next()
    if has(s("restriction_letter")) { s("restriction_letter"); next() }
    {
      set par(first-line-indent: 0pt, leading: single, spacing: 8pt, justify: false)
      align(center, image("assets/logo.png", width: 36.6mm, alt: "Universiti Malaysia Pahang Al-Sultan Abdullah"))
      v(5mm)
      align(center, strong(t([PENGAKUAN PENYELIA], [SUPERVISOR’S DECLARATION])))
      if has(s("supervisor_declaration")) { s("supervisor_declaration") } else {
        [#t([Saya mengesahkan bahawa tesis ini telah disemak dan memenuhi skop dan kualiti untuk penganugerahan ijazah], [I hereby declare that I have checked this thesis and in my opinion it is adequate in terms of scope and quality for the award of the degree of]) #programme.]
      }
      signature(t([Tandatangan penyelia], [Supervisor's signature]), p("advisor"), p("advisor_position"), p("supervisor_date"))
      if has(p("coadvisor")) { signature(t([Tandatangan penyelia bersama], [Co-supervisor's signature]), p("coadvisor"), p("coadvisor_position"), p("coadvisor_date")) }
    }
    next()
    {
      set par(first-line-indent: 0pt, leading: single, spacing: 8pt, justify: false)
      align(center, image("assets/logo.png", width: 36.6mm, alt: "Universiti Malaysia Pahang Al-Sultan Abdullah"))
      v(5mm)
      align(center, strong(t([PENGAKUAN PELAJAR], [STUDENT’S DECLARATION])))
      if has(s("student_declaration")) { s("student_declaration") } else {
        t([Saya mengaku bahawa tesis ini adalah hasil kerja asal saya kecuali petikan dan rujukan yang dinyatakan.], [I hereby declare that the work in this thesis is based on my original work except for quotations and citations which have been duly acknowledged. I also declare that it has not been previously or concurrently submitted for any other degree at this or any other institution.])
      }
      signature(t([Tandatangan pelajar], [Student's signature]), author, p("student_id"), p("signed_date"))
    }
    next()
  }
  {
    set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
    align(center, {
      v(25mm)
      upper(meta.title)
      v(1fr)
      upper(author)
      v(1fr)
      text(size: 12pt, t(if partial { [Disertasi dikemukakan bagi memenuhi sebahagian daripada syarat penganugerahan ijazah] } else { [Tesis dikemukakan bagi memenuhi syarat penganugerahan ijazah] }, if partial { [Dissertation submitted in partial fulfilment of the requirements for the degree of] } else { [Thesis submitted in fulfilment of the requirements for the degree of] }))
      parbreak()
      programme
      v(1fr)
      if has(g("faculty")) { g("faculty"); parbreak() }
      school
      v(10mm)
      g("date")
      v(25mm)
    })
  }
  next()
  counter(page).update(2)
  set page(numbering: "i", number-align: bottom+center, footer-descent: 50%, footer: context align(center, counter(page).display("i")))
  let front(c, listed: true) = {
    show heading: set text(size: fs, top-edge: fs, weight: "bold")
    show heading: set par(first-line-indent: 0pt, leading: single, spacing: single)
    show heading: set block(width: 100%, sticky: true, above: 0pt, below: pitch)
    show heading: set align(center)
    heading(numbering: none, level: 1, outlined: listed, c)
  }
  let section(c, b) = if has(b) { front(c); b; next() }
  let listing(c, target) = context if query(target).len() > 0 {
    front(c)
    set par(first-line-indent: 0pt, leading: lead, spacing: lead)
    outline(title: none, target: target)
    next()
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
  let many-appendices = has(s("appendix")) and chapters(s("appendix")).len() > 5
  let contents(c) = {
    front(c, listed: true)
    set par(first-line-indent: 0pt, leading: single, spacing: 8pt, justify: false)
    show outline.entry: e => link(e.element.location(), block(width: 100%, inset: (left: (e.level - 1) * 7mm), above: if e.level == 1 { 7pt } else { 0pt }, below: 2pt, grid(columns: (1fr, auto), column-gutter: 8pt, align: (left+top, right+top), [#if e.element.supplement == app and e.level == 1 { [#upper(app) ] }#e.prefix() #if e.level == 1 and e.element.numbering != none { upper(e.body()) } else { e.body() }], e.page())))
    outline(title: none, depth: 3)
    next()
  }
  let abs(c, malay, keys) = if has(c) {
    set text(lang: if malay { "ms" } else { "en" }, region: "MY")
    set par(first-line-indent: 0pt, leading: single, spacing: single, justify: true)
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
  let abstracts() = {
    abs(if ms { primary } else { second }, true, if ms { keys } else { keys2 })
    abs(if ms { second } else { primary }, false, if ms { keys2 } else { keys })
  }
  if not meta.is_blind {
    set par(leading: single, spacing: single)
    section(t([DEDIKASI], [DEDICATION]), s("dedication"))
    section(t([PENGHARGAAN], [ACKNOWLEDGEMENTS]), s("acknowledgements"))
  }
  abstracts()
  contents(t([ISI KANDUNGAN], [TABLE OF CONTENTS]))
  listing(t([SENARAI JADUAL], [LIST OF TABLES]), figure.where(kind: table))
  listing(t([SENARAI RAJAH], [LIST OF FIGURES]), figure.where(kind: image))
  section(t([SENARAI SIMBOL], [LIST OF SYMBOLS]), s("symbols"))
  section(t([SENARAI SINGKATAN], [LIST OF ABBREVIATIONS]), s("abbreviations"))
  if many-appendices {
    context {
      front(t([SENARAI LAMPIRAN], [LIST OF APPENDICES]))
      set par(first-line-indent: 0pt, leading: lead, spacing: lead)
      for (i, (h, pre, b)) in chapters(s("appendix")).enumerate() {
        let m = query(metadata.where(value: "umpsa-appendix-" + str(i))).first(default: none)
        if m != none {
          let loc = m.location()
          link(loc, grid(columns: (auto, 1fr, auto), column-gutter: 8pt, align: left+top, [#app #numbering("A", i + 1)], if h == none { [] } else { h.body }, str(counter(page).at(loc).first())))
        }
      }
      next()
    }
  }
  counter(page).update(1)
  set page(numbering: "1", number-align: bottom+center, footer: context align(center, counter(page).display("1")), footer-descent: 50%)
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
  show heading.where(level: 4): set heading(outlined: false)
  show heading.where(level: 5): set text(style: "italic")
  show heading.where(level: 5): set heading(numbering: none)
  show heading.where(level: 5): set heading(outlined: false)
  show heading.where(level: 1): set block(above: 0pt, below: 50.1pt)
  show heading.where(level: 1): h => block(width: 100%, sticky: true, align(center, {
    if h.numbering != none { context counter(heading).display(h.numbering); v(29.4pt) }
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
    counter(heading).update(0)
    set heading(numbering: (..ns) => if ns.pos().len() == 1 { numbering("A", ns.pos().first()) } else { numbering("A.1", ..ns.pos()) }, supplement: app)
    show heading.where(level: 1): set heading(supplement: app, outlined: not many-appendices)
    if many-appendices { show heading.where(level: 2): set heading(outlined: false); show heading.where(level: 3): set heading(outlined: false) }
    show heading.where(level: 1): h => block(width: 100%, sticky: true, align(center, context [#upper(app) #counter(heading).display(h.numbering) #upper(h.body)]))
    set figure(numbering: n => [#numbering("A", counter(heading).get().first()).#n])
    set math.equation(numbering: n => [(#numbering("A", counter(heading).get().first()).#n)])
    for (i, (h, pre, b)) in chapters(s("appendix")).enumerate() {
      if i > 0 { next() }
      reset()
      metadata("umpsa-appendix-" + str(i))
      pre.join()
      if h == none { heading(level: 1, []) } else { h }
      b.join()
    }
  }
  if has(s("publications")) and not meta.is_blind { next(); front(t([SENARAI PENERBITAN], [LIST OF PUBLICATIONS])); s("publications") }
}
