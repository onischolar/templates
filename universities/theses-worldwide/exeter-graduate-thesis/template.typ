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
  let choice = m("degree", d: "Doctor of Philosophy")
  let degree = if choice in ("other-thesis", "other-dissertation") { m("degree_other") } else { choice }
  let word = if choice in ("Master of Philosophy", "Master by Research", "Doctor of Education", "other-dissertation") { "dissertation" } else { "thesis" }
  let lead = if m("line_spacing", d: "1.5") == "2" { 15.6pt } else { 8.7pt }
  let kws = m("keywords")
  set document(title: m("title"), author: names)
  set text(font: ("Arial",) + latin-sans, size: 12pt, fill: black, lang: "en", region: "GB", top-edge: 1em, bottom-edge: 0pt)
  set page(paper: "a4", margin: (left: 30mm, right: 30mm, top: 20mm, bottom: 20mm), numbering: "1", number-align: right + bottom)
  set par(justify: true, first-line-indent: 0pt, leading: lead, spacing: lead)
  let fresh() = pagebreak(weak: true)
  align(center, {
    set par(justify: false)
    v(1fr)
    if has(m("title")) { block(width: 100%, text(weight: "bold", m("title"))) }
    if names.len() > 0 { [Submitted by #names.join(", ")]; linebreak() }
    if has(degree) {
      if names.len() > 0 { [to the University of Exeter as a #word for the degree of] } else { [A #word submitted to the University of Exeter for the degree of] }
      linebreak()
      degree
      if has(m("programme")) { [ in #m("programme")] }
    } else { [University of Exeter] }
    if has(m("submission_date")) { linebreak(); m("submission_date") }
    v(1fr)
    [This #word is available for Library use on the understanding that it is copyright material and that no quotation from the #word may be published without proper acknowledgement.]
    if named and m("certification") == "confirm" {
      v(lead * 2)
      [I certify that all material in this #word which is not my own work has been identified and that any material that has previously been submitted and approved for the award of a degree by this or any other University has been acknowledged.]
    }
    v(1fr)
  })
  if has(m("word_count")) { align(left, [Word count: #m("word_count")]) }
  fresh()
  let front-title(x) = {
    set heading(numbering: none, outlined: false)
    show heading: it => block(width: 100%, sticky: true, above: 0pt, below: lead, text(size: 14pt, weight: "bold", it.body))
    heading(x)
  }
  let front(x, body) = if has(body) {
    fresh()
    front-title(x)
    body
  }
  if named {
    front([Acknowledgements], s("acknowledgements"))
    front([Dedications], s("dedication"))
  }
  if has(s("abstract")) or has(kws) {
    fresh()
    front-title([Abstract])
    if has(s("abstract")) { s("abstract") }
    if has(kws) {
      v(lead)
      front-title([Keywords])
      kws
    }
  }
  context if query(heading.where(outlined: true)).len() > 0 {
    fresh()
    front-title([Table of Contents])
    outline(title: none, target: heading.where(outlined: true), indent: 1.5em)
  }
  context {
    let tables = query(figure.where(kind: table, outlined: true)).any(f => f.caption != none)
    let images = query(figure.where(kind: image, outlined: true)).any(f => f.caption != none)
    if tables or images {
      fresh()
      front-title([List of Tables, Figures & Illustrations])
      if tables {
        [*Tables*]
        outline(title: none, target: figure.where(kind: table), indent: 0pt)
      }
      if images {
        v(lead)
        [*Figures*]
        outline(title: none, target: figure.where(kind: image), indent: 0pt)
      }
    }
  }
  front([List of accompanying material], s("accompanying_material"))
  front([Definitions, Abbreviations, Glossary], s("abbreviations"))
  if m("ai_statement") in ("no", "yes") {
    fresh()
    front-title([The Use of Generative AI in the preparation of this research])
    if m("ai_statement") == "no" {
      [I have not used any AI tools in preparing this #word.]
    } else {
      [I confirm that I have used AI tool(s) responsibly in my work and that no content from generative AI has been presented as my own work. All generated content from AI has been acknowledged and referenced according to the University of Exeter guidelines.]
      parbreak()
      [The use of AI throughout my research degree has been detailed in the methodology and/or recorded in a log as an appendix at the end of the #word.]
    }
  }
  if named {
    front([Ethics Approval], s("ethics"))
    front([List of candidate publications included in thesis], s("publications"))
    front([Contribution to co-authored publications], s("contribution"))
    front([Statement of parts of the thesis submitted to qualify for the award of another degree], s("prior_degree"))
    front([Covid Impact Statement], s("covid_impact"))
  }
  if has(s("body")) or has(s("appendix")) or has(s("bibliography")) {
    fresh()
    set heading(numbering: "1.1")
    show heading: set block(sticky: true, above: lead + 12pt, below: lead)
    show heading.where(level: 1): it => {
      fresh()
      block(width: 100%, sticky: true, above: 0pt, below: lead, text(size: 14pt, weight: "bold", it))
    }
    show heading.where(level: 2): set text(size: 12pt, weight: "bold")
    show heading.where(level: 3): set text(size: 12pt, weight: "bold")
    show heading.where(level: 4): set text(size: 12pt, weight: "bold")
    set figure(gap: 6pt)
    show figure.caption: set text(size: 12pt)
    show figure.caption: set par(leading: 3pt, justify: false)
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show table.cell: set text(size: 12pt)
    show table.cell: set par(leading: 3pt, spacing: 3pt, justify: false)
    show footnote.entry: set text(size: 12pt)
    show footnote.entry: set par(leading: 0pt, spacing: 0pt)
    show quote.where(block: true): set par(leading: 0pt)
    set par(spacing: lead + 12pt*0.5)
    if has(s("body")) { s("body") }
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering: (..ns) => if ns.pos().len() == 1 { "Appendix " + numbering("A", ns.pos().first()) } else { numbering("A.1", ..ns.pos()) })
      set figure(numbering: n => [#numbering("A", counter(heading).get().first()).#n])
      set math.equation(numbering: n => [(#numbering("A", counter(heading).get().first()).#n)])
      show heading.where(level: 1): set heading(supplement: [Appendix])
      show heading.where(level: 1): it => {
        counter(figure.where(kind: table)).update(0)
        counter(figure.where(kind: image)).update(0)
        counter(math.equation).update(0)
        it
      }
      s("appendix")
    }
    if has(s("bibliography")) {
      heading(numbering: none, [References])
      render-bib(s("bibliography"), size: 12pt, leading: lead, hanging-indent: .5in)
    }
  }
}
