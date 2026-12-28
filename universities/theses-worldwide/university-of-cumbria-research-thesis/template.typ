#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, d: "") = meta.at(k, default: d)
  let at(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let named = not meta.is_blind
  let name = if named and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  set document(title: meta.title, author: if has(name) { (name,) } else { () })

  let roman = get("page_style") == "roman"
  set page(paper: "a4", margin: (left: 35mm, right: 25mm, top: 25mm, bottom: 25mm))
  set text(font: latin-serif, size: 12pt, lang: "en", region: "GB", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 6pt, spacing: 12pt, first-line-indent: 0pt, justify: false)

  show heading: set par(first-line-indent: 0pt)
  show heading: set block(width: 100%, above: 18pt, below: 10pt, sticky: true)
  show heading: set text(weight: "bold", size: 12pt)
  show heading.where(level: 1): set text(size: 16pt)
  show heading.where(level: 2): set text(size: 14pt)
  show heading.where(level: 3): set text(size: 12pt)
  show heading.where(level: 4): set text(size: 12pt, style: "italic")

  set figure(gap: 8pt)
  show figure: set block(above: 12pt, below: 12pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show table: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  set table(align: left + top)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)

  {
    set align(center)
    v(30pt)
    text(size: 18pt, weight: "bold", meta.title)
    v(1fr)
    if has(name) {
      name
      if has(get("qualifications")) { parbreak(); get("qualifications") }
    }
    v(1fr)
    if has(get("volume")) { get("volume"); parbreak() }
    if has(get("degree")) { [This thesis is submitted for the degree of #get("degree")]; parbreak() }
    [University of Cumbria]
    if has(get("department")) { parbreak(); get("department") }
    if has(get("date")) { parbreak(); get("date") }
    if has(get("word_count")) { parbreak(); [Word count: #get("word_count")] }
    v(1fr)
  }
  pagebreak(weak: true)
  set page(numbering: if roman { "i" } else { "1" }, footer: context align(center, counter(page).display(if roman { "i" } else { "1" })), footer-descent: 50%)
  set heading(numbering: none, outlined: true)
  let front(t, b, outlined: true) = {
    pagebreak(weak: true)
    heading(level: 1, numbering: none, outlined: outlined, t)
    b
  }
  if has(at("abstract")) {
    front([Abstract], {
      align(left, {
        if has(name) { name; parbreak() }
        strong(meta.title)
      })
      parbreak()
      at("abstract")
    })
  }
  context {
    if query(heading.where(outlined: true)).len() > 0 {
      front([Table of contents], {
        set par(leading: 5pt, spacing: 6pt)
        outline(title: none, depth: 4, indent: 12pt)
      }, outlined: false)
    }
    for (t, k) in (([List of tables], table), ([List of figures], image)) {
      if query(figure.where(kind: k)).len() > 0 {
        front(t, {
          set par(leading: 5pt, spacing: 6pt)
          outline(title: none, target: figure.where(kind: k))
        })
      }
    }
  }
  if named and has(at("acknowledgements")) { front([Acknowledgements], at("acknowledgements")) }
  if named and has(at("declaration")) { front([Author's declaration], at("declaration")) }
  pagebreak(weak: true)
  if roman { counter(page).update(1) }
  set page(numbering: "1", footer: context align(center, counter(page).display("1")))
  set heading(numbering: "1.1", outlined: true)
  show heading.where(level: 1): set heading(numbering: "1", supplement: [Chapter])
  show heading.where(level: 1): h => { pagebreak(weak: true); h }
  show heading.where(level: 4): set heading(numbering: "1.1.1.1")
  at("body")
  if has(at("abbreviations")) {
    heading(level: 1, numbering: none, [Glossary and abbreviations])
    at("abbreviations")
  }
  if has(at("bibliography")) or has(at("bib_manual")) {
    heading(level: 1, numbering: none, [References])

  if has(at("bibliography")) {
    render-bib(at("bibliography"), hanging-indent: .5in, leading: 4pt, entry-spacing: 12pt)
  } else if has(at("bib_manual")) {
    at("bib_manual")
  }
  }
  if has(at("appendix")) {
    counter(heading).update(0)
    show heading.where(level: 1): set heading(numbering: n => [Appendix #numbering("A", n)], supplement: [Appendix])
    show heading.where(level: 2): set heading(numbering: "A.1")
    show heading.where(level: 3): set heading(numbering: "A.1.1")
    show heading.where(level: 4): set heading(numbering: "A.1.1.1")
    at("appendix")
  }
}
