#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, d: "") = meta.at(k, default: d)
  let s(k) = slots.at(k, default: [])
  let has(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let author-names = if named { meta.authors.map(a => a.name).join(", ") } else { "" }
  let degree = g("degree_type", d: "Tesis")
  let undergraduate = degree.starts-with("Tugas Akhir")
  let doctorate = degree == "Disertasi"
  let designation = if undergraduate { "Sarjana" } else if doctorate { "Doktor" } else { "Magister" }
  let study = g("program", d: "Teknik Geologi")
  let program = "Program Studi " + designation + " " + study
  let program-en = if undergraduate { "Bachelor's Program" } else if doctorate { "Doctoral Program" } else { "Master's Program" }
  let mode = g("printing", d: "duplex")
  let next() = pagebreak(weak: true)
  let chapter = state("itb-chapter", "")
  let lead = 8.7pt
  let pitch = 20.7pt
  set document(title: meta.title, author: if named { meta.authors.map(a => a.name) } else { () })
  set text(font: latin-serif, lang: "id", size: 12pt, fill: black, top-edge: 1em, bottom-edge: 0pt)
  let margins = if mode == "duplex" {
    (inside: 4cm, outside: 3cm, top: 3cm, bottom: 3cm)
  } else { (left: 4cm, right: 3cm, top: 3cm, bottom: 3cm) }
  set page(paper: "a4", margin: margins, numbering: none, footer-descent: 50%)
  set par(justify: true, first-line-indent: 0pt, leading: lead, spacing: lead + pitch)
  let single(c) = {
    set par(leading: 1.8pt, spacing: 1.8pt, first-line-indent: 0pt)
    c
  }
  let center-line(c, size: 12pt, bold: false) = block(width: 100%, {
    set par(justify: false, leading: 1.8pt, spacing: 1.8pt, first-line-indent: 0pt)
    align(center, text(size: size, weight: if bold {"bold"} else {"regular"}, c))
  })
  let title(c) = center-line(upper(c), size: 14pt, bold: true)
  show heading: set text(weight: "bold", size: 12pt)
  show heading.where(level: 1): set text(size: 14pt)
  show heading: set par(justify: false, first-line-indent: 0pt)
  show heading: set block(above: 20.7pt, below: 8.7pt, sticky: true)
  let front-t(c, outlined: true) = align(center, heading(numbering: none, outlined: outlined, level: 1, c))
  let front(k, c) = if named and has(s(k)) { front-t(c); s(k); next() }
  // Official Figure on cover is supplied by the student, not redistributed.
  title(meta.title)
  v(1fr)
  title(degree)
  center-line([Karya tulis sebagai salah satu syarat#linebreak()untuk memperoleh gelar #designation dari#linebreak()Institut Teknologi Bandung], bold: true)
  v(1fr)
  if named {
    center-line([Oleh], bold: true)
    title(author-names)
    if has(g("student_id")) { center-line([NIM: #g("student_id")], size: 14pt, bold:true) }
  }
  center-line([(#program)], size: 14pt, bold: true)
  v(1fr)
  if has(s("cover-logo")) {
    align(center,{
      show figure: set figure(outlined: false)
      show figure: f => f.body
      show image: set image(height: 3.5cm)
      s("cover-logo")
    })
  } else { v(3.5cm) }
  v(1fr)
  center-line([INSTITUT TEKNOLOGI BANDUNG], size: 14pt, bold: true)
  if has(g("date_month")) { center-line(g("date_month"), size: 14pt, bold: true) }
  next()
  set page(numbering: "i", footer: context align(center, move(dx: if mode == "duplex" and calc.even(here().page()) {5mm}else{-5mm}, counter(page).display("i"))), footer-descent: 50%)
  counter(page).update(1)
  let abstracts(en: false) = {
    front-t(if en { [ABSTRACT] } else { [ABSTRAK] })
    center-line(if en { upper(g("title_en", d: meta.title)) } else {upper(meta.title)}, size: 14pt,bold: true)
    v(13.8pt)
    center-line(if en {[By]} else {[Oleh]})
    if named {
      center-line(author-names, size:14pt,bold:true)
      if has(g("student_id")) {center-line([NIM: #g("student_id")],size:14pt,bold:true)}
    }
    center-line(if en {[(#program-en in #g("program_en",d:study))]} else {[(#program)]},size:14pt,bold:true)
    v(41.4pt)
    single({ s(if en {"abstract-en"}else{"abstract"}); parbreak()
      let keys = if en {meta.keywords_en_list} else {meta.keywords_list}
      if keys.len()>0 {[#if en {[Keywords:]}else{[Kata kunci:]} #keys.join(", ")]}
    })
    next()
  }
  if has(s("abstract")) { abstracts() }
  if has(s("abstract-en")) { abstracts(en:true) }
  let advisors = if named { g("advisor").split("\n").filter(has) } else { () }
  if named and (advisors.len()>0 or has(s("approval"))) {
    // Title of this front page is a TOC entry. Actual signature field stays empty.
    { show heading: _=>[]; heading(level:1, numbering:none, outlined:true, [HALAMAN PENGESAHAN]) }
    title(meta.title)
    v(18pt)
    center-line([Oleh])
    center-line(author-names,bold:true)
    if has(g("student_id")) { center-line([NIM: #g("student_id")],bold:true) }
    center-line([(#program)],bold:true)
    v(12pt)
    center-line([Institut Teknologi Bandung])
    v(32pt)
    center-line([Menyetujui])
    center-line(if advisors.len()>1 {[Tim Pembimbing]}else{[Pembimbing]})
    center-line([Tanggal #g("approval_date")])
    v(20pt)
    if has(s("approval")) { s("approval") }
    let sig(i,a) = center-line({
      if doctorate { if i==0 {[Ketua]}else{[Anggota]} }
      else if advisors.len()>1 { if i==0 {[Pembimbing Pertama]}else if i==1 {[Pembimbing Kedua]}else{[Pembimbing #numbering("1",i+1)]} }
      v(32pt)
      line(length:86%,stroke:.5pt)
      linebreak()
      [(#a)]
    })
    if advisors.len() == 3 {
      sig(0,advisors.first())
      v(16pt)
      grid(columns:(1fr,1fr),column-gutter:12pt,align:left+top,sig(1,advisors.at(1)),sig(2,advisors.at(2)))
    } else if advisors.len()==1 { sig(0,advisors.first()) }
    else if advisors.len()>1 { grid(columns:(1fr,1fr),column-gutter:12pt,row-gutter:12pt,align:left+top,..advisors.enumerate().map(((i,a))=>sig(i,a))) }
    next()
  }
  if named {
    front-t([PEDOMAN PENGGUNAAN #upper(degree)])
    if has(s("usage")) { s("usage") }
    else {
      [#if doctorate {[Disertasi Doktor]} else if undergraduate {[Tugas Akhir]} else {[Tesis S2]} yang tidak dipublikasikan terdaftar dan tersedia di Perpustakaan Institut Teknologi Bandung, dan terbuka untuk umum dengan ketentuan bahwa hak cipta ada pada pengarang dengan mengikuti aturan HaKI yang berlaku di Institut Teknologi Bandung. Referensi kepustakaan diperkenankan dicatat, tetapi pengutipan atau peringkasan hanya dapat dilakukan seizin pengarang dan harus disertai dengan kaidah ilmiah untuk menyebutkan sumbernya.]
      if author-names!="" and g("date_month")!="" {
        let year = g("date_month").split(" ").last()
        parbreak()
        [Sitasi hasil penelitian #degree ini dapat ditulis dalam bahasa Indonesia sebagai berikut:]
        par(hanging-indent:1cm)[#author-names. (#year): #meta.title, #degree Program #designation, Institut Teknologi Bandung.]
        if g("title_en")!="" {
          parbreak()
          [dan dalam bahasa Inggris sebagai berikut:]
          par(hanging-indent:1cm)[#author-names. (#year): #g("title_en"), #if doctorate {[Doctoral Dissertation]} else if undergraduate {[Bachelor's Thesis]} else {[Master’s Program Thesis]}, Institut Teknologi Bandung.]
        }
      }
      if not undergraduate {
        parbreak()
        [Memperbanyak atau menerbitkan sebagian atau seluruh #lower(degree) haruslah seizin Dekan Sekolah Pascasarjana, Institut Teknologi Bandung.]
      }
    }
    next()
  }
  if named and has(s("dedication")) {
    { show heading: _=>[]; heading(level:1,numbering:none,outlined:true,[HALAMAN PERUNTUKAN]) }
    v(1fr); align(center,emph(s("dedication"))); v(1fr); next()
  }
  front("acknowledgements",[KATA PENGANTAR])
  context if query(heading.where(outlined:true)).len()>0 {
    front-t([DAFTAR ISI])
    single({
      show outline.entry: it=>if it.element.func()!=heading or it.element.supplement != [Lampiran] {it}
      outline(title:none,depth:3)
    })
    next()
  }
  let listof(c,t) = context if query(t).len()>0 {front-t(c);single(outline(title:none,target:t));next()}
  listof([DAFTAR LAMPIRAN],heading.where(supplement:[Lampiran]))
  listof([DAFTAR GAMBAR DAN ILUSTRASI],figure.where(kind:image,outlined:true))
  listof([DAFTAR TABEL],figure.where(kind:table,outlined:true))
  if has(s("symbols")) {front-t([DAFTAR SINGKATAN DAN LAMBANG]);single(s("symbols"));next()}
  if has(s("abbreviations")) {front-t([DAFTAR SINGKATAN]);single(s("abbreviations"));next()}
  set page(numbering:"1",footer: context align(center, move(dx: if mode == "duplex" and calc.even(here().page()) {5mm}else{-5mm}, counter(page).display("1"))),footer-descent:50%)
  counter(page).update(1)
  counter(heading).update(0)
  let reset-floats() = {
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let float-num(n) = {
    if chapter.get()=="" {str(n)} else {[#chapter.get().#n]}
  }
  set figure(numbering:float-num,gap:13.8pt)
  show figure: set block(above:20.7pt,below:20.7pt)
  show figure.where(kind:image): set figure(supplement:[Gambar])
  show figure.where(kind:table): set figure(supplement:[Tabel])
  show figure.where(kind:table): set figure.caption(position:top)
  set figure.caption(separator:[ ])
  show figure.caption: set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  show figure.caption: c=>context {
    let prefix = [#c.supplement #numbering(c.numbering, ..c.counter.get()) ]
    let width = 14cm
    let prefix-width=measure(prefix).width
    block(width:100%,sticky:c.position==top,{
      if measure(c.body).width + prefix-width > width {
        set par(justify:true,hanging-indent:prefix-width)
        align(left,c)
      }else{align(center,c)}
    })
  }
  set table(align:left+top)
  show table.cell: set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  show table.cell: set text(hyphenate:true)
  show table.cell: it=>block(width:100%,inset:(top:3pt,bottom:4pt),it.body)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(leading:1.8pt,spacing:1.8pt)
  set footnote.entry(clearance:15pt)
  show quote.where(block:true): set par(leading:1.8pt,spacing:1.8pt)
  set math.equation(numbering:n=>[(#float-num(n))],supplement:[Persamaan],number-align:right)
  {
    set heading(numbering:(..n)=>{
      let ns=n.pos()
      if ns.len()==1 {[Bab #numbering("I",ns.first())]} else {numbering("I.1.1.1",..ns)}
    },supplement:[Bab])
    show heading.where(level:1): set align(center)
    show heading.where(level:1):set block(above:0pt,below:8.7pt)
    show heading.where(level:1): h=>{
      next()
      chapter.update(numbering("I",counter(heading).at(h.location()).first()))
      reset-floats()
      h
    }
    s("body")
  }
  if has(s("bibliography")) { next(); front-t([DAFTAR PUSTAKA]);render-bib(s("bibliography"),size:12pt,leading:1.8pt,hanging-indent:1cm) }
  if has(s("appendix")) {
    next()
    v(1fr)
    front-t([LAMPIRAN])
    v(1fr)
    next()
    counter(heading).update(0)
    set heading(numbering:(..n)=>{
      let ns=n.pos()
      if ns.len()==1 {[Lampiran #numbering("A",ns.first())]} else {numbering("A.1.1",..ns)}
    },supplement:[Lampiran])
    show heading.where(level:1):h=>{
      next()
      chapter.update(numbering("A",counter(heading).at(h.location()).first()))
      reset-floats()
      h
    }
    let a=s("appendix")
    let ns=if a.has("children"){a.children}else{(a,)}
    let top(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
    if ns.any(top) {
      let i=ns.position(top)
      let prefix=ns.slice(0,i)
      if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
      ns.at(i)
      prefix.join()
      ns.slice(i+1).join()
    } else {heading(level:1)[Data tambahan];a}
  }
}
