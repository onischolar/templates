#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind { (("ethics", meta.at("anonymous_ethics", default: "")),).filter(x => x.last() != "").fold(slots, (acc, pair) => acc + ((pair.first()): text(pair.last()))) } else { slots }
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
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
  let complete = meta.at("document_mode", default: "submission") == "complete-draft"
  if complete {
    block(width: 100%, inset: 5pt, stroke: 0.5pt, [*Complete draft — not the submission proof.* AAAAI does not accept graphics or tables in the abstract.])
  }
  show table: t=>if complete{t}else{pdf.artifact(block(width:100%,inset:5pt,stroke:.5pt)[*Tables are not accepted in the submitted abstract.* Select Complete draft to review the original.])}
  show figure: it => if complete or it.kind not in (image, table) { it } else { context {
    let parts = oni-parts(it)
    let caption = if parts != none { parts.title } else if it.caption != none { it.caption.body } else { none }
    block(width: 100%, inset: 5pt, stroke: 0.5pt, [
      *Not accepted — remove this figure or table before submission.* Use Export mode → Complete draft to view the original.
      #if has(caption) { parbreak(); caption }
    ])
  } }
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
    [*RATIONALE:* #if has(s("abstract-background")) { s("abstract-background") } #if has(s("abstract-objective")) { s("abstract-objective") }]
    parbreak()
  }
  if has(s("abstract-methods")) {
    [*METHODS:* #s("abstract-methods")]
    parbreak()
  }
  if has(s("abstract-results")) {
    [*RESULTS:* #s("abstract-results")]
    parbreak()
  }
  if has(s("abstract-conclusions")) {
    [*CONCLUSIONS:* #s("abstract-conclusions")]
    parbreak()
  }
  if has(s("body")) { s("body") }
  if has(s("tables")) { s("tables") }
  if has(s("figures")) { s("figures") }
  if meta.keywords_list.len() > 0 {
    block(width: 100%, above: 8pt, [*Keyword (separate selection):* #meta.keywords_list.join("; ")])
    if meta.keywords_list.len() > 1 {
      [Select one keyword from the submission portal list.]
      parbreak()
    }
  }
  if not meta.is_blind and has(s("funding")) {
    heading(numbering: none, outlined: false, [Funding disclosure (separate field)])
    s("funding")
    parbreak()
  }
  if not meta.is_blind and has(s("ai-disclosure")) {
    heading(numbering: none, outlined: false, [Generative AI disclosure (separate field)])
    s("ai-disclosure")
    parbreak()
  }
  if not meta.is_blind and has(s("conflict-of-interest")) {
    heading(numbering: none, outlined: false, [Conflict-of-interest disclosure (separate field)])
    s("conflict-of-interest")
    parbreak()
  }
  if has(s("ethics")) {
    heading(numbering: none, outlined: false, [Ethics approval])
    s("ethics")
    parbreak()
  }
  if not meta.is_blind and has(s("acknowledgements")) {
    heading(numbering: none, outlined: false, [Acknowledgments (draft review)])
    s("acknowledgements")
    parbreak()
  }
  if has(s("appendix")) {
    heading(numbering: none, outlined: false, [Draft-only additional material])
    [The conference research abstract has no separate appendix field. Review this material before submission.]
    s("appendix")
  }
  if has(s("bibliography")) or has(s("bib_manual")) {
    heading(numbering: none, outlined: false, [Draft reference list — review the submission portal before including citations.])
    if has(s("bibliography")) {
      render-bib(s("bibliography"), size: 10pt, leading: 2.5pt, entry-spacing: 4pt)
    } else { s("bib_manual") }
  }
}
