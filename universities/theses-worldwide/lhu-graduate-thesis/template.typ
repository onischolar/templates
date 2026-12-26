#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, [], [ ])
  let technical = m("work") == "technical"
  let printed = m("edition") == "print"
  let english = m("language") == "english"
  let ch-number = m("numbering_style") != "serial"
  show: oni-academic-defaults.with(continued: (page, last) => {
    if page == 0 { return none }
    let f = query(selector(figure.where(kind: table)).before(here())).last(default: none)
    if f == none { return none }
    let n = counter(figure.where(kind: table)).at(f.location()).first()
    let chapter = counter(heading).at(f.location()).first()
    let appendix = query(selector(<lhu-appendices>).before(f.location())).len() > 0
    let num = if ch-number { numbering(if appendix { "A.1" } else { "1.1" }, chapter, n) } else { str(n) }
    block(width: 100%, align(center, if english { [Table #num (continued)] } else { [表#num（續）] }))
  })
  let work = "碩士學位論文"
  let name = if meta.is_blind { "" } else { meta.authors.map(a => a.name).first(default: "") }
  let private(k) = if meta.is_blind { "" } else { m(k) }
  let title-zh = if english { m("title_zh") } else { m("title") }
  let title-en = if english { m("title") } else { m("title_en") }
  let name-zh = if english { private("author_translation") } else { name }
  let name-en = if english { name } else { private("author_translation") }
  let paper = (paper: "a4", margin: (top: 25mm, bottom: 27.5mm, left: 35mm, right: 25mm))
  set document(title: m("title"), author: if name == "" { () } else { (name,) })
  set text(font: if english { ("Times New Roman",) + latin-serif } else { zh-kai }, size: 12pt, lang: if english { "en" } else { "zh" }, region: if english { "US" } else { "TW" }, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, first-line-indent: (amount: 2em, all: true), leading: 6pt, spacing: 6pt)
  let center-line(x, z: 18pt, latin: false, lead: 0pt) = if x != "" and has(x) {
    block(width: 100%, {
      set par(justify: false, first-line-indent: 0pt, leading: lead, spacing: 0pt)
      align(center, text(size: z, weight: "bold", font: if latin { latin-serif } else { zh-kai }, x))
    })
  }
  let deco(x) = {
    show figure: set figure(numbering: none, outlined: false)
    show figure: f => f.body
    x
  }
  let watermark = if has(s("watermark")) { align(center + horizon, pdf.artifact(deco(s("watermark")))) }
  let title-page(mark: none) = page(..paper, numbering: none, header: none, footer: none, background: mark, {
    if has(s("cover-logo")) {
      grid(columns:(18mm,1fr),column-gutter:8pt,align:center+horizon, block(width:18mm,deco(s("cover-logo"))),center-line("龍華科技大學",z:36pt,lead:18pt))
    } else { center-line("龍華科技大學", z: 36pt, lead: 18pt) }
    v(14pt)
    center-line(m("department"), z: 24pt, lead: 12pt)
    center-line(work, z: 24pt, lead: 12pt)
    if technical { center-line("（技術報告）",z:24pt,lead:12pt) }
    v(1fr)
    center-line(title-zh, z: 24pt, lead: 8pt)
    if title-en != "" { v(8pt); center-line(title-en, z: 20pt, latin: true, lead: 6pt) }
    v(1fr)
    if name-zh != "" { center-line([研究生：#name-zh]) } else if name != "" { center-line([研究生：#name]) }
    v(1fr)
    if private("supervisor") != "" { center-line([指導教授：#private("supervisor")]) }
    v(1fr)
    if m("roc_date") != "" { center-line([中華民國 #m("roc_date")]) }
  })
  title-page()
  if printed { page(..paper, numbering: none, header: none, footer: none, []) }
  title-page(mark: watermark)
  if not meta.is_blind and has(s("approval")) {
    page(..paper, numbering: none, header: none, footer: none, background: watermark, s("approval"))
  } else if not meta.is_blind and (name != "" or private("supervisor") != "") {
    page(..paper, numbering: none, header: none, footer: none, background: watermark, {
      center-line("龍華科技大學", z: 24pt)
      v(12pt)
      center-line("碩士學位考試委員會審定書", z: 20pt)
      v(22pt)
      [本校 #m("department") #name 君]
      parbreak()
      [所提#work#if technical {[（技術報告）]}]
      v(10pt)
      center-line(m("title"), z: 18pt, lead: 6pt)
      v(14pt)
      [經本委員會審定通過，特此證明。]
      parbreak()
      [學位考試委員會]
      v(14pt)
      set par(first-line-indent: 0pt, justify: false)
      let members = if private("committee") == "" { () } else { private("committee").split("\n") }
      for i in range(calc.max(3,members.len())) {
        let member = members.at(i,default:"")
        v(9mm)
        grid(columns: (43mm, 1fr), align: left + top, [委員：], block(width: 100%, stroke: (bottom: .5pt), member))
      }
      v(9mm)
      grid(columns: (43mm, 1fr), align: left + top, [指導教授：], block(width: 100%, stroke: (bottom: .5pt), private("supervisor")))
      v(9mm)
      grid(columns: (43mm, 1fr), align: left + top, [系主任（所長）：], block(width: 100%, stroke: (bottom: .5pt), private("chair")))
      v(1fr)
      align(center, if m("approval_date") != "" { m("approval_date") } else { [中華民國　　年　　月　　日] })
    })
  }
  let pagenum(numbering) = align(center, move(dx: -5mm, text(font: latin-serif, size: 12pt, context counter(page).display(numbering))))
  let nodes(x) = if x.has("children") { x.children } else { (x,) }
  let chapters = nodes(slots.body).any(x => x.func() == heading)
  let front(t, body, listed: true) = {
    show heading: it => block(width: 100%, above: 18pt, below: 18pt, sticky: true, align(center, text(size: 20pt, weight: "bold", it.body)))
    heading(t, numbering: none, outlined: listed)
    body
    pagebreak(weak: true)
  }
  let field(label, x) = if x != "" { [#label#x] }
  let combine(a,b) = if has(a) { if has(b) and a != b { a + parbreak() + b } else { a } } else { b }
  let ab-zh = if english { s("abstract-zh") } else { combine(s("abstract"), s("abstract-zh")) }
  let ab-en = if english { combine(s("abstract"), s("abstract-en")) } else { s("abstract-en") }
  if has(ab-zh) or has(ab-en) or chapters or (not meta.is_blind and has(s("acknowledgements"))) {
    set page(..paper, background: watermark, numbering: "i", number-align: center+bottom, footer-descent: 4.75mm, footer: pagenum("i"), header: none)
    counter(page).update(1)
    let num(loc) = {
      let start = query(<lhu-body>).first(default: none)
      if start != none and loc.page() >= start.location().page() { "1" } else { "i" }
    }
    show outline.entry: it => link(it.element.location(), it.indented(it.prefix(), [
      #it.body() #h(.25em)#box(width: 1fr,it.fill)#h(.25em)#context numbering(num(it.element.location()), ..counter(page).at(it.element.location()))
    ]))
    if has(ab-zh) {
      front([摘要], {
        set text(font: zh-kai, lang:"zh",region:"TW")
        set par(first-line-indent: 0pt, justify: false)
        grid(columns: (1fr, 25mm), align: left + top, field([論文名稱：], title-zh), field([頁數：], m("abstract_pages")))
        parbreak()
        grid(columns: (1fr, 1fr), column-gutter: 10pt, row-gutter: 8pt, align: left + top,
          [校所別：龍華科技大學], field([研究所：], m("department")),
          field([畢業時間：], m("academic_term")), [學位：碩士],
          field([研究生：], name-zh), field([指導教授：], private("supervisor")))
        v(12pt)
        let extra = if m("keywords_zh") == "" { () } else { m("keywords_zh").split(regex("[、,，;；]+")) }
        let kw = if english { extra } else { (meta.keywords_list + extra).dedup() }
        if kw.len() > 0 { [關鍵詞：#kw.join("、")]; v(18pt) }
        set par(first-line-indent: (amount: 2em, all: true), justify: true)
        ab-zh
      })
    }
    if has(ab-en) {
      front([ABSTRACT], {
        set text(font: latin-serif, lang: "en", region: "US")
        set par(first-line-indent: 0pt, justify: false)
        grid(columns: (1fr, 25mm), align: left + top, field([Thesis Title: ], title-en), field([Pages: ], m("abstract_pages")))
        parbreak()
        [University: Lunghwa University of Science and Technology]
        parbreak()
        field([Graduate School: ], m("department_en"))
        parbreak()
        grid(columns: (1fr, 1fr), row-gutter: 8pt, align: left + top,
          field([Date: ], m("date_en")), [Degree: Master],
          field([Graduate Student: ], name-en), field([Advisor: ], private("supervisor_en")))
        v(12pt)
        let kw = if english { (meta.keywords_list + meta.keywords_en_list).dedup() } else { meta.keywords_en_list }
        if kw.len() > 0 { [Keywords: #kw.join(", ")]; v(18pt) }
        set par(first-line-indent: (amount: 2em, all: true), justify: true)
        ab-en
      })
    }
    if not meta.is_blind and has(s("acknowledgements")) { front(if english {[Acknowledgements]} else {[誌謝]}, s("acknowledgements")) }
    if chapters {
      front(if english {[Contents]} else {[目錄]}, outline(title: none, depth: 4, indent: 1em), listed: false)
      context if query(figure.where(kind: table)).filter(f => f.outlined).len() > 0 {
        front(if english {[List of Tables]} else {[表目錄]}, outline(title: none, target: figure.where(kind: table)), listed: false)
      }
      context if query(figure.where(kind: image)).filter(f => f.outlined).len() > 0 {
        front(if english {[List of Figures]} else {[圖目錄]}, outline(title: none, target: figure.where(kind: image)), listed: false)
      }
    }
  }
  set page(..paper, background: watermark, numbering: "1", footer-descent: 4.75mm, footer: pagenum("1"), header: none)
  counter(page).update(1)
  [#metadata(none)<lhu-body>]
  set heading(numbering: (..ns) => {
    let n = ns.pos()
    if n.len() == 1 { if english { [Chapter #n.first()] } else { [第#numbering("一", n.first())章] } } else { numbering("1.1", ..n) }
  })
  let app-number(..ns) = {
    let n = ns.pos()
    if n.len() == 1 { [#if english {[Appendix]} else {[附錄]} #numbering("A",n.first())] } else { numbering("A.1",..n) }
  }
  show heading: it => {
    let app = it.numbering == app-number
    let z = if app { 12pt } else { (20pt, 18pt, 16pt, 14pt, 12pt).at(it.level - 1, default: 12pt) }
    set text(size: z, weight: "bold")
    set par(first-line-indent: 0pt, justify: false, leading: 6pt, spacing: 0pt)
    if it.level == 1 { pagebreak(weak: true) }
    block(width: 100%, above: 18pt, below: if it.level == 1 { 18pt } else { 6pt }, sticky: true, if it.level == 1 and not app {
      if english and it.numbering != none { align(center, [#context counter(heading).display(it.numbering) \ #upper(it.body)]) } else { align(center, it) }
    } else { it })
  }
  set figure(gap: 6pt, numbering: if ch-number { n => numbering("1.1", counter(heading).get().first(), n) } else { "1" })
  show heading.where(level: 1): it => {
    if ch-number {
      counter(figure.where(kind: table)).update(0)
      counter(figure.where(kind: image)).update(0)
    }
    counter(math.equation).update(0)
    it
  }
  show figure: set block(above: 18pt, below: 18pt)
  show figure.caption: set figure.caption(separator: if english { [. ] } else { [ ] })
  show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: 6pt)
  show table: set par(first-line-indent: 0pt, leading: 5pt)
  set table(inset: 4pt)
  set math.equation(numbering: n => numbering("(1.1)", counter(heading).get().first(), n))
  show math.equation.where(block: true): set block(above: 6pt, below: 6pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt)
  slots.body
  if has(s("bibliography")) {
    heading(if english {[References]} else {[參考文獻]}, numbering: none)
    render-bib(s("bibliography"), size: 12pt, leading: 6pt)
  }
  if has(s("appendix")) {
    pagebreak(weak: true)
    counter(heading).update(0)
    [#metadata(none)<lhu-appendices>]
    set heading(numbering: app-number)
    set figure(numbering: if ch-number { n => numbering("A.1",counter(heading).get().first(),n) } else { "1" })
    set math.equation(numbering: n => numbering("(A.1)",counter(heading).get().first(),n))
    if not nodes(s("appendix")).any(x => x.func() == heading and x.depth == 1) { heading([附錄], numbering: none) }
    s("appendix")
  }
  if has(s("symbols")) { heading([符號（公式）說明], numbering: none); s("symbols") }
  if not meta.is_blind and has(s("biography")) { heading([作者簡介], numbering: none); s("biography") }
}
