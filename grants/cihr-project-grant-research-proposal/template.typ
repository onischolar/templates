#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align: left)
  let has(x) = x not in (none, "", [], [ ])
  let s(k) = slots.at(k, default: none)
  let title = meta.at("title", default: "")
  let mode = meta.at("attachment", default: "draft")
  let lang = meta.at("lang_code", default: "en")
  let fr = lang in ("fr", "fr-CA", "fr-FR")
  set document(title: if title == none { "" } else { title }, author: ())
  set page(paper: "us-letter", margin: 2cm, numbering: "1", number-align: center + bottom)
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, lang: if fr { "fr" } else { "en" }, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 2pt, spacing: 2pt, first-line-indent: 0pt, justify: false)
  set heading(numbering: none)
  let narrative(c) = {
    set par(first-line-indent: 1.2em)
    show heading: set par(first-line-indent: 0pt)
    c
  }
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(sticky: true, above: 14pt, below: 2pt)
  show heading.where(level: 2): set text(style: "italic")
  set figure(gap: 6pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: image): set figure(supplement: if fr { [Figure] } else { [Figure] }, numbering: "1")
  show figure.where(kind: table): set figure(supplement: if fr { [Tableau] } else { [Table] }, numbering: "1")
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 2pt, justify: false)
  set math.equation(numbering: "(1)")
  if mode != "references" {
    if has(title) {
      block(width: 100%, below: 14pt, sticky: true, text(weight: "bold", title))
    }
    if has(s("abstract")) { s("abstract"); parbreak() }
    if has(s("body")) { narrative(s("body")) }
    if has(s("appendix")) { narrative(s("appendix")) }
  }
  if mode != "proposal" and has(s("bibliography")) {
    if mode == "draft" and (has(title) or has(s("body")) or has(s("abstract"))) { pagebreak(weak: true) }
    heading(numbering: none, if fr { [Références du projet] } else { [Project References] })
    render-bib(s("bibliography"), size: 12pt, leading: 2pt, entry-spacing: 2pt)
  }
}
