#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: none)
  let g(k) = meta.at(k, default: "")
  let has(x) = x not in (none, [], "", [ ])
  let mode = meta.at("export_part", default: "main")
  let named = not meta.is_blind and mode != "abstract"
  let au = meta.authors
  set document(title: meta.title, author: if named { au.map(a => a.name) } else { () })
  set page(paper: "a4", margin: 20mm)
  set text(font: ("Times New Roman",) + latin-serif, size: 11pt, top-edge: 1em, bottom-edge: 0pt, lang: meta.lang_code)
  set par(justify: true, leading: 1.65pt, spacing: 6pt, first-line-indent: 0pt)
  set heading(numbering: none)
  show heading: set text(size: 11pt, weight: "bold")
  show heading: set block(above: 12pt, below: 6pt, sticky: true)
  show heading.where(level: 3): set text(size: 11pt, weight: "regular", style: "italic")
  show heading.where(level: 4): set text(size: 11pt, weight: "regular", style: "italic")
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 1.5pt)
  show figure: set align(left)
  show figure: set block(above: 6pt, below: 6pt)
  show table.cell: set text(size: 10pt)
  set table(align: left + top)
  show: oni-figures.with(layout: p => {
    block(width: 100%, sticky: true, {
      set text(size: 10pt)
      set par(justify: false)
      if p.number != none { [#strong(p.number). #p.title] } else { p.title }
      if p.translated != none { parbreak(); p.translated }
    })
    v(6pt)
    p.body
    if p.note != none { v(3pt); text(size: 9pt, style: "italic", p.note) }
    p.footnotes
  })
  let title() = block(width: 100%, below: 12pt, align(center, text(size: 12pt, weight: "bold", upper(meta.title))))
  let abstract-block() = {
    set text(size: 10pt)
    set par(leading: 1.5pt, spacing: 6pt)
    if meta.keywords_list.len() > 0 { [*Keywords:* #meta.keywords_list.join(", ")]; parbreak() }
    if has(g("jel_codes")) { [*JEL Code:* #g("jel_codes")]; parbreak() }
    let fields = (("abstract-purpose", "Purpose"), ("abstract-methodology", "Design/Methodology/Approach"), ("abstract-findings", "Findings"), ("abstract-implications", "Practical Implications"), ("abstract-originality", "Originality/Value"))
    if has(s("abstract")) or fields.any(p => has(s(p.first()))) {
      heading(numbering: none)[Abstract]
      let draw() = {
        set text(size: 10pt, style: "italic")
        if has(s("abstract")) { s("abstract") }
        for (k, label) in fields {
          if has(s(k)) { [#strong(label): #s(k)]; parbreak() }
        }
      }
      if mode != "complete" {
        show figure: it => [#if it.kind == table { [This table] } else { [This figure] } cannot be included in this abstract. The full content is available in Export part → Complete draft.]
        show table: it => [A table cannot be included in this abstract. See Export part → Complete draft.]
        draw()
      } else { draw() }
    }
    if has(g("paper_type")) { block(width: 100%, [*Paper type:* #g("paper_type")]) }
  }
  title()
  if named and au.len() > 0 {
    block(width: 100%, {
      set par(justify: false)
      for a in au {
        strong(a.name)
        if has(a.at("affiliation", default: "")) { [ — #a.affiliation] }
        if has(a.at("email", default: "")) { [ — #a.email] }
        if has(a.at("orcid", default: "")) { [ — ORCID: #a.orcid] }
        parbreak()
      }
    })
  }
  if named and has(s("author-note")) { s("author-note") }
  abstract-block()
  if mode != "abstract" {
    if has(s("introduction")) { heading(level: 1)[Introduction:]; s("introduction") }
    s("body")
    if has(s("conclusion")) { heading(level: 1)[Conclusions, Proposals, Recommendations:]; s("conclusion") }
    if named and has(s("funding")) { heading(numbering: none)[Funding Statement]; s("funding") }
    if named and has(s("acknowledgements")) { heading(numbering: none)[Acknowledgements]; s("acknowledgements") }
    if named or g("conflict_status") == "none" {
      heading(numbering: none)[Conflicts of Interest]
      if named and has(s("competing-interests")) { s("competing-interests") }
      else if g("conflict_status") == "none" { [The authors declare no conflicts of interest.] }
    }
    for (k, title) in (("data-availability", "Data Availability"), ("ai-declaration", "Generative AI Declaration")) {
      if has(s(k)) { heading(numbering: none, title); s(k) }
    }
    if has(s("bibliography")) {
      heading(numbering: none)[References:]
      render-bib(s("bibliography"), size: 11pt, leading: 1.65pt, entry-spacing: 6pt)
    }
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering: (..ns) => [Appendix #numbering("A.1", ..ns.pos())])
      s("appendix")
    }
  }
}
