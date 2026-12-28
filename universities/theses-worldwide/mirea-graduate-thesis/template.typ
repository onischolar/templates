#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, default: "") = meta.at(k, default: default)
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let degree = g("degree", default: "candidate")
  let research = degree in ("candidate", "doctor")
  let specialist = degree == "specialist"
  let bychapter = g("numbering-scope", default: "chapter") == "chapter"
  let names = meta.authors.map(a => a.name).filter(has)
  let named = not meta.is_blind
  let author = if named and names.len() > 0 { names.first() } else { "" }
  let size = 14pt
  let lead = 10.15pt
  let indent = 12.5mm
  let margin = if research { (left: 25mm, right: 10mm, top: 20mm, bottom: 20mm) } else { (left: 30mm, right: 15mm, top: 20mm, bottom: 20mm) }
  let avail = 210mm - margin.left - margin.right
  let c(x) = block(width: 100%, align(center, x))
  let next() = pagebreak(weak: true)
  let ministry = [МИНОБРНАУКИ РОССИИ]
  let institution = [Федеральное государственное бюджетное образовательное учреждение высшего образования \ «МИРЭА – Российский технологический университет»]
  let city = g("city", default: "Москва")
  let year = g("year", default: "2026")
  let inst = if g("institute").starts-with("Институт") { g("institute") } else { [Институт #g("institute")] }
  let dept = if g("department").starts-with("Кафедра") { g("department") } else { [Кафедра #g("department")] }
  let ruled(x, hint: none) = block(width: 100%, {
    x
    line(length: 100%, stroke: .4pt)
    if hint != none { c(text(size: 8pt, hint)) }
  })
  let signature(label, value) = grid(columns: (26%, 17%, 57%), align: (left + top, center + bottom, left + top), column-gutter: 4pt,
    label, ruled([], hint: [подпись]), ruled(value))
  set document(title: meta.title, author: if author != "" { (author,) } else { () })
  set page(paper: "a4", margin: margin, numbering: none)
  set text(font: latin-serif, lang: "ru", region: "RU", size: size, top-edge: 1em, bottom-edge: 0pt, fill: black)
  set par(first-line-indent: 0pt, justify: false, leading: 3pt, spacing: 3pt)
  if research {
    c(institution)
    if has(g("partner")) { c(g("partner")) }
    v(.5fr)
    align(right, [На правах рукописи])
    v(.65fr)
    if author != "" { c(upper(author)) }
    v(.5fr)
    c(strong(upper(meta.title)))
    v(.5fr)
    if has(g("program-code")) or has(g("program")) {
      c([#g("program-code")#if has(g("program-code")) and has(g("program")) {[ — ]}#g("program")])
    }
    v(.5fr)
    c([Диссертация на соискание ученой степени \ #if degree == "doctor" {[доктора]} else {[кандидата]} #g("science-branch", default: "технических") наук])
    v(.8fr)
    if named and has(g("supervisor")) {
      align(right, block(width: 65%, align(right, [
        #if degree == "doctor" {[Научный консультант:]} else {[Научный руководитель:]} \
        #g("supervisor")
      ])))
    }
    if named and has(g("consultant")) { align(right, [Научный консультант: #g("consultant")]) }
    v(.9fr)
    c([#city – #year])
  } else {
    set text(size: 12pt)
    v(15mm)
    c(ministry)
    c(institution)
    c(strong([РТУ МИРЭА]))
    v(5pt)
    line(length: 100%, stroke: .7pt)
    c(inst)
    c(dept)
    line(length: 100%, stroke: .7pt)
    v(9mm)
    if named {
      align(right, block(width: 56%, {
        set par(justify: false)
        strong([РАБОТА ДОПУЩЕНА К ЗАЩИТЕ])
        parbreak()
        [Заведующий кафедрой]
        ruled(g("head"), hint: [И.О. Фамилия])
        align(right, if has(g("approval-date")) { g("approval-date") } else { "«____» __________ 20___ г." })
      }))
    }
    v(.6fr)
    c(text(size: 14pt, weight: "bold", [ВЫПУСКНАЯ КВАЛИФИКАЦИОННАЯ РАБОТА]))
    grid(columns: (51%, 49%), align: (left, center),
      if specialist { [по направлению подготовки (специальности)] } else { [по направлению подготовки бакалавров] },
      ruled(g("program-code"), hint: [код]))
    ruled(g("program"), hint: if specialist { [Наименование специальности] } else { [наименование направления подготовки] })
    [На тему:]
    ruled(meta.title)
    v(.6fr)
    if named {
      signature([Обучающийся], author)
      v(4pt)
      grid(columns: (26%, 31%, 43%), align: (left, left, left), [шифр], ruled(g("student-code")), [], [группа], ruled(g("group")), [])
      v(8pt)
      signature([Руководитель работы], g("supervisor"))
      if has(g("consultant")) {
        v(6pt)
        signature([Консультант], g("consultant"))
      }
    }
    v(.65fr)
    c([#city #year г.])
  }
  next()
  set page(numbering: "1", header-ascent: 5mm, footer-descent: 5mm,
    header: if research { context align(center, text(size: 12pt, counter(page).display("1"))) } else { none },
    footer: if research { none } else { context align(center, text(size: 12pt, counter(page).display("1"))) })
  set text(size: size)
  set par(leading: lead, spacing: lead, first-line-indent: (amount: indent, all: true), justify: true)
  set heading(numbering: "1.1", supplement: [Раздел])
  show heading: set text(weight: "bold", size: size, hyphenate: false)
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: if research { 2 * lead + size } else { lead }, below: if research { 2 * lead + size } else { lead }, sticky: true)
  show heading: set align(if research { center } else { left })
  show heading.where(level: 1): set align(center)
  let h0(x, outlined: true) = heading(level: 1, numbering: none, outlined: outlined, upper(x))
  let part(title, body, outlined: true) = {
    h0(title, outlined: outlined)
    body
    next()
  }
  if research and named and has(s("assignment")){block(width:100%,above:6pt,below:6pt,[Задание на ВКР выводится в форматах бакалавриата и специалитета. Выберите соответствующий уровень, если он применим.])}
  if not research and named and has(s("assignment")) {
    {
      set text(size: 12pt)
      set par(first-line-indent: 0pt, justify: false, leading: 4pt, spacing: 4pt)
      c(ministry)
      c(institution)
      c(strong([РТУ МИРЭА]))
      line(length: 100%, stroke: .5pt)
      c(inst)
      c(dept)
      line(length: 100%, stroke: .5pt)
      grid(columns: (1fr,1fr), column-gutter: 15mm, align: (left, left),
        [СОГЛАСОВАНО \ Заведующий кафедрой],
        [УТВЕРЖДАЮ \ Директор института (филиала)],
        ruled(g("head"), hint: [подпись / Фамилия, имя, отчество]),
        ruled(g("director"), hint: [подпись / Фамилия, имя, отчество]))
      v(12pt)
      c(strong([ЗАДАНИЕ]))
      c(strong([на выполнение выпускной квалификационной работы #if specialist {[специалиста]} else {[бакалавра]}]))
      grid(columns: (34%, 66%), align: (left, left), row-gutter: 5pt,
        [Обучающийся], ruled(author), [Шифр], ruled(g("student-code")), [Направление подготовки], ruled([#g("program-code") #g("program")]), [Группа], ruled(g("group")))
      v(10pt)
      [1. Тема выпускной квалификационной работы]
      ruled(meta.title)
      [2. Цель и задачи выпускной квалификационной работы]
      s("assignment")
    }
    next()
  }
  if has(s("abstract")) {
    part([Аннотация], {
      s("abstract")
      if has(meta.keywords) { parbreak(); [Ключевые слова: #meta.keywords] }
      if has(s("abstract-en")) { parbreak(); {set text(lang: "en", region: "US", font: latin-serif); s("abstract-en")} }
    }, outlined: false)
  }
  context if query(heading.where(outlined: true)).len() > 0 {
    part([Оглавление], {
      set par(first-line-indent: 0pt, justify: false)
      outline(title: none, depth: 3, indent: 14pt)
    }, outlined: false)
  }
  if has(s("abbreviations")) { part([Список используемых сокращений и обозначений], s("abbreviations")) }
  let ap = state("mirea-appendix", "")
  let letters = "АБВГДЕЖИКЛМНПРСТУФХЦШЩЭЮЯ"
  let letter(n) = letters.clusters().at(n - 1, default: str(n))
  let num(n) = {
    let a = ap.get()
    if a != "" { [#a.#n] }
    else if bychapter { [#counter(heading).get().first().#n] }
    else { str(n) }
  }
  set figure(numbering: num)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [Рисунок])
  show figure.where(kind: table): set figure(supplement: [Таблица])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set align(left)
  set figure.caption(separator: [ — ])
  show figure.caption: set text(size: 12pt)
  show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: 4pt, spacing: 4pt)
  show figure.caption: cap => block(width: 100%, sticky: true, align(if cap.kind == table { left } else { center }, cap))
  set table(stroke: .5pt, align: left + top, inset: 4pt)
  show table.cell: set text(size: 12pt)
  show table.cell: set par(first-line-indent: 0pt, justify: false, leading: 3pt, spacing: 3pt)
  show figure.where(kind: table): f => context {
    let t = f.body.fields().at("children", default: (f.body,)).first()
    let first = t.fields().at("children", default: ()).first(default: none)
    if f.caption == none or first == none or first.func() != table.header { f }
    else {
      let equal = t.columns.all(x => x == auto)
      let width = if equal { avail } else { measure(t, width: avail).width }
      let raw = f.caption.counter.at(f.location()).first()
      let a = ap.at(f.location())
      let chapter = counter(heading).at(f.location()).first()
      let num = if a != "" { [#a.#raw] } else if bychapter { [#chapter.#raw] } else { str(raw) }
      let label = block(width: width, text(size: 12pt, [Продолжение таблицы #num]))
      let extra = measure(label, width: width).height + 4pt
      set table(stroke: (_, y) => (top: if y == 0 { none } else { .5pt }, bottom: .5pt, left: if y == 0 { none } else { .5pt }, right: if y == 0 { none } else { .5pt }))
      show table.cell: cell => context {
        let cont = cell.y == 0 and here().page() > f.location().page()
        if cell.y == 0 {
          block(width: if equal { width * cell.colspan / t.columns.len() } else { auto }, above: 0pt, below: 0pt, {
            if cell.x == 0 {
              if cont { place(top + left, pdf.artifact(label)) }
              place(top + left, dy: if cont { extra } else { 0pt }, line(length: width, stroke: .5pt))
            }
            if cont { v(extra, weak: false) }
            align(center, cell.body)
          })
        } else { cell }
      }
      f
    }
  }
  set math.equation(numbering: n => [(#num(n))], supplement: [Формула], number-align: right)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  if has(s("introduction")) { let intro-content=s("introduction")
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and it.depth==1)
  if intro-titled{for item in intro-nodes{
      if item.func()==heading and item.depth==1{{set heading(numbering:none,outlined:true);item}}else{item}
    };next()}else{part([Введение], s("introduction"))} }
  counter(heading).update(0)
  {
    set heading(numbering: (..ns) => if ns.pos().len() == 1 { [Глава #ns.pos().first().] } else { numbering("1.1", ..ns.pos()) })
    show heading.where(level: 1): hd => {
      next()
      if bychapter {
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
      }
      if research { upper(hd) } else { hd }
    }
    s("body")
  }
  if has(s("conclusion")) {
    next()
    let section-content=s("conclusion")
    let section-nodes=if section-content.has("children"){section-content.children}else{(section-content,)}
    let section-titled=section-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if section-titled{for it in section-nodes{if it.func()==heading and it.depth==1{{set heading(numbering:none,outlined:true);it}}else{it}};next()}else{part([Заключение],s("conclusion"))}
  }
  if has(s("glossary")) { next(); part([Словарь терминов], s("glossary")) }
  if has(s("bib_manual")) and slots.at("bib_entries", default: ()).len() == 0 {
    next()
    h0([Список литературы])
    s("bib_manual")
  } else if has(s("bibliography")) {
    next()
    h0([Список литературы])
    render-bib(s("bibliography"), size: size, leading: lead, hanging-indent: indent)
  }
  if research {
    context {
      let fs = query(figure.where(kind: image)).filter(f => ap.at(f.location()) == "" and f.caption != none)
      let ts = query(figure.where(kind: table)).filter(f => ap.at(f.location()) == "" and f.caption != none)
      if fs.len() + ts.len() > 0 {
        next()
        h0([Список иллюстративного материала])
        for f in fs + ts {
          let raw = f.caption.counter.at(f.location()).first()
          let chapter = counter(heading).at(f.location()).first()
          let n = if bychapter { [#chapter.#raw] } else { str(raw) }
          let pg = counter(page).at(f.location()).first()
          block(width: 100%, {
            set par(first-line-indent: 0pt)
            link(f.location(), [#f.supplement #n — #f.caption.body #h(1fr) #pg])
          })
        }
      }
    }
  }
  if has(s("appendix")) {
    next()
    counter(heading).update(0)
    {
      set heading(numbering: (..ns) => if ns.pos().len() == 1 { [Приложение #letter(ns.pos().first())] } else { [#letter(ns.pos().first()).#numbering("1.1", ..ns.pos().slice(1))] })
      show heading.where(level: 1): hd => context {
        next()
        ap.update(letter(counter(heading).get().first()))
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        hd
      }
      let a = s("appendix")
      let children = a.fields().at("children", default: (a,))
      if not children.any(x => x.func() == heading and x.fields().at("depth", default: x.fields().at("level", default: 1)) == 1) { heading(level: 1, [Дополнительные материалы]) }
      a
    }
  }
}
