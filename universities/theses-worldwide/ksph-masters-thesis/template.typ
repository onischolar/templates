#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let field(k, default: "") = {
    let x = meta.at(k, default: default)
    if x == none or x == "" { default } else { x }
  }
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [])
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name).filter(a => a != "") } else { () }
  let kk = meta.at("lang_code", default: "ru") == "kk"
  let tr(ru, kz) = if kk { kz } else { ru }
  let lang = tr("ru", "kk")
  let project = field("degree", default: "dissertation") == "project"
  let chapter-numbering = field("item_numbering", default: "continuous") == "chapter"
  let indent = 12.5mm
  let size = 14pt
  let lead = 2.1pt
  let figure-word = tr([Рисунок], [Сурет])
  let table-word = tr([Таблица], [Кесте])
  let appendix-word = tr([Приложение], [Қосымша])
  let continuation = context {
    let f = query(selector(figure.where(kind: table)).before(here())).last(default: none)
    if f != none and f.numbering != none {
      let n = numbering(f.numbering, ..f.counter.at(f.location()))
      block(width: 100%, inset: (bottom: 5pt), sticky: true, align(left, tr([Продолжение таблицы #n], [#(n)-кестенің жалғасы])))
    }
  }
  show: oni-academic-defaults.with(continued: (none, continuation, continuation), table-align: left)
  show: oni-figures
  set document(title: meta.title, author: names)
  set text(font: ("Times New Roman",) + latin-serif, lang: lang, region: "KZ", size: size, fill: black, top-edge: 1em, bottom-edge: 0pt)
  set page(paper: "a4", margin: (left: 30mm, right: 15mm, top: 20mm, bottom: 25mm), numbering: none)
  set par(first-line-indent: (amount: indent, all: true), leading: lead, spacing: lead, justify: true)
  show link: set text(fill: black)
  let fresh() = pagebreak(weak: true)
  let centred(c) = block(width: 100%, {
    set par(first-line-indent: 0pt, justify: false)
    align(center, c)
  })
  {
    set par(first-line-indent: 0pt, justify: false, leading: lead, spacing: lead)
    set text(weight: "bold")
    centred(tr([Министерство здравоохранения Республики Казахстан], [Қазақстан Республикасы Денсаулық сақтау министрлігі]))
    centred(tr([Казахстанский медицинский университет «ВШОЗ»], [«ҚДСЖМ» Қазақстандық медицина университеті]))
    v(1.1fr)
    centred(if project { tr([МАГИСТЕРСКИЙ ПРОЕКТ], [МАГИСТРЛІК ЖОБА]) } else { tr([МАГИСТЕРСКАЯ ДИССЕРТАЦИЯ], [МАГИСТРЛІК ДИССЕРТАЦИЯ]) })
    v(10mm)
    if names.len() > 0 { centred(upper(names.join(", "))) }
    v(12mm)
    centred(meta.title)
    v(10mm)
    if field("qualification") != "" {
      centred(tr([на соискание академической степени «#field("qualification")»], [«#field("qualification")» академиялық дәрежесін алу үшін]))
    }
    if field("programme") != "" {
      centred(tr([по образовательной программе «#field("programme")»], [«#field("programme")» білім беру бағдарламасы бойынша]))
    }
    v(2fr)
    if named and field("supervisor") != "" {
      grid(columns: (1fr, 48%), align: (left + top, left + top), column-gutter: 15mm,
        tr([Научный руководитель], [Ғылыми жетекші]),
        [#field("supervisor")#if field("supervisor_rank") != "" { linebreak(); text(weight: "regular", field("supervisor_rank")) }])
    }
    v(1.6fr)
    let place-name = field("city")
    let year = field("year")
    if place-name != "" or year != "" {
      centred((place-name, year).filter(x => x != "").join(", "))
    }
  }
  let has-content = ("body", "abstract", "normative-references", "definitions", "abbreviations", "introduction", "conclusions", "recommendations", "bibliography", "appendix").any(has)
  if has-content {
    fresh()
    set page(numbering: "1", number-align: center + bottom)
    let chapter-title(c) = block(width: 100%, above: 0pt, below: size + lead, sticky: true, centred(c))
    let num(h) = context if h.numbering != none { numbering(h.numbering, ..counter(heading).at(h.location())) }
    let appendix-mode = state("ksph-appendix", false)
    let letters = "АБВГДЖИКЛМНПРСТУФХЦШЭЮЯ"
    let letter(n) = letters.clusters().at(n - 1, default: str(n))
    set heading(numbering: "1.1", supplement: tr([Раздел], [Бөлім]))
    show heading: set text(size: size, weight: "bold")
    show heading.where(level: 1): h => {
      fresh()
      if chapter-numbering and h.numbering != none {
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
      }
      if h.numbering == none { chapter-title(h.body) }
      else {
        block(width: 100%, above: 0pt, below: size + lead, sticky: true, {
          set par(first-line-indent: 0pt, justify: false)
          pad(left: indent, [#num(h) #h.body])
        })
      }
    }
    show heading.where(level: 2): h => block(width: 100%, above: 2 * size + lead, below: lead, sticky: true, {
      set par(first-line-indent: 0pt, justify: false)
      pad(left: indent, [#num(h) #h.body])
    })
    show heading.where(level: 3): h => block(width: 100%, above: lead, below: lead, sticky: true, {
      set par(first-line-indent: 0pt, justify: false)
      pad(left: indent, [#num(h) #h.body])
    })
    context if query(heading.where(outlined: true)).len() > 0 {
      chapter-title(tr([Содержание], [Мазмұны]))
      set par(first-line-indent: 0pt, justify: false, spacing: lead)
      show outline.entry: e => {
        let h = e.element
        let app = h.supplement == appendix-word
        let prefix = if app and h.depth == 1 { [] } else { e.prefix() }
        let entry = if app and h.depth == 1 { [#appendix-word #e.prefix() – #e.body()] } else { e.body() }
        link(h.location(), grid(columns: (15mm, 1fr, auto), align: (left + top, left + top, right + top), column-gutter: 2mm,
          pad(left: (h.depth - 1) * 2mm, prefix), entry, e.page()))
      }
      outline(title: none, depth: 5)
      fresh()
    }
    let section(k, title) = {
      if has(k) { let intro-content=s(k)
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if intro-titled{for it in intro-nodes{
      if it.func()==heading and it.depth==1{{set heading(numbering:none);it}}else{it}
    }}else{heading(level: 1, numbering: none, title);intro-content} }
    }
    section("abstract", tr([Аннотация], [Аңдатпа]))
    section("normative-references", tr([Нормативные ссылки], [Нормативтік сілтемелер]))
    section("definitions", tr([Определения], [Анықтамалар]))
    section("abbreviations", tr([Обозначения и сокращения], [Белгілеулер мен қысқартулар]))
    set figure(numbering: if chapter-numbering { n => [#counter(heading).get().first().#n] } else { "1" }, gap: 5pt)
    show figure.where(kind: image): set figure(supplement: figure-word)
    show figure.where(kind: table): set figure(supplement: table-word)
    set figure.caption(separator: [ – ])
    show figure.where(kind: image): set figure.caption(position: bottom)
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: lead)
    show figure.caption: c => block(width: 100%, sticky: true, align(if c.kind == table { left } else { center }, c))
    show figure: set block(above: size + lead, below: size + lead)
    set table(inset: 4pt, align: left + top)
    show figure.where(kind: table): set table.cell(stroke: .45pt)
    show table.cell: set text(size: 12pt)
    show table.cell.where(y: 0): set align(center)
    set math.equation(numbering: if chapter-numbering { n => [(#counter(heading).get().first().#n)] } else { "(1)" }, supplement: tr([Формула], [Формула]), number-align: right)
    show math.equation.where(block: true): set block(above: size + lead, below: size + lead)
    show ref: r => context {
      let e = r.element
      if e != none and e.func() == math.equation and e.numbering != none {
        let n = counter(math.equation).at(e.location()).first()
        let chapter = counter(heading).at(e.location()).first()
        let label = if appendix-mode.at(e.location()) { [(#letter(chapter)#n)] } else if chapter-numbering { [(#chapter.#n)] } else { [(#n)] }
        link(e.location(), label)
      } else { r }
    }
    section("introduction", tr([Введение], [Кіріспе]))
    if has("body") { s("body") }
    section("conclusions", tr([Заключение], [Қорытынды]))
    section("recommendations", tr([Практические рекомендации], [Практикалық ұсынымдар]))
    if has("bibliography") {
      heading(level: 1, numbering: none, tr([Список использованных источников], [Пайдаланылған дереккөздер тізімі]))
      render-bib(s("bibliography"), size: size, leading: lead, entry-spacing: lead, hanging-indent: 0pt)
    }
    if has("appendix") {
      appendix-mode.update(true)
      counter(heading).update(0)
      let appbody = s("appendix")
      let heads = appbody.fields().at("children", default: (appbody,)).filter(h => h.func() == heading and h.depth == 1)
      set heading(numbering: (..n) => [#letter(n.pos().first())#if n.pos().len() > 1 { [.#n.pos().slice(1).map(str).join(".")] }], supplement: appendix-word)
      set figure(numbering: n => [#letter(counter(heading).get().first())#n])
      set math.equation(numbering: n => [(#letter(counter(heading).get().first())#n)])
      show heading.where(level: 1): h => {
        fresh()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        block(width: 100%, sticky: true, above: 0pt, below: size + lead, {
          centred([#appendix-word #num(h)])
          centred(strong(h.body))
        })
      }
      if heads.len() == 0 { heading(level: 1, tr([Дополнительные материалы], [Қосымша материалдар])) }
      appbody
    }
  }
}
