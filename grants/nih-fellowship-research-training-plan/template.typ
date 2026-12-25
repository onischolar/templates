#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align: left)
  let has(x) = x not in (none, "", [], [ ])
  let s(k) = slots.at(k, default: none)
  let title = meta.at("title", default: "")
  let mode = meta.at("attachment", default: "draft")
  set document(title: if has(title) { title } else { "" }, author: ())
  set page(paper: "us-letter", margin: 0.5in, numbering: none)
  set text(font: ("Arial",) + latin-sans, size: 11pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 2pt, spacing: 2pt, first-line-indent: 0pt, justify: false)
  set heading(numbering: none)
  let narrative(c) = {
    set par(first-line-indent: 1.2em)
    show heading: set par(first-line-indent: 0pt)
    c
  }
  show heading: set text(size: 11pt, weight: "bold")
  show heading: set block(sticky: true, above: 13pt, below: 2pt)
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
  let sections = (
    candidate: (("overall-training-goals", [Overall Training Goals]), ("candidate-preparedness", [Candidate's Preparedness]), ("candidate-self-assessment", [Candidate Self-Assessment]), ("scientific-perspective", [Scientific Perspective])),
    timeline: (("training-activities", [Training Activities and Timeline]),),
    aims: (("specific-aims", [Specific Aims]),),
    strategy: (("scientific-foundation", [Scientific Foundation and Rationale]), ("approach", [Approach])),
    rcr: (("responsible-conduct", [Training in the Responsible Conduct of Research]),),
    sponsor: (("mentoring-plan", [A. Mentoring Approach and Candidate Mentoring Plan]), ("prior-mentoring", [B. Prior Commitment to Training and Mentoring]), ("research-training-commitment", [C. Commitment to the Candidate's Research Training Plan]), ("research-training-environment", [D. Research Training Environment]), ("candidate-potential", [E. Candidate's Potential])),
  )
  let fields = sections.at(if mode == "draft" { "strategy" } else { mode }, default: ())
  if mode != "references" {
    if mode == "sponsor" and (has(title) or has(s("body")) or fields.any(e => has(s(e.first())))) {
      heading(numbering: none, [Sponsor(s) Commitment])
    } else if has(title) {
      block(width: 100%, below: 13pt, sticky: true, text(weight: "bold", title))
    }
    if has(s("abstract")) { s("abstract"); parbreak() }
    for (key, label) in fields {
      if has(s(key)) { heading(numbering: none, label); narrative(s(key)) }
    }
    if has(s("body")) { narrative(s("body")) }
    if has(s("appendix")) { narrative(s("appendix")) }
  }
  if mode in ("draft", "references") {
    if has(s("bibliography")) {
      if mode == "draft" and (has(title) or has(s("body")) or fields.any(e => has(s(e.first()))) or has(s("abstract"))) { pagebreak(weak: true) }
      heading(numbering: none, [Bibliography and References Cited])
      render-bib(s("bibliography"), size: 11pt, leading: 2pt, entry-spacing: 2pt)
    }
  }
}
