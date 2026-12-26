#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let value(k) = slots.at(k, default: [])
  let present(v) = v not in ([], none, "")
  let title = meta.at("title", default: "")
  let keywords = meta.at("keywords_list", default: ())
  set document(title: title, author: ())
  set page(paper: "a4", margin: 25mm, header: none, footer: context align(center, text(size: 10pt, counter(page).display("1"))))
  set text(font: latin-serif, lang: "en", size: 11pt, top-edge: 1em, bottom-edge: 0pt, fill: black)
  set par(first-line-indent: 0pt, justify: false, leading: 3pt, spacing: 3pt)
  set heading(numbering: none)
  show heading: set text(size: 11pt, weight: "bold")
  show heading: set block(above: 9pt, below: 3pt, sticky: true)
  set table(align: left + top, stroke: (_, y) => (top: if y == 0 { .9pt }, bottom: if y == 0 { .5pt }))
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set block(breakable: true)
  show figure.caption.where(kind: table): it => block(sticky: true, width: 100%, align(center, it))
  show figure.where(kind: image): it => context {
    let gap = text.size + par.leading
    if it.placement == none { set block(above: gap, below: gap);it }
    else { set place(clearance: calc.max(gap.to-absolute(), place.clearance.to-absolute())); it }
  }
  let prose(c) = {
    set par(spacing: 9pt)
    show table.cell: set par(spacing: 3pt)
    show figure.caption: set par(spacing: 3pt)
    show footnote.entry: set par(spacing: 3pt)
    c
  }
  let section(label, body, depth: 1) = if present(body) { heading(level: depth, label); prose(body) }
  if title != "" { block(above: 0pt, below: 6pt, sticky: true, text(size: 15pt, weight: "bold", title)) }
  section([1\. Abstract], value("abstract"))
  if keywords.len() > 0 { parbreak(); [#strong[Keywords:] #keywords.join("; ")] }
  section([2\. Relevance and Justification], value("relevance"))
  section([3\. State of the Art and Research Gap], value("research-gap"))
  if present(value("body")) or present(value("timeline")) {
    heading[4. Research Plan, Methods, and Timeframe]
    prose(value("body"))
    section([Milestones and Timeframe], value("timeline"), depth: 2)
  }
  section([5\. Expected Results and Follow-up], value("follow-up"))
  section([6\. Experience of the Applicants], value("team-experience"))
  section([7\. Promotion of Female and Emerging Researchers], value("researcher-development"))
  section([8\. Intended Intellectual Property Rights], value("intellectual-property"))
  section([9\. Ethical, Safety, and Regulatory Issues], value("ethics"))
  if present(value("bibliography")) and (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    heading[10. Bibliography]
    render-bib(value("bibliography"), size: 11pt, leading: 3pt, entry-spacing: 3pt, hanging-indent: 0.5in)
  }
}
