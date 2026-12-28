#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  // Same-language abstract aliases share one section; keep both distinct texts.
  let same-abstract-key = if meta.at("lang_code", default: "en") == "en" { "abstract_en" } else { none }
  if same-abstract-key != none {
    let primary-abstract = slots.at("abstract", default: none)
    let language-abstract = slots.at(same-abstract-key, default: none)
    if language-abstract not in (none, [], [ ], "") {
      slots.insert("abstract", if primary-abstract in (none, [], [ ], "") or primary-abstract == language-abstract {
        language-abstract
      } else {
        [#primary-abstract #parbreak() #language-abstract]
      })
      slots.insert(same-abstract-key, none)
    }
  }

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
  set text(font: latin-sans, size: 12pt, fill: black, lang: "en", region: "GB", top-edge: 1em, bottom-edge: 0pt)
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: center + bottom)
  set par(justify: false, leading: lead, spacing: lead)
  let fresh() = pagebreak(weak: true)
  align(center, {
    set par(leading: 5pt, spacing: 5pt)
    v(1fr)
    if has(m("title")) { block(width: 100%, text(size: 20pt, weight: "bold", m("title"))) }
    if has(m("english_title")) { block(width: 100%, text(size: 16pt, m("english_title"))) }
    v(1fr)
    if names.len() > 0 { text(size: 16pt, names.join(", ")); parbreak() }
    if named and has(m("prior_degrees")) { m("prior_degrees") }
    v(1fr)
    if has(degree) { [A thesis submitted for the degree of #degree]; parbreak() }
    if has(m("school")) { m("school"); parbreak() }
    [Queen's University Belfast]
    parbreak()
    if has(m("submission_date")) { m("submission_date") }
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
  front([Abstract], s("abstract"))
  front([Abstract (English)], s("abstract_en"))
  if named {
    front([Declaration], s("declaration"))
    front([Dedication], s("dedication"))
    front([Acknowledgements], s("acknowledgements"))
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
      outline(title: none, target: figure.where(kind: kind), indent: 0pt)
    }
  }
  front([List of Abbreviations], s("abbreviations"))
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) {
    fresh()
    counter(heading).update(0)
    set par(spacing:lead + 12pt*0.5)
    set heading(numbering: "1.1")
    show heading: set block(sticky: true, above: lead + 12pt, below: lead)
    show heading.where(level: 1): it => {
      fresh()
      block(width: 100%, sticky: true, above: 0pt, below: lead, text(size: 16pt, weight: "bold", it))
    }
    show heading.where(level: 2): set text(size: 14pt, weight: "bold")
    show heading.where(level: 2): set block(above: lead - 2pt + 12pt)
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
    show footnote.entry: set par(leading: 2pt, spacing: 2pt)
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
