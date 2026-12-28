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
  let degree = m("degree", d: "PhD")
  if degree == "Other" { degree = m("other_degree") }
  let lead = if m("line_spacing") == "1" { 1.8pt } else if m("line_spacing") == "2" { 15.6pt } else { 8.7pt }
  let preview = m("output_mode", d: "preview") == "preview"
  let examination = m("submission_stage", d: "archive") == "examination"
  set document(title: m("title"), author: names)
  set text(font: latin-serif, size: 12pt, lang: "en", region: "GB", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set page(paper: "a4", margin: 30mm, numbering: none)
  set par(leading: lead, spacing: lead + 3pt, justify: false, first-line-indent: 0pt)
  let fresh() = pagebreak(weak: true)
  if preview {
    align(center, {
      set par(leading: 6pt, spacing: 6pt)
      text(size: 10pt, style: "italic", [Draft title page – replace with the unedited MySaint title page])
      v(1fr)
      if has(m("title")) { block(width: 100%, text(size: 18pt, weight: "bold", m("title"))) }
      if has(m("translated_title")) { v(6pt); text(size: 14pt, m("translated_title")) }
      v(0.8fr)
      if names.len() > 0 { text(size: 14pt, names.join(", ")) }
      v(0.8fr)
      if has(degree) { [A thesis submitted for the degree of #degree] }
      parbreak()
      [University of St Andrews]
      v(0.8fr)
      if has(m("submission_date")) { m("submission_date") }
      v(1fr)
    })
    fresh()
  }
  set page(numbering: "i", number-align: right + bottom)
  if preview {
    counter(page).update(1)
  } else {
    let n = m("official_pages", d: "4")
    if n.match(regex("^[0-9]+$")) != none { counter(page).update(calc.max(1, int(n))) }
  }
  let front-title(x, listed: true) = {
    set heading(numbering: none, outlined: listed)
    show heading: it => block(width: 100%, sticky: true, above: 0pt, below: calc.max(4pt, lead), text(size: 14pt, weight: "bold", it.body))
    heading(x)
  }
  let front(x, body) = if has(body) {
    fresh()
    front-title(x)
    body
  }
  if preview and named and m("preview_declaration", d: "yes") == "yes" and has(s("declaration")) {
    front-title([Declarations (draft text only)])
    s("declaration")
  }
  if named { front([Publications], s("publications")) }
  if (named and (has(s("acknowledgements")) or has(s("funding")) or has(s("ethics")))) or has(s("data_access")) {
    fresh()
    front-title([Acknowledgements])
    let item(title, body) = if has(body) {
      block(width: 100%, sticky: true, above: calc.max(10pt, lead), below: calc.max(6pt, lead), align(center, text(weight: "bold", style: "italic", title)))
      body
    }
    if named {
      item([General acknowledgements], s("acknowledgements"))
      item([Funding], s("funding"))
    }
    item([Research Data/Digital Outputs access statement], s("data_access"))
    if named { item([Ethics statement], s("ethics")) }
  }
  front([List of Abbreviations], s("abbreviations"))
  front([Abstract], s("abstract"))
  front([Summary in English], s("english_summary"))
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
  if has(s("body")) or has(s("appendix")) or has(s("bibliography")) or has(s("supplementary_data")) or (named and has(s("ethics_letter"))) {
    fresh()
    set page(numbering: "1")
    counter(page).update(1)
    counter(heading).update(0)
    set heading(numbering: "1.1")
    show heading: set block(sticky: true, above: lead, below: lead)
    show heading.where(level: 1): it => {
      fresh()
      block(width: 100%, sticky: true, above: 0pt, below: lead, text(size: 16pt, weight: "bold", it))
    }
    show heading.where(level: 2): set text(size: 14pt, weight: "bold")
    show heading.where(level: 2): set block(above: calc.max(0pt, lead - 2pt))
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
    if has(s("bibliography")) {
      heading(numbering: none, [References])
      render-bib(s("bibliography"), size: 12pt, leading: lead, entry-spacing: lead + 3pt, hanging-indent: .5in)
    }
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering: (..ns) => if ns.pos().len() == 1 { "Appendix " + numbering("A", ns.pos().first()) } else { numbering("A.1", ..ns.pos()) })
      show heading.where(level: 1): set heading(supplement: [Appendix])
      s("appendix")
    }
    if has(s("supplementary_data")) {
      heading(numbering: none, [Supplementary Data])
      s("supplementary_data")
    }
    if not examination and named and has(s("ethics_letter")){block(width:100%,above:6pt,below:6pt,[The full ethical opinion letter belongs to the examination version. For the final Library copy, include an ethics statement in Acknowledgements and Statements instead.])}
    if examination and named and has(s("ethics_letter")) {
      heading(numbering: none, [Ethical Opinion Letter])
      s("ethics_letter")
    }
  }
}
