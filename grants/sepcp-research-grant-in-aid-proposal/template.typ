#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let title = meta.at("title", default: "")
  let part(key) = slots.at(key, default: [])
  let present(key) = part(key) not in (none, [])
  let lead = 1.65pt
  set document(title: title, author: ())
  set page(paper: "us-letter", margin: 1in, header: none, footer: none, numbering: none)
  set text(font: latin-serif, lang: "en", size: 11pt, fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: lead, spacing: lead, first-line-indent: 0pt, justify: false)
  set heading(numbering: none)
  show heading: set text(weight: "bold", size: 11pt)
  show heading: set block(above: lead + 5pt, below: lead, sticky: true)
  show heading.where(level: 3): set text(style: "italic")
  set table(align: left + top)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set block(breakable: true)
  show figure.caption.where(kind: table): it => block(sticky: true, width: 100%, align(center, it))
  show figure.where(kind: image): it => context {
    let gap = text.size + par.leading
    if it.placement == none { block(above: gap, below: gap, it) }
    else { set place(clearance: calc.max(gap.to-absolute(), place.clearance.to-absolute())); it }
  }
  let prose(c) = {
    set par(first-line-indent: (amount: 11pt, all: true))
    show heading: set par(first-line-indent: 0pt)
    show figure.caption: set par(first-line-indent: 0pt)
    show table.cell: set par(first-line-indent: 0pt)
    show footnote.entry: set par(first-line-indent: 0pt)
    c
  }
  let section(label, key) = if present(key) { heading(level: 2, label); prose(part(key)) }
  heading(level: 1, title)
  section([Abstract], "abstract")
  section([Project Purpose], "purpose")
  section([Theoretical Rationale], "rationale")
  section([Research Methodology], "body")
  section([Analytical Procedures], "analysis-plan")
  section([Relevance to SEPCP], "relevance")
  if present("bibliography") and (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    heading(level: 2)[References]
    render-bib(part("bibliography"), size: 11pt, leading: lead, entry-spacing: lead, hanging-indent: 0.25in)
  }
}
