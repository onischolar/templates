#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let g(k, d: "") = meta.at(k, default: d)
  let s(k) = slots.at(k, default: [])
  let has(x) = x not in (none, "", [], [ ], ())
  let authors = if meta.is_blind { () } else { meta.authors }
  let affiliations(a) = a.at("affiliation_list", default: ()).map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let units = authors.map(affiliations).flatten().dedup()
  let sup(a) = affiliations(a).map(u => str(units.position(x => x == u) + 1)).join(",")
  let sect(k, name) = {
    if has(s(k)) {
      heading(level: 1, numbering: none, name)
      s(k)
    }
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (left:36pt,right:36pt,top:56pt,bottom:56pt), columns:2, numbering: "1", number-align:center)
  let times = g("font_option", d:"times") == "times"
  let delta = if times { .5pt } else { 0pt }
  set text(font: (if times { "Times New Roman" } else { "Cambria" },) + latin-serif, size: 9pt + delta, top-edge: 1em, bottom-edge: 0pt, lang: "en")
  set par(first-line-indent: 7pt, leading: 1.5pt, spacing: 3pt, justify: true)
  set heading(numbering: "1.1.")
  show heading: set text(size: 9pt + delta, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 8pt, below: 3pt, sticky: true)
  show heading.where(level: 2): set text(size: 9pt + delta)
  show heading.where(level: 3): set text(size: 9pt + delta, style: "italic")
  show heading.where(level: 4).or(heading.where(level: 5)).or(heading.where(level: 6)): set text(size: 9pt + delta, style: "italic", weight: "regular")

  set figure(gap: 6pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure.caption(position: top)

  show figure.caption: set text(size: 8pt + delta)
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
  show figure.caption: c => block(width: 100%, sticky: c.position == top, inset: (bottom: if c.position == top { 3pt } else { 0pt }), align(if c.kind == image {center} else {left}, c))
  set table(align: left + top, inset: (x: 3pt, y: 3pt))
  show table.cell: set text(size: 8pt + delta)
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  show math.equation.where(block: true): set block(above: 8pt, below: 8pt)
  show footnote.entry: set text(size: 9pt + delta)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  set columns(gutter: 12pt)
  let mode = g("document_part", d: "proof")
  if mode != "supplement" {
    let front = {
      set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
      align(center, text(size: 8pt, style: "italic")[CIRP Annals–Manufacturing Technology])
      line(length:100%, stroke: .5pt)
      block(width: 100%, inset: 12pt, fill: luma(225), align(center, {
        text(size: 8pt)[Contents lists available at ScienceDirect]
        v(7pt)
        text(size: 16pt)[CIRP Annals Manufacturing Technology]
        v(7pt)
        text(size: 8pt)[Journal homepage: www.elsevier.com/locate/cirp]
      }))
      line(length:100%, stroke: .5pt)
      v(14pt)
      if has(meta.title) { block(width:100%, below:14pt, text(size:14pt, meta.title)) }
      if authors.len()>0 {
        block(width: 100%, below:6pt, text(size:11pt, authors.map(a => [#a.name#if has(sup(a)){super(sup(a))}]).join(", ")))
        for (j,u) in units.enumerate() { block(width:100%, text(size:7.5pt, style:"italic", [#super(str(j+1)) #u])) }
      }
      if not meta.is_blind and has(g("sponsor")) { block(width:100%, text(size:7.5pt,style:"italic",[Submitted by #g("sponsor")])) }
      if has(s("abstract")) or meta.keywords_list.len()>0 { line(length:100%,stroke:.5pt); v(4pt) }
      if has(s("abstract")) {
        show footnote: f => [(#f.body)]
        text(size:8pt,s("abstract"))
      }
      if meta.keywords_list.len()>0 { v(7pt); text(size:8pt,meta.keywords_list.join("; ")) }
      line(length:100%,stroke:.5pt)
    }
    place(top, scope:"parent", float:true, clearance: 10pt, front)
    s("body")
    if not meta.is_blind { sect("acknowledgements",[Acknowledgments]);sect("funding",[Funding]) }
    sect("ai-disclosure",[Declaration of generative AI])
    if has(s("bibliography")) {
      heading(numbering:none)[References]
      render-bib(s("bib_manual"),size:7pt + delta,leading:2pt,entry-spacing:2pt,hanging-indent:1em)
      if slots.bib_entries.len() > 0 {
        set text(size: 7pt + delta)
        oni-bib-default(entries: slots.bib_entries.map(e => e + (label: "[" + str(e.index) + "]",)), mode:"hanging", hanging-indent:1em, leading:2pt,entry-spacing:2pt)
      }
    }
  }
  if mode == "main" and (has(s("appendix")) or has(s("supplementary"))) {
    block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Supplementary material: Not included in this submission — export Document output → Online appendix.]))
  }
  if mode=="supplement" or (mode=="proof" and (has(s("appendix")) or has(s("supplementary")))) {
    if mode=="proof" {pagebreak(weak:true)}
    set page(columns:1)
    heading(numbering:none)[Supplementary material]
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      s("appendix")
    }
    s("supplementary")
    if mode=="supplement" and (has(s("appendix")) or has(s("supplementary"))) {
      if has(s("bibliography")) {
        heading(numbering:none)[References]
        render-bib(s("bib_manual"),size:7pt + delta,leading:2pt,entry-spacing:2pt,hanging-indent:1em)
        if slots.bib_entries.len() > 0 {
          set text(size: 7pt + delta)
          oni-bib-default(entries: slots.bib_entries.map(e => e + (label: "[" + str(e.index) + "]",)), mode:"hanging", hanging-indent:1em, leading:2pt,entry-spacing:2pt)
        }
      }
    }
  }
}
