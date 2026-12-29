#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(continued: (none, "(Devam)", "(Devam)"), repeat-caption: true)
  show: oni-figures
  let g(k, d: "") = meta.at(k, default: d)
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let p(k) = if meta.is_blind { "" } else { g(k) }
  let author = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let up(x) = upper(x.replace("i", "İ").replace("ı", "I"))
  let ordinals = ("BİRİNCİ", "İKİNCİ", "ÜÇÜNCÜ", "DÖRDÜNCÜ", "BEŞİNCİ", "ALTINCI", "YEDİNCİ", "SEKİZİNCİ", "DOKUZUNCU", "ONUNCU")
  let heading-up(h) = if h.func() == text { up(h.text) } else { upper(h) }
  let degree = g("degree", d: "master")
  let deg = if degree == "doctor" { "Doktora Tezi" } else if degree == "art" { "Sanatta Yeterlik Tezi" } else { "Yüksek Lisans Tezi" }
  let deg-en = if degree == "doctor" { "Doctoral Thesis" } else if degree == "art" { "Proficiency in Art Thesis" } else { "Master's Thesis" }
  let next() = pagebreak(weak: true)
  let pitch = 20.7pt
  let fs = 12pt
  let lead = 8.7pt
  let single = 1.8pt
  let marker = metadata("dpu-cover")
  let on-cover() = query(metadata.where(value: "dpu-cover")).any(m => m.location().page() == here().page())
  set document(title: meta.title, author: if has(author) { (author,) } else { () })
  set text(font: ("Times New Roman",) + latin-serif, hyphenate: false, size: fs, top-edge: fs, bottom-edge: 0pt, lang: "tr", region: "TR", fill: black)
  set par(first-line-indent: (amount: 15mm, all: true), leading: lead, spacing: lead + 12pt, justify: true)
  set page(paper: "a4", margin: (x: 30mm, y: 20mm), numbering: none)
  {
    set text(size: 10pt, top-edge: 10pt, weight: "bold")
    set par(justify: false, first-line-indent: 0pt, leading: 1.5pt, spacing: 5pt)
    v(1fr)
    align(center, [#up(meta.title) \ (#deg) \ #up(author) \ Kütahya #g("year")])
  }
  next()
  {
    set par(first-line-indent: 0pt, leading: single, spacing: 4pt, justify: false)
    align(center, {
      [T.C. \ KÜTAHYA DUMLUPINAR ÜNİVERSİTESİ \ LİSANSÜSTÜ EĞİTİM ENSTİTÜSÜ]
      if has(g("programme")) { linebreak(); [#g("programme") Anabilim Dalı] }
      v(1fr)
      deg
      v(1fr)
      text(size: 14pt, top-edge: 14pt, weight: "bold", up(meta.title))
      v(1fr)
      if has(p("advisor")) { [Danışman: \ #p("advisor")] }
      v(1fr)
      if has(author) { [Hazırlayan: \ #author] }
      v(1fr)
      [Kütahya #g("year")]
    })
  }
  next()
  let front(c, listed: true) = {
    show heading: set text(size: 12pt, top-edge: 12pt, weight: "bold")
    show heading: set block(width: 100%, sticky: true, above: 0pt, below: pitch)
    show heading: set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
    show heading: set align(center)
    show heading.where(level: 1): h => block(width: 100%, sticky: true, align(center, h.body))
    heading(numbering: none, level: 1, outlined: listed, c)
  }
  if not meta.is_blind and (has(author) or has(p("advisor")) or has(s("approval"))) {
    set page(margin: (x: 30mm, y: 25mm))
    set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
    front([Kabul ve Onay], listed: false)
    align(center, [Kütahya Dumlupınar Üniversitesi \ Lisansüstü Eğitim Enstitüsü])
    parbreak()
    [#if has(g("programme")) { [#g("programme") Anabilim Dalında ] } #if has(p("student_id")) { [#p("student_id") öğrenci numaralı ] } #if has(author) { [#author tarafından hazırlanan ] } #emph(meta.title) başlıklı #deg ile ilgili tez savunma sınavı.]
    if has(s("approval")) { parbreak(); s("approval") }
    if has(g("defense_date")) { align(right, g("defense_date")) }
    v(8mm)
    let jury = (p("advisor"), p("jury1"), p("jury2"), p("jury3"), p("jury4")).filter(has)
    table(columns: (1fr, 16mm, 16mm), align: left+top, inset: 4pt, stroke: .5pt + black,
      table.header(table.cell(rowspan: 2, [Tez Jürisi]), table.cell(colspan: 2, [İmza]), [Kabul], [Ret]),
      ..jury.map(name => (block(height: 14mm, name), [], [])).flatten())
    if has(p("director")) { v(12mm); align(right, [Onay \ #p("director") \ Enstitü Müdürü]) }
    next()
  }
  front([Bilimsel Etik Bildirimi], listed: false)
  if has(s("declaration")) and not meta.is_blind { s("declaration") } else {
    [Bu çalışmanın bilimsel etik ve akademik kurallara uygun olarak yürütüldüğünü, yararlanılan bütün kaynakların belirtildiğini beyan ederim.]
  }
  v(18mm)
  align(right, [#g("defense_date") \ #author])
  next()
  if has(s("ai_declaration")) and not meta.is_blind {
    front([Üretken Yapay Zekâ Kullanım Beyanı], listed: false)
    s("ai_declaration")
    v(15mm)
    align(right, author)
    next()
  }
  if has(s("biography")) and not meta.is_blind {
    front([Öz Geçmiş], listed: false)
    s("biography")
    next()
  }
  counter(page).update(5)
  metadata("dpu-first-prelim")
  set page(margin: (left: 40mm, right: 20mm, y: 25mm), numbering: "i", number-align: top+right, header: context if not on-cover() { align(right, if query(metadata.where(value: "dpu-first-prelim")).any(m => m.location().page() == here().page()) { [v] } else { counter(page).display("i") }) })
  let abstract(c, en, title, keys) = if has(c) {
    set text(lang: if en { "en" } else { "tr" })
    front(if en { [ABSTRACT] } else { [ÖZET] })
    align(center, {
      set par(justify: false, first-line-indent: 0pt, leading: single, spacing: single)
      if has(title) { strong(if en { upper(title) } else { up(title) }); parbreak() }
      if has(author) { strong(author); parbreak() }
      [#if en { deg-en } else { deg } #g("programme")]
      if has(p("advisor")) { parbreak(); [#if en { [Supervisor:] } else { [Tez Danışmanı:] } #p("advisor")] }
      if has(g("date")) or has(s("body")) {
        parbreak()
        if has(g("date")) { g("date") }
        if has(s("body")) {
          if has(g("date")) { [, ] }
          context [#counter(page).final().first() #if en { [pages] } else { [sayfa] }]
        }
      }
    })
    v(pitch)
    c
    if has(keys) { parbreak(); [#strong(if en { [Keywords:] } else { [Anahtar Kelimeler:] }) #keys] }
    next()
  }
  let keys = meta.at("keywords_list", default: ()).sorted().join(", ")
  let en-keys = if has(g("keywords_en")) { g("keywords_en") } else { meta.at("keywords_en_list", default: ()).sorted().join(", ") }
  abstract(s("abstract"), false, meta.title, keys)
  abstract(s("abstract-en"), true, g("title_en"), en-keys)
  if has(s("acknowledgements")) and not meta.is_blind { front([ÖNSÖZ]); s("acknowledgements"); next() }
  front([İÇİNDEKİLER], listed: false)
  {
    set par(first-line-indent: 0pt, leading: single, spacing: 6pt)
    show outline.entry: e => link(e.element.location(), block(width: 100%, inset: (left: (e.level - 1) * 7mm), above: if e.level == 1 { 9pt } else { 0pt }, below: 3pt, context {
      if e.level == 1 and e.element.numbering == "1.1." {
        let n = counter(heading).at(e.element.location()).first()
        align(center, strong([#ordinals.at(n - 1, default: str(n)) BÖLÜM \ #upper(e.body())]))
      } else {
        grid(columns: (1fr, auto), column-gutter: 7pt, align: (left+top, right+top), if e.level == 1 { strong([#if e.element.supplement == [Ek] { [Ek ] } #e.prefix() #e.body() #box(width: 1fr, repeat[.])]) } else { [#e.prefix() #e.body() #box(width: 1fr, repeat[.])] }, e.page())
      }
    }))

    outline(title: none)
  }
  next()
  let listing(c, target) = context if query(target).len() > 0 {
    front(c)
    set par(first-line-indent: 0pt, leading: single, spacing: 6pt)
    outline(title: none, target: target)
    next()
  }
  listing([TABLOLAR LİSTESİ], figure.where(kind: table))
  listing([ŞEKİLLER LİSTESİ], figure.where(kind: image))
  if has(s("symbols")) { front([SİMGELER LİSTESİ]); s("symbols"); next() }
  if has(s("abbreviations")) { front([KISALTMALAR LİSTESİ]); s("abbreviations"); next() }
  if has(s("body")) {
    marker
    v(1fr)
    align(center, [TEZ METNİ])
    v(10mm)
    next()
  }
  counter(page).update(1)
  set page(numbering: "1", number-align: top+right, header: context if not on-cover() { align(right, counter(page).display("1")) })
  counter(heading).update(0)
  set heading(numbering: "1.1.", supplement: [Bölüm])
  show heading: set text(size: fs, top-edge: fs, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
  show heading: set block(width: 100%, sticky: true, above: 2 * pitch, below: 1.5 * pitch)
  show heading.where(level: 1): h => block(width: 100%, sticky: false, align(center, {
    v(1fr)
    if h.numbering != none { context {
      let n = counter(heading).get().first()
      [#ordinals.at(n - 1, default: str(n)) BÖLÜM]
    }; linebreak() }
    heading-up(h.body)
    v(10mm)
  }))
  show heading.where(level: 1): set block(above: 0pt, below: 0pt)
  show figure: set block(above: pitch, below: pitch)
  show figure.where(kind: table): set figure(supplement: [Tablo])
  show figure.where(kind: image): set figure(supplement: [Şekil])
  set figure(numbering: n => [#counter(heading).get().first().#n], gap: 8pt)
  show figure.caption: set text(size: 10pt, top-edge: 10pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt)
  show table.cell: set text(size: 10pt, top-edge: 10pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt)
  set table(align: left+top)
  show footnote.entry: set text(size: 10pt, top-edge: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 3pt)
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
    for (i, (h, pre, b)) in chapters(s("body")).enumerate() {
      if h != none {
        if i > 0 { next() }
        reset()
        let intro = i == 0 and (h.body == [Giriş] or h.body == [GİRİŞ] or h.body == [Introduction])
        if intro {
          show heading: set heading(numbering: (..ns) => numbering("a.1", ..ns.pos().slice(1)))
          show heading.where(level: 1): set heading(numbering: none)
          show heading.where(level: 1): x => block(width: 100%, sticky: true, text(weight: "bold", align(left, heading-up(x.body))))
          pre.join()
          h
          b.join()
          counter(heading).update(0)
        } else {
          marker
          pre.join()
          h
          next()
          block(width: 100%, sticky: true, text(weight: "bold", heading-up(h.body)))
          v(pitch)
          b.join()
        }
      } else { b.join() }
    }
  }
  if has(s("appendix")) {
    next()
    marker
    v(1fr)
    align(center, strong([EKLER]))
    v(10mm)
    next()
    counter(heading).update(0)
    set heading(numbering: "1.1", supplement: [Ek])
    show heading.where(level: 1): h => block(width: 100%, sticky: true, align(center, [Ek #context counter(heading).display(h.numbering) #h.body]))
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
  if has(s("bibliography")) or has(s("bib_manual")) {
    next()
    front([KAYNAKÇA])
    set par(first-line-indent: 0pt, leading: lead, spacing: 12pt)
    if has(s("bibliography")) { render-bib(s("bibliography"), size: fs, leading: lead, entry-spacing: 12pt, hanging-indent: 15mm) } else { s("bib_manual") }
  }
  if has(s("index")) {
    next()
    front([DİZİN])
    columns(2, s("index"))
  }
}
