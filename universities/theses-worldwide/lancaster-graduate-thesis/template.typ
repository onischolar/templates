#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k, d: "") = {
    let x = meta.at(k, default: d)
    if x == none { d } else { x }
  }
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let named = not m("is_blind", d: false)
  let names = if named { m("authors", d: ()).map(a => a.at("name", default: "")).filter(has) } else { () }
  let degree = m("degree", d: "Doctor of Philosophy")
  if degree == "Other" { degree = m("other_degree") }
  let roman = m("front_numbering", d: "arabic") == "roman"
  let lead = 6pt
  set document(title: m("title"), author: names)
  set text(font: latin-sans, size: 12pt, lang: "en", region: "GB", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set page(paper: "a4", margin: (left: 35mm, right: 25mm, top: 25mm, bottom: 25mm), numbering: none)
  set par(leading: lead, spacing: lead, justify: false, first-line-indent: 0pt)
  let fresh() = pagebreak(weak: true)
  align(center, {
    set par(leading: 6pt, spacing: 6pt)
    v(1fr)
    if names.len() > 0 { text(size: 14pt, names.join(", ")); parbreak() }
    if named and has(m("qualifications")) { m("qualifications") }
    v(0.6fr)
    if has(m("title")) { block(width: 100%, text(size: 18pt, weight: "bold", m("title"))) }
    if has(m("subtitle")) { text(size: 14pt, m("subtitle")); parbreak() }
    if has(m("volume_number")) and has(m("volumes")) { [Volume #m("volume_number") of #m("volumes")] }
    v(0.6fr)
    if has(degree) { [This thesis is submitted for the degree of #degree] }
    parbreak()
    [Lancaster University]
    if has(m("department")) { parbreak(); m("department") }
    v(0.6fr)
    if has(m("submission_date")) { m("submission_date") }
    if m("sponsor_logo", d: "yes") == "yes" and has(s("cover-logo")) {
      v(0.35fr)
      show image: set image(alt: "Sponsor logo")
      show figure.where(kind: image): set figure(numbering: none, outlined: false)
      show figure.where(kind: image): it => it.body
      s("cover-logo")
    }
    v(1fr)
  })
  fresh()
  counter(figure.where(kind: image)).update(0)
  set page(numbering: if roman { "i" } else { "1" }, number-align: center + bottom)
  let front-title(x, listed: true) = {
    set heading(numbering: none, outlined: listed)
    show heading: it => block(width: 100%, sticky: true, above: 0pt, below: lead, text(size: 14pt, weight: "bold", it.body))
    heading(x)
  }
  let front(x, body) = if has(body) {
    fresh()
    front-title(x)
    body
  }
  if has(s("abstract")) {
    fresh()
    if names.len() > 0 { text(weight: "bold", names.join(", ")); parbreak() }
    if has(m("title")) { text(weight: "bold", m("title")); parbreak() }
    front-title([Abstract])
    s("abstract")
  }
  context if query(heading.where(outlined: true)).len() > 0 {
    fresh()
    front-title([Table of Contents], listed: false)
    outline(title: none, target: heading.where(outlined: true), indent: 1.5em)
  }
  context for (kind, title) in ((table, [List of Tables]), (image, [List of Figures])) {
    if query(figure.where(kind: kind, outlined: true)).any(f => f.caption != none) {
      fresh()
      front-title(title)
      outline(title: none, target: figure.where(kind: kind, outlined: true), indent: 0pt)
    }
  }
  if named {
    front([Acknowledgements], s("acknowledgements"))
    if m("declaration_confirm") == "confirm" or has(s("declaration")) or has(m("word_count")) or m("word_limit", d: "unset") != "unset" {
      fresh()
      front-title([Author's Declaration])
      if m("declaration_confirm") == "confirm" {
        [I declare that this thesis is my own work and has not been submitted in substantially the same form for a higher degree elsewhere.]
      }
      if has(s("declaration")) { parbreak(); s("declaration") }
      if has(m("word_count")) { parbreak(); [Word count: #m("word_count")] }
      if m("word_limit") == "within" { parbreak(); [The thesis does not exceed the permitted maximum word count.] }
      if m("word_limit") == "approved" { parbreak(); [Formal approval to exceed the permitted maximum word count has been obtained.] }
    }
  }
  if has(s("body")) or has(s("appendix")) or has(s("bibliography")) or has(s("abbreviations")) or has(s("glossary")) {
    fresh()
    set page(numbering: "1")
    if roman { counter(page).update(1) }
    counter(heading).update(0)
    set par(spacing: lead + 6pt)
    set heading(numbering: "1.1")
    show heading: set block(sticky: true, above: lead + 12pt, below: lead)
    show heading.where(level: 1): it => {
      fresh()
      block(width: 100%, sticky: true, above: 0pt, below: lead, text(size: 16pt, weight: "bold", it))
    }
    show heading.where(level: 2): set text(size: 14pt, weight: "bold")
    show heading.where(level: 2): set block(above: lead + 12pt)
    show heading.where(level: 3): set text(size: 12pt, weight: "bold")
    show heading.where(level: 4): set text(size: 12pt, weight: "bold", style: "italic")
    set figure(gap: 6pt)
    show figure: set par(spacing: 6pt)
    show figure.caption: set text(size: 11pt)
    show figure.caption: set par(leading: 3pt, justify: false)
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show table.cell: set text(size: 11pt)
    show table.cell: set par(leading: 3pt, spacing: 3pt, justify: false)
    show footnote.entry: set text(size: 11pt)
    show footnote.entry: set par(leading: 0pt, spacing: 0pt)
    if has(s("body")) { s("body") }
    if has(s("abbreviations")) { heading(numbering: none, [List of Abbreviations]); s("abbreviations") }
    if has(s("glossary")) { heading(numbering: none, [Glossary]); s("glossary") }
    let appendices = {
      counter(heading).update(0)
      set heading(numbering: (..ns) => if ns.pos().len() == 1 { "Appendix " + numbering("A", ns.pos().first()) } else { numbering("A.1", ..ns.pos()) })
      show heading.where(level: 1): set heading(supplement: [Appendix])
      s("appendix")
    }
    if has(s("appendix")) and m("appendix_order") == "before" { appendices }
    if has(s("bibliography")) {
      heading(numbering: none, [References])
      render-bib(s("bibliography"), size: 12pt, leading: lead, entry-spacing: lead, hanging-indent: .5in)
    }
    if has(s("appendix")) and m("appendix_order", d: "after") != "before" { appendices }
  }
}
