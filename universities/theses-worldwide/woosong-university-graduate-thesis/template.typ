#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let private(k) = if meta.is_blind { "" } else { m(k) }
  let en = m("manuscript_language") == "english"
  let phd = m("degree") == "doctor"
  let thesis = if phd { "Doctoral Dissertation" } else { "Master’s Thesis" }
  let degree = if phd { "박사" } else { "석사" }
  let title = m("title")
  let title-ko = if en and has(m("title_ko")) { m("title_ko") } else { title }
  let title-en = if en { title } else { m("title_en") }
  let candidate = if meta.is_blind { "" } else { meta.authors.map(a => a.name).first(default: "") }
  let name-ko = if en and has(private("author_translation")) { private("author_translation") } else { candidate }
  let name-en = if not en and has(private("author_translation")) { private("author_translation") } else { candidate }
  let major = m("major")
  let school = if has(m("graduate_school")) { "우송대학교 " + m("graduate_school") } else { "우송대학교 대학원" }
  let school-en = if has(m("graduate_school_en")) { m("graduate_school_en") } else { "The Graduate School of" }
  let year = str(m("graduation_year"))
  let submit = m("submit_date")
  let approval = if has(m("approval_date")) { m("approval_date") } else { submit }
  let full-degree = if has(m("degree_name_en")) { m("degree_name_en") } else if phd { "Doctoral Degree" } else { "Master’s Degree" }
  let dept = (m("department"), major).filter(has).join(" ")
  let dept-en = (m("department_en"), m("major_en")).filter(has).join(", ")
  let margins = (top: 45mm, bottom: 55mm, left: 35mm, right: 35mm)
  set document(title: if has(title) { title } else { "Woosong University Thesis" }, author: if candidate == "" { () } else { (candidate,) })
  set text(font: if en { latin-serif } else { zh-serif }, lang: if en { "en" } else { "ko" }, region: if en { "US" } else { "KR" }, size: 11pt, tracking: .03em, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 10pt, all: true), leading: 11pt, spacing: 11pt, justify: true)
  let c(x, size: 16pt) = if has(x) {
    block(width: 100%, {
      set text(size: size)
      set par(leading: 7pt, spacing: 0pt, first-line-indent: 0pt, justify: false)
      align(center, x)
    })
  }
  let sheet(body) = page(paper: "a4", margin: (top: 40mm, bottom: 35mm, left: 30mm, right: 30mm), numbering: none, header: none, footer: none, {
    set par(first-line-indent: 0pt, justify: false, leading: 6pt, spacing: 0pt)
    body
  })
  let cover() = sheet({
    if en {
      v(24mm)
      c(title, size: 22pt)
      if has(m("subtitle")) { v(10mm); c(m("subtitle")) }
      v(25mm)
      c(name-en)
      v(1fr)
      if has(m("department_en")) { c([Department of #m("department_en")]) }
      if has(m("major_en")) { v(3mm); c(m("major_en")) }
      v(6mm)
      c(school-en)
      c("Woosong University")
    } else {
      if has(private("supervisor")) { text(size: 16pt, [#private("supervisor") 교수 지도]); parbreak(); v(5mm) }
      text(size: 16pt, degree + "학위 청구논문")
      v(22mm)
      c(title, size: 22pt)
      if has(m("subtitle")) { v(10mm); c([- #m("subtitle") -]) }
      v(1fr)
      c(year)
      v(30mm)
      c(school)
      if has(dept) { v(5mm); c(dept) }
      if has(name-ko) { v(5mm); c(name-ko) }
    }
  })
  cover()
  let combine(a,b) = if has(a) and has(b) { if a == b { a } else { a + parbreak() + b } } else if has(a) { a } else { b }
  let ko-abs = if en { s("abstract-ko") } else { combine(s("abstract"),s("abstract-ko")) }
  let en-abs = if en { combine(s("abstract"),s("abstract-en")) } else { s("abstract-en") }
  let main-abs = if en { en-abs } else { ko-abs }
  let other-abs = if en { ko-abs } else { en-abs }
  let body-present = has(main-abs) or has(other-abs) or has(s("body")) or has(s("bibliography")) or has(s("bib_manual")) or has(s("appendix")) or has(s("acknowledgements"))
  if body-present {
    page(paper: "a4", margin: margins, numbering: none, header: none, footer: none, [])
    cover()
    sheet({
      c(title, size: 22pt)
      if has(m("subtitle")) { v(5mm); c([- #m("subtitle") -]) }
      v(20mm)
      if en {
        c([A #thesis], size: 15pt)
        c([Submitted to the], size: 15pt)
        c([Graduate School of Woosong University], size: 15pt)
        c([in partial fulfillment of the requirements], size: 15pt)
        c([for the degree of], size: 15pt)
        c(full-degree, size: 15pt)
        v(1fr)
        c(name-en)
        v(22mm)
        c(submit)
      } else {
        if has(private("supervisor")) { c([#private("supervisor") 교수 지도]); v(16mm) }
        c("이 논문을 " + degree + "학위논문으로 제출함")
        v(1fr)
        c(submit)
        v(25mm)
        c(school)
        if has(dept) { v(5mm); c(dept) }
        if has(name-ko) { v(5mm); c(name-ko) }
      }
    })
    let members = if has(private("committee")) { private("committee").split("\n").filter(has) } else { () }
    sheet({
      if en {
        c([This is to certify that we have examined the], size: 14pt)
        c([#thesis of], size: 14pt)
        c(name-en, size: 14pt)
        if has(m("department_en")) { c([Submitted to Department of #m("department_en")], size: 14pt) }
        v(15mm)
        c([Approved as to style and content:], size: 14pt)
      } else {
        c([인 준 서], size: 22pt)
        v(25mm)
        c((if has(name-ko) { name-ko + "의 " } else { "" }) + degree + "학위 논문으로 인준함")
        v(15mm)
        c(approval)
      }
      v(10mm)
      let count = if phd { if en { 6 } else { 5 } } else { 3 }
      for i in range(count) {
        let label = if en { if i == 0 { "Thesis Advisor" } else if i == 1 { "Committee Chairman" } else { "Committee Member" } } else { if i == 0 { "심사위원장" } else { "심사위원" } }
        let person = if en and i == 0 { private("supervisor") } else { members.at(if en { i - 1 } else { i }, default: "") }
        grid(columns: (if en { 48mm } else { 32mm }, 1fr, auto), column-gutter: 5pt, align: left + bottom,
          text(size: if en { 13pt } else { 15pt }, label),
          block(width: 100%, stroke: (bottom: .45pt), inset: (top: 8mm, bottom: 3pt), person),
          text(size: 11pt, if en { "signature" } else { "(서명 또는 인)" }),
        )
        if i < count - 1 { v(5mm) }
      }
      v(1fr)
      if en { c(school-en); c("Woosong University") } else { c(school) }
    })
    let words = if en {
      (overview: [Research Overview], toc: [Contents], fig: [List of Figures], tab: [List of Tables], bib: [References], app: [Appendix], ack: [Acknowledgements])
    } else {
      (overview: [논문개요], toc: [목 차], fig: [그림목차], tab: [표목차], bib: [참고문헌], app: [부 록], ack: [감사의 글])
    }
    let front(label, body, listed: false) = {
      show heading: h => block(width: 100%, above: 0pt, below: 22pt, sticky: true, align(center, text(size: 16pt, h.body)))
      heading(label, numbering: none, outlined: listed)
      body
      pagebreak(weak: true)
    }
    set page(paper: "a4", margin: margins, numbering: "- i -", footer: context align(center, counter(page).display("- i -")), header: none)
    counter(page).update(1)
    if not meta.is_blind and has(s("acknowledgements")) { front(words.ack, s("acknowledgements")) }
    if has(main-abs) {
      front(words.overview, {
        main-abs
        if meta.keywords_list.len() > 0 {
          parbreak()
          [#if en { [Keywords:] } else { [주요어:] } #meta.keywords_list.join(", ")]
        }
      }, listed: true)
    }
    show outline.entry: it => link(it.element.location(), it.indented(it.prefix(), [
      #it.body() #h(.25em)#box(width: 1fr, it.fill)#h(.25em)#context {
        let start = query(<woosong-main>).first(default: none)
        numbering(if start != none and it.element.location().page() >= start.location().page() { "1" } else { "i" }, ..counter(page).at(it.element.location()))
      }
    ]))
    let nodes(x) = if x == none { () } else if x.has("children") { x.children } else { (x,) }
    if nodes(s("body")).any(x => x.func() == heading) { front(words.toc, outline(title: none, depth: 4, indent: 1em)) }
    context if query(figure.where(kind: image)).any(x => x.outlined) { front(words.fig, outline(title: none, target: figure.where(kind: image))) }
    context if query(figure.where(kind: table)).any(x => x.outlined) { front(words.tab, outline(title: none, target: figure.where(kind: table))) }
    set page(paper: "a4", margin: margins, numbering: "- 1 -", footer: context align(center, counter(page).display("- 1 -")), header: none)
    counter(page).update(1)
    [#metadata(none)<woosong-main>]
    set heading(numbering: (..ns) => {
      let n = ns.pos()
      let l = n.len()
      if m("numbering_style") == "chapter" {
        if l == 1 { if en { [Chapter #n.first()] } else { [제 #n.first() 장] } }
        else if l == 2 { if en { [Section #n.last()] } else { [제 #n.last() 절] } }
        else { numbering(("1.", "1)", "(1)", "①").at(l - 3, default: "1."), n.last()) }
      } else if l == 1 { numbering("I.", n.first()) }
      else { numbering(("1.", "1)", "①", "(1)").at(l - 2, default: "1."), n.last()) }
    }, supplement: if en { [Section] } else { [절] })
    show heading: it => {
      set text(size: (15pt, 13pt, 11pt).at(it.level - 1, default: 11pt), weight: "regular")
      set par(first-line-indent: 0pt, leading: 6pt, spacing: 0pt, justify: false)
      block(width: 100%, sticky: true, above: 16pt, below: 11pt, align(left, it))
    }
    set figure(numbering: "1", gap: 6pt)
    show figure.where(kind: table): set figure(supplement: if en { [Table] } else { [표] })
    show figure.where(kind: image): set figure(supplement: if en { [Figure] } else { [그림] })
    show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
    show table: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
    set table(align: left + top)
    set math.equation(numbering: "(1)", supplement: if en { [Equation] } else { [식] })
    set footnote(numbering: "1)")
    show footnote.entry: set text(size: 9pt)
    show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
    s("body")
    let entries = slots.at("bib_entries", default: ())
    if has(s("bib_manual")) or has(s("bibliography")) or entries.len() > 0 {
      pagebreak(weak: true)
      heading(words.bib, numbering: none)
      if has(s("bib_manual")) { s("bib_manual"); parbreak() }
      if entries.any(e => e.label != none) { oni-bib-default(mode: "grid", entries: entries, leading: 11pt) }
      else if entries.len() > 0 {
        let arranged = entries.sorted(key: e => if e.lang in ("ko", "zh", "zh-TW", "ja") {0} else {1})
        oni-bib-default(mode: "hanging", entries: arranged, hanging-indent: 2em, leading: 11pt)
      } else if has(s("bibliography")) and not has(s("bib_manual")) { render-bib(s("bibliography"), size: 11pt, leading: 11pt) }
    }
    if has(other-abs) {
      pagebreak(weak: true)
      set text(font: if en { zh-serif } else { latin-serif }, lang: if en { "ko" } else { "en" }, region: if en { "KR" } else { "US" })
      show heading: h => block(width: 100%, above: 0pt, below: 22pt, sticky: true, align(center, text(size: 16pt, h.body)))
      heading(if en { [국문초록] } else { [ABSTRACT] }, numbering: none)
      c(if en { title-ko } else { if has(title-en) { title-en } else { title } }, size: 14pt)
      v(9mm)
      block(width: 100%, {
        set par(first-line-indent: 0pt, justify: false, leading: 6pt, spacing: 0pt)
        for item in (if en { (name-ko, dept, school) } else { (name-en, dept-en, school-en, "Woosong University") }).filter(has) { item; parbreak() }
      })
      v(11pt)
      other-abs
      let kw = if en { m("keywords_ko").split(",").filter(has) } else { meta.keywords_en_list }
      if kw.len() > 0 { parbreak(); [#if en {[주요어:]} else {[Keywords:]} #kw.join(", ")] }
    }
    if has(s("appendix")) {
      pagebreak(weak: true)
      counter(heading).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(figure.where(kind: image)).update(0)
      counter(math.equation).update(0)
      set heading(numbering: (..ns) => {
        let n = ns.pos()
        if n.len() == 1 { [#if en { [Appendix] } else { [부록] } #numbering("A", n.first())] } else { numbering("A.1", ..n) }
      })
      set figure(numbering: n => [#numbering("A", counter(heading).get().first(default: 1)).#n])
      set math.equation(numbering: n => [(#numbering("A", counter(heading).get().first(default: 1)).#n)])
      if not nodes(s("appendix")).any(x => x.func() == heading and x.depth == 1) { heading(words.app, numbering: none); counter(heading).update(1) }
      s("appendix")
    }
    if m("print_flyleaf") == "print" {
      page(paper: "a4", margin: margins, numbering: none, header: none, footer: none, [])
    }
  }
}
