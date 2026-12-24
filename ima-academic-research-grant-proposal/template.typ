#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let title = meta.at("title", default: "")
  let s(k) = slots.at(k, default: [])
  let has(k) = s(k) not in ([], none)
  set document(title: title, author: ())
  let typeface = latin-serif
  set text(font: typeface, lang: "en", size: 12pt, fill: black, top-edge: 1em, bottom-edge: 0pt)
  set page(paper: "us-letter", margin: 1in, header: none, footer-descent: 20pt,
    footer: context align(right, text(font: latin-sans, size: 11pt, counter(page).display("1"))))
  set par(first-line-indent: (amount: .5in, all: true), justify: false, leading: 8.7pt, spacing: 8.7pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt)
  show heading: set block(sticky: true, above: 8.7pt, below: 8.7pt)
  show heading.where(level: 2): set text(style: "italic", weight: "regular")
  show table: set par(first-line-indent: 0pt)
  set table(align: left + top)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set block(breakable: true)
  show figure.caption.where(kind: table): it => block(width: 100%, sticky: true, align(center, it))
  show figure.where(kind: image): it => context {
    let gap = text.size + par.leading
    if it.placement == none { block(above: gap, below: gap, it) }
    else { set place(clearance: calc.max(gap.to-absolute(), place.clearance.to-absolute())); it }
  }
  let section(label, key) = if has(key) { heading(label); s(key) }
  let top-title() = if title != "" {
    block(width: 100%, sticky: true, above: 0pt, below: 20.7pt, align(center, strong(title)))
  }
  if has("abstract") {
    top-title()
    heading[Executive Summary / Abstract]
    { set par(first-line-indent: 0pt); s("abstract") }
    pagebreak(weak: true)
  }
  top-title()
  section([Research Objectives and Questions], "objectives")
  section([Research Methodology], "body")
  section([Background and Theoretical Foundation], "background")
  section([Contribution to Management Accounting], "contribution")
  section([Human Subjects Statement], "human-subjects")
  if has("bibliography") and (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    heading[References]
    render-bib(s("bibliography"), size: 12pt, leading: 8.7pt, entry-spacing: 8.7pt, hanging-indent: .5in)
  }
}
