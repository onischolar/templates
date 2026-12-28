#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let p(k, default: "") = meta.at(k, default: default)
  let s(k) = slots.at(k, default: none)
  let has(v) = v not in (none, "", [], [ ])
  let named = not meta.is_blind
  let author = if named and meta.authors.len() > 0 {meta.authors.first().name} else {""}
  let mode = p("degree", default: "phd")
  let degree = if mode == "phd" {[Doctor of Philosophy]} else if mode == "mtech-research" {[Master of Technology (Research)]} else {[Master of Technology]}
  let project = mode == "mtech"
  set document(title: if has(meta.title) {meta.title} else {[Thesis]}, author: if has(author) {(author,)} else {()})
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set page(paper: "a4", margin: (left: 22.86mm, right: 16.93mm, top: 42mm, bottom: 33.5mm), numbering: none, header: none, footer: none, footer-descent: 18pt)
  set par(leading: 6pt, spacing: 6pt, first-line-indent: 12pt, justify: true)
  let cover-line(t, size: 12pt, weight: "regular", sans: false) = align(center, text(size: size, weight: weight, font: if sans {latin-sans} else {latin-serif}, t))
  {
    set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
    cover-line(meta.title, size: 20pt, weight: "bold", sans: true)
    v(1fr)
    cover-line(if project {[A PROJECT REPORT]} else {[A THESIS]}, sans: true)
    cover-line(if project {[SUBMITTED IN PARTIAL FULFILMENT OF THE REQUIREMENTS FOR]} else {[SUBMITTED FOR THE DEGREE OF]}, sans: true)
    cover-line(degree, size: 17pt, weight: "bold")
    if has(p("faculty")) {
      cover-line(if project {[IN]} else {[IN THE]}, sans: true)
      cover-line(p("faculty"), size: 17pt, weight: "bold")
    }
    v(1fr)
    cover-line([BY], sans: true)
    if has(author) {cover-line(author, size: 15pt, weight: "bold")}
    v(1fr)
    if named and p("cover_logo", default: "yes") == "yes" and has(s("cover-logo")) {
      show figure: f => f.body
      align(center, block(width: 38mm, s("cover-logo")))
    } else {box(height: 38mm)}
    v(1fr)
    if has(p("department")) {cover-line(p("department"), sans: true)}
    cover-line([Indian Institute of Science], sans: true)
    cover-line([Bangalore – 560 012 (INDIA)], sans: true)
    if has(p("month_year")) {v(8pt); cover-line(p("month_year"), sans: true)}
    v(5mm)
  }
  pagebreak()
  {
    set page(numbering: "1", footer: context align(center, text(size: 12pt, counter(page).display("1"))))
    counter(page).update(1)
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: true)
    align(center, underline(text(size: 20pt, weight: "bold", [Declaration of Originality])))
    v(12pt)
    if named {
      [I#if has(author) {[, #strong(author)]}#if has(p("student_id")) {[, with SR No. #strong(p("student_id"))]} declare that the work presented in this thesis represents my own original research at the Indian Institute of Science.]
      if has(meta.title) {align(center, strong(meta.title))}
      if has(p("department")) {parbreak(); [Department: #p("department").]}
      if has(p("years")) {parbreak(); [Research period: #p("years").]}
      parbreak()
      [I certify that:]
      list(
        [I have not manipulated research data or results.],
        [I have credited and referenced the intellectual contributions of others and have not plagiarised.],
        [I have acknowledged collaborative research and discussions.],
        [I understand that any false declaration may lead to disciplinary action.],
        [I understand that the work may be reviewed for academic misconduct.]
      )
      v(1fr)
      grid(columns: (1fr, 1fr), align: (left, right), [Date: #p("declaration_date")], [Student Signature])
      v(20pt)
      [I, as the supervisor of this work, certify that the statements above are accurate to the best of my knowledge, and that I have undertaken due diligence regarding the originality of the work.]
      v(1fr)
      grid(columns: (1fr, 1fr), align: (left, right), [Advisor Name: #linebreak() #p("advisor")], [Advisor Signature])
    }
  }
  pagebreak()
  align(center+horizon, {
    set text(size: 14pt, weight: "bold")
    if named and has(author) {[© #author]}
    if has(p("month_year")) {linebreak(); p("month_year")}
    if not named or not has(author) {[]}
    linebreak()
    [All rights reserved]
  })
  if named and has(s("dedication")) {
    pagebreak()
    align(center+horizon, { [DEDICATED TO]; v(20pt); emph(s("dedication")) })
  }
  pagebreak(weak: true)
  let running-header = context {
    let pg = here().page()
    let hs = query(heading.where(level: 1)).filter(h => h.location().page() <= pg)
    if hs.len() > 0 and hs.last().location().page() < pg {
      align(right, text(size: 12pt, weight: "bold", upper(hs.last().body)))
    }
  }
  set page(numbering: "i", header: running-header, footer: context align(center, text(size: 12pt, counter(page).display("i"))))
  counter(page).update(1)
  let chap-num(..ns) = if ns.pos().len() == 1 {[Chapter #ns.pos().first() #linebreak()]} else {numbering("1.1.1", ..ns.pos())}
  set heading(numbering: none)
  show heading: set text(weight: "bold", size: 17pt)
  show heading: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
  show heading: set block(above: 14pt, below: 6pt, sticky: true)
  show heading.where(level: 1): set text(size: 24pt)
  show heading.where(level: 1): set heading(hanging-indent: 0pt)
  show heading.where(level: 1): set block(below: 18pt)
  show heading.where(level: 3): set text(size: 14pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)): set text(size: 12pt)
  let front(h, c, listed: true) = {
    pagebreak(weak: true)
    v(24mm)
    show heading.where(level: 1): set block(below: 24pt)
    heading(numbering: none, outlined: listed, h)
    c
  }
  if named and has(s("acknowledgements")) {front([Acknowledgements], s("acknowledgements"))}
  if has(s("abstract")) {
    front([Abstract], {
      s("abstract")
      if has(meta.keywords) and p("keywords_page", default: "yes") == "no" {parbreak();[*Keywords:* #meta.keywords]}
    })
  }
  if has(meta.keywords) and p("keywords_page", default: "yes") == "yes" {front([Keywords], meta.keywords)}
  if named and has(s("publications")) {front([Publications based on this Thesis], s("publications"))}
  context {
    if query(heading.where(outlined: true)).len() > 0 {
      front([Contents], {
        set par(leading: 4pt, spacing: 7pt, first-line-indent: 0pt, justify: false)
        show outline.entry.where(level: 1): e => {
          let h = e.element
          if h.func() == heading and h.numbering == chap-num {
            let n = counter(heading).at(h.location()).first()
            link(h.location(), block(width: 100%, [#strong([#n #h.body]) #box(width: 1fr, repeat[.]) #e.page()]))
          } else {e}
        }
        outline(title: none, target: heading.where(outlined: true), depth: 3, indent: 1.3em)
      }, listed: false)
    }
  }
  context {
    if query(figure.where(kind: image)).len() > 0 {
      front([List of Figures], {
        set par(leading: 3pt, spacing: 8pt, first-line-indent: 0pt, justify: false)
        outline(title: none, target: figure.where(kind: image))
      })
    }
  }
  context {
    if query(figure.where(kind: table)).len() > 0 {
      front([List of Tables], {
        set par(leading: 3pt, spacing: 8pt, first-line-indent: 0pt, justify: false)
        outline(title: none, target: figure.where(kind: table))
      })
    }
  }
  if has(s("nomenclature")) {front([Nomenclature], s("nomenclature"))}
  if has(s("abbreviations")) {front([Abbreviations], s("abbreviations"))}
  if has(s("body")) or has(s("appendix")) or has(s("bibliography")) {
    pagebreak(weak: true)
    counter(page).update(1)
  }
  set page(numbering: "1", header: running-header, footer: context align(center, text(size: 12pt, counter(page).display("1"))))
  set figure(numbering: n => [#counter(heading).get().first().#n], gap: 7pt)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 11pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: true)
  show figure.caption: set block(width: 100%, sticky: true)
  set table(align: left+top, inset: (x: 5pt, y: 4pt))
  show table: set text(size: 11pt)
  show table: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  set math.equation(numbering: n => [(#counter(heading).get().first().#n)])
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  if has(s("body")) {
    counter(heading).update(0)
    set heading(numbering: chap-num)
    show heading.where(level: 1): h => {
      pagebreak(weak: true)
      counter(figure.where(kind: table)).update(0)
      counter(figure.where(kind: image)).update(0)
      counter(math.equation).update(0)
      v(24mm)
      h
    }
    s("body")
  }
  if has(s("appendix")) {
    pagebreak(weak: true)
    counter(heading).update(0)
    set heading(numbering: "A.1.1", supplement: [Appendix])
    set figure(numbering: n => [#numbering("A", counter(heading).get().first()).#n])
    set math.equation(numbering: n => [(#numbering("A", counter(heading).get().first()).#n)])
    show heading.where(level: 1): h => {
      pagebreak(weak: true)
      counter(figure.where(kind: table)).update(0)
      counter(figure.where(kind: image)).update(0)
      counter(math.equation).update(0)
      v(24mm)
      h
    }
    s("appendix")
  }
  if has(s("bibliography")) {
    front([Bibliography], {
      set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: true)
      render-bib(s("bibliography"))
    })
  }
}
