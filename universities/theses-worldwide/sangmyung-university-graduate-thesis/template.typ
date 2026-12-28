#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let m(k, d: "") = meta.at(k, default: d)
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let en = m("language") == "English"
  let phd = m("degree") == "Doctor"
  let deg = if phd { [박사] } else { [석사] }
  let school = if has(m("graduate_school")) { m("graduate_school") } else { "대학원" }
  let tr(ko, eng) = if en { eng } else { ko }
  let named = not meta.is_blind
  let author = if named { meta.authors.map(a => a.name).first(default: "") } else { "" }
  let kt = if en { m("title_ko") } else { meta.title }
  let et = if en { meta.title } else { m("title_en") }
  let title = if has(kt) { kt } else { meta.title }
  let date = m("degree_date")
  let dept = m("department")
  let major = m("major")
  let members = if named { m("committee").split("\n").filter(x => has(x)) } else { () }
  let paper = if m("paper_size") == "B5 editing" { (width: 176mm, height: 250mm) } else { (width: 182mm, height: 257mm) }
  let margins = (top: 25mm, bottom: 35mm, left: 25mm, right: 25mm)
  let active = ("abstract", "abstract-ko", "abstract-en", "nomenclature", "body", "bibliography", "bib_manual", "appendix", "acknowledgements", "index").any(k => has(s(k)))
  let next() = pagebreak(weak: true)
  let ko(x) = oni-passage("ko", x)
  let eng(x) = text(font: latin-serif, lang: "en", x)
  set document(title: meta.title, author: if has(author) { (author,) } else { () }, keywords: meta.keywords_list)
  set text(font: if en { latin-serif } else { zh-serif }, size: 11pt, lang: tr("ko", "en"), top-edge: .85em, bottom-edge: -.15em)
  set par(leading: 11pt, spacing: 11pt, first-line-indent: (amount: 22pt, all: true), justify: true)
  set page(..paper, margin: margins, numbering: none, header: none, footer: none)
  let cp(b, color: black, bg: white) = page(..paper, margin: (top: 40mm, bottom: 40mm, left: 25mm, right: 25mm), numbering: none, header: none, footer: none, fill: bg, {
    set text(fill: color, font: zh-serif, lang: "ko")
    set par(first-line-indent: 0pt, justify: false, leading: 4pt, spacing: 0pt)
    b
  })
  let c(x, z: 16pt) = if has(x) { block(width: 100%, align(center, text(size: z, x))) }
  let school-line = [상명대학교 #school]
  let dep-line = [#dept#if has(major) { [ #major] }]
  let titles() = {
    c(ko(title))
    if has(m("subtitle_ko")) { c([- #m("subtitle_ko") -], z: 13pt) }
    if has(et) and et != title { v(4mm); c(eng(et), z: 13pt) }
    if has(m("subtitle_en")) { c(eng([- #m("subtitle_en") -]), z: 12pt) }
  }
  let imprint() = {
    c(ko(school-line))
    v(5mm)
    c(ko(dep-line), z: 13pt)
    v(5mm)
    c(ko(author))
    v(5mm)
    c(ko(date), z: 13pt)
  }
  let cover() = {
    align(left, text(size: 14pt, [#deg 학위논문]))
    v(20mm)
    titles()
    v(1fr)
    imprint()
  }
  let hard = m("edition") == "Hardbound"
  cp(cover(), color: if hard { rgb("#d9bd62") } else { black }, bg: if hard { black } else { white })
  if active {
    // The binding guide requires a blank leaf before the inner title page.
    if hard { page(..paper, numbering: none, header: none, footer: none, [#v(1pt)]) }
    cp(cover())
    cp({
      v(5mm)
      titles()
      v(5mm)
      if named and has(m("advisor")) { c(ko([지도교수 #m("advisor")])) }
      c(ko([이 논문을 #deg#text("학위") 논문으로 제출함.]))
      v(25mm)
      imprint()
    })
    if named and (has(author) or members.len() > 0) {
      cp({
        v(15mm)
        c(ko([#author 의]))
        c(ko([#deg 학위 논문을 인준함.]))
        v(25mm)
        set text(size: 13pt)
        for i in range(if phd { 5 } else { 3 }) {
          grid(columns: (auto, 1fr, auto), column-gutter: 4pt, align: left + horizon,
            if i == 0 { [심사위원장] } else { [심사위원] },
            members.at(i, default: ""),
            [(서명/날인)],
          )
          v(7mm)
        }
        v(1fr)
        c(ko(school-line))
        c(ko(date), z: 13pt)
      })
    }
    set page(..paper, margin: margins, numbering: "i", number-align: center + bottom, footer: context align(center, counter(page).display("i")), footer-descent: 20mm)
    counter(page).update(1)
    set heading(numbering: "1.1.")
    show heading: set text(size: 11pt, weight: "bold")
    show heading: set par(first-line-indent: 0pt, justify: false)
    show heading: set block(width: 100%, above: 11pt, below: 11pt, sticky: true)
    show heading.where(level: 1): set text(size: 16pt)
    show heading.where(level: 2): set text(size: 13pt)
    show heading.where(level: 3): set text(size: 12pt)
    show footnote.entry: set text(size: 9pt)
    show footnote.entry: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
    set figure(numbering: "1", gap: 6pt)
    show figure.caption: set block(width: 100%, sticky: true)
    show figure.caption: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show table.cell: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
    set math.equation(numbering: "(1)")
    let front-label(t) = heading(numbering: none, outlined: true, t)
    let part(t, b) = if has(b) {
      next()
      front-label(t)
      b
    }
    let body-anchor = <smu-body-start>
    if has(s("body")) or has(s("appendix")) {
      {
        show heading: set align(center)
        heading(numbering: none, outlined: false, tr([차 례], [Table of Contents]))
      }
      {
        set par(first-line-indent: 0pt, leading: 3pt, spacing: 5pt, justify: false)
        show outline.entry: e => link(e.element.location(), e.indented(e.prefix(), [
          #e.body() #h(.25em)#box(width: 1fr, e.fill)#h(.25em)#context {
            let start = query(body-anchor).first(default: none)
            if start != none and e.element.location().page() >= start.location().page() { counter(page).at(e.element.location()).first() } else { numbering("i", counter(page).at(e.element.location()).first()) }
          }
        ]))
        outline(title: none, depth: 4)
      }
    }
    for (k, t) in ((table, tr([표 차례], [List of Tables])), (image, tr([그림 차례], [List of Figures]))) {
      context if query(figure.where(kind: k)).len() > 0 {
        next()
        front-label(t)
        set par(first-line-indent: 0pt, leading: 3pt, spacing: 5pt)
        outline(title: none, target: figure.where(kind: k))
      }
    }
    part(tr([약기호표], [List of Abbreviations]), s("nomenclature"))
    let abs-ko = if not en and has(s("abstract")) { s("abstract") + if has(s("abstract-ko")) { parbreak() + s("abstract-ko") } else { [] } } else { s("abstract-ko") }
    let abs-en = if en and has(s("abstract")) { s("abstract") + if has(s("abstract-en")) { parbreak() + s("abstract-en") } else { [] } } else { s("abstract-en") }
    if has(abs-ko) {
      next()
      front-label(ko([국문 요약]))
      c(ko(title), z: 13pt)
      ko(abs-ko)
      if not en and meta.keywords_list.len() > 0 { v(8pt); ko([주제어: #meta.keywords_list.join(", ")]) }
    }
    if has(s("body")) or has(s("bibliography")) or has(s("bib_manual")) or has(s("appendix")) or has(abs-en) or has(s("index")) or (named and has(s("acknowledgements"))) {
      next()
      set page(..paper, margin: margins, numbering: "1", footer: context align(center, counter(page).display("1")), footer-descent: 20mm)
      counter(page).update(1)
      [#metadata(none)<smu-body-start>]
      s("body")
      if has(s("bibliography")) or has(s("bib_manual")) {
        next()
        front-label(tr([참고문헌], [References]))
        {
          set par(first-line-indent: 0pt, leading: 4pt, spacing: 7pt)
          if has(s("bibliography")) { render-bib(s("bibliography"), size: 11pt, hanging-indent: 1em, leading: 4pt, entry-spacing: 7pt) }
          else { s("bib_manual") }
        }
      }
      if has(s("appendix")) {
        next()
        counter(heading).update(0)
        set heading(numbering: "A.1", supplement: tr([부록], [Appendix]))
        let nodes(x) = if x.has("children") { x.children } else { (x,) }
        if not nodes(s("appendix")).any(x => x.func() == heading and x.depth == 1) { heading(level: 1, tr([부록], [Appendix])) }
        s("appendix")
      }
      part(tr([색인], [Index]), s("index"))
      if has(abs-en) {
        next()
        front-label(eng([ABSTRACT]))
        if has(et) { c(eng(et), z: 13pt) }
        eng(abs-en)
        if en and meta.keywords_list.len() > 0 { v(8pt); eng([Keywords: #meta.keywords_list.join(", ")]) }
      }
      if named { part(tr([감사의 글], [Acknowledgements]), s("acknowledgements")) }
    }
  }
}
