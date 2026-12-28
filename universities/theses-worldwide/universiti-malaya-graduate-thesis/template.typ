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
  let lead = 15.6pt
  let pitch = fs + lead
  let candidate = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let private(k) = if meta.is_blind { "" } else { get(k) }
  let degree = get("degree", d: "master")
  let doctor = degree in ("doctoral", "doctoral-mixed")
  let mixed = degree in ("master-mixed", "doctoral-mixed")
  let programme = if has(get("programme")) { get("programme") } else { if doctor { t("DOKTOR FALSAFAH", "DOCTOR OF PHILOSOPHY") } else { t("SARJANA", "MASTER’S DEGREE") } }
  let kind = if not doctor { t("Disertasi", "Dissertation") } else { t("Tesis", "Thesis") }
  let chapter = t("BAB", "CHAPTER")
  let appendix = t("Lampiran", "Appendix")
  let leftmargin = 4cm
  let rightmargin = 2cm
  let vertical = 2cm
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
  {
    set par(justify: false, first-line-indent: 0pt, leading: 2.1pt, spacing: single)
    set text(size: 14pt, top-edge: 14pt)
    align(center, {
      upper(meta.title)
      v(1fr)
      upper(candidate)
      v(1fr)
      { upper(award) }
      v(.65fr)
      if has(get("faculty")) { upper(get("faculty")); linebreak() }
      { [UNIVERSITI MALAYA \ KUALA LUMPUR] }
      v(.5fr)
      if has(get("date")) { upper(get("date")) }
    })
  }
  next()
  set page(numbering: "i", number-align: bottom+right, footer-descent: 25%, footer: context align(right, text(size: 10pt, counter(page).display("i"))))
  counter(page).update(2)
  let front(c, listed: true) = {
    set par(first-line-indent: 0pt, leading: single, spacing: single)
    show heading: set text(size: fs, weight: "bold")
    show heading: set align(center)
    show heading: set block(width: 100%, above: 0pt, below: pitch, sticky: true)
    heading(level: 1, numbering: none, outlined: listed, c)
  }
  let declaration() = {
    front({ t([PERAKUAN KEASLIAN PENULISAN], [ORIGINAL LITERARY WORK DECLARATION]) })
    set par(first-line-indent: 0pt, leading: single, spacing: 8pt)
    {
      grid(columns: (auto, 1fr), column-gutter: 8pt, row-gutter: 10pt, align: left+top,
        t([Nama:], [Name:]), candidate,
        t([No. Pendaftaran:], [Registration No.:]), private("student_id"),
        t([Nama Ijazah:], [Degree:]), programme,
        t([Tajuk:], [Title:]), meta.title,
        t([Bidang Penyelidikan:], [Field of research:]), get("faculty"))
    }
    if has(s("declaration")) and not meta.is_blind { s("declaration") }
    else {
      if ms { [Saya mengaku bahawa saya ialah pengarang tunggal karya asli ini. Penggunaan karya berhak cipta telah dinyatakan serta pengarangnya diakui. Saya tidak mengetahui sebarang pelanggaran hak cipta dalam karya ini. Hak cipta karya diserahkan kepada Universiti Malaya dan penghasilan semula memerlukan persetujuan bertulis universiti. Saya memahami bahawa pelanggaran hak cipta boleh menyebabkan tindakan undang-undang atau tindakan lain oleh universiti.] }
      else {
        [I declare that I am the sole writer of this original work.]
        parbreak()
        [All copyrighted material used has been disclosed and its authorship acknowledged; the use is for permitted purposes and fair dealing.]
        parbreak()
        [I am not aware of any infringement of copyright in this work. Copyright in the work is assigned to Universiti Malaya. Reproduction requires the University’s written consent. I understand that copyright infringement may entail legal action or other action determined by the University.]
      }
    }
    v(18mm)
    grid(columns: (auto, 1fr), align: left+top, column-gutter: 8pt, row-gutter: 10pt,
      t([Tandatangan:], [Signature:]), line(length: 85%, stroke: .45pt),
      t([Nama:], [Name:]), candidate,
      t([Tarikh:], [Date:]), blankfield(private("defense_date")))
    {
      v(18mm)
      t([Tandatangan saksi:], [Witness signature:]); line(length: 67%, stroke: .45pt)
      v(4pt)
      private("advisor")
    }
    next()
  }
  { declaration() }
  let section(label, content, private-section: false) = if has(content) and (not private-section or not meta.is_blind) {
    front(label)
    content
    next()
  }

  let abstract(c, malay, title, keywords) = if has(c) {
    set text(lang: if malay { "ms" } else { "en" }, region: "MY")
    {
      align(center, strong(upper(title)))
      v(pitch)
    }
    front(if malay { [ABSTRAK] } else { [ABSTRACT] })
    set par(first-line-indent: 0pt, leading: lead, spacing: lead)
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
  { section(t([PENGHARGAAN], [ACKNOWLEDGEMENTS]), s("acknowledgements"), private-section: true) }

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
    listing(t([SENARAI RAJAH], [LIST OF FIGURES]), figure.where(kind: image))
    listing(t([SENARAI JADUAL], [LIST OF TABLES]), figure.where(kind: table))
  }
  section(t([SENARAI SINGKATAN], [LIST OF ABBREVIATIONS]), s("abbreviations"))
  section(t([SENARAI SIMBOL], [LIST OF SYMBOLS]), s("symbols"))
  set page(numbering: "1", number-align: bottom+right, footer: context align(right, text(size: 10pt, counter(page).display("1"))))
  counter(page).update(1)
  counter(heading).update(0)
  set heading(numbering: (..ns) => if ns.pos().len() == 1 { [#chapter #ns.pos().first()] } else { numbering("1.1", ..ns.pos()) }, supplement: t([Bahagian], [Section]))
  show heading.where(level: 1): set heading(supplement: none)
  show heading: set text(size: fs, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(width: 100%, sticky: true, above: pitch, below: lead)
  show heading.where(level: 1): set block(above: 0pt, below: pitch)
  show heading.where(level: 1): h => block(width: 100%, sticky: true, align(center, {
    if h.numbering != none {
      context [#counter(heading).display(h.numbering)#{ [: ] }#upper(h.body)]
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
  show footnote.entry: set text(size: 8pt, top-edge: 8pt)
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
        if i > 0 { { next() } }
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
