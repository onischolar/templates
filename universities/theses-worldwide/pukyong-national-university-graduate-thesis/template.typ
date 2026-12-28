#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let m(k, d: "") = meta.at(k, default: d)
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let en = m("language") == "English"
  let phd = m("degree") == "Doctor"
  let en-degree = if has(m("degree_en")) { m("degree_en") } else if phd { "Doctor of Philosophy" } else { "Master of Science" }
  let ko-degree = if has(m("degree_ko")) { m("degree_ko") } else if phd { "박사" } else { "석사" }
  let tr(ko, eng) = if en { eng } else { ko }
  let named = not meta.is_blind
  let author = if named { meta.authors.map(a => a.name).first(default: "") } else { "" }
  let title = meta.title
  let kt = if en { m("title_ko") } else { title }
  let date = m("degree_date")
  let dept = m("department")
  let advisors = if named { m("advisor") } else { "" }
  let coadvisor = if named { m("coadvisor") } else { "" }
  let members = if named { m("committee").split("\n").filter(x => has(x)) } else { () }
  let a4 = m("paper_size") == "A4 editing"
  let paper = if a4 { (paper: "a4") } else { (width: 190mm, height: 260mm) }
  // The A4 editing guide fixes 52/35/38/38 mm and a 15 mm footer.
  // Centered trimming to the 190x260 bound leaf retains the text frame.
  let margins = if a4 { (top: 52mm, bottom: 50mm, left: 38mm, right: 38mm) } else { (top: 33.5mm, bottom: 31.5mm, left: 28mm, right: 28mm) }
  let active = ("abstract", "abstract-ko", "abstract-en", "body", "bibliography", "bib_manual", "appendix", "acknowledgements").any(k => has(s(k)))
  let next() = pagebreak(weak: true)
  let ko(x) = oni-passage("ko", x)
  let eng(x) = text(font: latin-serif, lang: "en", x)
  let school = tr([국립부경대학교 대학원], [The Graduate School \ Pukyong National University])
  set document(title: title, author: if has(author) { (author,) } else { () }, keywords: meta.keywords_list)
  set text(font: if en { latin-serif } else { zh-serif }, size: 11pt, lang: tr("ko", "en"), top-edge: .85em, bottom-edge: -.15em)
  set par(leading: 6.6pt, spacing: 6.6pt, first-line-indent: (amount: 1em, all: true), justify: true)
  set page(..paper, margin: margins, numbering: none, header: none, footer: none)
  let c(x, z: 14pt) = if has(x) { block(width: 100%, align(center, text(size: z, x))) }
  let cp(b, color: black, bg: white) = page(..paper,
    margin: (top: if a4 { 58.5mm } else { 40mm }, bottom: if a4 { 58.5mm } else { 40mm }, left: margins.left, right: margins.right),
    numbering: none, header: none, footer: none, fill: bg, {
      set text(fill: color)
      set par(first-line-indent: 0pt, justify: false, leading: 4pt, spacing: 0pt)
      b
    })
  let hard = m("edition") == "Print binding"
  cp({
    c(tr([#ko-degree 학위논문], [Thesis for the Degree of #en-degree]))
    v(15mm)
    c(title, z: 22pt)
    v(1fr)
    if en {
      if has(author) { c([by]); c(author) }
      c(dept)
      v(7mm)
      c(school)
      c(date, z: 12pt)
    } else {
      c(date, z: 12pt)
      v(10mm)
      c(school)
      v(10mm)
      c(dept)
      v(10mm)
      c(author)
    }
  }, color: if hard and phd { rgb("#d9bd62") } else { black },
     bg: if hard and phd { black } else if hard { rgb("#d6d6d6") } else { white })
  if active {
    cp({
      if not en { c([#ko-degree 학위논문]); v(15mm) }
      c(title, z: 22pt)
      if en and has(kt) { v(4mm); c(ko(kt), z: 14pt) }
      v(15mm)
      if has(advisors) { c(tr([지도교수 #advisors], [Advisor: #advisors]), z: tr(14pt, 12pt)) }
      if has(coadvisor) { c(tr([공동지도교수 #coadvisor], [Co-advisor: #coadvisor]), z: 12pt) }
      v(1fr)
      if en {
        if has(author) { c([by]); c(author) }
        v(10mm)
        c([A thesis submitted in partial fulfillment of the requirements for the degree of #en-degree], z: 12pt)
        if has(dept) { c(dept, z: 12pt) }
        c(school, z: 12pt)
        c(date, z: 12pt)
      } else {
        c([이 논문을 #ko-degree 학위논문으로 제출함.])
        c(date)
        v(10mm)
        c(school)
        c(dept)
        c(author)
      }
    })
    if named and (has(author) or members.len() > 0) {
      cp({
        if en {
          c(title)
          v(24mm)
          c(if phd { [A dissertation] } else { [A thesis] })
          c([by])
          c(author)
          v(12mm)
          c([Approved by:])
          let sign(i) = block(width: 100%, {
            v(12pt)
            line(length: 100%, stroke: .5pt)
            align(center, text(size: 10pt, {
              members.at(i, default: "")
              linebreak()
              if i == 0 { [(Chairman)] } else { [(Member)] }
            }))
          })
          align(center, block(width: 55%, sign(0)))
          for i in range(1, if phd { 5 } else { 3 }, step: 2) {
            v(5mm)
            grid(columns: (1fr, 1fr), column-gutter: 7mm, align: center, sign(i), sign(i + 1))
          }
          v(1fr)
          c(m("approval_date", d: date), z: 12pt)
        } else {
          c(ko([#author 의 #ko-degree 학위논문을 인준함.]), z: 22pt)
          v(15mm)
          c(m("approval_date", d: date), z: 12pt)
          v(8mm)
          for i in range(if phd { 5 } else { 3 }) {
            grid(columns: (auto, 1fr, auto), column-gutter: 5pt, align: left + horizon,
              if i == 0 { [위원장] } else { [위원] },
              members.at(i, default: ""),
              [(인)],
            )
            v(12mm)
          }
        }
      })
    }
    set page(..paper, margin: margins, numbering: "i", footer: context align(center, counter(page).display("i")), footer-descent: if a4 { 22mm } else { 15mm })
    counter(page).update(1)
    set heading(numbering: if m("heading_style") == "I.1" { "I.1.1." } else { "1.1.1." })
    show heading: set text(size: 11pt, weight: "bold")
    show heading: set par(first-line-indent: 0pt, justify: false)
    show heading: set block(width: 100%, above: 12pt, below: 9pt, sticky: true)
    show heading.where(level: 1): set text(size: 16.5pt)
    show heading.where(level: 2): set text(size: 13pt)
    show footnote.entry: set text(size: 10pt)
    show footnote.entry: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
    show quote.where(block: true): set text(size: 10pt)
    set figure(numbering: "1", gap: 6pt)
    set figure.caption(separator: [. ])
    let capfont = if en { latin-sans } else { zh-sans }
    show figure.caption: set text(font: capfont, size: 11pt)
    show figure.caption: set block(width: 100%, sticky: true)
    show figure.caption: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show figure.where(kind: table): set align(left)
    show figure.where(kind: image): set align(center)
    show table.cell: set text(size: 10pt)
    show table.cell: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
    set math.equation(numbering: "(1)")
    let part(t, b) = if has(b) { next(); heading(numbering: none, t); b }
    let body-anchor = <pknu-body-start>
    if has(s("body")) or has(s("appendix")) {
      {
        show heading: set text(size: 15pt)
        show heading: set align(center)
        heading(numbering: none, outlined: false, tr([목 차], [Table of Contents]))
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
    for (k, t) in ((table, tr([표목차], [List of Tables])), (image, tr([그림목차], [List of Figures]))) {
      context if query(figure.where(kind: k)).len() > 0 {
        next()
        heading(numbering: none, t)
        set par(first-line-indent: 0pt, leading: 3pt, spacing: 5pt)
        outline(title: none, target: figure.where(kind: k))
      }
    }
    let native-abstract = if en { s("abstract-en") } else { s("abstract-ko") }
    let primary = if has(s("abstract")) { s("abstract") + if has(native-abstract) { parbreak() + native-abstract } else { [] } } else { native-abstract }
    let secondary = if en { s("abstract-ko") } else { s("abstract-en") }
    let abs(t, ttl, a, keys: false) = if has(a) {
      next()
      {
        set text(size: 10pt)
        set par(first-line-indent: 0pt, leading: 4pt, spacing: 7pt)
        c(ttl, z: 10pt)
        v(10mm)
        c(author, z: 10pt)
        c([#school#if has(dept) { [ #dept] }], z: 10pt)
        v(5mm)
        heading(numbering: none, t)
        a
        if keys and meta.keywords_list.len() > 0 { v(6pt); [#tr([주제어:], [Keywords:]) #meta.keywords_list.join(", ")] }
      }
    }
    abs(tr([요 약], [Summary]), title, primary, keys: true)
    if has(secondary) { abs(tr([ABSTRACT], [국문 초록]), if en { kt } else { m("title_en") }, if en { ko(secondary) } else { eng(secondary) }) }
    if has(s("body")) or has(s("bibliography")) or has(s("bib_manual")) or has(s("appendix")) or (named and has(s("acknowledgements"))) {
      next()
      set page(..paper, margin: margins, numbering: "1", footer: context align(center, counter(page).display("1")), footer-descent: if a4 { 22mm } else { 15mm })
      counter(page).update(1)
      [#metadata(none)<pknu-body-start>]
      s("body")
      if has(s("bibliography")) or has(s("bib_manual")) {
        next()
        heading(numbering: none, tr([참고문헌], [References]))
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
      if named { part(tr([감사의 글], [Acknowledgements]), s("acknowledgements")) }
    }
  }
}
