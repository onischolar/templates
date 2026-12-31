#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let has(x) = x not in (none, "", [], [ ], ())
  let m(k, d: "") = {
    let v = meta.at(k, default: d)
    if v == none { d } else { v }
  }
  let s(k) = slots.at(k, default: none)
  let named = not m("is_blind", d: false)
  let names = if named { m("authors", d: ()).map(a => a.at("name", default: "")).filter(has) } else { () }
  let degree = m("degree", d: "Doctor of Philosophy")
  let dis = degree in ("Master of Arts by Dissertation", "Master of Science by Dissertation")
  if degree == "Professional Doctorate" and has(m("professional_degree")) { degree = m("professional_degree") }
  let font = if m("font", d: "serif") == "sans" { ("Arial",) + latin-sans } else { ("Times New Roman",) + latin-serif }
  let size = int(m("font_size", d: "12")) * 1pt
  let lead = 1.3 * size
  let pg = lead + 6pt
  set document(title: m("title"), author: names)
  set page(paper: "a4", margin: 25mm, numbering: "1", number-align: top + right, header-ascent: 48%)
  set text(font: font, size: size, lang: "en", region: "GB", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: lead, spacing: pg, justify: false, first-line-indent: 0pt)
  let fresh() = pagebreak(weak: true)
  align(center, {
    set par(leading: 8pt, spacing: 8pt)
    v(1fr)
    if has(m("title")) { block(width: 100%, text(size: 14pt, weight: "bold", m("title"))) }
    v(0.9fr)
    if names.len() > 0 { text(size: 12pt, names.join(", ")); parbreak() }
    v(0.4fr)
    if has(degree) { [A #if dis{[dissertation]}else{[thesis]} submitted for the degree of #degree]; parbreak() }
    if has(m("school")) { m("school"); parbreak() }
    [University of Essex]
    v(0.3fr)
    if has(m("submission_date")) { m("submission_date"); parbreak() }
    if has(m("resubmission_date")) { [Resubmitted: #m("resubmission_date")] }
    v(1.1fr)
  })
  let front-title(x, listed: true) = {
    set heading(numbering: none, outlined: listed)
    show heading: it => block(width: 100%, sticky: true, below: pg, align(left, text(size: 14pt, weight: "bold", it)))
    heading(x)
  }
  let front(x, content) = if has(content) {
    fresh()
    front-title(x)
    content
  }
  front([Abstract], s("abstract"))
  if named { front([Acknowledgements], s("acknowledgements")) }
  if named { front([Statement of Authorship], s("declaration")) }
  front([Declaration of AI Use], s("ai-disclosure"))
  context if query(heading.where(outlined: true)).len() > 0 {
    fresh()
    front-title([Table of Contents], listed: false)
    outline(title: none, target: heading.where(outlined: true))
  }
  context if query(figure.where(kind: table)).len() > 0 {
    fresh()
    front-title([List of Tables])
    outline(title: none, target: figure.where(kind: table))
  }
  context if query(figure.where(kind: image)).len() > 0 {
    fresh()
    front-title([List of Figures])
    outline(title: none, target: figure.where(kind: image))
  }
  front([List of Abbreviations], s("abbreviations"))
  if has(s("body")) or has(s("appendix")) or has(s("bibliography")) {
    fresh()
    set heading(numbering: "1.1")
    show heading: set block(above: pg, below: pg, sticky: true)
    show heading.where(level: 1): it => {
      if it.numbering != none { fresh() }
      block(width: 100%, sticky: true, below: pg, text(size: 14pt, weight: "bold", it))
    }
    show heading.where(level: 2): set text(weight: "bold")
    show heading.where(level: 3): set text(weight: "bold", style: "italic")
    set par(first-line-indent: (amount: 36pt, all: true))
    show heading: set par(first-line-indent: 0pt)
    show quote.where(block: true): set par(leading: 1.8pt, spacing: 1.8pt, first-line-indent: 0pt)
    show figure: set par(spacing: 6pt, first-line-indent: 0pt)
    set figure(gap: 6pt)
    show figure.caption: set text(size: 11pt)
    show figure.caption: set par(leading: 2pt, spacing: 2pt, first-line-indent: 0pt)
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show figure.where(kind: image): it => {
      let p = oni-parts(it)
      if p == none { it } else {
        if p.number != none { block(width: 100%, sticky: true, below: 4pt, align(left, text(size: 11pt, p.number))) }
        p.body
        if p.title != none { block(width: 100%, above: 5pt, align(left, text(size: 11pt, p.title))) }
        if p.translated != none { p.translated }
        if p.note != none { p.note }
        p.footnotes
      }
    }
    show table.cell: set par(leading: 2pt, spacing: 2pt, first-line-indent: 0pt, justify: false)
    show table.cell: set text(size: 11pt)
    show footnote.entry: set text(size: 10pt)
    show footnote.entry: set par(leading: 2pt, spacing: 2pt, first-line-indent: 0pt)
    if has(s("body")) { s("body") }
    if has(s("bibliography")) {
      fresh()
      front-title([References])
      render-bib(s("bibliography"), size: size, leading: lead, entry-spacing: pg)
    }
    if has(s("appendix")) {
      fresh()
      counter(heading).update(0)
      set heading(numbering: "A.1", supplement: [Appendix])
      s("appendix")
    }
  }
}
