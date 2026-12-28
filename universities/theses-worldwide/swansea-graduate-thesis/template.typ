#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let filled(c) = c not in (none, "", [], [ ], ())
  let val(k, d: "") = {
    let v = meta.at(k, default: d)
    if v == none { d } else { v }
  }
  let part(k) = slots.at(k, default: none)
  let visible = not val("is_blind", d: false)
  let authors = if visible { val("authors", d: ()).map(a => a.at("name", default: "")).filter(filled) } else { () }
  let award = val("award", d: "Doctor of Philosophy")
  if award == "Other research degree" and filled(val("award_name")) { award = val("award_name") }
  let family = ("Times New Roman",) + latin-serif
  let size = 12pt
  let lead = 8.7pt
  let heading-gap = lead + 8pt
  set document(title: val("title"), author: authors)
  set page(paper: "a4", margin: (left: 40mm, right: 25mm, top: 25mm, bottom: 25mm), numbering: "1", number-align: bottom + center)
  set text(font: family, size: size, lang: "en", region: "GB", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: false, leading: lead, spacing: lead, first-line-indent: 0pt)
  let next() = pagebreak(weak: true)
  align(center, {
    set par(leading: 6pt, spacing: 6pt)
    v(1fr)
    if filled(val("title")) { text(size: 16pt, weight: "bold", val("title")); parbreak() }
    if filled(val("subtitle")) { text(size: 14pt, val("subtitle")); parbreak() }
    v(1fr)
    if authors.len() > 0 {
      text(size: 14pt, authors.join(", "))
      if filled(val("qualifications")) { linebreak(); val("qualifications") }
      parbreak()
    }
    v(0.7fr)
    [Submitted to Swansea University in fulfilment of the requirements for the Degree of #award]
    parbreak()
    if filled(val("school")) { val("school"); parbreak() }
    [Swansea University]
    parbreak()
    if filled(val("year")) { val("year"); parbreak() }
    if visible and filled(val("supervisor")) { v(16pt); [Supervised by #val("supervisor")] }
    v(1fr)
  })
  let title(c, listed: true) = {
    set heading(numbering: none, outlined: listed)
    show heading: h => block(width: 100%, sticky: true, below: heading-gap, align(center, text(size: 14pt, weight: "bold", h)))
    heading(c)
  }
  let section(c, body, single: false) = if filled(body) {
    next()
    title(c)
    if single {
      set par(leading: 1.8pt, spacing: 1.8pt, first-line-indent: 0pt)
      body
    } else { body }
  }
  section([Summary], part("abstract"), single: true)
  if visible { section([Declarations and Statements], part("declaration")) }
  context if query(heading.where(outlined: true)).len() > 0 {
    next()
    title([Table of Contents], listed: false)
    set par(leading: 4pt, spacing: 4pt)
    outline(title: none, target: heading.where(outlined: true))
  }
  if visible {
    section([Acknowledgements], part("acknowledgements"))
    section([Dedication], part("dedication"))
  }
  context if query(figure.where(kind: table)).len() > 0 {
    next()
    title([List of Tables])
    set par(leading: 4pt, spacing: 4pt)
    outline(title: none, target: figure.where(kind: table))
  }
  context if query(figure.where(kind: image)).len() > 0 {
    next()
    title([List of Figures])
    set par(leading: 4pt, spacing: 4pt)
    outline(title: none, target: figure.where(kind: image))
  }
  section([Definitions and Abbreviations], part("abbreviations"))
  if filled(part("body")) or filled(part("appendix")) or filled(part("glossary")) or filled(part("bibliography")) {
    next()
    set heading(numbering: "1.1")
    show heading: set block(above: heading-gap, below: lead, sticky: true)
    show heading: set par(first-line-indent: 0pt, justify: false)
    show heading: set text(weight: "bold")
    show heading.where(level: 1): h => {
      if h.numbering != none { next() }
      block(width: 100%, below: lead, sticky: true, text(size: 14pt, weight: "bold", h))
    }
    show heading.where(level: 3): set text(style: "italic")
    show quote.where(block: true): set par(leading: 1.8pt, spacing: 1.8pt, first-line-indent: 0pt)
    show figure: set par(first-line-indent: 0pt)
    set figure(gap: 6pt)
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show figure.caption: set text(size: 11pt)
    show figure.caption: set par(leading: 2pt, spacing: 2pt, first-line-indent: 0pt)
    show table.cell: set text(size: 11pt)
    show table.cell: set par(leading: 2pt, spacing: 2pt, first-line-indent: 0pt, justify: false)
    show footnote.entry: set text(size: 10pt)
    show footnote.entry: set par(leading: 1.5pt, spacing: 1.5pt, first-line-indent: 0pt)
    let prose(c) = {
      set par(first-line-indent: (amount: 36pt, all: true))
      c
    }
    if filled(part("body")) { prose(part("body")) }
    if filled(part("appendix")) {
      next()
      counter(heading).update(0)
      set heading(numbering: "A.1", supplement: [Appendix])
      prose(part("appendix"))
    }
    section([Glossary], part("glossary"))
    if filled(part("bibliography")) {
      next()
      title([Bibliography])
      render-bib(part("bibliography"), size: size, leading: 2pt, entry-spacing: 6pt)
    }
  }
}
