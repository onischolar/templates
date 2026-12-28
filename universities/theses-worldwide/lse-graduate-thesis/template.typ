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
  let short-degree = if degree == "Master of Philosophy" { "MPhil" } else { "PhD" }
  let lead = if m("line_spacing", d: "1.5") == "2" { 15.6pt } else { 8.7pt }
  set document(title: m("title"), author: names)
  set text(font: latin-sans, size: 12pt, fill: black, lang: "en", region: "GB", top-edge: 1em, bottom-edge: 0pt)
  set page(paper: "a4", margin: (left: 40mm, right: 20mm, top: 20mm, bottom: 20mm), numbering: "1", number-align: right + bottom)
  set par(justify: false, leading: lead, spacing: lead, first-line-indent: 0pt)
  let fresh() = pagebreak(weak: true)
  align(left, {
    set par(leading: 6pt, spacing: 6pt)
    v(12mm)
    block(width: 100%, text(size: 16pt, weight: "bold", [The London School of Economics and Political Science]))
    v(1fr)
    if has(m("title")) { block(width: 100%, text(size: 18pt, style: "italic", m("title"))) }
    v(1fr)
    if names.len() > 0 { text(size: 16pt, names.join(", ")) }
    v(1fr)
    block(width: 100%, {
      set text(size: 16pt)
      set par(justify: true, leading: 4pt)
      if has(m("department")) {
        [A thesis submitted to the #m("department") of the London School of Economics and Political Science for the degree of #degree]
      } else {
        [A thesis submitted to the London School of Economics and Political Science for the degree of #degree]
      }
      if has(m("submission_date")) { [, London, #m("submission_date")] }
    })
    v(1.2fr)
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
  if named and (has(s("body")) or has(s("abstract")) or m("certification") == "confirm" or has(m("word_count")) or has(s("coauthored_work")) or has(s("previous_work")) or has(s("editorial_help"))) {
    fresh()
    front-title([Declaration])
    if m("certification") == "confirm" {
      [I certify that the thesis I have presented for examination for the #short-degree degree of the London School of Economics and Political Science is solely my own work other than where I have clearly indicated that it is the work of others (in which case the extent of any work carried out jointly by me and any other person is clearly identified in it).]
      parbreak()
    }
    [The copyright of this thesis rests with the author. Quotation from it is permitted, provided that full acknowledgement is made. This thesis may not be reproduced without my prior written consent.]
    if m("certification") == "confirm" {
      parbreak()
      [I warrant that this authorisation does not, to the best of my belief, infringe the rights of any third party.]
    }
    if has(m("word_count")) {
      parbreak()
      [I declare that my thesis consists of #m("word_count") words.]
    }
    for (k, title) in (("coauthored_work", [Statement of co-authored work]), ("previous_work", [Statement of inclusion of previous work]), ("editorial_help", [Statement of use of third party for editorial help])) {
      if has(s(k)) {
        parbreak()
        block(sticky: true, above: lead, below: lead, text(size: 14pt, weight: "bold", title))
        s(k)
      }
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
  if named { front([Acknowledgements], s("acknowledgements")) }
  front([List of Abbreviations], s("abbreviations"))
  front([List of Accompanying Material], s("accompanying_material"))
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) {
    fresh()
    counter(heading).update(0)
    set par(spacing:lead + (12pt+lead)/2)
    set heading(numbering: "1.1")
    show heading:set block(sticky:true,above:lead + (12pt+lead),below:lead)
    show heading.where(level: 1): it => {
      fresh()
      block(width: 100%, sticky: true, above: 0pt, below: lead, text(size: 16pt, weight: "bold", it))
    }
    show heading.where(level: 2): set text(size: 14pt, weight: "bold")
    show heading.where(level: 2): set block(above: lead + (12pt+lead) - 2pt)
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
    show footnote.entry: set text(size: 11pt)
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
