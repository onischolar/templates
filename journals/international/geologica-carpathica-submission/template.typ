#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, [], "", [ ])
  let named = not meta.is_blind
  let au = meta.authors
  set document(title: meta.title, author: if named { au.map(a => a.name) } else { () })
  set page(paper: "a4", margin: 25mm, numbering: "1", number-align: right + bottom)
  set text(font: latin-serif, size: 12pt, lang: meta.lang_code, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: 8.7pt, spacing: 14.7pt)
  set heading(numbering: none)
  set par.line(numbering: "1", numbering-scope: "document") if meta.at("line_numbers", default: true)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 22pt, below: 14.7pt, sticky: true)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(weight: "regular", style: "italic")
  show heading.where(level: 4): h => text(weight: "regular", style: "italic", h.body)
  show heading.where(level: 5): h => text(weight: "regular", style: "italic", h.body)
  show heading.where(level: 6): h => text(weight: "regular", style: "italic", h.body)
  show figure: set block(above: 8pt, below: 8pt)
  show figure: set align(center)
  show figure.caption: set text(size: 11pt)
  set figure(gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [Fig.])
  set table(align: left + top)
  let field(label, value) = if has(value) { heading(numbering: none, label); value }
  let capture(content) = {
    show figure: f => context {
      if f.kind in (image, table) {
        let p = oni-parts(f)
        let n = counter(figure.where(kind: f.kind)).at(f.location()).first()
        let nr = if f.numbering == none { none } else { numbering(f.numbering, n) }
        pdf.artifact([#metadata((kind: f.kind, body: if p == none { f.body } else { p.body },
          title: if p == none { if f.caption == none { none } else { f.caption.body } } else { p.title },
          note: if p == none { none } else { p.note }, translated: if p == none { none } else { p.translated }, nr: nr))<gc-object>])
        block(above: 6pt, below: 6pt, [#if f.kind == image { [Figure] } else { [Table] } #nr — see the tables and figures after References.])
      } else { f }
    }
    show table: t => pdf.artifact([#metadata((kind: table, body: t, title: none, note: none, translated: none, nr: none))<gc-object>#block(above: 6pt, below: 6pt)[Unnumbered table — see the tables and figures after References.]])
    content
  }
  block(width: 100%, text(size: 14pt, weight: "bold", meta.title))
  if named {
    for a in au {
      block(width: 100%, {
        strong(a.name)
        if a.at("corresponding", default: false) { [ *Corresponding author*] }
        if has(a.at("affiliation", default: "")) { linebreak(); a.affiliation }
        if has(a.at("email", default: "")) { linebreak(); a.email }
        if has(a.at("orcid", default: "")) { linebreak(); [ORCID: #a.orcid] }
      })
    }
    s("author-note")
  }
  if has(s("abstract")) or meta.keywords_list.len() > 0 {
    field("Abstract", s("abstract"))
    if meta.keywords_list.len() > 0 { block(width: 100%, [*Keywords:* #meta.keywords_list.join(", ")]) }
  }
  capture({
    field("Introduction", s("introduction"))
    s("body")
    field("Conclusions", s("conclusion"))
    s("tables")
    s("figures")
  })
  if named and (has(s("acknowledgements")) or has(s("funding"))) {
    field("Acknowledgments", s("acknowledgements"))
    field("Funding", s("funding"))
  }
  if has(s("bibliography")) {
    pagebreak(weak: true)
    heading(numbering: none)[References]
    render-bib(s("bibliography"), size: 12pt, leading: 8.7pt, entry-spacing: 8.7pt)
  }
  capture({
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering: (..ns) => [Appendix #numbering("A.1", ..ns.pos())])
      s("appendix")
    }
  })
  context {
    let all = query(<gc-object>).map(x => x.value)
    let tables = all.filter(p => p.kind == table)
    let figures = all.filter(p => p.kind == image)
    if tables.len() + figures.len() > 0 or has(s("figure-legends")) {
      pagebreak(weak: true)
      heading(numbering: none)[Table headings and figure captions]
      for p in tables + figures {
        if p.nr != none or p.title != none {
          [#if p.nr != none { if p.kind == table { [Table] } else { [Fig.] }; [ #p.nr.] } #if p.title != none { p.title }]
          parbreak()
        }
        if p.translated != none { p.translated }
      }
      s("figure-legends")
    }
    for p in tables {
      pagebreak(weak: true)
      if p.nr != none { block(width: 100%, sticky: true, [Table #p.nr]) }
      show figure.where(kind: table): set block(breakable: true)
      figure(p.body, kind: table, numbering: none, supplement: [], outlined: false)
      if p.note != none { p.note }
    }
    for p in figures {
      pagebreak(weak: true)
      if p.nr != none { block(width: 100%, sticky: true, [Fig. #p.nr]) }
      figure(p.body, kind: image, numbering: none, supplement: [], outlined: false)
      if p.note != none { p.note }
    }
  }
}
