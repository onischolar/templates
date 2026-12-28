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
  let lead = if m("line_spacing", d: "1.5") == "2" { 15.6pt } else { 8.7pt }
  set document(title: m("title"), author: names)
  set text(font: latin-serif, size: 12pt, fill: black, lang: "en", region: "GB", top-edge: 1em, bottom-edge: 0pt)
  set page(paper: "a4", margin: (left: 40mm, right: 20mm, top: 20mm, bottom: 20mm), numbering: "1", number-align: center + bottom)
  set par(justify: false, leading: lead, spacing: lead)
  let fresh() = pagebreak(weak: true)
  align(center, {
    set par(leading: 6pt, spacing: 6pt)
    v(1fr)
    if has(m("title")) { block(width: 100%, text(size: 20pt, weight: "bold", m("title"))) }
    v(1fr)
    if names.len() > 0 { text(size: 16pt, names.join(", ")) }
    v(1fr)
    if has(degree) { block(width: 100%, text(size: 14pt, [Submitted in partial fulfilment of the requirements of the Degree of #degree])) }
    parbreak()
    if has(m("school")) { m("school"); parbreak() }
    [Queen Mary University of London]
    parbreak()
    if has(m("submission_date")) { m("submission_date") }
    v(1fr)
    if named and has(m("funding_acknowledgement")) { block(width: 100%, m("funding_acknowledgement")) }
    v(1fr)
  })
  fresh()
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
  if named and (has(s("body")) or has(s("abstract")) or m("certification") == "confirm" or has(s("collaboration_publications"))) {
    fresh()
    front-title([Statement of Originality])
    if m("certification") == "confirm" {
      if has(m("genai_programmes")) {
        [I acknowledge the ethical use of Generative Artificial Intelligence to support my editing, proofreading and/or reference list generation in this thesis. I confirm that I have kept and can provide (if requested) detailed records of my input into Generative Artificial Intelligence tools, the outputs I received, and how I used these outputs. I used the following GenAI programme(s): #m("genai_programmes").]
        parbreak()
      }
      [I accept that Queen Mary University of London has the right to use plagiarism detection software to check the electronic version of the thesis.]
      parbreak()
      [I confirm that this thesis has not been previously submitted for the award of a degree by this or any other university.]
      parbreak()
    }
    [The copyright of this thesis rests with the author and no quotation from it, or information derived from it may be published without the prior written consent of the author.]
    if m("certification") == "confirm" {
      if has(m("signature_name")) { parbreak(); [*Signature:* #m("signature_name")] }
      if has(m("declaration_date")) { parbreak(); [*Date:* #m("declaration_date")] }
    }
    if has(s("collaboration_publications")) {
      parbreak()
      block(sticky: true, below: lead, [*Details of collaboration and publications:*])
      s("collaboration_publications")
    }
  }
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
      outline(title: none, target: figure.where(kind: kind), indent: 0pt)
    }
  }
  front([List of Illustrative Material], s("illustrative_material"))
  if named { front([Acknowledgements], s("acknowledgements")) }
  front([List of Abbreviations], s("abbreviations"))
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) {
    fresh()
    counter(heading).update(0)
    set heading(numbering: "1.1")
    set par(spacing: lead + (lead + 12pt) / 2)
    show heading: set block(sticky: true, above: lead + ((lead + 12pt) / 2), below: lead)
    show heading.where(level: 1): it => {
      fresh()
      block(width: 100%, sticky: true, above: 0pt, below: lead, text(size: 16pt, weight: "bold", it))
    }
    show heading.where(level: 2): set text(size: 14pt, weight: "bold")
    show heading.where(level: 2): set block(above: lead - 2pt + ((lead + 12pt) / 2))
    show heading.where(level: 3): set text(size: 12pt, weight: "bold")
    show heading.where(level: 4): set text(size: 12pt, weight: "bold")
    set figure(gap: 6pt)
    show figure: set par(spacing: 6pt)
    show figure.caption: set text(size: 11pt)
    show figure.caption: set par(leading: 3pt, justify: false)
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show table.cell: set text(size: 11pt)
    show table.cell: set par(leading: 3pt, spacing: 3pt, justify: false)
    show footnote.entry: set text(size: 10pt)
    show footnote.entry: set par(leading: 0pt, spacing: 0pt)
    show quote.where(block: true): set par(leading: 0pt)
    if has(s("body")) { s("body") }
    if has(s("bibliography")) {
      heading(numbering: none, [Bibliography])
      render-bib(s("bibliography"), size: 12pt, leading: lead, entry-spacing: lead, hanging-indent: .5in)
    }
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering: (..ns) => if ns.pos().len() == 1 { "Appendix " + numbering("A", ns.pos().first()) } else { numbering("A.1", ..ns.pos()) })
      show heading.where(level: 1): set heading(supplement: [Appendix])
      s("appendix")
    }
  }
}
