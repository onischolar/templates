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
  let school = [백석대학교 #if has(m("graduate_school")) { m("graduate_school") } else { [대학원] }]
  let school-en = if has(m("graduate_school_en")) { m("graduate_school_en") } else { "The Graduate School" }
  let dept = if has(m("major")) { [#m("major") 전공] } else { [] }
  let dept-en = m("major_en")
  let sheet = (width: 190mm, height: 260mm, margin: (left: 30mm, right: 20mm, top: 30mm, bottom: 30mm))
  set document(title: if has(m("title")) { m("title") } else { "Baekseok University Thesis" }, author: if name == "" { () } else { (name,) })
  set text(font: if en { latin-serif } else { zh-serif }, size: 11pt, lang: if en { "en" } else { "ko" }, region: if en { "US" } else { "KR" }, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), justify: true, leading: 7.7pt, spacing: 7.7pt)
  let c(x, z: 14pt, english: false) = if has(x) {
    block(width: 100%, {
      set par(first-line-indent: 0pt, justify: false, leading: 5pt, spacing: 0pt)
      align(center, text(font: if english { latin-serif } else { zh-serif }, lang: if english { "en" } else { "ko" }, size: z, x))
    })
  }
  let degree-field = if has(m("degree_field")) { [#m("degree_field") #degree] } else { degree }
  let cover(inner: false, submit: false) = page(..sheet, numbering: none, header: none, footer: none, {
    set text(font: zh-serif, lang: "ko", region: "KR", size: 14pt)
    set par(first-line-indent: 0pt, justify: false, leading: 8pt, spacing: 8pt)
    if submit { v(25mm) }
    if not inner and not submit {
      if has(m("academic_year")) { [#m("academic_year") 학년도]; parbreak() }
      [#degree-field 학위논문]
    } else {
      [#degree-field 학위논문]
      if has(private("supervisor")) { parbreak(); [지도교수 #private("supervisor")] }
    }
    v(if submit { 10mm } else { 25mm })
    c(if has(title-ko) { title-ko } else { title-en }, z: 22pt, english: not has(title-ko))
    if has(m("subtitle")) { v(4mm); c([– #m("subtitle") –], z: 16pt) }
    if (inner or submit) and has(title-en) and has(title-ko) and title-en != title-ko {
      v(4mm)
      c(title-en, z: 16pt, english: true)
    }
    if submit { v(12mm); c([이 논문을 #degree-field 학위 청구 논문으로 제출합니다], z: 16pt) }
    v(1fr)
    if inner or submit {
      let date = if submit and has(m("submission_date")) { m("submission_date") } else { m("graduation_date") }
      if has(date) { c(date); v(8mm) }
    }
    c(school, z: 16pt)
    if has(dept) { v(5mm); c(dept) }
    if has(name-ko) { v(12mm); c(name-ko, z: 16pt) }
    v(5mm)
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
        c([이 논문을 #if has(name-ko) { [#name-ko 의 ] }#degree-field 학위 논문으로 인준함], z: 16pt)
        v(25mm)
        let members = private("committee").split("\n").filter(has)
        for i in range(if phd { 5 } else { 3 }) {
          grid(columns: (34mm, 1fr, auto), column-gutter: 8pt, align: left + bottom,
            if i == 0 { [심사위원장] } else { [심 사 위 원] },
            block(width: 100%, inset: (bottom: 4pt), stroke: (bottom: .5pt), if i == (if phd { 4 } else { 2 }) and has(private("supervisor")) { private("supervisor") } else { members.at(i, default: "") }),
            [인],
          )
          if i < (if phd { 4 } else { 2 }) { v(9mm) }
        }
        v(1fr)
        c(school)
        
        v(10mm)
      })
    }
    let words = if en { (toc: [Contents], tab: [List of Tables], fig: [List of Figures], bib: [References], app: [Appendix], ack: [Acknowledgements], gloss: [Glossary]) } else { (toc: [목 차], tab: [표 목차], fig: [그림 목차], bib: [참고문헌], app: [부록], ack: [감사의 글], gloss: [용어 설명]) }
    let folio(pattern) = context align(center, if pattern == "i" { counter(page).display(pattern) } else { [#"-" #counter(page).display(pattern) #"-"] })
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
      block(width: 100%, above: 0pt, below: 16pt, align(center, text(size: 16pt, if english { [ABSTRACT] } else { [국문초록] })))
      if english { c(title-en, z: 22pt, english: true); if has(m("subtitle")) { c(m("subtitle"), z: 16pt, english: true) }; v(12mm) }
      if english {
        block(width: 100%, {
          set par(first-line-indent: 0pt, justify: false, leading: 7.7pt, spacing: 7.7pt)
          set text(size: 14pt)
          align(right, {
            if has(name-en) { name-en; parbreak() }
            if has(dept-en) { dept-en; parbreak() }
            school-en
            parbreak()
            [BAEKSEOK UNIVERSITY]
          })
        })
        v(15pt)
      }
      content
      let extra = m("keywords_ko").split(",").filter(has)
      let keys = if english { if en { (meta.keywords_list + meta.keywords_en_list).dedup() } else { meta.keywords_en_list } } else { if en { extra } else { (meta.keywords_list + extra).dedup() } }
      if keys.len() > 0 {
        parbreak()
        [#if english { [Key Words] } else { [주제어] } #linebreak() #keys.join(", ")]
      }

    }
    if m("edition") == "personal" and has(s("acknowledgements")) and not meta.is_blind {
      page(..sheet, numbering: none, footer: none, header: none, {
        c(words.ack, z: 16pt)
        v(12pt)
        s("acknowledgements")
      })
    }
    let omitted-section-notice={
    if m("edition") != "personal" and has(s("acknowledgements")) and not meta.is_blind {
      block(width:100%,above:8pt,below:8pt,if en {
        [Acknowledgements are omitted from the submission edition. Select the personal edition to export them.]
      }else{
        [제출용 논문에는 감사의 글을 넣지 않습니다. 개인소장용을 선택하여 출력할 수 있습니다.]
      })
    }
    }
    set page(..sheet, numbering: "i", footer: folio("i"), footer-descent: 10mm, header: none)
    counter(page).update(1)
    show outline: set par(justify: false, first-line-indent: 0pt, leading: 7.7pt, spacing: 7.7pt)
    show outline.entry: it => link(it.element.location(), it.indented(it.prefix(), [
      #it.body() #h(.25em)#box(width: 1fr, it.fill)#h(.25em)#context {
        let marker = query(<baekseok-body-start>).first(default: none)
        numbering(if marker != none and it.element.location().page() >= marker.location().page() { "1" } else { "i" }, ..counter(page).at(it.element.location()))
      }
    ]))
    if chapters { front(words.toc, {outline(title: none, depth: 4, indent: 1em);omitted-section-notice}) }else{omitted-section-notice}
    context if query(figure.where(kind: image)).any(x => x.outlined) { front(words.fig, outline(title: none, target: figure.where(kind: image))) }
    context if query(figure.where(kind: table)).any(x => x.outlined) { front(words.tab, outline(title: none, target: figure.where(kind: table))) }
    if has(s("glossary")) { front(words.gloss, s("glossary")) }
    if has(abs-ko) { abstract-page(abs-ko); pagebreak(weak: true) }
    set page(..sheet, numbering: "1", footer: folio("1"), footer-descent: 10mm, header: none)
    counter(page).update(1)
    [#metadata(none)<baekseok-body-start>]
    set heading(supplement: if en { [Section] } else { [절] }, numbering: (..ns) => {
      let n = ns.pos()
      let i = n.last()
      if n.len() == 1 { if en { [Chapter #i] } else { [#("제" + str(i) + "장")] } }
      else if n.len() == 2 { if en { [Section #i] } else { [#("제" + str(i) + "절")] } }
      else if n.len() == 3 { numbering("1.", i) }
      else if n.len() == 4 { if en { numbering("A.", i) } else { numbering("가.", i) } }
      else if n.len() == 5 { numbering("1)", i) }
      else { if en { numbering("(a)", i) } else { numbering("(가)", i) } }
    })
    show heading: it => {
      if it.level == 1 and it.numbering != none { counter(footnote).update(0) }
      set text(size: (16pt,16pt,14pt,11pt).at(it.level - 1, default: 11pt), weight: if it.level <= 3 { "bold" } else { "regular" })
      set par(first-line-indent: 0pt, justify: false, leading: 5pt, spacing: 0pt)
      block(width: 100%, sticky: true, above: 15pt, below: 11pt, if it.level <= 2 { align(center, it) } else { it })
    }
    let cap-en = en
    set figure(gap: 6pt, numbering: "1")
    show figure.where(kind: table): set figure(supplement: if cap-en { [Table] } else { [표] })
    show figure.where(kind: image): set figure(supplement: if cap-en { [Figure] } else { [그림] })
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show figure.caption: set text(size: 11pt)
    show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, justify: false)
    show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
    set math.equation(numbering: "(1)", supplement: if en { [Equation] } else { [식] })
    set footnote.entry(separator: line(length: 50mm, stroke: .5pt))
    show footnote.entry: set text(size: 10pt)
    show footnote.entry: set par(first-line-indent: 15mm, leading: 7pt, spacing: 10pt)
    s("body")
    if has(s("bibliography")) or has(slots.at("bib_manual", default: none)) {
      pagebreak(weak: true)
      heading(words.bib, numbering: none)
      if has(slots.at("bib_manual", default: none)) { slots.at("bib_manual", default: none) }
      let entries = s("bib_entries")
      if entries != none and entries.len() > 0 {
        let groups = (
          entries.filter(e => e.lang == "ko"),
          entries.filter(e => e.lang != "ko"),
        ).filter(g => g.len() > 0)
        for (i, group) in groups.enumerate() {
          if i > 0 { v(11pt) }
          oni-bib-default(mode: "hanging", entries: group, leading: 11pt)
        }
      } else if has(s("bibliography")) and not has(slots.at("bib_manual", default: none)) { render-bib(s("bibliography"), size: 11pt, leading: 11pt) }
    }
    if has(s("appendix")) {
      pagebreak(weak: true)
      block(width: 100%, height: 100%, align(center + horizon, text(size: 18pt, words.app)))
      pagebreak(weak: true)
      counter(heading).update(0)
      set heading(numbering: (..ns) => {
        let n = ns.pos()
        if n.len() == 1 { [#words.app #n.first()] } else { numbering("1.1", ..n) }
      })
      if not nodes(s("appendix")).any(x => x != none and x.func() == heading and x.depth == 1) { heading(words.app, numbering: none) }
      s("appendix")
    }
    if has(s("index")) { pagebreak(weak: true); heading(if en { [Index] } else { [색인] }, numbering: none); s("index") }
    if has(abs-en) { pagebreak(weak: true); abstract-page(abs-en, english: true) }
  }
}
