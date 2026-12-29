#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let lang = meta.lang_code
  let ro = lang != "ru" and lang != "en"
  let ru = lang == "ru"
  let tr(r, u, e) = if ru { u } else if ro { r } else { e }
  let bare-app=[#tr("Anexa","Приложение","Appendix")#metadata("oni-bare-appendix")]
  let continued = tr("Continuarea tabelului", "Продолжение таблицы", "Continuation of the table")
  show: oni-academic-defaults.with(continued: (none, continued, continued), repeat-caption: true, mark-first: true)
  show: oni-figures.with(layout: p => {
    let captions = {
      p.words
      p.captions
    }
    if p.above { captions; p.body } else { p.body; captions }
    if p.note != none {
      block(width: 100%, above: 3pt, align(if p.above { left } else { center }, text(size: 12pt, style: "italic", p.note)))
    }
    p.footnotes
  })
  let get(k, d: "") = {
    let v = meta.at(k, default: d)
    if v == none { d } else { v }
  }
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let candidate = if named and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let private(k) = if named { get(k) } else { "" }
  let blank(v) = if has(v) { v } else { [—] }
  let deg = get("degree", d: "master")
  let kind(l) = if l == "ru" {
    if deg == "year" { "Курсовая работа" } else if deg == "bachelor" { "Дипломная работа" } else { "Магистерская работа" }
  } else if l == "en" {
    if deg == "year" { "Year thesis" } else if deg == "bachelor" { "Bachelor thesis" } else { "Master thesis" }
  } else {
    if deg == "year" { "Teză de an" } else if deg == "bachelor" { "Teză de licență" } else { "Teză de master" }
  }
  let fs = 12pt
  let lead = 8.7pt
  let pitch = fs + lead
  let single = 1.8pt
  let next() = pagebreak(weak: true)
  set document(title: meta.title, author: if has(candidate) { (candidate,) } else { () })
  set text(font: latin-serif, lang: lang, fill: black, size: fs, top-edge: fs, bottom-edge: 0pt, region: "MD")
  set par(justify: true, first-line-indent: (amount: 1cm, all: true), leading: lead, spacing: lead)
  set page(paper: "a4", margin: (left: 2.5cm, right: 1.5cm, y: 2cm), numbering: none)
  let dep(l) = if get("department", d: "informatics") == "mathematics" {
    if l == "ro" { [DEPARTAMENTUL DE MATEMATICĂ] } else if l == "ru" { [ДЕПАРТАМЕНТ МАТЕМАТИКИ] } else { [DEPARTMENT OF MATHEMATICS] }
  } else {
    if l == "ro" { [DEPARTAMENTUL DE INFORMATICĂ] } else if l == "ru" { [ДЕПАРТАМЕНТ ИНФОРМАТИКИ] } else { [DEPARTMENT OF INFORMATICS] }
  }
  let cover(l, second-title: false) = {
    let local(r, u, e) = if l == "ro" { r } else if l == "ru" { u } else { e }
    let title = if l == "ro" and not ro { get("title_ro") } else { meta.title }
    let programme = if l == "ro" and not ro { get("programme_ro") } else { get("programme") }
    let author = if l == "ro" and not ro and has(private("name_ro")) { private("name_ro") } else { candidate }
    set text(size: 14pt, top-edge: 14pt, lang: l)
    set par(first-line-indent: 0pt, justify: false, leading: 6pt, spacing: 6pt)
    align(center, {
      text(size: 16pt, top-edge: 16pt, weight: "bold", local([UNIVERSITATEA DE STAT DIN MOLDOVA], [МОЛДАВСКИЙ ГОСУДАРСТВЕННЫЙ УНИВЕРСИТЕТ], [MOLDOVA STATE UNIVERSITY]))
      v(6pt)
      strong(local([FACULTATEA DE MATEMATICĂ ȘI INFORMATICĂ], [ФАКУЛЬТЕТ МАТЕМАТИКИ И ИНФОРМАТИКИ], [FACULTY OF MATHEMATICS AND INFORMATICS]))
      v(6pt)
      strong(dep(l))
      v(1fr)
      text(size: 16pt, top-edge: 16pt, weight: "bold", upper(author))
      v(.45fr)
      text(size: 16pt, top-edge: 16pt, weight: "bold", upper(title))
      if second-title and has(get("title_ro")) {
        v(4pt)
        text(size: 16pt, top-edge: 16pt, weight: "bold", [(#get("title_ro"))])
      }
      v(18pt)
      strong(upper(programme))
      v(18pt)
      strong(kind(l))
      v(.65fr)
    })
    let sig() = block(width: 100%, {
      v(10pt)
      line(length: 100%, stroke: .55pt)
      align(center, text(size: 12pt, local([(semnătura)], [(подпись)], [(signature)])))
    })
    if named {
      grid(columns: (145pt, 95pt, 1fr), column-gutter: 7pt, row-gutter: 16pt, align: left + top,
        local([Șef de departament:], [Директор департамента:], [Head of department:]), sig(), private("head"),
        local([Conducător științific:], [Научный руководитель:], [Scientific supervisor:]), sig(), private("advisor"),
        local([Autor:], [Автор:], [Author:]), sig(), [])
    }
    v(.9fr)
    align(center, strong([#local("CHIȘINĂU", "КИШИНЕВ", "CHIȘINĂU") – #get("year")]))
    v(18mm)
  }
  let single-cover = not ro and deg == "year" and get("year_cover", d: "dual") == "single"
  if not ro and not single-cover {
    cover("ro")
    next()
  }
  cover(if ro { "ro" } else { lang }, second-title: single-cover)
  next()
  set page(numbering: "1", footer: context align(center, move(dx: -5mm, counter(page).display("1"))))
  let front-h(title, listed: true) = {
    show heading: set text(size: 14pt, top-edge: 14pt, weight: "bold")
    show heading: set align(center)
    show heading: set block(above: 0pt, below: 6pt, sticky: true)
    show heading.where(level: 1): h => block(width: 100%, sticky: true, below: 6pt, align(center, h.body))
    heading(level: 1, numbering: none, outlined: listed, title)
  }
  front-h(tr([CUPRINS], [ОГЛАВЛЕНИЕ], [CONTENTS]), listed: false)
  {
    set par(justify: false, first-line-indent: 0pt, leading: lead, spacing: lead)
    show outline.entry: set block(above: 0pt, below: lead)
    show outline.entry: e=>if e.element.func()==heading and e.element.body==bare-app { link(e.element.location(), e.indented(e.prefix(), [#text(" ")#box(width:1fr,e.fill) #text("\u{2060}")#e.page()])) } else { e }
    outline(title: none, depth: 3, indent: 1.2em)
  }
  next()
  let annotation(l, title, body, structure, keywords) = if has(body) or has(structure) {
    let local(r, u, e) = if l == "ro" { r } else if l == "ru" { u } else { e }
    set text(lang: l)
    front-h(local([ADNOTARE], [АННОТАЦИЯ], [ANNOTATION]))
    let author = if l == "ro" and not ro and has(private("name_ro")) { private("name_ro") } else { candidate }
    align(center, strong([
      #local("la", "к работе", "for") #kind(l) „#title” #local("a studentului", "студента", "by") #author#if has(get("group")) { [, #local("grupa", "группа", "group") #get("group")] }#if has(get("programme")) { [, #local("programul de studii", "программа обучения", "study programme") #if l == "ro" and not ro { get("programme_ro") } else { get("programme") }] }
    ]))
    v(pitch)
    if has(structure) { [#strong(local("Structura tezei.", "Структура работы.", "Thesis structure.")) #structure]; parbreak() }
    if keywords.len() > 0 { [#strong(local("Cuvinte-cheie:", "Ключевые слова:", "Keywords:")) #emph(keywords.join(", "))]; parbreak() }
    body
    next()
  }
  if deg == "master" {
    annotation("ro", if ro { meta.title } else { get("title_ro") }, if ro { (s("abstract"),s("abstract-ro")).filter(has).join(parbreak()) } else { s("abstract-ro") }, if ro { (s("abstract-structure"),s("abstract-ro-structure")).filter(has).join([ ]) } else { s("abstract-ro-structure") }, if ro { meta.keywords_list } else { get("keywords_ro").split(",").filter(x => x != "") })
    if ru {
      annotation("ru", meta.title, s("abstract"), s("abstract-structure"), meta.keywords_list)
    }
    annotation("en", if not ro and not ru { meta.title } else { get("title_en") }, if not ro and not ru { (s("abstract"),s("abstract-en")).filter(has).join(parbreak()) } else { s("abstract-en") }, if not ro and not ru { (s("abstract-structure"),s("abstract-en-structure")).filter(has).join([ ]) } else { s("abstract-en-structure") }, if not ro and not ru { meta.keywords_list } else { meta.keywords_en_list })
  }
  if has(s("abbreviations")) {
    front-h(tr([LISTA DE ABREVIERI], [СПИСОК СОКРАЩЕНИЙ], [LIST OF ABBREVIATIONS]))
    s("abbreviations")
    next()
  }
  let listing(title, target) = context if deg != "year" and query(target).len() > 0 {
    front-h(title)
    set par(first-line-indent: 0pt, justify: false)
    show outline.entry: set block(above: 0pt, below: lead)
    outline(title: none, target: target)
    next()
  }
  listing(tr([LISTA FIGURILOR], [СПИСОК РИСУНКОВ], [LIST OF FIGURES]), figure.where(kind: image))
  listing(tr([LISTA TABELELOR], [СПИСОК ТАБЛИЦ], [LIST OF TABLES]), figure.where(kind: table))
  if named and has(s("acknowledgements")) {
    front-h(tr([MULȚUMIRI], [БЛАГОДАРНОСТИ], [ACKNOWLEDGEMENTS]))
    s("acknowledgements")
    next()
  }
  counter(heading).update(0)
  set heading(numbering: (..ns) => if ns.pos().len() == 1 { numbering("I.", ..ns.pos()) } else { numbering("1.1", ..ns.pos()) })
  show heading: set text(size: fs, weight: "bold")
  show heading: set par(justify: false, first-line-indent: 0pt, leading: lead, spacing: lead)
  show heading: set block(above: 12pt, below: 6pt, sticky: true)
  show heading.where(level: 1): set text(size: 14pt, top-edge: 14pt)
  show heading.where(level: 1): h => block(width: 100%, sticky: true, above: 0pt, below: 6pt, align(center, context {
    if h.numbering != none { counter(heading).display(h.numbering); [ ] }
    if h.body!=bare-app{upper(h.body)}
  }))
  show heading.where(level: 2): set block(inset: (left: 1cm), above: 12pt, below: 6pt)
  show heading.where(level: 3): set block(inset: (left: 1cm), above: 12pt, below: 6pt)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set block(inset: (left: 1cm), above: 12pt, below: 6pt)
  show heading.where(level: 4): set text(style: "italic")
  set figure(numbering: n => {
    let ch = counter(heading).get().first(default: 0)
    if ch == 0 { [#n] } else { [#ch.#n] }
  })
  show figure.where(kind: table): set figure(supplement: tr([Tabelul], [Таблица], [Table]))
  show figure.where(kind: image): set figure(supplement: tr([Figura], [Рисунок], [Figure]))
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set text(size: fs, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: single, spacing: single)
  show figure.caption: c => block(width: 100%, sticky: c.position == top, align(center, c))
  show figure: set block(above: lead, below: lead)
  set table(align: left + top, stroke: .5pt)
  show table.cell: set par(justify: false, first-line-indent: 0pt, leading: single, spacing: single)
  set math.equation(numbering: n => {
    let ch = counter(heading).get().first(default: 0)
    if ch == 0 { [(#n)] } else { [(#ch.#n)] }
  }, supplement: tr([Formula], [Формула], [Equation]))
  show math.equation.where(block: true): set block(above: lead, below: lead, width: 100%)
  let segments(body) = {
    let parts = ()
    let title = none
    let carry = ()
    let data = ()
    let empty(x) = x in ([], [ ]) or x.func() == parbreak
    for x in body.at("children", default: (body,)) {
      if x.func() == heading and x.fields().at("depth", default: x.fields().at("level", default: 1)) == 1 {
        let k = data.enumerate().filter(p => not empty(p.last())).last(default: none)
        let markers = if k != none and k.last().func() == (context []).func() { data.slice(k.first()) } else { () }
        if markers.len() > 0 { data = data.slice(0, k.first()) }
        if title != none or data.any(x => not empty(x)) { parts.push((title, carry, data)) }
        title = x
        carry = markers
        data = ()
      } else { data.push(x) }
    }
    if title != none or data.len() > 0 { parts.push((title, carry, data)) }
    parts
  }
  let reset() = {
    counter(figure.where(kind: table)).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(math.equation).update(0)
  }
  if has(s("body")) {
    for (i, (h, markers, data)) in segments(s("body")).enumerate() {
      if h != none {
        if i > 0 { next() }
        reset()
        markers.join()
        let unnumbered = h.body in ([Introducere], [Введение], [Introduction], [Concluzii și recomandări], [Concluzii generale și recomandări], [Concluzii finale și recomandări], [Заключительные выводы и рекомендации], [Conclusion], [Conclusions and recommendations])
        if unnumbered {
          {
            set heading(numbering: none)
            h
            data.join()
          }
          if i == 0 { counter(heading).update(0) }
        } else { h; data.join() }
      } else { data.join() }
    }
  }
  if has(s("bibliography")) or has(s("bib_manual")) {
    next()
    front-h(tr([BIBLIOGRAFIE], [БИБЛИОГРАФИЯ], [BIBLIOGRAPHY]))
    render-bib(s("bibliography"), size: fs, leading: lead, entry-spacing: lead, hanging-indent: 2em)
  }
  if has(s("appendix")) {
    next()
    {
      counter(heading).update(0)
      set heading(numbering: (..ns) => if ns.pos().len() == 1 { [#tr("Anexa", "Приложение", "Appendix") #ns.pos().first()] } else { numbering("1.1", ..ns.pos()) }, supplement: [])
      set figure(numbering: n => [A#counter(heading).get().first().#n])
      set math.equation(numbering: n => [(A#counter(heading).get().first().#n)])
      for (i, (h, markers, data)) in segments(s("appendix")).enumerate() {
        if i > 0 { next() }
        reset()
        markers.join()
        if h != none { h } else { heading(level:1,bare-app) }
        data.join()
      }
    }
  }
  if named {
    next()
    let label = tr([Declarație privind asumarea răspunderii], [Декларация об ответственности], [Declaration of responsibility])
    front-h(label)
    v(14pt)
    if has(s("declaration")) {
      s("declaration")
    } else if ro {
      [Subsemnatul #blank(candidate) absolvent al Universității de Stat din Moldova, programul de licență/master #blank(get("programme")), declar pe propria răspundere că #lower(kind("ro")) cu tema #meta.title este rezultatul muncii mele, este realizată pe baza propriilor cercetări și pe baza informațiilor obținute din surse care au fost citate și indicate, conform normelor etice.]
      parbreak()
      [De asemenea, declar că sursele utilizate în teză, inclusiv cele din Internet, precum și fragmentele generate de aplicații deschise de inteligență artificială generativă, sunt indicate cu respectarea regulilor de evitare a plagiatului:]
      list([Fragmentele de text reproduse sunt scrise între ghilimele, cu referința precisă a sursei;], [Rezumarea ideilor altor autori și/sau redarea/reformularea lor în cuvinte proprii conține referința precisă a sursei.], [Fragmentele generate de Open AI sunt menționate explicit.])
      parbreak()
      [Conștientizez că, în caz contrar, urmează să suport consecințele în conformitate cu legislația în vigoare.]
    } else if ru {
      [Я, #blank(candidate), обучающийся по программе #blank(get("programme")) в Молдавском государственном университете, подтверждаю личную ответственность за работу «#meta.title». Она подготовлена мной самостоятельно на основе собственных исследований и источников, указанных с соблюдением норм академической этики.]
      parbreak()
      [Подтверждаю, что все заимствования, ресурсы сети Интернет и материалы, полученные средствами генеративного искусственного интеллекта, обозначены надлежащим образом.]
      list([Прямые цитаты заключены в кавычки и сопровождаются точными ссылками.], [При изложении или перефразировании чужих идей приводятся ссылки на источники.], [Использование материалов, созданных генеративным ИИ, указано явно.])
      parbreak()
      [Осознаю ответственность за нарушения по действующему законодательству.]
    } else {
      [I, #blank(candidate), a student of Moldova State University in the programme #blank(get("programme")), affirm that the thesis “#meta.title” is my own work based on my research and ethically cited sources.]
      parbreak()
      [I declare that all sources, including online resources and material produced by generative artificial intelligence, have been identified appropriately.]
      list([Direct quotations are enclosed in quotation marks and include precise references.], [Summaries and paraphrases of other authors’ ideas provide precise source references.], [Generative AI material is explicitly acknowledged.])
      parbreak()
      [I understand that violations carry consequences under applicable law.]
    }
    v(18pt)
    align(right, block(width: 42%, align(left, {
      set par(justify: false, first-line-indent: 0pt)
      [#tr("Numele, prenumele", "Фамилия, имя", "Name"): #blank(candidate)]
      v(14pt)
      [#tr("Semnătura", "Подпись", "Signature"):]
      line(length: 90%, stroke: .5pt)
      v(14pt)
      [#tr("Data", "Дата", "Date"): #blank(private("date"))]
    })))
    // A blank physical leaf for the envelopes specified by section 3.1.
    page(margin: 0pt, numbering: none, header: none, footer: none)[#metadata("usm-envelope-leaf")]
  }
}
