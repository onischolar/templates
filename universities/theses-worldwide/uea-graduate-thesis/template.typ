#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults.with(continued: (none, [(Continued)#v(4pt)], [(Continued)#v(4pt)]), repeat-caption: true)
  show: oni-figures
  let has(x) = x not in (none, "", [], [ ], ())
  let m(k, d: "") = {
    let v = meta.at(k, default: d)
    if v == none { d } else { v }
  }
  let s(k) = slots.at(k, default: none)
  let names = if m("is_blind", d: false) { () } else { m("authors", d: ()).map(a => a.at("name", default: "")).filter(has) }
  let degree = m("degree", d: "Doctor of Philosophy")
  if degree == "Other" { degree = m("other_degree") }
  let lead = if m("line_spacing", d: "1.5") == "2" { 15.6pt } else { 8.7pt }
  let para-gap = lead + 6pt
  set document(title: m("title"), author: names)
  set page(paper: "a4", margin: (left: 40mm, right: 25mm, top: 25mm, bottom: 25mm), numbering: none)
  set text(font: latin-sans, size: 12pt, lang: "en", region: "GB", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: lead, spacing: para-gap, justify: false, first-line-indent: 0pt)
  let fresh() = pagebreak(weak: true)
  align(center, {
    set par(leading: 6pt, spacing: 6pt)
    v(0.6fr)
    if has(m("title")) { block(width: 100%, text(size: 20pt, m("title"))) }
    if has(m("subtitle")) { text(size: 16pt, m("subtitle")); parbreak() }
    v(0.7fr)
    if names.len() > 0 { text(size: 18pt, names.join(", ")); parbreak() }
    v(0.5fr)
    if has(degree) { text(size: 14pt, [Submission for the degree of #degree]); parbreak() }
    text(size: 14pt, [University of East Anglia])
    if has(m("school")) { parbreak(); m("school") }
    if has(m("submission_date")) { parbreak(); m("submission_date") }
    if has(m("registration_number")) and not m("is_blind", d: false) { parbreak(); [University Registration Number: #m("registration_number")] }
    if has(m("word_count")) { parbreak(); [Word Count: #m("word_count")] }
    v(0.8fr)
    block(width: 100%, text(size: 11pt, style: "italic", [This copy of the thesis has been supplied on condition that anyone who consults it is understood to recognise that its copyright rests with the author and that use of any information derived there-from must be in accordance with current UK Copyright Law. In addition, any quotation or extract must include full attribution.]))
    v(0.6fr)
  })
  fresh()
  set page(numbering: "1", number-align: center + bottom)
  let front-title(x, listed: true) = {
    set heading(numbering: none, outlined: listed)
    show heading: it => block(width: 100%, sticky: true, below: para-gap, align(center, text(size: 16pt, weight: "bold", it)))
    heading(x)
  }
  let front(x, content) = if has(content) {
    fresh()
    front-title(x)
    content
  }
  front([Abstract], s("abstract"))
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
    front-title([List of Illustrations])
    outline(title: none, target: figure.where(kind: image))
  }
  front([List of Accompanying Material], s("accompanying-material"))
  front([Preface], s("preface"))
  if not m("is_blind", d: false) { front([Acknowledgements], s("acknowledgements")) }
  front([Statement of Original Contribution], s("declaration"))
  front([Statement on the Use of Artificial Intelligence], s("ai-disclosure"))
  if has(s("body")) or has(s("appendix")) or has(s("bibliography")) or has(s("glossary")) or has(s("abbreviations")) or has(s("index")) {
    fresh()
    set heading(numbering: "1.1")
    show heading: set block(above: para-gap, below: para-gap, sticky: true)
    show heading.where(level: 1): it => {
      if it.numbering != none { fresh() }
      block(width: 100%, sticky: true, above: 0pt, below: para-gap, text(size: 16pt, weight: "bold", it))
    }
    show heading.where(level: 2): set text(size: 14pt, weight: "bold")
    show heading.where(level: 3): set text(size: 12pt, weight: "bold")
    show heading.where(level: 4): set text(size: 12pt, weight: "bold", style: "italic")
    set figure(gap: 6pt)
    show figure: set par(spacing: 6pt)
    show figure.caption: set text(size: 11pt)
    show figure.caption: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show figure.caption: set block(width: 100%)
    show figure.caption: set align(left)
    show table.cell: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt, justify: false)
    show table.cell: set text(size: 11pt)
    show footnote.entry: set text(size: 10pt)
    show footnote.entry: set par(leading: 2pt, spacing: 2pt)
    if has(s("body")) { s("body") }
    if has(s("appendix")) {
      fresh()
      counter(heading).update(0)
      set heading(numbering: "A.1", supplement: [Appendix])
      s("appendix")
    }
    front([Glossary], s("glossary"))
    front([List of Abbreviations], s("abbreviations"))
    if has(s("bibliography")) {
      fresh()
      front-title([References])
      render-bib(s("bibliography"), size: 11pt, leading: 3pt, entry-spacing: 3pt)
    }
    front([Index], s("index"))
  }
}
