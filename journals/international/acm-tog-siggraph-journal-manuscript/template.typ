#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(v) = v not in (none, "", [], [ ])
  let blind = meta.at("is_blind", default: false)
  let numbered = if g("line_numbers") == "off" {false} else {blind}
  let siggraph = g("manuscript_format") == "siggraph"
  let requested = meta.at("document_part", default: "auto")
  let part = if requested == "auto" { if siggraph { "main" } else { "complete" } } else { requested }
  let authors = if blind { () } else { meta.at("authors", default: ()) }
  let serif = ("Linux Libertine O",) + latin-serif
  let sans = ("Linux Biolinum O",) + latin-sans
  set document(title: g("title"), author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: (left: 51pt, right: 51pt, top: 72pt, bottom: 52pt), columns: 2, numbering: if blind {"1"} else {none}, number-align: bottom + left, header: context {
    if counter(page).get().first() > 1 and blind and has(g("submission_id")) {
      text(font: sans, size: 8pt)[Paper #g("submission_id")]
    }
  })
  set columns(gutter: 21pt)
  set text(font: serif, size: 9pt, lang: "en", fill: black, top-edge: 0.8em, bottom-edge: -0.2em)
  set par(justify: true, first-line-indent: 9pt, leading: 2pt, spacing: if blind { 5pt } else { 2pt })
  set heading(numbering: "1.1")
  show heading: set text(font: sans, size: 10pt, weight: "regular")
  show heading: set block(above: 9pt, below: 4pt, sticky: true)
  show heading.where(level: 4): set text(size: 9pt, style: "italic")
  show heading.where(level: 5): set text(size: 9pt, style: "italic")
  show heading.where(level: 6): set text(size: 9pt, style: "italic")
  set figure(gap: 5pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure: set block(above: 7pt, below: 7pt)
  show figure.caption: set text(size: 8pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt)
  show figure.where(kind: table): set figure.caption(position: top)
  set table(align: left + top, inset: 3pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 2pt)
  set math.equation(numbering: "(1)")
  show footnote.entry: set text(size: 7pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt)
  let bibliography-section() = {
    if has(s("bibliography")) {
      heading(numbering: none)[References]
      render-bib(s("bibliography"), size: 8pt, leading: 2pt, entry-spacing: 2pt)
    }
  }
  let appendices() = {
    if has(s("appendix")) {
      set heading(numbering: "A.1", supplement: [Appendix])
      counter(heading).update(0)
      s("appendix")
    }
  }
  if part == "supplement" {
    place(top, scope: "parent", float: true, clearance: 7pt, block(width: 100%, text(font: sans, size: 17pt, [Appendices: #g("title")])))
    if blind and has(g("submission_id")) { block(width: 100%)[Paper #g("submission_id")] }
    appendices()
    if has(s("supplement")) {
      heading(numbering: none)[Supplemental material]
      s("supplement")
    }
    bibliography-section()
    return
  }
  place(top, scope: "parent", float: true, clearance: 7pt, block(width: 100%)[
    #set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
    #block(width: 100%, below: 10pt)[#text(font: sans, size: 17pt, g("title"))]
    #if blind {
      block(width: 100%)[#text(font: sans, size: 12pt)[Anonymous Author(s)]]
      if has(g("submission_id")) { [Paper #g("submission_id")] }
    } else {
      for a in authors {
        let affiliations = a.at("affiliation_list", default: ()).map(u => u.name).filter(has)
        block(width: 100%, above: 0pt, below: 2pt)[
          #text(font: sans, size: 12pt, upper(a.name))#if affiliations.len() > 0 { [, #affiliations.join("; ")] }
        ]
      }
    }
  ])
  set par.line(numbering: if numbered { n => text(size: 6pt, fill: red, str(n)) } else { none }, numbering-scope: "document", number-margin: left, number-clearance: 3pt)
  show table: set par.line(numbering: none)
  show figure: set par.line(numbering: none)
  show footnote.entry: set par.line(numbering: none)
  if has(s("abstract")) {
    block(width: 100%, below: 5pt)[#set par(first-line-indent: 0pt); #s("abstract")]
  }
  if has(g("ccs_concepts")) {
    block(width: 100%, below: 4pt)[#set par(first-line-indent: 0pt); #text(weight: "bold")[CCS Concepts:] #g("ccs_concepts")]
  }
  if meta.at("keywords_list", default: ()).len() > 0 {
    block(width: 100%, below: 5pt)[#set par(first-line-indent: 0pt); Additional Key Words and Phrases: #meta.keywords_list.join(", ")]
  }
  if not blind and has(g("author_contact")) { footnote([Authors' Contact Information: #g("author_contact")]) }
  s("body")
  if not blind and has(s("acknowledgements")) {
    heading(numbering: none)[Acknowledgments]
    s("acknowledgements")
  }
  if has(s("ai-use")) {heading(numbering:none)[AI Use Disclosure];s("ai-use")}
  if siggraph and part == "main" and (has(s("appendix")) or has(s("supplement"))) {
    block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Appendices and supplemental material are submitted separately. Select Separate appendices to export the additional material.]))
  }
  bibliography-section()
  if part == "main" and not siggraph {
    if slots.at("appendix", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Appendix not included in this main paper. Select Separate appendices to export it, or Complete draft to inspect it.]))
    }
  }
  if part == "complete" {
    appendices()
    if has(s("supplement")) {
      heading(numbering: none)[Supplemental material]
      s("supplement")
    }
  }
}
