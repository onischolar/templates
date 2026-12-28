#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(continued: (page, last) => if page > 0 { block([(Continued)]) }, repeat-caption: true)
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let authors = if meta.is_blind { () } else { meta.authors }
  let degrees = meta.at("author_degrees", default: "").split(";")
  let orgs = authors.map(a => a.affiliation_list).flatten().filter(u => has(u.name)).dedup(key: u => u.name)
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: none)
  set text(font: ("Times New Roman",) + latin-serif, lang: meta.lang_code, size: 10pt, top-edge: 0.85em, bottom-edge: 0.15em)
  set par(leading: 3pt, spacing: 3pt, justify: true, first-line-indent: 0pt)
  set heading(numbering: none)
  show heading: set text(size: 10pt, weight: "bold")
  show heading: set par(justify: false, first-line-indent: 0pt)
  show heading: set block(above: 12pt, below: 1.5pt, sticky: true)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(weight: "regular", style: "italic")
  show heading.where(level: 4): set text(weight: "regular")
  set math.equation(numbering: "(1)")
  set figure(gap: 5pt)
  set figure.caption(separator: [. ])
  show figure: set block(above: 8pt, below: 8pt)
  show figure.caption: set text(size: 10pt)
  show figure.caption: set par(justify: false, leading: 2pt)
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.caption: it => context {
    block(width: 100%, sticky: it.position == top, align(left, {
      if it.numbering != none { strong[#it.supplement #it.counter.display(it.numbering). ] }
      it.body
    }))
  }
  show figure.caption.where(position: top): set block(sticky: true, below: 4pt)
  show table: set text(size: 10pt)
  show table.header: strong
  show table.cell: set par(first-line-indent: 0pt, justify: false, leading: 2pt)
  set table(stroke: 0.5pt, inset: (x: 3pt, y: 3pt), align: left + top)
  show footnote.entry: set text(size: 8pt)
  show footnote.entry: set par(leading: 2pt, first-line-indent: 0pt)
  if has(meta.title) {
    block(width: 100%, below: 2pt, align(center, text(size: 14pt, weight: "bold", meta.title)))
  }
  if authors.len() > 0 {
    block(width: 100%, below: 3pt, align(center, text(size: 12pt, weight: "bold", {
      set par(justify: false, leading: 2pt)
      authors.enumerate().map(((i, a)) => {
        let creds = degrees.at(i, default: "")
        let marks = a.affiliation_list.filter(u => has(u.name)).map(u => str(orgs.position(z => z.name == u.name) + 1)).join(",")
        [#a.name#if has(creds) { [, #creds] }#if has(marks) { super(marks) }]
      }).join([, ])
    })))
  }
  if orgs.len() > 0 {
    block(width: 100%, below: 8pt, align(center, text(size: 12pt, weight: "bold", {
      set par(justify: false, leading: 2pt)
      orgs.enumerate().map(((i, u)) => [#super(str(i + 1))#u.name]).join([; ])
    })))
  }
  if has(s("abstract")) {
    heading(numbering: none, outlined: false)[Abstract]
    emph(s("abstract"))
  }
  let sections = (("introduction", [Introduction]), ("methods", [Methods]), ("results", [Results]), ("body", none), ("discussion", [Discussion]), ("conclusion", [Conclusion]))
  for (key, title) in sections {
    if has(s(key)) {
      if title != none {
        heading(numbering: none, title)
      }
      s(key)
    }
  }
  if not meta.is_blind and has(s("acknowledgements")) {
    heading(numbering: none, outlined: false)[Acknowledgements]
    s("acknowledgements")
  }
  if has(s("bibliography")) {
    align(center, heading(numbering: none, outlined: false)[References])
    render-bib(s("bibliography"), size: 10pt, leading: 3pt, entry-spacing: 3pt, hanging-indent: 18pt)
  }
  if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: [Appendix])
    s("appendix")
  }
}
