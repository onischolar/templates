#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let complete = meta.at("document_mode", default: "Complete draft") == "Complete draft"
  let authors = if meta.is_blind { () } else { meta.authors }
  let orgs = authors.map(a => a.affiliation_list).flatten().filter(u => has(u.name)).dedup(key: u => u.name)
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 25mm, numbering: none)
  set text(font: latin-sans, lang: meta.lang_code, size: 11pt, top-edge: 0.85em, bottom-edge: 0.15em)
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
  if authors.len() > 10 {
    block(width: 100%, inset: 5pt, stroke: 0.5pt, [*Draft author list — ACR permits at most ten authors.*])
  }
  context {
    let graphics = query(figure.where(kind: image)).len()
    if graphics > 2 {
      block(width: 100%, inset: 5pt, stroke: 0.5pt, [*Draft only — ACR permits one small image and one graph. Use suitable PNG or PDF artwork at 500 dpi or higher.*])
    }
  }
  if has(meta.title) {
    block(width: 100%, below: 6pt, text(size: 14pt, weight: "regular", meta.title))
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
    heading(numbering: none, outlined: false, [Purpose])
    if has(s("abstract-background")) { s("abstract-background") }
    if has(s("abstract-objective")) { s("abstract-objective") }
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
    heading(numbering: none, outlined: false, [Conclusion])
    s("abstract-conclusions")
    parbreak()
  }
  if has(s("body")) { s("body") }
  if has(s("tables")) { s("tables") }
  if has(s("figures")) { s("figures") }
  if not meta.is_blind and has(s("conflict-of-interest")) {
    heading(numbering: none, outlined: false, [Financial disclosure (separate field)])
    s("conflict-of-interest")
    parbreak()
  }
  if not meta.is_blind and has(s("funding")) {
    heading(numbering: none, outlined: false, [Research support (separate disclosure)])
    s("funding")
    parbreak()
  }
  if has(s("appendix")) {
    heading(numbering: none, outlined: false, [Draft-only additional material])
    if complete {
      [The conference has no separate appendix field. This material is retained for drafting only.]
      s("appendix")
    } else {
      [The conference does not provide an appendix field. This appendix is not included in the submission draft. Choose Document mode → Complete draft to view or export its full contents.]
    }
  }

  if slots.at("bibliography", default: none) not in (none, [], [ ]) or slots.at("bib_manual", default: none) not in (none, [], [ ]) or slots.at("bib_entries", default: ()).len() > 0 {
    if complete {
      heading(numbering: none, outlined: false, [Draft references (not part of submission text)])
      if slots.at("bibliography",default:none) not in (none,[],[ ]) {
        render-bib(slots.bibliography,size:10pt,leading:3pt,entry-spacing:3pt)
      } else {
        slots.at("bib_manual",default:none)
      }
    } else {
      block(width: 100%, above: 9pt, inset: 5pt, stroke: 0.5pt, [*Reference note (not part of submission text).* This abstract export does not include a separate reference list. Select Complete draft to view the full reference list. Follow the meeting instructions and include essential citations in the abstract text where permitted.])
    }
  }

}
