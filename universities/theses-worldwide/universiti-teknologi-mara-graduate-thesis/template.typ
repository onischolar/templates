#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let ms = meta.lang_code == "ms"
  let t(m, e) = if ms { m } else { e }
  show: oni-academic-defaults.with(continued: (none, t("(sambungan)", "(continued)"), t("(sambungan)", "(continued)")), repeat-caption: true)
  show: oni-figures
  let g(k, d: "") = meta.at(k, default: d)
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let p(k) = if meta.is_blind { "" } else { g(k) }
  let name = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let degree = g("degree", d: "master-research")
  let doctoral = degree in ("doctor-research", "doctor-mixed")
  let mixed = degree in ("master-mixed", "doctor-mixed")
  let programme = if has(g("programme")) { g("programme") } else { if doctoral { t("Doktor Falsafah", "Doctor of Philosophy") } else { t("Sarjana Sains", "Master of Science") } }
  let kind = if mixed { t([Disertasi], [Dissertation]) } else { t([Tesis], [Thesis]) }
  let fs = 12pt
  let single = 1.8pt
  let lead = 8.7pt
  let pitch = fs + lead
  let next() = pagebreak(weak: true)
  let chapter = t([BAB], [CHAPTER])
  let app = t([Lampiran], [Appendix])
  set document(title: meta.title, author: if has(name) { (name,) } else { () })
  set text(font: ("Times New Roman",) + latin-serif, size: fs, top-edge: fs, bottom-edge: 0pt, lang: if ms { "ms" } else { "en" }, region: "MY", fill: black)
  set par(first-line-indent: (amount: .5in, all: true), leading: lead, spacing: lead, justify: true)
  set page(paper: "a4", margin: (x: 5cm, y: 5cm), numbering: none)
  {
    set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
    align(center, {
      text(size: 18pt, top-edge: 18pt, weight: "bold", [UNIVERSITI TEKNOLOGI MARA])
      v(3cm)
      text(size: 18pt, top-edge: 18pt, weight: "bold", upper(meta.title))
      v(1fr)
      set text(size: 14pt, top-edge: 14pt)
      strong(upper(name))
      v(.65fr)
      if ms {
        [#kind dikemukakan bagi memenuhi #if mixed { [sebahagian daripada] } syarat untuk memperoleh ijazah]
      } else {
        [#kind submitted in #if mixed { [partial] } fulfilment \ of the requirements for the degree of]
      }
      linebreak()
      strong(programme)
      v(1.5cm)
      if has(g("faculty")) { strong(g("faculty")); v(1.5cm) }
      strong(g("date"))
    })
  }
  next()
  set page(margin: (left: 3.8cm, right: 2.5cm, top: 2.5cm, bottom: 3.1cm), numbering: "i", number-align: bottom+center, footer-descent: 0%)
  counter(page).update(2)
  let front(c, centered: true, listed: true) = {
    show heading: set text(size: 14pt, top-edge: 14pt, weight: "bold")
    show heading: set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
    show heading: set align(if centered { center } else { left })
    show heading: set block(width: 100%, sticky: true, above: 0pt, below: 2cm)
    heading(level: 1, numbering: none, outlined: listed, c)
  }
  {
    front(t([PENGESAHAN PANEL PEMERIKSA], [CONFIRMATION BY PANEL OF EXAMINERS]))
    set par(first-line-indent: 0pt, leading: single, spacing: 6pt)
    if not meta.is_blind {
      if has(s("approval")) { s("approval") } else {
        if ms {
          [Saya mengesahkan bahawa Panel Pemeriksa telah bersidang pada #p("defense_date") bagi menjalankan peperiksaan akhir #name untuk #kind bertajuk “#meta.title” menurut Akta Universiti Teknologi MARA 1976 (Akta 173). Panel Pemeriksa memperakukan bahawa calon layak dianugerahi ijazah #programme.]
        } else {
          [I certify that a Panel of Examiners has met on #p("defense_date") to conduct the final examination of #name on the #programme #kind entitled “#meta.title” in accordance with Universiti Teknologi MARA Act 1976 (Act 173). The Panel recommends that the candidate be awarded the relevant degree.]
        }
        v(8mm)
        for (k, role) in (("chair", t([Pengerusi], [Chairman])), ("internal", t([Pemeriksa Dalaman], [Internal Examiner])), ("external", t([Pemeriksa Luar], [External Examiner])), ("examiner4", t([Pemeriksa], [Examiner]))) {
          if has(p(k)) {
            block(width: 100%, above: 1cm, {
              p(k)
              linebreak()
              [(#role)]
            })
          }
        }
      }
      v(15mm)
      align(right, block(width: 60%, {
        line(length: 100%, stroke: .5pt)
        strong(upper(p("dean")))
        linebreak()
        t([Dekan], [Dean])
        linebreak()
        t([Institut Pengajian Siswazah], [Institute of Postgraduate Studies])
        linebreak()
        [Universiti Teknologi MARA]
        if has(p("binding_date")) { linebreak(); [#t([Tarikh:], [Date:]) #p("binding_date")] }
      }))
    }
  }
  next()
  {
    front(t([DEKLARASI PENULIS], [AUTHOR’S DECLARATION]))
    set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
    if has(s("declaration")) and not meta.is_blind { s("declaration") } else {
      if ms {
        [Saya mengaku bahawa karya dalam #kind ini dijalankan mengikut peraturan Universiti Teknologi MARA. Karya ini asli dan hasil kerja saya sendiri, kecuali bahan yang dinyatakan atau diakui sebagai rujukan. Karya ini tidak pernah dikemukakan kepada institusi akademik atau bukan akademik untuk sebarang ijazah atau kelayakan lain.]
        v(1cm)
        [Saya mengakui bahawa saya telah dibekalkan Peraturan Akademik Pascasiswazah Universiti Teknologi MARA yang mengawal pengajian dan penyelidikan saya.]
      } else {
        [I declare that the work in this #kind was carried out in accordance with the regulations of Universiti Teknologi MARA. It is original and is the results of my own work, unless otherwise indicated or acknowledged as referenced work. This #kind has not been submitted to any other academic institution or non-academic institution for any degree or qualification.]
        v(1cm)
        [I, hereby, acknowledge that I have been supplied with the Academic Rules and Regulations for Postgraduate, Universiti Teknologi MARA, regulating the conduct of my study and research.]
      }
    }
    v(2cm)
    grid(columns: (auto, 4mm, 1fr), column-gutter: 4pt, row-gutter: 6pt, align: left+top,
      t([Nama Pelajar], [Name of Student]), [:], name,
      t([No. Pelajar], [Student I.D. No.]), [:], p("student_id"),
      t([Program], [Programme]), [:], programme,
      t([Fakulti], [Faculty]), [:], g("faculty"),
      t([Tajuk], [Thesis Title]), [:], meta.title,
      [], [], [],
      t([Tandatangan], [Signature of Student]), [:], line(length: 90%, stroke: .5pt),
      t([Tarikh], [Date]), [:], g("date"))
  }
  next()
  let abs(c, malay, keys) = if has(c) {
    set text(lang: if malay { "ms" } else { "en" }, region: "MY")
    front(if malay { [ABSTRAK] } else { [ABSTRACT] })
    set par(first-line-indent: 0pt, leading: single, spacing: single, justify: true)
    c
    if has(keys) { parbreak(); [#strong(if malay { [Kata kunci:] } else { [Keywords:] }) #keys] }
    next()
  }
  let same = if ms { s("abstract-ms") } else { s("abstract-en") }
  let primary = if has(s("abstract")) and has(same) { [#s("abstract")#parbreak()#same] } else if has(s("abstract")) { s("abstract") } else { same }
  let second = if ms { s("abstract-en") } else { s("abstract-ms") }
  abs(primary, ms, meta.at("keywords_list", default: ()).join(", "))
  abs(second, not ms, meta.at("keywords_en_list", default: ()).join(", "))
  if has(s("acknowledgements")) and not meta.is_blind {
    front(t([PENGHARGAAN], [ACKNOWLEDGEMENT]))
    set par(first-line-indent: 0pt, leading: single, spacing: single)
    s("acknowledgements")
    next()
  }
  front(t([ISI KANDUNGAN], [TABLE OF CONTENTS]), listed: false)
  {
    set par(first-line-indent: 0pt, leading: lead, spacing: 6pt, justify: false)
    align(right, strong(t([Halaman], [Page])))
    show outline.entry: e => link(e.element.location(), block(width: 100%, inset: (left: (e.level - 1) * 6mm), above: if e.level == 1 { 14pt } else { 0pt }, below: 2pt, grid(columns: (1fr, auto), column-gutter: 8pt, align: (left+top, right+top), if e.level == 1 { strong([#e.prefix() #upper(e.body())]) } else { [#e.prefix() #e.body()] }, e.page())))
    outline(title: none, depth: 4)
  }
  next()
  let listing(c, target) = context if query(target).len() > 0 {
    front(c)
    set par(first-line-indent: 0pt, leading: lead, spacing: 6pt)
    outline(title: none, target: target)
    next()
  }
  listing(t([SENARAI JADUAL], [LIST OF TABLES]), figure.where(kind: table))
  listing(t([SENARAI RAJAH], [LIST OF FIGURES]), figure.where(kind: image))
  let section(c, b) = if has(b) { front(c); b; next() }
  section(t([SENARAI SIMBOL], [LIST OF SYMBOLS]), s("symbols"))
  section(t([SENARAI SINGKATAN], [LIST OF ABBREVIATIONS]), s("abbreviations"))
  section(t([SENARAI TATANAMA], [LIST OF NOMENCLATURES]), s("nomenclature"))
  set page(numbering: "1", number-align: bottom+center)
  counter(page).update(1)
  counter(heading).update(0)
  set heading(numbering: (..ns) => if ns.pos().len() == 1 { [#chapter #ns.pos().first()] } else { numbering("1.1", ..ns.pos()) }, supplement: t([Bahagian], [Section]))
  show heading.where(level: 1): set heading(supplement: none)
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set text(size: fs, top-edge: fs, weight: "bold")
  show heading: set block(width: 100%, sticky: true, above: pitch, below: 1cm)
  show heading.where(level: 4): set text(style: "italic")
  show heading.where(level: 1): set block(above: 0pt, below: 2cm)
  show heading.where(level: 1): h => block(width: 100%, sticky: true, align(center, {
    set text(size: 14pt, top-edge: 14pt, weight: "bold")
    if h.numbering != none { context counter(heading).display(h.numbering); linebreak() }
    upper(h.body)
  }))
  set figure(numbering: n => [#counter(heading).get().first().#n], gap: 5pt)
  show figure.where(kind: table): set figure(supplement: t([Jadual], [Table]))
  show figure.where(kind: image): set figure(supplement: t([Rajah], [Figure]))
  show figure.caption: set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
  show figure: set block(above: pitch, below: pitch)
  set table(align: left+top)
  show table.cell: set text(size: 11pt, top-edge: 11pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
  show footnote.entry: set text(size: 10pt, top-edge: 10pt)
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
    {
      show heading: set text(size: 14pt, top-edge: 14pt, weight: "bold")
      show heading: set block(width: 100%, sticky: true, above: 0pt, below: 1cm)
      show heading: set align(left)
      heading(numbering: none, t([RUJUKAN], [REFERENCES]))
    }
    set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
    if has(s("bibliography")) { render-bib(s("bibliography"), size: fs, leading: lead, entry-spacing: lead, hanging-indent: .5in) } else { s("bib_manual") }
  }
  if has(s("appendix")) {
    next()
    let parts = chapters(s("appendix"))
    let multiple = parts.len() > 1
    if multiple {
      v(1fr)
      align(center, text(size: 16pt, top-edge: 16pt, weight: "bold", t([LAMPIRAN], [APPENDICES])))
      v(1fr)
      next()
    }
    counter(heading).update(0)
    set heading(numbering: (..ns) => if ns.pos().len() == 1 { if multiple { [#upper(app) #numbering("A", ns.pos().first())] } else { upper(app) } } else { numbering("A.1", ..ns.pos()) }, supplement: none)
    show heading.where(level: 1): h => block(width: 100%, sticky: true, align(center, {
      text(size: 14pt, top-edge: 14pt, weight: "bold", context counter(heading).display(h.numbering))
      linebreak()
      strong(h.body)
    }))
    set figure(numbering: n => [#numbering("A", counter(heading).get().first()).#n])
    set math.equation(numbering: n => [(#numbering("A", counter(heading).get().first()).#n)])
    for (i, (h, pre, b)) in parts.enumerate() {
      if i > 0 { next() }
      reset()
      pre.join()
      if h == none { heading(level: 1, []) } else { h }
      b.join()
    }
  }
  if not meta.is_blind and (has(s("biography")) or has(s("publications"))) {
    next()
    front(t([PROFIL PENULIS], [AUTHOR’S PROFILE]))
    if has(s("biography")) { s("biography") }
    if has(s("publications")) {
      v(pitch)
      strong(t([SENARAI PENERBITAN], [LIST OF PUBLICATIONS]))
      parbreak()
      s("publications")
    }
  }
}
