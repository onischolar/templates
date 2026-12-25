#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {

  show: oni-academic-defaults
  let g(k, d: "") = meta.at(k, default: d)
  let s(k) = slots.at(k, default: [])
  let has(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors.map(a => a.name).join(", ") } else { "" }
  let kind = g("degree_type", d: "Skripsi")
  let doctoral = kind == "Disertasi"
  let degree = if kind == "Skripsi" { "Sarjana" } else if doctoral { "Doktor" } else { "Magister" }
  let degree-name = g("degree_name", d: if kind == "Skripsi" { "Sarjana Teknik" } else if doctoral { "Doktor" } else { "Master of Engineering" })
  let study = g("program", d: "Teknik Sipil")
  let version = g("paper_mode", d: "digital")
  let next() = pagebreak(weak: true)
  let new-chapter() = {
    if version == "print-duplex" {
      pagebreak(weak:true)
      metadata("ugm-blank")
      pagebreak(to:"odd",weak:true)
    } else { next() }
  }
  let lead = 3.87pt
  let pitch = 15.87pt
  let phase = state("ugm-dtsl-phase", 0)
  let chapter = state("ugm-dtsl-chapter", "")
  set document(title: meta.title, author: if named { meta.authors.map(a => a.name) } else { () })
  set text(font: latin-serif, lang: "id", size: 12pt, top-edge: 1em, bottom-edge: 0pt, fill: black)
  set page(
    paper: "a4",
    margin: (top: 25mm, bottom: 30mm, left: if version == "digital" { 25mm } else { 35mm }, right: 25mm),
    numbering: "i",
    footer-descent: 50%,
    footer: context {
      let p = phase.get()
      if p == 1 {
        align(right, counter(page).display("i"))
      } else if p >= 2 {
        let numbered-start = query(heading.where(level: 1)).any(h => h.location().page() == here().page() and h.numbering != none)
        if (not numbered-start or p == 3) and not query(metadata.where(value:"ugm-blank")).any(m=>m.location().page()==here().page() and not numbered-start) { align(center, counter(page).display("1")) }
      }
    },
  )
  set par(justify: true, first-line-indent: 0pt, leading: lead, spacing: 9.87pt)
  let single(c) = {
    set par(justify: true, leading: 1.8pt, spacing: 1.8pt, first-line-indent: 0pt)
    c
  }
  let front-title(t, outlined: true) = {
    align(center, heading(level: 1, numbering: none, outlined: outlined, t))
  }
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set par(justify: false, first-line-indent: 0pt, leading: lead)
  show heading: set block(sticky: true, above: 6pt, below: 6pt)
  let logo = {
    if has(s("cover-logo")) {
      show figure: set figure(outlined: false)
      show figure: f => f.body
      show image: set image(width: 50mm)
      s("cover-logo")
    } else { v(50mm) }
  }
  let cover() = align(center, {
    set par(leading: 8.7pt, spacing: 8.7pt, justify: false)
    strong(upper(kind))
    v(10pt)
    strong(upper(meta.title))
    v(13.8pt)
    [Diajukan untuk memenuhi salah satu persyaratan memperoleh gelar #degree-name pada Program #degree Program Studi #study]
    v(.7fr)
    logo
    v(.7fr)
    if named and has(authors) {
      strong[Disusun Oleh:]
      linebreak()
      underline(strong(upper(authors)))
      if has(g("student_id")) { linebreak(); strong(g("student_id")) }
    }
    v(1fr)
    strong([
      PROGRAM #upper(degree)#linebreak()
      PROGRAM STUDI #upper(study)#linebreak()
      DEPARTEMEN TEKNIK SIPIL DAN LINGKUNGAN#linebreak()
      FAKULTAS TEKNIK#linebreak()
      UNIVERSITAS GADJAH MADA#linebreak()
      YOGYAKARTA
      #if named and has(g("year")) { linebreak(); g("year") }
    ])
  })
  if version != "digital" { cover(); next() }
  cover()
  counter(page).update(1)
  next()
  phase.update(1)
  let signature-row(role, value) = {
    set par(justify: false, leading: 1.8pt, spacing: 1.8pt)
    grid(
      columns: (1fr, 43mm), column-gutter: 9mm, align: left + top,
      [#strong(role)#linebreak()#value],
      [#line(length: 100%, stroke: .45pt)#linebreak()Tanggal:],
    )
    v(18pt)
  }
  let advisers = if named { g("advisor").split("\n").filter(has) } else { () }
  let examiners = if named { g("committee").split("\n").filter(has) } else { () }
  let approval-head() = {
    align(center, single({
      strong(upper(meta.title))
      v(18pt)
      [Disusun oleh:]
      linebreak()
      underline(strong(authors))
      if has(g("student_id")) { linebreak(); g("student_id") }
    }))
  }
  if named and (has(s("consent")) or advisers.len() > 0) {
    front-title([HALAMAN PERSETUJUAN])
    align(center, [#if doctoral { [Tim Promotor] } else { [Pembimbing] } menyetujui #lower(kind)])
    approval-head()
    v(24pt)
    s("consent")
    for (idx, a) in advisers.enumerate() {
      signature-row(if doctoral { if idx == 0 { "Promotor:" } else { "Ko-Promotor:" } } else { "Dosen Pembimbing:" }, a)
    }
    next()
  }
  if named and (has(s("approval")) or advisers.len() > 0 or examiners.len() > 0) {
    front-title([HALAMAN PENGESAHAN])
    align(center, upper(kind))
    approval-head()
    v(20pt)
    if has(s("approval")) { s("approval"); v(14pt) }
    if has(g("defense_date")) { align(center, [Tanggal: #g("defense_date")]); v(14pt) }
    for (idx,a) in advisers.enumerate() {
      signature-row(if doctoral { if idx == 0 { "Promotor:" } else { "Ko-Promotor:" } } else { "Dosen Pembimbing:" }, a)
    }
    for (idx,a) in examiners.enumerate() {
      signature-row(if idx == 0 { "Ketua Tim Penguji:" } else { "Anggota Penguji:" }, a)
    }
    if has(g("head")) { align(center, [Mengetahui,#linebreak()Ketua Departemen]); v(28pt); align(center, g("head")) }
    next()
  }
  if named and has(s("originality")) {
    front-title([HALAMAN PERNYATAAN])
    [Saya yang bertanda tangan di bawah ini:]
    single(grid(columns: (auto,auto,1fr), align: left+top, column-gutter: 6pt, row-gutter: 3pt,
      [Nama], [:], authors,
      [NIM], [:], g("student_id"),
      [Program], [:], degree,
      [Program Studi], [:], study,
      [Fakultas], [:], [Teknik]))
    s("originality")
    v(28pt)
    align(right, [Yogyakarta#if has(g("defense_date")) { [, #g("defense_date")] }])
    align(right, block(width: 50mm, align(left, {
      [Materai Rp 10.000]
      v(30pt)
      authors
      linebreak()
      g("student_id")
    })))
    next()
  }
  if named and has(s("dedication")) { front-title([HALAMAN PERSEMBAHAN]); s("dedication"); next() }
  if named and has(s("acknowledgements")) {
    front-title([KATA PENGANTAR])
    s("acknowledgements")
    v(24pt)
    align(right, [Yogyakarta#if has(g("defense_date")) { [, #g("defense_date")] } #linebreak()Penulis])
    next()
  }
  context {
    if query(heading.where(level: 1)).len() > 0 {
      front-title([DAFTAR ISI], outlined: false)
      single({
        show outline.entry.where(level: 1): it => link(it.element.location(),it.indented(it.prefix(),[#upper(it.body()) #box(width:1fr,repeat[.]) #it.page()]))
        outline(title: none, depth: 4)
      })
      next()
    }
  }
  context {
    for (k,t) in ((table,[DAFTAR TABEL]), (image,[DAFTAR GAMBAR])) {
      let items = figure.where(kind: k, outlined: true)
      if query(items).len() > 0 {
        front-title(t)
        single(outline(title: none, target: items))
        next()
      }
    }
  }
  for (k,t) in (("appendix-list",[DAFTAR LAMPIRAN]), ("symbols",[DAFTAR LAMBANG]), ("abbreviations",[DAFTAR SINGKATAN]), ("glossary",[DAFTAR ISTILAH])) {
    if has(s(k)) { front-title(t); single(s(k)); next() }
  }
  if has(s("abstract")) {
    front-title([INTISARI])
    single({
      s("abstract")
      if meta.keywords_list.len() > 0 { parbreak(); [*Kata kunci:* #meta.keywords_list.join(", ")] }
    })
    next()
  }
  if has(s("abstract-en")) {
    front-title([ABSTRACT])
    single({
      s("abstract-en")
      if meta.keywords_en_list.len() > 0 { parbreak(); [*Keywords:* #meta.keywords_en_list.join(", ")] }
    })
    next()
  }
  set page(numbering:"1")
  phase.update(2)
  counter(page).update(1)
  counter(heading).update(0)
  let reset-floats() = {
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
  }
  let float-num(n) = {
    let c = chapter.get()
    if c == "" { str(n) } else { [#c.#n] }
  }
  set figure(numbering: float-num, gap: 6pt)
  show figure: set block(above: 9.87pt, below: 9.87pt)
  show figure.where(kind: table): set figure(supplement: [Tabel])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure(supplement: [Gambar])
  show figure.where(kind: image): set figure.caption(position: bottom)
  set figure.caption(separator: [ ])
  show figure.caption: set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt, justify: false)
  show figure.caption: set align(center)
  show table.cell: set text(size: 10pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt)
  set table(align: left + top)
  set math.equation(numbering: n => [(#float-num(n))], supplement: [Persamaan], number-align: right)
  show math.equation.where(block: true): set align(left)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 1.8pt, spacing: 1.8pt)
  set footnote.entry(clearance: 14pt)
  {
    set heading(numbering: (..n) => {
      let ns = n.pos()
      if ns.len() == 1 { [BAB #numbering("I", ns.first())#linebreak()] }
      else { numbering("1.1.1.1", ..ns) }
    }, supplement: [Bab])
    show heading.where(level: 1): set align(center)
    show heading.where(level: 1): set block(above: 0pt, below: 6pt)
    show heading.where(level: 2): set block(above: 12pt, below: 6pt)
    show heading.where(level: 3): set block(above: 6pt, below: lead)
    show heading.where(level: 1): h => {
      new-chapter()
      chapter.update(str(counter(heading).at(h.location()).first()))
      reset-floats()
      upper(h)
    }
    s("body")
  }
  phase.update(3)
  if has(s("bibliography")) {
    next()
    front-title([DAFTAR PUSTAKA])
    render-bib(slots.bibliography, size: 12pt, leading: 1.8pt, hanging-indent: 1cm)
  }
  if has(s("appendix")) {
    next()
    counter(heading).update(0)
    chapter.update("A")
    reset-floats()
    set heading(numbering: (..ns) => if ns.pos().len()==1 {[LAMPIRAN #ns.pos().first()]} else {numbering("1.1",..ns.pos())}, supplement: [Lampiran])
    show heading.where(level: 1): h => {
      next()
      chapter.update(numbering("A", counter(heading).at(h.location()).first()))
      reset-floats()
      h
    }
    let a = s("appendix")
    let ns = if a.has("children") { a.children } else { (a,) }
    if ns.any(x => x.func() == heading and x.fields().at("depth", default: x.fields().at("level", default: 1)) == 1) { a }
    else { heading(level: 1)[Lampiran]; a }
  }
}
