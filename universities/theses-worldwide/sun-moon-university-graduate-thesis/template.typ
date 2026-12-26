#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let en = m("language") == "english"
  let phd = m("degree") == "doctor"
  let degree = if phd { "박사" } else { "석사" }
  let name = if meta.is_blind { "" } else { meta.authors.map(a => a.name).first(default: "") }
  let private(k) = if meta.is_blind { "" } else { m(k) }
  let name-ko = if en and has(private("author_translation")) { private("author_translation") } else { name }
  let name-en = if en { name } else { private("author_translation") }
  let title-ko = if en { m("title_ko") } else { m("title") }
  let title-en = if en { m("title") } else { m("title_en") }
  let school = [선문대학교 #if has(m("graduate_school")) { m("graduate_school") } else { [대학원] }]
  let school-en = if has(m("graduate_school_en")) { m("graduate_school_en") } else { "The Graduate School" }
  let dept = (m("department"), m("major")).filter(has).join(" ")
  let dept-en = (m("department_en"), m("major_en")).filter(has).join(", ")
  let sheet = if m("paper_size") == "a4" {
    (width: 210mm, height: 297mm, margin: (left: 30mm, right: 45mm, top: 30mm, bottom: 62mm))
  } else {
    (width: 190mm, height: 260mm, margin: (left: 30mm, right: 25mm, top: 30mm, bottom: 25mm))
  }
  set document(title: if has(m("title")) { m("title") } else { "Sun Moon University Thesis" }, author: if name == "" { () } else { (name,) })
  set text(font: if en { latin-serif } else { zh-serif }, size: 11pt, lang: if en { "en" } else { "ko" }, region: if en { "US" } else { "KR" }, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 1.5em, all: true), justify: true, leading: 11pt, spacing: 11pt)
  let c(x, z: 14pt, english: false) = if has(x) {
    block(width: 100%, {
      set par(first-line-indent: 0pt, justify: false, leading: 5pt, spacing: 0pt)
      align(center, text(font: if english { latin-serif } else { zh-serif }, lang: if english { "en" } else { "ko" }, size: z, x))
    })
  }
  let cover(inner: false, submit: false) = page(..sheet, numbering: none, header: none, footer: none, {
    set text(font: zh-serif, lang: "ko", region: "KR", size: 14pt)
    set par(first-line-indent: 0pt, justify: false, leading: 8pt, spacing: 8pt)
    if inner { v(5mm) }
    align(right, [#degree 학위논문])
    if has(private("supervisor")) { align(right, [지도교수 #private("supervisor")]) }
    v(16mm)
    c(if has(title-ko) { title-ko } else { title-en }, z: 16pt, english: not has(title-ko))
    if has(m("subtitle")) { v(3pt); c(m("subtitle")) }
    if not submit and has(title-en) and title-en != title-ko and has(title-ko) { v(3pt); c(title-en, english: true) }
    if submit { v(20mm); c([이 논문을 #degree 학위논문으로 제출합니다.]) }
    v(1fr)
    c(school)
    if has(dept) { v(8mm); c(dept) }
    if has(name-ko) { v(8mm); c(name-ko) }
    if has(m("graduation_date")) { v(8mm); c(m("graduation_date")) }
    v(10mm)
  })
  let combine(a, b) = if has(a) { if has(b) and a != b { a + parbreak() + b } else { a } } else { b }
  let abs-ko = if en { s("abstract-ko") } else { combine(s("abstract"), s("abstract-ko")) }
  let abs-en = if en { combine(s("abstract"), s("abstract-en")) } else { s("abstract-en") }
  let full = (s("body"), abs-ko, abs-en, s("appendix"), s("bibliography"), slots.at("bib_manual", default: none), s("glossary"), s("acknowledgements")).any(has)
  cover()
  if full {
    cover(inner: true)
    cover(submit: true)
    if has(name-ko) or has(private("committee")) {
      page(..sheet, numbering: none, header: none, footer: none, {
        set text(font: zh-serif, lang: "ko", size: 14pt)
        set par(first-line-indent: 0pt, justify: false, leading: 8pt, spacing: 8pt)
        c([이 논문을 #if has(name-ko) { [#name-ko 의 ] }#degree 학위논문으로 인준함.])
        v(25mm)
        let members = private("committee").split("\n").filter(has)
        for i in range(if phd { 5 } else { 3 }) {
          grid(columns: (34mm, 1fr, auto), column-gutter: 8pt, align: left + bottom,
            if i == 0 { [심사위원장] } else { [심 사 위 원] },
            block(width: 100%, inset: (bottom: 4pt), stroke: (bottom: .5pt), members.at(i, default: "")),
            [인],
          )
          if i < (if phd { 4 } else { 2 }) { v(9mm) }
        }
        v(1fr)
        c(school)
        if has(m("approval_date")) { v(8mm); c(m("approval_date")) }
        v(10mm)
      })
    }
    let words = if en { (toc: [Contents], tab: [List of Tables], fig: [List of Figures], bib: [References], app: [Appendix], ack: [Acknowledgements], gloss: [Glossary]) } else { (toc: [목 차], tab: [표 목차], fig: [그림 목차], bib: [참고문헌], app: [부록], ack: [감사의 글], gloss: [용어 설명]) }
    let folio(pattern) = context align(center, [#"-" #counter(page).display(pattern) #"-"])
    let nodes(x) = if x != none and x.has("children") { x.children } else { (x,) }
    let chapters = nodes(s("body")).any(x => x != none and x.func() == heading)
    let front(t, body, listed: false) = {
      show heading: it => block(width: 100%, above: 0pt, below: 20pt, sticky: true, align(center, text(size: 14pt, weight: "bold", it.body)))
      heading(t, numbering: none, outlined: listed)
      body
      pagebreak(weak: true)
    }
    let abstract-page(content, english: false) = if has(content) {
      set text(font: if english { latin-serif } else { zh-serif }, lang: if english { "en" } else { "ko" }, size: 11pt)
      block(width: 100%, above: 0pt, below: 16pt, text(size: 14pt, if english { [ABSTRACT] } else { [국문요약] }))
      c(if english { title-en } else { title-ko }, z: 16pt, english: english)
      v(16mm)
      block(width: 100%, {
        set par(first-line-indent: 0pt, justify: false, leading: 11pt, spacing: 11pt)
        align(right, {
          let author = if english { name-en } else { name-ko }
          let d = if english { dept-en } else { dept }
          if has(author) { author; parbreak() }
          if has(d) { d; parbreak() }
          if english { school-en; parbreak(); [SUN MOON UNIVERSITY] } else { school }
        })
      })
      v(12mm)
      content
      let extra = m("keywords_ko").split(",").filter(has)
      let keys = if english { if en { (meta.keywords_list + meta.keywords_en_list).dedup() } else { meta.keywords_en_list } } else { if en { extra } else { (meta.keywords_list + extra).dedup() } }
      if keys.len() > 0 {
        parbreak()
        [#if english { [Keywords:] } else { [주제어 :] } #keys.join(", ")]
      }
      if english {
        parbreak()
        v(10mm)
        text(size: 10pt, [A thesis for the degree of #if phd { [Doctor] } else { [Master] }.])
      }
    }
    set page(..sheet, numbering: "i", footer: folio("i"), footer-descent: 10mm, header: none)
    counter(page).update(1)
    if has(abs-ko) { abstract-page(abs-ko); pagebreak(weak: true) }
    show outline: set par(justify: false, first-line-indent: 0pt, leading: 11pt, spacing: 11pt)
    show outline.entry: it => link(it.element.location(), it.indented(it.prefix(), [
      #it.body() #h(.25em)#box(width: 1fr, it.fill)#h(.25em)#context {
        let marker = query(<sunmoon-body-start>).first(default: none)
        numbering(if marker != none and it.element.location().page() >= marker.location().page() { "1" } else { "i" }, ..counter(page).at(it.element.location()))
      }
    ]))
    if chapters { front(words.toc, outline(title: none, depth: 4, indent: 1em)) }
    context if query(figure.where(kind: table)).any(x => x.outlined) { front(words.tab, outline(title: none, target: figure.where(kind: table))) }
    context if query(figure.where(kind: image)).any(x => x.outlined) { front(words.fig, outline(title: none, target: figure.where(kind: image))) }
    if has(s("glossary")) { front(words.gloss, s("glossary")) }
    set page(..sheet, numbering: "1", footer: folio("1"), footer-descent: 10mm, header: none)
    counter(page).update(1)
    [#metadata(none)<sunmoon-body-start>]
    set heading(supplement: if en { [Section] } else { [절] }, numbering: (..ns) => {
      let n = ns.pos()
      let i = n.last()
      if n.len() == 1 {
        if m("number_style") == "roman" { numbering("I.", i) }
        else if en { [Chapter #i] } else { [#("제" + str(i) + "장")] }
      } else if n.len() == 2 { numbering("1.", i) }
      else if n.len() == 3 { if en { numbering("A.", i) } else { numbering("가.", i) } }
      else if n.len() == 4 { numbering("1)", i) }
      else if n.len() == 5 { if en { numbering("a)", i) } else { numbering("가)", i) } }
      else { numbering("(1)", i) }
    })
    show heading: it => {
      set text(size: (14pt,14pt,11pt).at(it.level - 1, default: 11pt), weight: if it.level <= 2 { "bold" } else { "regular" })
      set par(first-line-indent: 0pt, justify: false, leading: 5pt, spacing: 0pt)
      block(width: 100%, sticky: true, above: if it.level <= 2 { 22pt } else { 11pt }, below: if it.level == 1 { 22pt } else { 11pt }, if it.level == 1 { align(center, it) } else { it })
    }
    let cap-en = en or m("figure_style") == "english"
    set figure(gap: 6pt, numbering: "1")
    show figure.where(kind: table): set figure(supplement: if cap-en { "<Table" } else { "<표" }, numbering: n => str(n) + ">")
    show figure.where(kind: image): set figure(supplement: if cap-en { "[Fig." } else { "[그림" }, numbering: n => str(n) + "]")
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show figure.caption: set text(size: 11pt)
    show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, justify: false)
    show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
    set math.equation(numbering: "(1)", supplement: if en { [Equation] } else { [식] })
    show footnote.entry: set text(size: 9pt)
    show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
    s("body")
    if has(s("bibliography")) or has(slots.at("bib_manual", default: none)) {
      pagebreak(weak: true)
      heading(words.bib, numbering: none)
      if has(slots.at("bib_manual", default: none)) { slots.at("bib_manual", default: none) }
      let entries = s("bib_entries")
      if entries != none and entries.len() > 0 {
        let groups = (
          entries.filter(e => e.lang == "ko"),
          entries.filter(e => e.lang in ("zh", "zh-TW", "ja")),
          entries.filter(e => e.lang not in ("ko", "zh", "zh-TW", "ja")),
        ).filter(g => g.len() > 0)
        for (i, group) in groups.enumerate() {
          if i > 0 { v(11pt) }
          oni-bib-default(mode: "hanging", entries: group, leading: 11pt)
        }
      } else if has(s("bibliography")) and not has(slots.at("bib_manual", default: none)) { render-bib(s("bibliography"), size: 11pt, leading: 11pt) }
    }
    if has(s("appendix")) {
      pagebreak(weak: true)
      counter(heading).update(0)
      set heading(numbering: (..ns) => {
        let n = ns.pos()
        if n.len() == 1 { [#words.app #n.first()] } else { numbering("1.1", ..n) }
      })
      if not nodes(s("appendix")).any(x => x != none and x.func() == heading and x.depth == 1) { heading(words.app, numbering: none) }
      s("appendix")
    }
    if has(s("acknowledgements")) and not meta.is_blind { pagebreak(weak: true); heading(words.ack, numbering: none); s("acknowledgements") }
    if has(abs-en) { pagebreak(weak: true); abstract-page(abs-en, english: true) }
  }
}
