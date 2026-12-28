#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let tr = meta.lang_code == "tr"
  let t(a, b) = if tr { a } else { b }
  let cap(x) = if tr { upper(x.replace("i", "İ").replace("ı", "I")) } else { upper(x) }
  let cap-content(x) = if x.func() == text { cap(x.text) } else if x.at("children", default: none) != none { x.children.map(cap-content).join() } else { upper(x) }
  show: oni-academic-defaults.with(continued: (none, t("(devamı)", "(continued)"), t("(devamı)", "(continued)")), repeat-caption: true)
  show: oni-figures
  let g(k, d: "") = meta.at(k, default: d)
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let p(k) = if meta.is_blind { "" } else { g(k) }
  let author = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let doctor = g("degree", d: "master") == "doctor"
  let degree = if doctor { t([Doktora], [Doctor of Philosophy]) } else { t([Yüksek Lisans], [Master of Science]) }
  let fs = 12pt
  let lead = 8.7pt
  let single = 1.8pt
  let pitch = fs + lead
  let next() = pagebreak(weak: true)
  let chapter = t([BÖLÜM], [CHAPTER])
  let app = t([Ek], [Appendix])
  set document(title: meta.title, author: if has(author) { (author,) } else { () })
  set text(font: ("Times New Roman",) + latin-serif, size: fs, top-edge: fs, bottom-edge: 0pt, lang: if tr { "tr" } else { "en" }, region: if tr { "TR" } else { "US" }, fill: black, hyphenate: false)
  set par(first-line-indent: 0pt, leading: lead, spacing: lead + 12pt, justify: true)
  set page(paper: "a4", margin: 1.5cm, numbering: none)
  {
    set text(size: 16pt, top-edge: 16pt, weight: "bold")
    set par(first-line-indent: 0pt, leading: 11.6pt, spacing: 6pt, justify: false)
    align(center, {
      t([ANKARA YILDIRIM BEYAZIT ÜNİVERSİTESİ \ FEN BİLİMLERİ ENSTİTÜSÜ], [ANKARA YILDIRIM BEYAZIT UNIVERSITY \ GRADUATE SCHOOL OF NATURAL AND APPLIED SCIENCES])
      v(15mm)
      image("assets/logo.png", width: 38mm, alt: "Ankara Yıldırım Beyazıt University")
      v(.6fr)
      cap(meta.title)
      v(1fr)
      author
      if has(g("programme")) { v(12pt); g("programme") }
      v(1fr)
      set text(size: fs, top-edge: fs)
      g("date")
      linebreak()
      [ANKARA]
    })
  }
  next()
  set page(margin: (left: 4cm, right: 2.5cm, y: 3cm), numbering: none)
  {
    set par(first-line-indent: 0pt, leading: lead, spacing: 6pt, justify: false)
    align(center, {
      strong(cap(meta.title))
      v(1fr)
      if tr {
        [Ankara Yıldırım Beyazıt Üniversitesi Fen Bilimleri Enstitüsüne #if has(g("programme")) { [#g("programme") Ana Bilim Dalında] } #degree derecesi için sunulan tez]
      } else {
        [A Thesis Submitted to \ The Graduate School of Natural and Applied Sciences of \ Ankara Yıldırım Beyazıt University \ In Partial Fulfilment of the Requirements for the Degree of #degree#if has(g("programme")) { [ in #g("programme"), Department of #g("programme")] }]
      }
      v(1fr)
      if has(author) { t([Hazırlayan], [by]); linebreak(); author }
      v(1fr)
      g("date")
      linebreak()
      [ANKARA]
    })
  }
  next()
  set page(numbering: "i", number-align: top+right, header-ascent: 25%, header: context align(right, if query(metadata.where(value: "aybu-first-preliminary")).any(m => m.location().page() == here().page()) { [ii] } else { counter(page).display("i") }))
  counter(page).update(2)
  metadata("aybu-first-preliminary")
  let front(c, center-title: false, listed: true) = {
    show heading: set text(size: 14pt, top-edge: 14pt, weight: "bold")
    show heading: set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
    show heading: set align(if center-title { center } else { left })
    show heading: set block(width: 100%, sticky: true, above: 0pt, below: pitch)
    heading(numbering: none, level: 1, outlined: listed, c)
  }
  {
    front(if doctor { t([DOKTORA TEZİ SONUÇ FORMU], [Ph.D. THESIS EXAMINATION RESULT FORM]) } else { t([YÜKSEK LİSANS TEZİ SONUÇ FORMU], [M.Sc. THESIS EXAMINATION RESULT FORM]) }, center-title: true)
    set par(first-line-indent: 0pt, leading: lead, spacing: 8pt)
    if not meta.is_blind {
      if has(s("approval")) { s("approval") } else {
        t([#author tarafından #p("advisor") danışmanlığında hazırlanan “#meta.title” başlıklı tezin kapsam ve nitelik bakımından #degree derecesi için yeterli olduğunu onaylarız.], [We have read the thesis entitled “#meta.title” completed by #author#if has(p("advisor")) { [ under the supervision of #p("advisor")] } and certify that it is adequate in scope and quality for the degree of #degree.])
        let signature(k, role) = block(width: 100%, breakable: false, align(center, {
          set par(justify: false, first-line-indent: 0pt)
          v(10mm)
          line(length: 90%, stroke: .5pt)
          if has(p(k)) { strong(cap(p(k))); linebreak() }
          role
        }))
        v(7mm)
        if has(p("coadvisor")) {
          grid(columns: (1fr, 1fr), column-gutter: 12mm, align: center+top, signature("advisor", t([Danışman], [Supervisor])), signature("coadvisor", t([İkinci Danışman], [Co-supervisor])))
        } else {
          align(center, block(width: 65%, signature("advisor", t([Danışman], [Supervisor]))))
        }
        let juries = ("jury1", "jury2", "jury3", "jury4").filter(k => has(p(k)))
        if juries.len() > 0 {
          v(5mm)
          grid(columns: (1fr, 1fr), row-gutter: 5mm, column-gutter: 12mm, align: center+top, ..juries.map(k => signature(k, t([Jüri Üyesi], [Jury Member]))))
        }
        v(7mm)
        align(center, block(width: 65%, signature("director", t([Fen Bilimleri Enstitüsü Müdürü], [Director, Graduate School of Natural and Applied Sciences]))))
      }
    }
  }
  next()
  {
    front(t([ETİK BEYAN], [ETHICAL DECLARATION]), center-title: true)
    set par(first-line-indent: 0pt, leading: lead, spacing: lead)
    if has(s("declaration")) and not meta.is_blind { s("declaration") } else {
      if tr {
        [Ankara Yıldırım Beyazıt Üniversitesi Fen Bilimleri Enstitüsü Tez Yazım Kılavuzuna uygun olarak hazırladığım bu tez çalışmasında;]
        list([Bütün bilgi ve belgeleri akademik ve etik kurallar çerçevesinde elde ettiğimi,], [Tüm bilgi, belge, değerlendirme ve sonuçları bilimsel etik ve ahlak kurallarına uygun olarak sunduğumu,], [Yararlandığım eserlerin tümüne uygun atıfta bulunarak kaynak gösterdiğimi,], [Kullanılan veriler üzerinde herhangi bir değişiklik yapmadığımı,], [Sunulan çalışmanın özgün olduğunu,])
        [aksi bir durumda aleyhime doğabilecek tüm hak kayıplarını kabullendiğimi beyan ederim.]
      } else {
        [I hereby declare that this thesis has been prepared in accordance with the Thesis Writing Manual of the Graduate School of Natural and Applied Sciences.]
        list([All data, information and documents are obtained within academic and ethical rules.], [All information, documents and assessments are presented according to scientific ethics and morals.], [All materials used are fully cited and referenced.], [No changes have been made to the materials used.], [All the works presented are original.])
        [In any contrary case to the above statements I accept the resulting loss of legal rights.]
      }
    }
    v(22mm)
    align(right, block(width: 60%, { line(length: 100%, stroke: .5pt); author; linebreak(); p("defense_date") }))
  }
  next()
  if not meta.is_blind and has(s("acknowledgements")) {
    front(t([TEŞEKKÜR], [ACKNOWLEDGEMENTS]))
    s("acknowledgements")
    v(18mm)
    grid(columns: (1fr, 1fr), align: (left, right), author, p("defense_date"))
    next()
  }
  let abs(c, turkish, title, keys) = if has(c) {
    set text(lang: if turkish { "tr" } else { "en" }, region: if turkish { "TR" } else { "US" })
    set par(first-line-indent: 0pt, leading: lead, spacing: 12pt)
    if has(title) { block(width: 100%, sticky: true, { set par(justify: false, first-line-indent: 0pt); align(center, text(size: 14pt, top-edge: 14pt, weight: "bold", if turkish { upper(title.replace("i", "İ").replace("ı", "I")) } else { upper(title) })) }); v(6pt) }
    {
      show heading: set text(size: 12pt, top-edge: 12pt, weight: "bold")
      show heading: set align(center)
      show heading: set block(width: 100%, sticky: true, below: 6pt, above: 6pt)
      heading(numbering: none, if turkish { [ÖZ] } else { [ABSTRACT] })
    }
    c
    if has(keys) { parbreak(); [#strong(if turkish { [Anahtar Kelimeler:] } else { [Keywords:] }) #keys] }
    next()
  }
  let en-abstract = if tr { s("abstract-en") } else { if has(s("abstract")) and has(s("abstract-en")) { [#s("abstract")#parbreak()#s("abstract-en")] } else if has(s("abstract")) { s("abstract") } else { s("abstract-en") } }
  let tr-abstract = if tr { if has(s("abstract")) and has(s("abstract-tr")) { [#s("abstract")#parbreak()#s("abstract-tr")] } else if has(s("abstract")) { s("abstract") } else { s("abstract-tr") } } else { s("abstract-tr") }
  let keys = meta.at("keywords_list", default: ()).join(", ")
  let translated = if has(g("translated_keywords")) { g("translated_keywords") } else { meta.at("keywords_en_list", default: ()).join(", ") }
  abs(en-abstract, false, if tr { g("title_en") } else { meta.title }, if tr { translated } else { keys })
  abs(tr-abstract, true, if tr { meta.title } else { g("title_tr") }, if tr { keys } else { translated })
  front(t([İÇİNDEKİLER], [CONTENTS]), listed: false)
  {
    set par(first-line-indent: 0pt, leading: single, spacing: 6pt, justify: false)
    show outline.entry: e => link(e.element.location(), block(width: 100%, inset: (left: (e.level - 1) * .5cm), above: if e.level == 1 { 6pt } else { 0pt }, below: 2pt, grid(columns: (1fr, auto), column-gutter: 6pt, align: (left+top, right+top), [#e.prefix() #e.body() #box(width: 1fr, repeat[.])], e.page())))
    outline(title: none, depth: 4)
  }
  next()
  let front-slot(c, b) = if has(b) { front(c); b; next() }
  front-slot(t([SİMGELER VE KISALTMALAR], [LIST OF SYMBOLS]), s("symbols"))
  front-slot(t([KISALTMALAR], [ABBREVIATIONS]), s("abbreviations"))
  let listing(c, target) = context if query(target).len() > 0 {
    front(c)
    set par(first-line-indent: 0pt, leading: single, spacing: 6pt)
    outline(title: none, target: target)
    next()
  }
  listing(t([TABLOLAR LİSTESİ], [LIST OF TABLES]), figure.where(kind: table))
  listing(t([ŞEKİLLER LİSTESİ], [LIST OF FIGURES]), figure.where(kind: image))
  counter(page).update(1)
  set page(numbering: "1", number-align: top+right, header: context align(right, counter(page).display("1")))
  counter(heading).update(0)
  set heading(numbering: (..ns) => if ns.pos().len() == 1 { [#chapter #ns.pos().first()] } else { numbering("1.1", ..ns.pos()) }, supplement: t([Bölüm], [Section]))
  show heading.where(level: 1): set heading(supplement: none)
  show heading: set text(size: 12pt, top-edge: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(width: 100%, above: lead + 12pt, below: 12pt, sticky: true)
  show heading.where(level: 2): set text(size: 14pt, top-edge: 14pt)
  show heading.where(level: 4): set text(weight: "regular", style: "italic")
  show heading.where(level: 5): set heading(numbering: none, outlined: false)
  show heading.where(level: 5): set text(weight: "regular", style: "italic")
  show heading.where(level: 1): set block(above: 0pt, below: 16pt)
  show heading.where(level: 1): h => block(width: 100%, sticky: true, align(center, {
    if h.numbering != none { text(size: 24pt, top-edge: 24pt, context counter(heading).display(h.numbering)); v(12pt) }
    text(size: 16pt, top-edge: 16pt, strong(cap-content(h.body)))
  }))
  set figure(numbering: n => [#counter(heading).get().first().#n], gap: 5pt)
  show figure.where(kind: table): set figure(supplement: t([Tablo], [Table]))
  show figure.where(kind: image): set figure(supplement: t([Şekil], [Figure]))
  show figure.caption: set text(size: 10pt, top-edge: 10pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 7.25pt, spacing: 6pt, justify: false)
  show figure.caption: set block(width: 100%, sticky: true)
  show figure: set block(above: 12pt, below: 24pt)
  show table.cell: set text(size: 10pt, top-edge: 10pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt, justify: false)
  set table(align: left+top)
  show footnote.entry: set text(size: 10pt, top-edge: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt)
  set math.equation(numbering: n => strong[(#counter(heading).get().first().#n)])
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
    front(t([KAYNAKLAR], [REFERENCES]))
    set par(first-line-indent: 0pt, leading: single, spacing: 12pt)
    if has(s("bibliography")) { render-bib(s("bibliography"), size: fs, leading: single, entry-spacing: 12pt, hanging-indent: 1cm) } else { s("bib_manual") }
  }
  if has(s("appendix")) {
    next()
    front(t([EKLER], [APPENDICES]))
    let parts = chapters(s("appendix"))
    for (i, (h, pre, body)) in parts.enumerate() { [#app #numbering("A", i+1): #if h != none { h.body }]; parbreak() }
    next()
    counter(heading).update(0)
    set heading(numbering: (..ns) => if ns.pos().len() == 1 { [#app #numbering("A", ns.pos().first())] } else { numbering("A.1", ..ns.pos()) }, supplement: app)
    show heading.where(level: 1): h => block(width: 100%, sticky: true, align(left, context [#counter(heading).display(h.numbering) – #h.body]))
    set figure(numbering: n => [#numbering("A", counter(heading).get().first()).#n])
    set math.equation(numbering: n => strong[(#numbering("A", counter(heading).get().first()).#n)])
    for (i, (h, pre, body)) in parts.enumerate() {
      if i > 0 { next() }
      reset()
      pre.join()
      if h == none { heading(level: 1, []) } else { h }
      body.join()
    }
  }
  if has(s("biography")) and not meta.is_blind { next(); front(t([ÖZGEÇMİŞ], [CURRICULUM VITAE])); s("biography") }
  if has(s("publications")) and not meta.is_blind { next(); front(t([TEZDEN TÜRETİLEN YAYINLAR], [PRESENT ORGANIZED SOURCES / PRESENTATION])); s("publications") }
}
