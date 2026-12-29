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
  let university = "Universiti Putra Malaysia"
  let candidate = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let private(k) = if meta.is_blind { "" } else { get(k) }
  let degree = get("degree", d: "master")
  let doctor = degree in ("doctoral", "doctoral-mixed")
  let programme = if has(get("programme")) { get("programme") } else { if doctor { t("DOKTOR FALSAFAH", "DOCTOR OF PHILOSOPHY") } else { t("SARJANA", "MASTER’S DEGREE") } }
  let chapter = t("BAB", "CHAPTER")
  let appendix = t("Lampiran", "Appendix")
  let leftmargin = 4cm
  let rightmargin = 2.5cm
  let vertical = 2.5cm
  let blankfield(c) = if has(c) { c } else { line(length: 65%, stroke: .45pt) }
  let next() = pagebreak(weak: true)
  set document(title: meta.title, author: if has(candidate) { (candidate,) } else { () })
  set text(font: ("Times New Roman",) + latin-serif, size: fs, lang: if ms { "ms" } else { "en" }, region: "MY", top-edge: fs, bottom-edge: 0pt, fill: black)
  set par(justify: true, leading: lead, spacing: 2 * pitch - fs, first-line-indent: (amount: .5in, all: false))
  set page(paper: "a4", margin: (left: leftmargin, right: rightmargin, top: vertical, bottom: 3.1cm), numbering: none)
  {
    set par(justify: false, first-line-indent: 0pt, leading: single, spacing: single)
    set text(size: fs, top-edge: fs)
    align(center, {
      image("assets/logo.png", width: 6.5cm, alt: "Universiti Putra Malaysia")
      v(1cm)
      strong(upper(meta.title))
      v(.7fr)
      t([Oleh], [By])
      v(.4fr)
      strong(upper(candidate))
      v(1fr)
      if ms { [Tesis dikemukakan kepada Sekolah Pengajian Siswazah, Universiti Putra Malaysia, sebagai memenuhi syarat penganugerahan ijazah #programme] }
      else { [Thesis submitted to the School of Graduate Studies, Universiti Putra Malaysia, in fulfilment of the requirements for the degree of #programme] }
      v(8pt)
      if has(get("date")) { get("date") }
    })
  }
  next()
  set page(numbering: "i", number-align: bottom+right, footer-descent: 0%)
  counter(page).update(2)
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
      if ms { [Saya mengesahkan bahawa tesis ini merupakan hasil kerja asli saya. Semua petikan, ilustrasi dan rujukan telah diakui. Tesis ini tidak pernah dikemukakan untuk ijazah lain. Pemilikan harta intelek dan hak cipta adalah tertakluk kepada Kaedah-Kaedah Universiti Putra Malaysia (Penyelidikan) 2012; kebenaran penyelia dan pejabat Timbalan Naib Canselor (Penyelidikan dan Inovasi) diperlukan sebelum penerbitan. Tesis ini tidak mengandungi plagiarisme atau pemalsuan data dan telah melalui pemeriksaan persamaan teks.] }
      else { [I confirm this thesis is my original work; all quotations, illustrations and citations have been acknowledged. The thesis has not been submitted previously or concurrently for another degree. Intellectual property and copyright are governed by the Universiti Putra Malaysia (Research) Rules 2012. Written permission from the supervisor and the office of the Deputy Vice-Chancellor (Research and Innovation) is required before publication. The thesis contains no plagiarism or falsified data and has undergone plagiarism detection.] }
    }
    v(18mm)
    grid(columns: (auto, 1fr), align: left+top, column-gutter: 8pt, row-gutter: 10pt,
      t([Tandatangan:], [Signature:]), line(length: 85%, stroke: .45pt),
      t([Nama dan No. Matrik:], [Name and matriculation number:]), [#candidate #private("student_id")],
      t([Tarikh:], [Date:]), blankfield(private("defense_date")))
    next()
  }
  {
    set par(first-line-indent: 0pt, leading: single, spacing: single)
    v(1fr)
    [© #get("date") Universiti Putra Malaysia.]
    parbreak()
    t([Hak cipta terpelihara.], [All rights reserved.])
    next()
  }
  let section(label, content, private-section: false) = if has(content) and (not private-section or not meta.is_blind) {
    front(label)
    content
    next()
  }
  { section(t([DEDIKASI], [DEDICATION]), s("dedication"), private-section: true) }
  let abstract(c, malay, title, keywords) = if has(c) {
    set text(lang: if malay { "ms" } else { "en" }, region: "MY")
    {
      show heading: h => block(width: 100%, sticky: true, text(size: fs, top-edge: fs, weight: "regular", align(center, if malay { [Abstrak tesis yang dikemukakan kepada Senat Universiti Putra Malaysia sebagai memenuhi keperluan untuk ijazah #programme] } else { [Abstract of thesis presented to the Senate of Universiti Putra Malaysia in fulfilment of the requirement for the degree of #programme] })))
      set heading(numbering: none)
      set par(first-line-indent: 0pt, leading: single, spacing: single)
      heading(level: 1, if malay { [ABSTRAK] } else { [ABSTRACT] })
      v(12pt)
      align(center, par(justify: false, first-line-indent: 0pt, strong(upper(title))))
      v(12pt)
      align(center, [#if malay { [Oleh] } else { [By] } \ #candidate \ #private("defense_date")])
      v(12pt)
      if has(private("advisor")) { [#if malay { [Pengerusi:] } else { [Chair:] } #private("advisor")]; parbreak() }
      if has(get("faculty")) { [#if malay { [Fakulti:] } else { [Faculty:] } #get("faculty")]; parbreak() }
    }
    set par(first-line-indent: 0pt, leading: lead, spacing: lead)
    c
    if has(keywords) {
      parbreak()
      [#strong(if malay { [Kata kunci:] } else { [Keywords:] }) #keywords]
    }
    if has(get("sdg")) { parbreak(); [SDG: #get("sdg")] }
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
  {
    if not meta.is_blind {
      set par(first-line-indent: 0pt, leading: single, spacing: 8pt)
      {
        show heading: set text(size: fs, weight: "bold")
        show heading: set align(center)
        heading(numbering: none, t([PERAKUAN], [APPROVAL]))
      }
      if has(s("approval")) { s("approval") } else {
        if ms { [Jawatankuasa Peperiksaan Tesis mengesyorkan bahawa calon #candidate dianugerahi ijazah #programme setelah pemeriksaan tesis pada #private("defense_date").] }
        else { [The Thesis Examination Committee convened on #private("defense_date") for the final examination of #candidate’s thesis entitled “#meta.title”. The Committee recommends the award of #programme.] }
        v(8pt)
        t([Ahli Jawatankuasa Peperiksaan Tesis:], [Members of the Thesis Examination Committee:])
        v(8pt)
        blankfield("")
        v(8pt)
        blankfield("")
        v(8pt)
        blankfield("")
      }
      v(20mm)
      align(right, block(width: 60%, {
        line(length: 100%, stroke: .45pt)
        private("deputy_dean")
        linebreak()
        t([Timbalan Dekan], [Deputy Dean])
        linebreak()
        t([Sekolah Pengajian Siswazah], [School of Graduate Studies])
        linebreak()
        university
      }))
      next()
      if has(s("approval2")) { s("approval2") } else {
        t([Tesis ini dikemukakan kepada Senat Universiti Putra Malaysia dan diterima bagi memenuhi syarat ijazah #programme.], [This thesis was submitted to the Senate of Universiti Putra Malaysia and accepted in fulfilment of the requirements for the degree of #programme.])
        v(8pt)
        t([Ahli Jawatankuasa Penyeliaan:], [Members of the Supervisory Committee:])
        v(8pt)
        private("advisor")
        v(8pt)
        blankfield("")
        v(8pt)
        blankfield("")
      }
      v(20mm)
      align(right, block(width: 60%, {
        line(length: 100%, stroke: .45pt)
        private("dean")
        linebreak()
        t([Dekan], [Dean])
        linebreak()
        t([Sekolah Pengajian Siswazah], [School of Graduate Studies])
        linebreak()
        university
      }))
      next()
    }
    declaration()
  }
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
  set page(numbering: "1", number-align: bottom+right, footer: context if counter(page).get().first() != 1 { align(right, counter(page).display("1")) })
  counter(page).update(1)
  counter(heading).update(0)
  set heading(numbering: (..ns) => if ns.pos().len() == 1 { [#chapter #ns.pos().first()] } else { numbering("1.1", ..ns.pos()) }, supplement: t([Bahagian], [Section]))
  show heading.where(level: 1): set heading(supplement: none)
  show heading: set text(size: fs, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(width: 100%, sticky: true, above: 2 * pitch, below: lead)
  show heading.where(level: 1): set block(above: 0pt, below: pitch)
  show heading.where(level: 2): set align(center)
  show heading.where(level: 4): set heading(outlined: false)
  show heading.where(level: 4): set block(inset: (left: 5em / 3))
  show heading.where(level: 1): h => block(width: 100%, sticky: true, align(center, {
    if h.numbering != none {
      context [#counter(heading).display(h.numbering)#{ linebreak() }#upper(h.body)]
    } else { upper(h.body) }
  }))
  show figure.where(kind: table): set figure(supplement: t([Jadual], [Table]))
  show figure.where(kind: image): set figure(supplement: t([Rajah], [Figure]))
  set figure(numbering: "1")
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
    set math.equation(numbering: n => [(#numbering("A", counter(heading).get().first()).#n)])
    for (i, (h, pre, body)) in sections(s("appendix")).enumerate() {
      if i > 0 { next() }
      reset()
      pre.join()
      if h == none { heading(level: 1, []) } else { h }
      body.join()
    }
  }
  { if has(s("biography")) and not meta.is_blind { next(); front(t([BIODATA PELAJAR], [BIODATA OF STUDENT])); s("biography") } }
  if has(s("publications")) and not meta.is_blind { next(); front(t([SENARAI PENERBITAN], [LIST OF PUBLICATIONS])); s("publications") }
}
