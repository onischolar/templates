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
  set text(font: latin-serif, lang: meta.lang_code, size: 11pt, top-edge: 0.85em, bottom-edge: 0.15em)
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

  let research = meta.at("abstract_type", default: "short") != "short"
  if authors.len() > 6 {
    block(width: 100%, inset: 5pt, stroke: 0.5pt, [*Draft author list — AMEE lists up to six authors; use the portal's et al. function for additional authors.*])
  }
  if authors.any(a => a.affiliation_list.filter(u => has(u.name)).len() > 1) {
    block(width: 100%, inset: 5pt, stroke: 0.5pt, [*Draft affiliations — the AMEE submission accepts one primary institution per author.*])
  }
  show figure: it => {
    if it.kind in (image, table) {
      block(width: 100%, inset: 5pt, stroke: 0.5pt, sticky: true, [*Draft figure/table — not a separate field in the AMEE abstract form.*])
    }
    it
  }
  if has(meta.title) {
    block(width: 100%, below: 6pt, text(size: 14pt, weight: "bold", meta.title))
  }
  if authors.len() > 0 {
    block(width: 100%, below: 3pt, {
      authors.map(a => {
        let marks = a.affiliation_list.filter(u => has(u.name)).map(u => str(orgs.position(z => z.name == u.name) + 1)).join(",")
        [#a.name#if has(marks) { super(marks) }]
      }).join([, ])
    })
  }
  if orgs.len() > 0 {
    block(width: 100%, below: 8pt, text(size: 10pt, {
      orgs.enumerate().map(((i, u)) => [#super(str(i + 1))#u.name]).join([; ])
    }))
  }
  if has(s("abstract")) { s("abstract") }
  if has(s("abstract-background")) or has(s("abstract-objective")) {
    heading(numbering: none, outlined: false, if research { [Introduction] } else { [Background] })
    if has(s("abstract-background")) { s("abstract-background") }
    if has(s("abstract-objective")) { s("abstract-objective") }
  }
  if has(s("abstract-methods")) {
    heading(numbering: none, outlined: false, if research { [Methods] } else { [Summary of Work] })
    s("abstract-methods")
  }
  if has(s("abstract-results")) {
    heading(numbering: none, outlined: false, [Summary of Results])
    s("abstract-results")
  }
  if has(s("abstract-conclusions")) {
    heading(numbering: none, outlined: false, [Discussion and Conclusion])
    s("abstract-conclusions")
  }
  if has(s("take-home-message")) {
    heading(numbering: none, outlined: false, if research { [Draft take-home message] } else { [Take-home Message(s)] })
    s("take-home-message")
    parbreak()
  }
  if has(s("body")) { s("body") }
  if has(s("tables")) { s("tables") }
  if has(s("figures")) { s("figures") }
  if not meta.is_blind and has(s("conflict-of-interest")) {
    heading(numbering: none, outlined: false, [Conflict of interest (separate field)])
    s("conflict-of-interest")
  }
  if not meta.is_blind and has(s("funding")) {
    heading(numbering: none, outlined: false, [Presentation funding disclosure (separate)])
    s("funding")
  }
  if has(s("appendix")) {
    heading(numbering: none, outlined: false, [Draft-only additional material])
    [The conference research abstract has no separate appendix field. Review this material before submission.]
    s("appendix")
  }

  if slots.at("bibliography", default: none) not in (none, [], [ ]) or slots.at("bib_manual", default: none) not in (none, [], [ ]) or slots.at("bib_entries", default: ()).len() > 0 {
    if research or meta.at("reference_export",default:"review-copy") == "review-copy" {
      if not research { block(width:100%,above:9pt,[*Complete review copy — references are not part of the short submission abstract.*]) }
      heading(numbering: none, outlined: false, [References])
      if slots.at("bibliography",default:none) not in (none,[],[ ]) {
        render-bib(slots.bibliography,size:10pt,leading:3pt,entry-spacing:3pt)
      } else {
        slots.at("bib_manual",default:none)
      }
      if research and slots.at("bib_entries", default: ()).len() > 2 {block(width: 100%, inset: 5pt, stroke: 0.5pt, [*Draft only — research paper and doctoral report abstracts permit at most two references.*])}
    } else {
    block(width: 100%, above: 9pt, inset: 5pt, stroke: 0.5pt, [*Reference note (not part of submission text).* This abstract export does not include a separate reference list. Select Complete review copy to view the full list. Follow the meeting instructions and include essential citations in the abstract text where permitted.])
    }
  }

}
