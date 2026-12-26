#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, d: "") = {
    let v = meta.at(k, default: d)
    if v == none or v == "" { d } else { v }
  }
  let slot(k) = slots.at(k, default: [])
  let has(k) = slot(k) not in (none, [], [ ])
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let name = if named { get("author_ko", d: names.first(default: "")) } else { "" }
  let advisor = if named { get("advisor") } else { "" }
  let members = if named { get("committee").split("\n").filter(s => s != "") } else { () }
  let lang = get("body_language", d: "ko")
  let ko = lang == "ko"
  let phd = get("degree_type", d: "masters") == "doctorate"
  let degree = if phd { "박사" } else { "석사" }
  let title = if ko { meta.title } else { get("title_ko", d: meta.title) }
  let fs = if get("body_size", d: "11") == "10" { 10pt } else if get("body_size", d: "11") == "12" { 12pt } else { 11pt }
  let lead = fs * .15
  let school = [한남대학교 대학원]
  let next() = pagebreak(weak: true)
  let centered(x, size: 14pt, weight: "regular") = block(width: 100%, {
    set text(size: size, weight: weight)
    set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
    align(center, oni-passage("ko", x))
  })
  let schoolinfo(date) = {
    if date != "" { centered(date, size: 14pt); v(20mm) }
    centered(school, size: 17pt)
    if get("department") != "" { v(10mm); centered(get("department")) }
    if name != "" { v(10mm); centered(name, size: 17pt) }
  }
  let tit() = {
    centered(title, size: 20pt)
    if get("subtitle") != "" { v(15mm); centered(get("subtitle")) }
  }
  set document(title: meta.title, author: names)
  set page(paper: "a4", margin: (top: 25mm, bottom: 35mm, x: 30mm), numbering: none, header: none, footer: none)
  set text(font: zh-serif, lang: "ko", region: "KR", fill: black, size: fs, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 1em, all: true), leading: 6pt, spacing: 6pt, justify: true)
  block(width: 100%, align(left, text(size: 14pt, oni-passage("ko", [#degree 학위논문]))))
  v(39mm)
  tit()
  v(1fr)
  schoolinfo(get("graduation"))
  next()
  v(35mm)
  tit()
  if advisor != "" { v(8mm); centered([지도교수 #advisor]) }
  v(1fr)
  centered([이 논문을 #degree 학위논문으로 제출함])
  v(16mm)
  schoolinfo(get("graduation"))
  next()
  v(15mm)
  centered([#name 의 #degree 학위논문으로 확인함], size: 20pt)
  v(15mm)
  block(width: 100%, oni-passage("ko", {
    set text(size: 14pt)
    set par(first-line-indent: 0pt, leading: 3pt, justify: false)
    for i in range(if phd { 5 } else { 3 }) {
      grid(columns: (44mm, 1fr, 10mm), column-gutter: 4mm, align: left + horizon,
        if i == 0 { [심사위원장] } else { [심사위원] },
        box(width: 100%, inset: (top: 5pt, bottom: 6pt), stroke: (bottom: .5pt), if i < members.len() { members.at(i) } else { [] }),
        [(인)])
      v(12mm)
    }
  }))
  v(1fr)
  centered(get("graduation"))
  v(15mm)
  centered(school, size: 17pt)
  next()
  set page(margin: (x: 20mm, y: 15mm), numbering: "i", footer: context align(center, counter(page).display("i")))
  counter(page).update(1)
  set text(font: latin-serif, lang: lang, region: if lang == "ko" { "KR" } else if lang == "en" { "US" } else if lang == "zh" { "CN" } else if lang == "ja" { "JP" } else if lang == "de" { "DE" } else { "FR" })
  set par(first-line-indent: (amount: 1em, all: true), leading: lead, spacing: lead, justify: true)
  set heading(numbering: none)
  show heading: set text(size: 14pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 12pt, below: 7pt, sticky: true)
  show heading.where(level: 2): set text(size: 12pt)
  show heading.where(level: 3): set text(size: fs)
  show heading.where(level: 4): set text(size: fs)
  show heading.where(level: 5): set text(size: fs)
  show heading.where(level: 6): set text(size: fs)
  let terms = (
    ko: ([감사의 글], [논문목차], [표목차], [그림목차], [참고문헌], [부록], [논문제출자의 인적사항], [표], [그림]),
    en: ([Acknowledgements], [Contents], [List of Tables], [List of Figures], [References], [Appendix], [Author Information], [Table], [Figure]),
    de: ([Danksagung], [Inhaltsverzeichnis], [Tabellenverzeichnis], [Abbildungsverzeichnis], [Literaturverzeichnis], [Anhang], [Lebenslauf], [Tabelle], [Abbildung]),
    fr: ([Remerciements], [Table des matières], [Liste des tableaux], [Liste des figures], [Références], [Annexe], [Notice biographique], [Tableau], [Figure]),
    ja: ([謝辞], [目次], [表目次], [図目次], [参考文献], [付録], [著者略歴], [表], [図]),
    zh: ([致谢], [目录], [表目录], [图目录], [参考文献], [附录], [作者简介], [表], [图]),
  ).at(lang)
  let head(x, listed: true) = heading(level: 1, numbering: none, outlined: listed, x)
  let part(x, c) = { next(); head(x); c }
  set table(align: left + top)
  set figure(numbering: n => [#numbering("I", counter(heading).get().first(default: 1))-#n], gap: 7pt)
  set figure.caption(separator: [ ])
  show figure.where(kind: table): set figure(supplement: terms.at(7))
  show figure.where(kind: image): set figure(supplement: terms.at(8))
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set text(size: fs)
  let ref-section = (ko: [절], en: [Section], de: [Abschnitt], fr: [Section], ja: [節], zh: [节]).at(lang)
  let ref-equation = (ko: [식], en: [Equation], de: [Gleichung], fr: [Équation], ja: [式], zh: [式]).at(lang)
  set math.equation(supplement: ref-equation, numbering: n => [(#numbering("I", counter(heading).get().first(default: 1))-#n)])
  if named and has("acknowledgements") { part(terms.at(0), slot("acknowledgements")); next() }
  head(terms.at(1), listed: false)
  outline(title: none, indent: 1em)
  context {
    let t = figure.where(kind: table)
    let f = figure.where(kind: image)
    if query(t).len() > 0 {
      next()
      head(terms.at(2), listed: false)
      outline(target: t, title: none)
    }
    if query(f).len() > 0 {
      next()
      head(terms.at(3), listed: false)
      outline(target: f, title: none)
    }
  }
  next()
  set page(numbering: "1", footer: context align(center, counter(page).display("1")))
  counter(page).update(1)
  let hn(..ns) = {
    let a = ns.pos()
    numbering(if a.len() == 1 { "I." } else if a.len() == 2 { "1." } else if a.len() == 3 { "1)" } else if a.len() == 4 { "(1)" } else if a.len() == 5 { "①" } else { "a." }, a.last(default: 1))
  }
  let reset() = {
    counter(figure.where(kind: table)).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(math.equation).update(0)
  }
  {
    set heading(numbering: hn, supplement: ref-section)
    show heading.where(level: 1): it => {
      reset()
      it
    }
    slots.body
  }
  if has("bibliography") { part(terms.at(4), render-bib(slots.bibliography, hanging-indent: 1em)) }
  let abstract(l, c) = {
    if c not in (none, [], [ ]) {
      next()
      set text(lang: l)
      let label = (ko: [요약/초록], en: [Abstract], de: [Zusammenfassung], fr: [Résumé]).at(l)
      if l == "ko" { oni-passage("ko", head(label)) } else { head(label) }
      if l == "ko" { oni-passage("ko", c) } else { c }
    }
  }
  abstract(get("abstract_language", d: "ko"), slot("abstract"))
  if has("abstract-en") { abstract("en", slot("abstract-en")) }
  if has("appendix") {
    next()
    head(terms.at(5))
    counter(heading).update(0)
    reset()
    set heading(numbering: "A.1", supplement: terms.at(5))
    set figure(numbering: n => [#numbering("A", calc.max(1, counter(heading).get().first(default: 1)))-#n])
    set math.equation(numbering: n => [(#numbering("A", calc.max(1, counter(heading).get().first(default: 1)))-#n)])
    slot("appendix")
  }
  if named and has("biography") { part(terms.at(6), slot("biography")) }
}
