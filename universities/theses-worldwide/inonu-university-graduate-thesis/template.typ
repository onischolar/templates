#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(continued: (none, "(Devam)", "(Devam)"), repeat-caption: true, table-align: left)
  show: oni-figures
  let g(k, d: "") = meta.at(k, default: d)
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let p(k) = if meta.is_blind { "" } else { g(k) }
  let author = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let up(x) = upper(x.replace("i", "İ").replace("ı", "I"))
  let heading-up(h) = if h.func() == text { up(h.text) } else { upper(h) }
  let doctor = g("degree", d: "master") == "doctor"
  let deg = if doctor { "Doktora Tezi" } else { "Yüksek Lisans Tezi" }
  let degfull = if g("joint", d: false) { [ORTAK #up(deg)] } else { up(deg) }
  let deg-en = if doctor { "DOCTORAL DISSERTATION" } else { "MASTER'S THESIS" }
  let inst = g("institute", d: "Lisansüstü Eğitim Enstitüsü")
  let fs = 11pt
  let single = fs * .15
  let lead = fs * .725
  let pitch = fs + lead
  let next() = pagebreak(weak: true)
  let jury = (p("jury1"), p("jury2"), p("jury3"), p("jury4"), p("advisor")).filter(has)
  set document(title: meta.title, author: if has(author) { (author,) } else { () })
  set text(font: ("Calibri",) + latin-sans, size: fs, top-edge: fs, bottom-edge: 0pt, lang: "tr", region: "TR", fill: black, hyphenate: false)
  set par(first-line-indent: (amount: 12.5mm, all: true), leading: lead, spacing: lead, justify: true)
  set page(paper: "a4", margin: 25mm, numbering: none)
  {
    set par(first-line-indent: 0pt, leading: 4.8pt, spacing: 4.8pt, justify: false)
    align(center, {
      image("assets/logo.png", width: 45mm, alt: "İnönü Üniversitesi")
      if has(inst) { parbreak(); strong(up(inst)) }
      v(1fr)
      text(size: 32pt, top-edge: 32pt, up(meta.title))
      v(1fr)
      text(size: 26pt, top-edge: 26pt, degfull)
      parbreak()
      text(size: 15pt, top-edge: 15pt, deg-en)
      v(1fr)
      text(size: 21pt, top-edge: 21pt, up(author))
      v(1fr)
      block(width: 100%, fill: if doctor { rgb("#D9A219") } else { rgb("#006078") }, inset: 5pt, text(size: 15pt, top-edge: 15pt, fill: if doctor { black } else { white }, [MALATYA #g("year")]))
    })
  }
  next()
  {
    set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
    set text(weight: "bold")
    align(center, {
      [T.C. \ İNÖNÜ ÜNİVERSİTESİ \ #up(inst)]
      v(1fr)
      up(meta.title)
      v(1fr)
      author
      v(1fr)
      if has(g("discipline")) { g("discipline"); linebreak() }
      if has(g("programme")) { g("programme") }
      v(1fr)
      deg
      v(1fr)
      if has(p("advisor")) { [Tez Danışmanı \ #p("advisor")] }
      if has(p("coadvisor")) { v(10pt); [İkinci Tez Danışmanı \ #p("coadvisor")] }
      if jury.len() > 0 {
        v(1fr)
        [Tez Jüri Üyeleri]
        set par(leading: single, spacing: single)
        for j in jury { parbreak(); j }
      }
      if has(g("funding")) { v(1fr); text(weight: "regular", [Bu araştırma İnönü Üniversitesi Bilimsel Araştırma Projeleri Birimi tarafından #g("funding") proje numarası ile desteklenmiştir.]) }
      v(1fr)
      underline([MALATYA])
      parbreak()
      g("year")
    })
  }
  next()
  let front(c, listed: true) = {
    show heading: set text(size: 14pt, top-edge: 14pt, weight: "bold")
    show heading: set block(width: 100%, sticky: true, above: 0pt, below: pitch)
    show heading: set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
    show heading: set align(center)
    show heading.where(level: 1): h => block(width: 100%, sticky: true, align(center, h.body))
    heading(numbering: none, level: 1, outlined: listed, c)
  }
  if not meta.is_blind and (has(author) or has(p("advisor")) or has(s("approval"))) {
    {
      set par(first-line-indent: 0pt, leading: single, spacing: 5pt, justify: true)
      table(columns: (36mm, 1fr, 38mm), align: center+horizon, stroke: .5pt, inset: 4pt,
        [İNÖNÜ ÜNİVERSİTESİ], strong([KABUL ONAY FORMU]), text(size: 9pt, [Doküman No: İNÜ-KYS-FRM-142]))
      v(5mm)
      align(center, strong([İNÖNÜ ÜNİVERSİTESİ \ #up(inst) MÜDÜRLÜĞÜ]))
      v(5mm)
      align(center, [#meta.title \ #degfull])
      v(8mm)
      grid(columns: if has(p("coadvisor")) { (1fr, 1fr, 1fr) } else { (1fr, 1fr) }, align: center+top, column-gutter: 5mm,
        [DANIŞMAN \ #p("advisor")], ..(if has(p("coadvisor")) { ([İKİNCİ TEZ DANIŞMANI \ #p("coadvisor")],) } else { () }), [HAZIRLAYAN \ #author])
      v(8mm)
      if has(p("student_id")) { [Öğrenci No: #p("student_id")]; parbreak() }
      if has(s("approval")) { s("approval") } else { [Jürimiz tarafından #g("defense_date") tarihinde yapılan tez savunma sınavı sonucunda bu tez değerlendirilmiştir.] }
      v(6mm)
      grid(columns: (1fr, 36mm), align: (left+top, center+top), row-gutter: 5mm, strong([Jüri Üyelerinin Unvanı Adı Soyadı]), strong([İmza]),
        ..jury.map(j => (block(height: 9mm, j), align(center, line(length: 30mm)))).flatten())
      v(6mm)
      align(center, strong([O N A Y]))
      [Bu tez İnönü Üniversitesi Lisansüstü Eğitim-Öğretim Yönetmeliği hükümleri uyarınca Enstitü Yönetim Kurulu tarafından değerlendirilmiştir.]
      if has(g("approval_date")) or has(g("approval_number")) { parbreak(); [#g("approval_date") #g("approval_number")] }
      if has(p("director")) { v(8mm); align(center, [#p("director") \ Enstitü Müdürü]) }
    }
    next()
  }
  if not meta.is_blind and (has(author) or has(s("declaration")) or has(s("ai_declaration"))) {
    front([ETİK VE ÜRETKEN YAPAY ZEKÂ BEYANI], listed: false)
    if not meta.is_blind {
      if has(s("declaration")) { s("declaration") } else { [Bu tez çalışmasında bilimsel etik ve akademik dürüstlük ilkelerine uygun davranıldığını ve kullanılan kaynakların belirtildiğini beyan ederim.] }
      parbreak()
      let use = g("ai_use", d: "unspecified")
      [#if use == "no" { [☒] } else { [☐] } Üretken yapay zekâ araçları kullanılmamıştır.]
      parbreak()
      [#if use == "yes" { [☒] } else { [☐] } Üretken yapay zekâ araçları kullanılmıştır.]
      if has(s("ai_declaration")) { parbreak(); s("ai_declaration") }
    }
    v(15mm)
    if has(author) { align(right, [#author \ #g("defense_date")]) }
    next()
  }
  if has(s("dedication")) and not meta.is_blind { align(center+horizon, s("dedication")); next() }
  // Preliminary pages from the covers are counted; no visible folios before the abstracts.
  set page(numbering: "i", number-align: bottom+right, footer: none)
  front([İÇİNDEKİLER], listed: false)
  {
    set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
    show outline.entry: e => link(e.element.location(), block(width: 100%, inset: (left: (e.level - 1) * 5mm), above: if e.level == 1 { 6pt } else { 0pt }, below: 3pt,
      grid(columns: (1fr, auto), align: (left+top, right+top), column-gutter: 6pt, [#if e.element.supplement == [Ek] { [EK-] }#e.prefix() #e.body() #box(width: 1fr, repeat[.])], e.page())))
    outline(title: none, depth: 3)
  }
  next()
  if has(s("acknowledgements")) and not meta.is_blind { front([TEŞEKKÜR], listed: false); s("acknowledgements"); next() }
  set page(footer: context align(right, counter(page).display("i")))
  let abstract(c, en, title, keys) = if has(c) {
    set text(lang: if en { "en" } else { "tr" })
    set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
    front(if en { [ABSTRACT] } else { [ÖZET] })
    if has(title) { block(width: 100%, sticky: true, align(center, par(justify: false, first-line-indent: 0pt, text(size: 12pt, top-edge: 12pt, weight: "bold", title)))); v(pitch) }
    c
    if has(keys) { parbreak(); [#strong(if en { [Keywords:] } else { [Anahtar Kelimeler:] }) #keys] }
    next()
  }
  let keys = meta.at("keywords_list", default: ()).sorted().join(", ")
  let enkeys = if has(g("keywords_en")) { g("keywords_en") } else { meta.at("keywords_en_list", default: ()).sorted().join(", ") }
  abstract(s("abstract"), false, meta.title, keys)
  abstract(s("abstract-en"), true, g("title_en"), enkeys)
  if has(s("symbols")) or has(s("abbreviations")) {
    front([SİMGELER VE KISALTMALAR DİZİNİ])
    if has(s("symbols")) { s("symbols") }
    if has(s("abbreviations")) { parbreak(); s("abbreviations") }
    next()
  }
  let listing(c, target) = context if query(target).len() > 0 { front(c); set par(first-line-indent: 0pt, leading: lead, spacing: lead); outline(title: none, target: target); next() }
  listing([ŞEKİLLER DİZİNİ], figure.where(kind: image))
  listing([TABLOLAR DİZİNİ], figure.where(kind: table))
  counter(page).update(1)
  set page(numbering: "1", number-align: bottom+center, footer: context align(center, counter(page).display("1")))
  counter(heading).update(0)
  set heading(numbering: "1.1.", supplement: [Bölüm])
  show heading: set text(size: fs, top-edge: fs, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(width: 100%, sticky: true, above: 12pt, below: 6pt, inset: (left: 12.5mm))
  show heading.where(level: 1): set block(above: 0pt, below: pitch, inset: 0pt)
  show heading.where(level: 1): set text(size: 14pt, top-edge: 14pt)
  show heading.where(level: 1): h => block(width: 100%, sticky: true, align(center, [#context counter(heading).display(h.numbering) #heading-up(h.body)]))
  show heading.where(level: 4): set heading(outlined: false)
  show heading.where(level: 5): set heading(numbering: none, outlined: false)
  show figure: set block(above: 12pt, below: 12pt)
  set figure(numbering: n => [#counter(heading).get().first().#n], gap: 6pt)
  show figure.where(kind: table): set figure(supplement: [Tablo])
  show figure.where(kind: image): set figure(supplement: [Şekil])
  show figure.caption: set block(width: 100%)
  show figure.caption.where(kind: table): set align(left)
  show figure.caption.where(kind: image): set align(center)
  show figure.caption: set text(size: fs, top-edge: fs)
  show figure.caption: set par(first-line-indent: 0pt, leading: lead, spacing: lead)
  show table.cell: set text(size: fs, top-edge: fs)
  show table.cell: set par(first-line-indent: 0pt, leading: lead, spacing: lead)
  set table(align: left+top)
  show footnote.entry: set text(size: 10pt, top-edge: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 3pt)
  set math.equation(numbering: n => [(#counter(heading).get().first().#n)])
  let reset() = { counter(figure.where(kind: table)).update(0); counter(figure.where(kind: image)).update(0); counter(math.equation).update(0) }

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
    for (i, (h, pre, b)) in chapters(s("body")).enumerate() {
      if h != none {
        if i > 0 { next() }
        reset()
        pre.join()
        h
        if i == 0 and (h.body == [Giriş] or h.body == [GİRİŞ]) {
          show heading: set heading(numbering: none, outlined: false)
          b.join()
        } else { b.join() }
      } else { b.join() }
    }
  }
  if has(s("bibliography")) or has(s("bib_manual")) {
    next()
    front([KAYNAKLAR])
    set par(first-line-indent: 0pt, leading: lead, spacing: lead)
    if has(s("bibliography")) { render-bib(s("bibliography"), size: fs, leading: lead, entry-spacing: lead, hanging-indent: 12.5mm) } else { s("bib_manual") }
  }
  if has(s("appendix")) {
    next()
    counter(heading).update(0)
    set heading(numbering: "1.1", supplement: [Ek])
    show heading.where(level: 1): h => block(width: 100%, sticky: true, align(left, [EK-#context counter(heading).display(h.numbering) #h.body]))
    show heading.where(level: 1): set block(above: 0pt, below: pitch)
    set figure(numbering: n => [Ek #counter(heading).get().first().#n])
    set math.equation(numbering: n => [(Ek #counter(heading).get().first().#n)])
    for (i, (h, pre, b)) in chapters(s("appendix")).enumerate() {
      if i > 0 { next() }
      reset()
      pre.join()
      if h == none { heading(level: 1, []) } else { h }
      b.join()
    }
  }
  if has(s("biography")) and not meta.is_blind {
    next()
    front([ÖZGEÇMİŞ], listed: false)
    s("biography")
  }
}
