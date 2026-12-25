#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, d: "") = meta.at(k, default: d)
  let s(k) = slots.at(k, default: [])
  let has(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let a = if named { meta.authors.map(a => a.name).join(", ") } else { "" }
  let kind = g("degree_type", d: "Skripsi")
  let phase = state("ui-phase", 0)
  let next() = pagebreak(weak: true)
  set document(title: meta.title, author: if named { meta.authors.map(a => a.name) } else { () })
  set text(font: latin-serif, lang: "id", size: 12pt, fill: black, top-edge: 12pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 1cm, all: true), leading: 8.7pt, spacing: 8.7pt, justify: true)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(sticky: true)
  set page(
    width: 215mm, height: 297mm, margin: 3cm, numbering: "i",
    header: context {
      if phase.get() >= 4 {
        let start = query(metadata.where(value: "ui-body-start")).first(default: none)
        let n = if start == none { counter(page).get().first() } else { here().page() - start.location().page() + 1 }
        align(if calc.odd(n) { right } else { left }, str(n))
      }
    },
    footer: context {
      let p = phase.get()
      if p == 2 or p == 3 {
        align(center, counter(page).display("i"))
      }
      if p == 3 or p == 4 {
        place(right, text(font: ("Arial",) + latin-sans, size: 10pt, weight: "bold")[Universitas Indonesia])
      }
    },
    header-ascent: 50%, footer-descent: 16%,
  )
  let compact(c) = {
    set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt, justify: false)
    c
  }
  let centered(c) = align(center, compact(c))
  let front-title(t, outlined: true) = {
    set text(weight: "bold")
    set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt)
    align(center, if outlined { heading(level: 1, numbering: none, t) } else { t })
    v(8.7pt)
  }
  let info(rows) = compact(grid(
    columns: (auto, auto, 1fr), column-gutter: 5pt, row-gutter: 5pt,
    align: (left, left, left + top), ..rows.filter(r => has(r.last())).flatten(),
  ))
  let logo = {
    if has(s("cover-logo")) {
      show figure: set figure(outlined: false)
      show figure: f => f.body
      show image: set image(width: 25mm)
      s("cover-logo")
    } else { v(25mm) }
  }
  let cover(inner: false) = {
    centered({
      logo
      v(6pt)
      strong[UNIVERSITAS INDONESIA]
      v(.7fr)
      text(size: 14pt, weight: "bold", upper(meta.title))
      v(1.4fr)
      text(size: 14pt, weight: "bold", upper(kind))
      if inner and has(g("degree_name")) {
        v(13pt)
        [Diajukan untuk memenuhi persyaratan memperoleh gelar #g("degree_name")]
      }
      v(1.2fr)
      if named and has(a) { strong(upper(a)) }
      if named and has(g("student_id")) { linebreak(); strong(g("student_id")) }
      v(1.2fr)
      if has(g("faculty")) { strong(upper(g("faculty"))); linebreak() }
      if has(g("program")) { strong(upper(g("program"))); linebreak() }
      if has(g("place")) { strong(upper(g("place"))); linebreak() }
      if has(g("date")) { strong(upper(g("date"))) }
    })
  }
  cover()
  next()
  phase.update(1)
  counter(page).update(1)
  cover(inner: true)
  next()
  phase.update(2)
  let declaration(t, k) = {
    v(32pt)
    front-title(t)
    set par(first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt)
    align(center, s(k))
    v(28pt)
    if named {
      info((("Nama", ":", a), ("NPM", ":", g("student_id")),
        ("Tanda Tangan", ":", line(length: 100pt)), ("Tanggal", ":", g("defense_date"))))
    }
    next()
  }
  if named {
    declaration([HALAMAN PERNYATAAN ORISINALITAS], "originality")
    declaration([HALAMAN PERNYATAAN PENGGUNAAN KECERDASAN ARTIFISIAL], "ai-declaration")
    front-title([HALAMAN PENGESAHAN])
    info((("Nama", ":", a), ("NPM", ":", g("student_id")),
      ("Program Studi", ":", g("program")), ("Judul " + kind, ":", meta.title)))
    v(22pt)
    s("approval")
    v(22pt)
    centered(strong[DEWAN PENGUJI])
    v(10pt)
    if has(g("advisor")) {
      info(((if kind == "Disertasi" { "Promotor" } else { "Pembimbing" }, ":", [#g("advisor") #h(1fr) (................)]),))
    }
    for ln in g("committee").split("\n").filter(has) {
      info((("Penguji", ":", [#ln #h(1fr) (................)]),))
      v(8pt)
    }
    v(24pt)
    info((("Ditetapkan di", ":", g("place")), ("Tanggal", ":", g("defense_date"))))
    next()
    if has(s("acknowledgements")) {
      front-title([KATA PENGANTAR])
      v(25pt)
      s("acknowledgements")
      next()
    }
    front-title([HALAMAN PERNYATAAN PERSETUJUAN PUBLIKASI KARYA ILMIAH UNTUK KEPENTINGAN AKADEMIS])
    info((("Nama", ":", a), ("NPM", ":", g("student_id")), ("Program Studi", ":", g("program")),
      ("Fakultas", ":", g("faculty")), ("Jenis karya", ":", kind)))
    v(18pt)
    s("publication")
    v(28pt)
    info((("Dibuat di", ":", g("place")), ("Pada tanggal", ":", g("defense_date"))))
    centered([Yang menyatakan#linebreak()#v(25pt)#a])
    next()
  }
  phase.update(3)
  let abstract-block(en: false) = {
    set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt, justify: true)
    front-title(if en { [ABSTRACT] } else { [ABSTRAK] })
    let labels = if en { ("Name", "Study Program", "Title") } else { ("Nama", "Program Studi", "Judul") }
    let title = if en { g("title_en") } else { meta.title }
    info(((labels.at(0), ":", a),
      (labels.at(1), ":", g("program")), (labels.at(2), ":", title)))
    v(12pt)
    s(if en { "abstract-en" } else { "abstract" })
    let kws = if en { meta.keywords_en_list } else { meta.keywords_list }
    if kws.len() > 0 {
      v(12pt)
      [#strong(if en { [Keywords:] } else { [Kata Kunci:] }) #kws.join("; ")]
    }
  }
  if has(s("abstract")) { abstract-block() }
  if has(s("abstract-en")) {
    if has(s("abstract")) { v(18pt) }
    abstract-block(en: true)
  }
  if has(s("abstract")) or has(s("abstract-en")) { next() }
  front-title([DAFTAR ISI], outlined: false)
  {
    set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt)
    show outline.entry.where(level: 1): it => {
      let h = it.element
      let prefix = if h.numbering == none { [] } else if h.supplement == [Bab] {
        [#counter(heading).at(h.location()).first(). ]
      } else { [#it.prefix() ] }
      link(h.location(), grid(columns: (1fr, auto), align: (left + top, right + bottom), column-gutter: 3pt,
        [#strong(upper(prefix + it.body())) #box(width: 1fr, repeat[.])], it.page()))
    }
    outline(title: none, depth: 4)
  }
  next()
  context {
    for (k,t) in ((table,[DAFTAR TABEL]), (image,[DAFTAR GAMBAR])) {
      let items = figure.where(kind: k, outlined: true)
      if query(items).len() > 0 {
        front-title(t, outlined: false)
        set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt)
        outline(title: none, target: items)
        next()
      }
    }
  }
  phase.update(4)
  set page(numbering: "1")
  counter(page).update(1)
  metadata("ui-body-start")
  counter(heading).update(0)
  let reset-floats() = {
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
  }
  let chapter-num(n) = [#calc.max(1, counter(heading).get().first()).#n]
  set figure(gap: 13.8pt)
  show figure: set block(above: 20.7pt, below: 20.7pt)
  show figure.where(kind: table): set figure(supplement: [Tabel], numbering: chapter-num)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure(supplement: [Gambar], numbering: chapter-num)
  show figure.caption: set text(size: 12pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt)
  show figure.caption: set align(center)
  show table: set text(size: 10pt)
  show table: set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt)
  set table(align: left + top)
  set math.equation(numbering: n => [(#chapter-num(n))], number-align: end)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  set footnote.entry(clearance: 14pt)
  {
    set heading(numbering: (..n) => {
      let ns = n.pos()
      if ns.len() == 1 { [BAB #ns.first()#linebreak()] }
      else { numbering("1.1.1.1", ..ns) }
    }, supplement: [Bab])
    show heading: set text(size: 12pt, weight: "bold")
    show heading: set par(first-line-indent: 0pt, justify: false, leading: 8.7pt)
    show heading: set block(above: 8.7pt, below: 8.7pt, sticky: true)
    show heading.where(level: 1): set align(center)
    show heading.where(level: 1): h => {
      next()
      reset-floats()
      set par(leading: 1.8pt)
      upper(h)
    }
    s("body")
  }
  if has(s("bibliography")) {
    next()
    front-title([DAFTAR REFERENSI])
    render-bib(slots.bibliography, size: 12pt, leading: 8.7pt)
  }
  if has(s("appendix")) {
    next()
    phase.update(5)
    front-title([LAMPIRAN])
    counter(heading).update(0)
    reset-floats()
    let appendix-num(n) = [#numbering("A", calc.max(1, counter(heading).get().first())).#n]
    show figure.where(kind: table): set figure(numbering: appendix-num)
    show figure.where(kind: image): set figure(numbering: appendix-num)
    set math.equation(numbering: n => [(#appendix-num(n))])
    set heading(numbering: "A.1.1.1", supplement: [Lampiran])
    show heading: set text(size: 12pt, weight: "bold")
    show heading: set block(sticky: true, above: 8.7pt, below: 8.7pt)
    show heading.where(level: 1): h => { reset-floats(); h }
    s("appendix")
  }
}
