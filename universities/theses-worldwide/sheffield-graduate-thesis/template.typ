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
  let lead = if m("line_spacing", d: "1.5") == "2" { 15.6pt } else if m("line_spacing") == "1" { 1.8pt } else { 8.7pt }
  set document(title: m("title"), author: names)
  set text(font: ("Source Sans Pro",) + latin-sans, size: 12pt, fill: black, lang: "en", region: "GB", top-edge: 1em, bottom-edge: 0pt)
  set page(paper: "a4", margin: (left: 25mm, right: 25mm, top: 25mm, bottom: 25mm), numbering: "1", number-align: center + bottom)
  set par(justify: false, leading: lead, spacing: lead)
  let fresh() = pagebreak(weak: true)
  align(center, {
    set par(leading: 3pt, spacing: 3pt)
    if m("cover_logo", d: "yes") == "yes" and has(s("cover-logo")) {
      show image: set image(width: 80mm, alt: "University of Sheffield")
      show figure.where(kind: image): set figure(numbering: none, outlined: false)
      show figure.where(kind: image): it => it.body
      s("cover-logo")
    } else {
      text(size: 18pt, weight: "bold", [University of Sheffield])
    }
    v(1fr)
    if has(m("title")) { block(width: 100%, text(size: 14pt, weight: "bold", m("title"))) }
    if has(m("volume")) { [Volume #m("volume")] }
    v(1fr)
    if names.len() > 0 { text(size: 14pt, weight: "bold", names.join(", ")) }
    v(1fr)
    if has(degree) { block(width: 100%, [A thesis submitted in partial fulfilment of the requirements for the degree of#linebreak()#degree]) }
    v(1fr)
    [The University of Sheffield]
    parbreak()
    if has(m("faculty")) { m("faculty"); parbreak() }
    if has(m("school")) { m("school") }
    v(1fr)
    if has(m("submission_date")) { m("submission_date") }
  })
  fresh()
  counter(figure.where(kind: image)).update(0)
  let front-title(x, listed: true) = {
    set heading(numbering: none, outlined: listed)
    show heading: it => block(width: 100%, sticky: true, above: 0pt, below: lead, align(center, text(size: 14pt, weight: "bold", it.body)))
    heading(x)
  }
  let front(x, body) = if has(body) {
    fresh()
    front-title(x)
    body
  }
  if named { front([Acknowledgements], s("acknowledgements")) }
  front([Abstract], s("abstract"))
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
  front([List of Illustrations], s("illustrations"))
  front([List of Accompanying Material], s("accompanying_material"))
  front([Preface], s("preface"))
  if named and (m("genai_use", d: "unset") != "unset" or m("integrity", d: "unset") == "confirm" or has(s("declaration")) or has(s("publications")) or has(s("genai_details"))) {
    fresh()
    front-title([Declaration])
    if m("genai_use") == "none" {
      block(sticky: true, above: lead, below: lead, [*GenAI self-declaration*])
      [I declare that no part of this thesis has been produced by GenAI. This is my own work, and all references are cited accordingly.]
    } else if m("genai_use") == "used" and has(m("genai_purposes")) {
      block(sticky: true, above: lead, below: lead, [*GenAI self-declaration*])
      [I acknowledge the use of GenAI software to #m("genai_purposes"). I declare that my use of GenAI software is consistent with the research degree award criteria outlined in the Code of Practice for Research Degree Programmes. This thesis is a genuine account of the research I have undertaken, and the content can still be considered my own, with all references cited accordingly.]
    }
    if has(s("genai_details")) {
      parbreak()
      s("genai_details")
    }
    if m("integrity") == "confirm" {
      parbreak()
      block(sticky: true, above: lead, below: lead, [*Academic Integrity statement*])
      [I, the author, confirm that the Thesis is my own work. I am aware of the University’s #link("https://www.sheffield.ac.uk/study-skills/assessment/academic-integrity/academic-integrity")[Guidance on Academic Integrity]. This work has not previously been presented for an award at this, or any other, university.]
    }
    if has(s("publications")) {
      parbreak()
      block(sticky: true, above: lead, below: lead, [*Publications arising from the thesis*])
      s("publications")
    }
    if has(s("declaration")) { parbreak(); s("declaration") }
  }
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) or has(s("index")) or has(s("abbreviations")) {
    fresh()
    counter(heading).update(0)
    set par(spacing:lead+6pt)
    set heading(numbering: "1.1")
    show heading: set block(sticky: true, above: lead+12pt, below: lead)
    show heading.where(level: 1): it => {
      fresh()
      block(width: 100%, sticky: true, above: 0pt, below: lead, text(size: 14pt, weight: "bold", it))
    }
    show heading.where(level: 2): set text(size: 12pt, weight: "bold")
    show heading.where(level: 3): set text(size: 12pt, weight: "bold", style: "italic")
    show heading.where(level: 4): set text(size: 12pt, weight: "bold")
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
    show quote.where(block: true): set par(leading: 0pt)
    if has(s("body")) { s("body") }
    if has(s("appendix")) {
      {
        counter(heading).update(0)
        set heading(numbering: (..ns) => if ns.pos().len() == 1 { "Appendix " + numbering("A", ns.pos().first()) } else { numbering("A.1", ..ns.pos()) })
        show heading.where(level: 1): set heading(supplement: [Appendix])
        s("appendix")
      }
    }
    if has(s("abbreviations")) {
      heading(numbering: none, [Abbreviations and/or Glossary])
      s("abbreviations")
    }
    if has(s("bibliography")) {
      heading(numbering: none, [Bibliography])
      render-bib(s("bibliography"), size: 12pt, leading: lead, entry-spacing: lead, hanging-indent: .5in)
    }
    if has(s("index")) {
      heading(numbering: none, [Index])
      s("index")
    }
  }
}
