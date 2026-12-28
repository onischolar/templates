#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let authors = if meta.is_blind { () } else { meta.authors }
  let orgs = authors.map(a => a.affiliation_list).flatten().filter(u => has(u.name)).dedup(key: u => u.name)
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25mm, numbering: none)
  set text(font: latin-serif, lang: "en", region: "GB", size: 11pt, top-edge: 0.85em, bottom-edge: 0.15em)
  set par(leading: 3.5pt, spacing: 6pt, justify: false, first-line-indent: 0pt)
  set heading(numbering: none)
  show heading: set text(size: 11pt, weight: "bold")
  show heading: set block(above: 9pt, below: 4pt, sticky: true)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(style: "italic", weight: "regular")
  set figure(gap: 5pt)
  show figure: set block(above: 8pt, below: 8pt)
  show figure.caption: set text(size: 10pt)
  show figure.caption: set par(justify: false, leading: 2pt)
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.caption.where(position: top): set block(sticky: true, below: 4pt)
  show table: set text(size: 10pt)
  show table.cell: set par(first-line-indent: 0pt, justify: false, leading: 2pt)
  set table(inset: (x: 3pt, y: 3pt))
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(leading: 2pt, first-line-indent: 0pt)
  set math.equation(numbering: "(1)")
  let complete = meta.at("document_mode", default: "submission") == "complete-draft"
  show underline: it => if complete { it } else { it.body }
  if complete {
    block(width: 100%, inset: 5pt, stroke: 0.5pt, [*Complete draft — not the submission proof.* ECNP does not accept pictures or graphs and permits only one table.])
  }
  show figure: it => if complete or it.kind != image { it } else { context {
    let parts = oni-parts(it)
    let caption = if parts != none { parts.title } else if it.caption != none { it.caption.body } else { none }
    block(width: 100%, inset: 5pt, stroke: 0.5pt, [
      *Not accepted — remove this picture or graph before submission.* Use Export mode → Complete draft to view the original.
      #if has(caption) { parbreak(); caption }
    ])
  } }
  context {
    if query(figure.where(kind: table)).len() > 1 {
      block(width: 100%, inset: 5pt, stroke: 0.5pt, [*Draft only — ECNP permits one table.*])
    }
  }
  let formatted = str(meta.at("author_initials", default: "")).split(";")
  if has(meta.title) {
    block(width: 100%, below: 6pt, text(size: 14pt, weight: "regular", meta.title))
  }
  if authors.len() > 0 {
    block(width: 100%, below: 3pt, {
      authors.enumerate().map(((i, a)) => {
        let marks = a.affiliation_list.filter(u => has(u.name)).map(u => str(orgs.position(z => z.name == u.name) + 1)).join(",")
        [#if formatted.at(i, default: "") != "" { formatted.at(i) } else { a.name }#if has(marks) { super(marks) }]
      }).join([, ])
    })
  }
  if orgs.len() > 0 {
    block(width: 100%, below: 8pt, text(size: 10pt, {
      orgs.enumerate().map(((i, u)) => [#super(str(i + 1))#u.name]).join([; ])
    }))
  }
  if has(s("abstract")) { s("abstract") }
  if has(s("abstract-background")) {
    heading(numbering: none, outlined: false, [Introduction])
    s("abstract-background")
    parbreak()
  }
  if has(s("abstract-objective")) {
    heading(numbering: none, outlined: false, [Aim])
    s("abstract-objective")
    parbreak()
  }
  if has(s("abstract-methods")) {
    heading(numbering: none, outlined: false, [Methods])
    s("abstract-methods")
    parbreak()
  }
  if has(s("abstract-results")) {
    heading(numbering: none, outlined: false, [Results])
    s("abstract-results")
    parbreak()
  }
  if has(s("abstract-conclusions")) {
    heading(numbering: none, outlined: false, [Conclusions])
    s("abstract-conclusions")
    parbreak()
  }
  if has(s("body")) { s("body") }
  if has(s("tables")) { s("tables") }
  if has(s("figures")) { s("figures") }
  if not meta.is_blind and has(s("funding")) {
    heading(numbering: none, outlined: false, [Funding acknowledgement (disclosure)])
    s("funding")
    parbreak()
  }
  if not meta.is_blind and has(s("conflict-of-interest")) {
    heading(numbering: none, outlined: false, [Potential conflicts of interest (disclosure)])
    s("conflict-of-interest")
    parbreak()
  }
  if has(s("appendix")) {
    heading(numbering: none, outlined: false, [Draft-only additional material])
    [The conference research abstract has no separate appendix field. Review this material before submission.]
    s("appendix")
  }

  if slots.at("bibliography", default: none) not in (none, [], [ ]) or slots.at("bib_manual", default: none) not in (none, [], [ ]) or slots.at("bib_entries", default: ()).len() > 0 {
    heading(numbering: none, outlined: false, [References])
    slots.at("bibliography", default: none)
    if slots.at("bib_entries", default: ()).len() > 5 { block(width: 100%, inset: 5pt, stroke: 0.5pt, [*Draft only — at most five references are accepted.*]) }
  }

}
