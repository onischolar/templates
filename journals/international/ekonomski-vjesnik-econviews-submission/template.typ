#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: none)
  let g(k) = meta.at(k, default: "")
  let has(x) = x not in (none, [], "", [ ])
  let named = not meta.is_blind
  let mode = meta.at("export_part", default: "main")
  let au = meta.authors
  set document(title: meta.title, author: if named { au.map(a => a.name) } else { () })
  set page(paper: "a4", margin: 25mm)
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, lang: meta.lang_code, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: 8.7pt, spacing: 14.7pt, first-line-indent: 0pt)
  let number-heading(..ns) = if ns.pos().len() == 1 { [#numbering("1.", ..ns.pos())] } else { numbering("1.1", ..ns.pos()) }
  set heading(numbering: number-heading)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 20.7pt, below: 14.7pt, sticky: true)
  show heading.where(level: 1): set block(above: 26.7pt, below: 14.7pt, sticky: true)
  show heading.where(level: 3): set text(size: 12pt, weight: "bold")
  show heading.where(level: 4): set text(size: 12pt, weight: "bold")
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 1.5pt)
  show figure: set align(left)
  show figure: set block(above: 6pt, below: 6pt)
  set table(align: left + top)
  show table.cell: set text(size: 10pt)
  show table.cell: set par(leading: 1.5pt)
  show: oni-figures.with(layout: p => {
    block(width: 100%, sticky: true, {
      set text(size: 10pt, weight: "bold")
      set par(leading: 1.5pt, justify: false)
      if p.number != none { [#p.number #p.title] } else { p.title }
      if p.translated != none { parbreak(); p.translated }
    })
    v(6pt)
    p.body
    if p.note != none { v(3pt); text(size: 10pt, p.note) }
    p.footnotes
  })
  let title() = block(width: 100%, below: 6pt, align(center, text(size: 14pt, weight: "bold", upper(meta.title))))
  let abstracts() = {
    set par(spacing: 8.7pt)
    let parts = (("abstract-purpose", "Purpose"), ("abstract-methodology", "Methodology"), ("abstract-results", "Results"), ("abstract-conclusion", "Conclusion"))
    if has(s("abstract")) or parts.any(pair => has(s(pair.first()))) {
      heading(numbering: none)[Abstract]
      if has(s("abstract")) { s("abstract") }
      for (k, title) in parts { if has(s(k)) { [#strong(title): #s(k)]; parbreak() } }
    }
  }
  let front() = {
    if has(g("jel_codes")) { align(right, [*JEL:* #g("jel_codes")]) }
    title()
    abstracts()
    if meta.keywords_list.len() > 0 { block(width: 100%, [*Keywords:* #meta.keywords_list.join(", ")]) }
  }
  let authors() = if named and au.len() > 0 {
    heading(numbering: none)[Authors]
    set par(justify: false, leading: 3.87pt, spacing: 5pt)
    for (i, a) in au.enumerate() {
      [*Author #(i+1)#if a.at("corresponding", default: false) {text("*")}:* #a.name]
      parbreak()
      if has(a.at("affiliation", default: "")) { [*Affiliation:* #a.affiliation]; parbreak() }
      if has(a.at("email", default: "")) { [*E-mail:* #a.email]; parbreak() }
      if has(a.at("orcid", default: "")) { [*ORCID:* #a.orcid]; parbreak() }
    }
  }
  let declarations() = if named {
    heading(numbering: none)[Declarations]
    set par(justify: false, leading: 3.87pt, spacing: 6pt)
    [*Conflict of interest:* #if has(s("competing-interests")) { s("competing-interests") } else if g("conflict_status") == "none" { [The authors declare no conflict of interest.] }]
    for (k, label) in (("funding", "Funding"), ("acknowledgements", "Acknowledgements"), ("data-availability", "Data availability"), ("ethics-approval", "Ethics statement")) {
      if has(s(k)) { parbreak(); [#strong(label): #s(k)] }
    }
    parbreak()
    [*Use of generative AI:* #if has(s("ai-declaration")) { [See the AI Use Disclosure Statement (Export part → AI use disclosure statement).] } else if g("ai_status") == "none" { [No generative AI tools were used in the preparation of this manuscript.] }]
  }
  let title-page() = {
    title()
    authors()
    if named and has(s("author-note")) { s("author-note") }
    declarations()
  }
  if mode == "title" or mode == "complete" {
    title-page()
    if mode == "complete" { pagebreak(weak: true) }
  }
  if mode == "ai" {
    title()
    heading(numbering: none)[AI Use Disclosure Statement]
    if named { au.map(a => a.name).join(", "); parbreak() }
    s("ai-declaration")
  }
  if mode == "main" or mode == "complete" {
    front()
    if mode == "main" and named {
      authors()
      if has(s("author-note")) { s("author-note") }
    }
    if has(s("introduction")) { heading(level: 1)[Introduction]; s("introduction") }
    s("body")
    if has(s("conclusion")) { heading(level: 1)[Conclusion]; s("conclusion") }
    if mode == "main" and named {
      declarations()
      if has(s("ai-declaration")) { s("ai-declaration") }
    }
    if has(s("bibliography")) {
      heading(numbering: none)[References]
      render-bib(s("bibliography"), size: 12pt, leading: 3.87pt, entry-spacing: 6pt)
    }
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering: (..ns) => [Appendix #numbering("A.1", ..ns.pos())])
      s("appendix")
    }
    if mode == "complete" and named and has(s("ai-declaration")) {
      pagebreak(weak: true)
      heading(numbering: none)[AI Use Disclosure Statement]
      s("ai-declaration")
    }
  }
}
