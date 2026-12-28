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
  let doc-type = m("document_type", d: "thesis")
  let sz = if m("body_size", d: "12") == "11" { 11pt } else { 12pt }
  let lead = if m("line_spacing", d: "1.5") == "1" { 1.8pt } else { sz*.725 }
  let para-gap = lead + 4pt
  let font = if m("font_family", d: "serif") == "sans" { latin-sans } else { latin-serif }
  let nonempty = has(s("body")) or has(s("abstract")) or has(s("bibliography")) or has(s("appendix"))
  set document(title: m("title"), author: names)
  set text(font: font, size: sz, lang: "en", region: "GB", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set page(paper: "a4", margin: 25mm, numbering: "1", number-align: center + bottom)
  set par(leading: lead, spacing: para-gap, justify: false, first-line-indent: 0pt)
  let fresh() = pagebreak(weak: true)
  align(center, {
    set par(leading: 6pt, spacing: 12pt)
    v(1fr)
    if has(m("title")) { block(width: 100%, text(weight: "bold", m("title"))) }
    if names.len() > 0 { names.join(", "); parbreak() }
    if has(degree) { [A #doc-type submitted for the degree of #degree]; parbreak() }
    [University of Bath]
    parbreak()
    if has(m("department")) { m("department"); parbreak() }
    if has(m("submission_date")) { m("submission_date") }
    v(1fr)
  })
  fresh()
  let front-title(x, listed: true) = {
    set heading(numbering: none, outlined: listed)
    show heading: it => block(width: 100%, sticky: true, above: 0pt, below: para-gap, text(size: sz + 2pt, weight: "bold", it.body))
    heading(x)
  }
  let front(x, body) = if has(body) {
    fresh()
    front-title(x)
    body
  }
  if nonempty and named {
    front-title([Copyright])
    [Attention is drawn to the fact that copyright of this thesis/portfolio rests with the author and copyright of any previously published materials included may rest with third parties. This thesis/portfolio has been supplied on condition that anyone who consults it understands that they must not copy it or use material from it except as licenced, permitted by law or with the consent of the author or other copyright owners, as applicable.]
    if m("licence", d: "unset") != "unset" {
      parbreak()
      [Licence: #m("licence")]
    }
    if has(s("copyright_restrictions")) { parbreak(); s("copyright_restrictions") }
  }
  if named {
    if m("prior_submission", d: "unset") != "unset" or has(s("previous_work")) or m("own_work", d: "unset") != "unset" or has(s("authorship")) or has(s("declaration")) {
      fresh()
      if m("prior_submission", d: "unset") != "unset" or has(s("previous_work")) {
        front-title([Declaration of any previous submission of the work])
        if m("prior_submission") == "yes" {
          [The material presented here for examination for the award of a research degree by research has been incorporated into a submission for another degree.]
        } else if m("prior_submission") == "no" {
          [The material presented here for examination for the award of a research degree by research has not been incorporated into a submission for another degree.]
        }
        if has(s("previous_work")) { parbreak(); s("previous_work") }
      }
      if m("own_work", d: "unset") != "unset" or has(s("authorship")) or has(s("declaration")) {
        v(para-gap)
        front-title([Declaration of authorship])
        if m("own_work") == "sole" {
          [I am the author of this #doc-type, and the work described therein was carried out by myself personally.]
        } else if m("own_work") == "collaborative" and has(s("authorship")) {
          [I am the author of this #doc-type, and the work described therein was carried out by myself personally, with the exceptions stated below.]
        }
        if has(s("authorship")) { parbreak(); s("authorship") }
        if has(s("declaration")) { parbreak(); s("declaration") }
      }
    }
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
  if named { front([Acknowledgments], s("acknowledgements")) }
  front([Abstract], s("abstract"))
  front([List of Abbreviations], s("abbreviations"))
  if has(s("body")) or has(s("appendix")) or has(s("bibliography")) {
    fresh()
    counter(heading).update(0)
    set heading(numbering: "1.1")
    show heading: set block(sticky: true, above: para-gap, below: para-gap)
    show heading.where(level: 1): it => {
      fresh()
      block(width: 100%, sticky: true, above: 0pt, below: lead, text(size: sz + 4pt, weight: "bold", it))
    }
    show heading.where(level: 2): set text(size: sz + 2pt, weight: "bold")
    show heading.where(level: 2): set block(above: calc.max(0pt, lead - 2pt), below: lead)
    show heading.where(level: 3): set text(size: sz, weight: "bold")
    show heading.where(level: 4): set text(size: sz, weight: "bold", style: "italic")
    set figure(gap: 7pt)
    show figure: set par(spacing: 6pt)
    show figure.caption: set text(size: sz)
    show figure.caption: set par(leading: lead, justify: false)
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show table.cell: set text(size: sz)
    show table.cell: set par(leading: 3pt, spacing: 3pt, justify: false)
    show footnote.entry: set text(size: 11pt)
    show footnote.entry: set par(leading: 0pt, spacing: 0pt)
    if has(s("body")) { s("body") }
    if has(s("bibliography")) {
      heading(numbering: none, [References])
      render-bib(s("bibliography"), size: sz, leading: lead, entry-spacing: para-gap, hanging-indent: .5in)
    }
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering: (..ns) => if ns.pos().len() == 1 { "Appendix " + numbering("A", ns.pos().first()) } else { numbering("A.1", ..ns.pos()) })
      show heading.where(level: 1): set heading(supplement: [Appendix])
      s("appendix")
    }
  }
}
