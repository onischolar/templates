#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align: left)
  let has(x) = x not in (none, "", [], [ ])
  let s(k) = slots.at(k, default: none)
  let title = meta.at("title", default: "")
  let filled = ("abstract","vision","approach","body","bibliography","workplan","appendix").any(k => has(s(k)))
  let display-title = if has(title) { title } else if filled { [Vision and Approach] } else { none }
  set document(title: if has(display-title) { display-title } else { "" }, author: ())
  set page(paper: "a4", margin: 2cm, numbering: none)
  set text(font: ("Arial",) + latin-sans, size: 11pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 1.7pt, spacing: 2pt, first-line-indent: 0pt, justify: false)
  set heading(numbering: none)
  let narrative(c) = {
    set par(first-line-indent: 1.2em)
    show heading: set par(first-line-indent: 0pt)
    c
  }
  show heading: set text(size: 11pt, weight: "bold")
  show heading: set block(sticky: true, above: 12.7pt, below: 2pt)
  show heading.where(level: 2): set text(style: "italic")
  set figure(gap: 6pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: image): set figure(supplement: [Figure], numbering: "1")
  show figure.where(kind: table): set figure(supplement: [Table], numbering: "1")
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 2pt, justify: false)
  set math.equation(numbering: "(1)")
  if has(display-title) {
    block(width: 100%, below: 12.7pt, sticky: true, text(weight: "bold", display-title))
  }
  if has(s("abstract")) { s("abstract"); parbreak() }
  if has(s("vision")) {
    heading(numbering: none, [Vision])
    narrative(s("vision"))
  }
  if has(s("approach")) {
    heading(numbering: none, [Approach])
    narrative(s("approach"))
  }
  if has(s("body")) { narrative(s("body")) }
  if has(s("appendix")) { narrative(s("appendix")) }
  if has(s("bibliography")) {
    heading(numbering: none, [References])
    render-bib(s("bibliography"), size: 11pt, leading: 1.7pt, entry-spacing: 2pt)
  }
  if has(s("workplan")) {
    if meta.at("workplan_page", default: false) { pagebreak(weak: true) }
    heading(numbering: none, [Workplan])
    narrative(s("workplan"))
  }
}
