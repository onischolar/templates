#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let private(k) = if meta.is_blind { "" } else { m(k) }
  let english = m("manuscript_language") == "english"
  let phd = m("degree") == "doctor"
  let level = if phd { "박사" } else { "석사" }
  let field = m("degree_field")
  let award = ((field, level + "학위논문").filter(has)).join(" ")
  let school = if phd or not has(m("graduate_school")) { "한성대학교 대학원" } else { "한성대학교 " + m("graduate_school") }
  let school-en = if phd or not has(m("graduate_school_en")) { "The Graduate School" } else { m("graduate_school_en") }
  let author = if meta.is_blind { "" } else { meta.authors.map(a => a.name).first(default: "") }
  let name-ko = if english and has(private("author_translation")) { private("author_translation") } else { author }
  let name-en = if not english and has(private("author_translation")) { private("author_translation") } else { author }
  let title = m("title")
  let title-ko = if english and has(m("title_ko")) { m("title_ko") } else { title }
  let title-en = if english { title } else { m("title_en") }
  let font-ko = ("NanumMyeongjo",) + zh-serif
  let font-en = ("NanumMyeongjo",) + latin-serif
  let paper = (width: 188mm, height: 255mm)
  let border = (top: 25mm, bottom: 25mm, left: 30mm, right: 25mm)
  set document(title: if has(title) { title } else { "Hansung University Thesis" }, author: if author == "" { () } else { (author,) })
  set text(size: 11pt, font: if english { font-en } else { font-ko }, lang: if english { "en" } else { "ko" }, region: if english { "US" } else { "KR" }, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 8.8pt, spacing: 8.8pt, first-line-indent: (amount: 1em, all: true), justify: true)
  let center-line(x, size: 13pt) = if has(x) {
    block(width: 100%, {
      set text(size: size)
      set par(leading: 6pt, spacing: 0pt, first-line-indent: 0pt, justify: false)
      align(center, x)
    })
  }
  let left-line(x, size: 14pt) = if has(x) {
    block(width: 100%, {
      set text(size: size)
      set par(first-line-indent: 0pt, justify: false, leading: 5pt, spacing: 0pt)
      x
    })
  }
  let year = str(m("graduation_year"))
  let year-mark = if has(year) { if year.ends-with("년") { year } else { year + "년" } } else { "" }
  let date = m("submit_date")
  let cover-name = if has(name-ko) { name-ko } else { author }
  let cover-sheet(body) = page(..paper, margin: (left: 30mm, right: 25mm, top: 30mm, bottom: 35mm), numbering: none, header: none, footer: none, {
    set text(font: font-ko, lang: "ko", region: "KR")
    set par(first-line-indent: 0pt, justify: false, leading: 5pt, spacing: 0pt)
    body
  })
  let signature-names = if meta.is_blind or not has(m("committee")) { () } else { m("committee").split("\n").filter(has) }
  let cover-footer() = {
    center-line(school, size: 17pt)
    if has(m("department")) { v(7mm); center-line(m("department"), size: 15pt) }
    if has(m("major")) { v(7mm); center-line(m("major"), size: 15pt) }
    if has(cover-name) { v(7mm); center-line(cover-name, size: 17pt) }
  }
  cover-sheet({
    left-line(level + "학위논문")
    v(24mm)
    center-line(title-ko, size: 20pt)
    if has(m("subtitle")) { v(8mm); center-line(m("subtitle")) }
    v(1fr)
    center-line(year-mark, size: 15pt)
    v(20mm)
    cover-footer()
  })
  let merge(a,b) = if has(a) and has(b) { if a == b { a } else { a + parbreak() + b } } else if has(a) { a } else { b }
  let abs-ko = if english { s("abstract-ko") } else { merge(s("abstract"), s("abstract-ko")) }
  let abs-en = if english { merge(s("abstract"), s("abstract-en")) } else { s("abstract-en") }
  let main-abs = if english { abs-en } else { abs-ko }
  let alt-abs = if english { abs-ko } else { abs-en }
  let substantive = has(s("body")) or has(main-abs) or has(alt-abs) or has(s("appendix")) or has(s("bib_manual")) or has(s("bibliography")) or has(s("acknowledgements"))
  if substantive {
    // The school explicitly retains this front flyleaf in the final PDF.
    page(..paper, margin: border, numbering: none, header: none, footer: none, [])
    for submit in (false, true) {
      cover-sheet({
        left-line(level + "학위논문")
        if has(private("supervisor")) { v(4mm); left-line([지도교수 #private("supervisor")]) }
        v(20mm)
        center-line(title-ko, size: 20pt)
        if has(m("subtitle")) { v(5mm); center-line(m("subtitle")) }
        if has(title-en) and title-en != title-ko { v(5mm); center-line(title-en) }
        if submit { v(8mm); center-line("위 논문을 " + award + "으로 제출함", size: 14pt) }
        v(1fr)
        center-line(date, size: 15pt)
        v(14mm)
        cover-footer()
      })
    }
    cover-sheet({
      v(10mm)
      center-line((if has(cover-name) { cover-name + "의 " } else { "" }) + award + "을 인준함", size: 15pt)
      v(25mm)
      center-line(if has(m("approval_date")) { m("approval_date") } else { date }, size: 15pt)
      v(17mm)
      for i in range(if phd {5} else {3}) {
        grid(columns: (32mm, 1fr, auto), align: left + bottom, column-gutter: 5pt,
          text(size: 13pt, if i == 0 { "심사위원장" } else { "심사위원" }),
          block(width: 100%, inset: (top: 9mm, bottom: 3pt), stroke: (bottom: .45pt), signature-names.at(i, default: "")),
          text(size: 13pt, "(인)"),
        )
        if i < (if phd {4} else {2}) { v(5mm) }
      }
    })
    let words = if english {
      (toc: [Contents], tab: [List of Tables], fig: [List of Figures], bib: [References], app: [Appendix], ack: [Acknowledgements])
    } else {
      (toc: [목 차], tab: [표 목 차], fig: [그 림 목 차], bib: [참 고 문 헌], app: [부 록], ack: [감사의 글])
    }
    let front-head(label, size: 15pt, listed: false) = {
      show heading: it => block(width: 100%, sticky: true, above: 0pt, below: 16pt, align(center, text(size: size, weight: "regular", it.body)))
      heading(label, numbering: none, outlined: listed)
    }
    let summary(content, en: false) = {
      set text(font: if en { font-en } else { font-ko }, lang: if en { "en" } else { "ko" }, region: if en { "US" } else { "KR" })
      front-head(if en { [ABSTRACT] } else { [국 문 초 록] }, listed: true)
      center-line(if en and has(title-en) { title-en } else { title-ko })
      v(7mm)
      let items = if en {
        (name-en, if has(m("major_en")) { [Major in #m("major_en")] }, if has(m("department_en")) { [Dept. of #m("department_en")] }, school-en, "Hansung University")
      } else {
        (school, m("department"), m("major"), name-ko)
      }
      align(right, block(width: auto, {
        set par(first-line-indent: 0pt, justify: false, leading: 6pt, spacing: 0pt)
        for item in items.filter(has) { item; parbreak() }
      }))
      v(10mm)
      set par(first-line-indent: (amount: 1.7em, all: true), justify: true)
      content
      let kw = if en { if english { (meta.keywords_list + meta.keywords_en_list).dedup() } else { meta.keywords_en_list } } else { if english { m("keywords_ko").split(",").filter(has) } else { meta.keywords_list } }
      if kw.len() > 0 { parbreak(); [#if en { [【Keywords】] } else { [【주요어】] } #kw.join(", ")] }
    }
    set page(..paper, margin: border, numbering: "- i -", footer: context align(center, counter(page).display("- i -")), header: none)
    counter(page).update(1)
    if has(main-abs) { summary(main-abs, en: english); pagebreak(weak: true) }
    show outline.entry: it => link(it.element.location(), it.indented(it.prefix(), [
      #it.body() #h(.25em)#box(width: 1fr, it.fill)#h(.25em)#context {
        let start = query(<hsu-main>).first(default: none)
        numbering(if start != none and it.element.location().page() >= start.location().page() { "1" } else { "i" }, ..counter(page).at(it.element.location()))
      }
    ]))
    let nodes(x) = if x == none { () } else if x.has("children") { x.children } else { (x,) }
    if nodes(s("body")).any(x => x.func() == heading) {
      front-head(words.toc)
      outline(title: none, depth: 4, indent: 1em)
      pagebreak(weak: true)
    }
    context if query(figure.where(kind: table)).any(x => x.outlined) {
      front-head(words.tab)
      outline(title: none, target: figure.where(kind: table))
      pagebreak(weak: true)
    }
    context if query(figure.where(kind: image)).any(x => x.outlined) {
      front-head(words.fig)
      outline(title: none, target: figure.where(kind: image))
      pagebreak(weak: true)
    }
    set page(..paper, margin: border, numbering: "- 1 -", footer: context align(center, counter(page).display("- 1 -")), header: none)
    counter(page).update(1)
    [#metadata(none)<hsu-main>]
    let number(..ns) = {
      let n = ns.pos()
      let l = n.len()
      if m("numbering_style") == "chapters" {
        if l == 1 { if english { [Chapter #n.first()] } else { [제 #n.first() 장] } }
        else if l == 2 { if english { [Section #n.last()] } else { [제 #n.last() 절] } }
        else { numbering(("1.", "가.", "1)", "가)", "(1)", "(가)", "①").at(l - 3, default: "1."), n.last()) }
      } else if l == 1 { numbering("I.", n.first()) } else { numbering("1.1", ..n) }
    }
    set heading(numbering: number, supplement: if english { [Section] } else { [절] })
    show heading: it => {
      set text(size: (16pt, 12pt, 11pt).at(it.level - 1, default: 11pt), weight: "regular")
      set par(first-line-indent: 0pt, leading: 6pt, spacing: 0pt, justify: false)
      block(width: 100%, above: if it.level == 1 { 19.8pt } else if it.level == 2 { 19.8pt } else { 10pt }, below: if it.level == 1 { 19.8pt } else { 8.8pt }, sticky: true, align(if it.level == 1 { center } else { left }, it))
    }
    show heading.where(level: 1): it => {
      if it.numbering != none {
        pagebreak(weak: true)
        counter(figure.where(kind: table)).update(0)
        counter(figure.where(kind: image)).update(0)
        counter(math.equation).update(0)
      }
      it
    }
    set figure(numbering: n => [#counter(heading).get().first(default: 1)-#n], gap: 6pt)
    show figure.where(kind: table): set figure(supplement: if english { [Table] } else { [표] })
    show figure.where(kind: image): set figure(supplement: if english { [Figure] } else { [그림] })
    show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
    show table: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
    set table(align: left + top)
    set math.equation(numbering: n => [(#counter(heading).get().first(default: 1)-#n)], supplement: if english { [Equation] } else { [식] })
    set footnote(numbering: "1)")
    show footnote.entry: set text(size: 9pt)
    show footnote.entry: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
    set footnote.entry(separator: line(length: 5cm, stroke: .5pt))
    s("body")
    let entries = slots.at("bib_entries", default: ())
    if has(s("bib_manual")) or has(s("bibliography")) or entries.len() > 0 {
      pagebreak(weak: true)
      heading(words.bib, numbering: none)
      if has(s("bib_manual")) { s("bib_manual"); parbreak() }
      if entries.any(e => e.label != none) {
        oni-bib-default(mode: "grid", entries: entries, leading: 8.8pt)
      } else if entries.len() > 0 {
        let groups = (entries.filter(e => e.lang in ("ko", "zh", "zh-TW", "ja")), entries.filter(e => e.lang not in ("ko", "zh", "zh-TW", "ja")))
        for (i, group) in groups.enumerate() {
          if group.len() > 0 {
            if groups.all(g => g.len() > 0) { block(sticky: true, above: 10pt, below: 6pt, if english { ("1. Asian References", "2. Western References").at(i) } else { ("1. 국내문헌", "2. 국외문헌").at(i) }) }
            oni-bib-default(mode: "hanging", entries: group, hanging-indent: 2em, leading: 8.8pt)
          }
        }
      } else if has(s("bibliography")) and not has(s("bib_manual")) { render-bib(s("bibliography"), size: 11pt, leading: 8.8pt) }
    }
    if has(s("appendix")) {
      pagebreak(weak: true)
      counter(heading).update(0)
      set heading(numbering: (..ns) => {
        let n = ns.pos()
        if n.len() == 1 { [#if english { [Appendix] } else { [부록] } #numbering("A", n.first())] } else { numbering("A.1", ..n) }
      })
      set figure(numbering: n => [#numbering("A", counter(heading).get().first(default: 1))-#n])
      set math.equation(numbering: n => [(#numbering("A", counter(heading).get().first(default: 1))-#n)])
      if not nodes(s("appendix")).any(x => x.func() == heading and x.depth == 1) { heading(words.app, numbering: none); counter(heading).update(1) }
      s("appendix")
    }
    if not meta.is_blind and has(s("acknowledgements")) {
      pagebreak(weak: true)
      heading(words.ack, numbering: none)
      s("acknowledgements")
    }
    if has(alt-abs) {
      pagebreak(weak: true)
      summary(alt-abs, en: not english)
    }
  }
}
