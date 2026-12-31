#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: none)
  let p(k, d: none) = meta.at(k, default: d)
  let has(x) = x not in (none, [], "", [ ])
  let named = not meta.is_blind
  set document(title: meta.title, author: if named { meta.authors.map(a => a.name) } else { () })
  set page(paper: "a4", margin: 25mm, numbering: "1", number-align: bottom + right)
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, lang: meta.lang_code, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: false, leading: 15.6pt, spacing: 15.6pt, first-line-indent: 5mm)
  set text(hyphenate: false)
  set par.line(numbering: "1", numbering-scope: "document") if p("line_numbers", d: true)
  set heading(numbering: "1.1.")
  show heading: set text(font: ("Arial",) + latin-sans, size: 11pt, weight: "regular")
  show heading: set block(above: 9pt, below: 6pt, sticky: true)
  show heading.where(level: 1): set text(size: 14pt, weight: "bold")
  show heading.where(level: 1): set block(above: 12pt, below: 12pt)
  show heading.where(level: 2): set text(size: 12pt, style: "italic")
  show heading.where(level: 4): it => [#h(5mm)#text(font: ("Times New Roman",) + latin-serif, size: 12pt, style: "italic", weight: "regular", it.body)]
  show heading.where(level: 5): h => text(size: 11pt, h.body)
  show heading.where(level: 6): h => text(size: 11pt, h.body)
  show figure.where(kind: table): set block(breakable: true)
  show figure: set block(above: 8pt, below: 8pt)
  set figure(gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.where(kind: table): set figure(supplement: [Tab.])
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
          note: if p == none { none } else { p.note }, translated: if p == none { none } else { p.translated }, nr: nr))<jg-object>])
        block(above: 6pt, below: 6pt, [#if f.kind == image { [Fig.] } else { [Tab.] } #nr — see the tables and figures after References and any appendix.])
      } else { f }
    }
    show table: t => pdf.artifact([#metadata((kind: table, body: t, title: none, note: none, translated: none, nr: none))<jg-object>#block(above: 6pt, below: 6pt)[Unnumbered table — see the tables and figures after References and any appendix.]])
    content
  }
  block(width: 100%, text(size: 14pt, weight: "bold", meta.title))
  if named {
    let af = meta.authors.map(a => a.at("affiliation", default: "")).filter(has).dedup()
    block(width: 100%, {
      meta.authors.map(a => {
        let i = af.position(x => x == a.at("affiliation", default: ""))
        a.name
        if i != none { super(str(i + 1)) }
        if a.at("corresponding", default: false) { super("*") }
      }).join(", ")
    })
    for (i, a) in af.enumerate() { block(width: 100%, emph([#super(str(i + 1)) #a])) }
    for a in meta.authors {
      if has(a.at("email", default: "")) { block(width: 100%, [#a.name: #a.email]) }
    }
  }
  if named { s("author-note") }
  if has(p("running_title")) { block(width: 100%, [Running title: #p("running_title")]) }
  if has(s("abstract")) or meta.keywords_list.len() > 0 {
    pagebreak(weak: true)
    set par(leading: 8.7pt, spacing: 8.7pt)
    field("Abstract", s("abstract"))
    if meta.keywords_list.len() > 0 { block(width: 100%, [*Key words:* #meta.keywords_list.join(", ")]) }
    pagebreak(weak: true)
  }
  capture({
    field("Introduction", s("introduction"))
    if has(s("body")) { oni-run-in-headings(s("body"), levels: (4,)) }
    field("Conclusions", s("conclusion"))
    s("tables")
    s("figures")
  })
  if named { field("Acknowledgements", s("acknowledgements")); field("Funding", s("funding")) }
  field("AI declaration", s("ai-declaration"))
  if has(s("bibliography")) { heading(numbering: none)[References]; render-bib(s("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 6pt) }
  capture({
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering: (..ns) => [Appendix #numbering("A.1", ..ns.pos())])
      s("appendix")
    }
  })
  context {
    let all = query(<jg-object>).map(x => x.value)
    let tables = all.filter(p => p.kind == table)
    let figures = all.filter(p => p.kind == image)
    if figures.len() > 0 or has(s("figure-legends")) {
      pagebreak(weak: true)
      heading(numbering: none)[Figure captions]
      for p in figures {
        if p.nr != none or p.title != none {
          [#if p.nr != none { [Fig. #p.nr.] } #if p.title != none { p.title }]
          parbreak()
        }
        if p.translated != none { p.translated }
      }
      s("figure-legends")
    }
    for p in tables {
      pagebreak(weak: true)
      if p.nr != none or p.title != none { block(width: 100%, sticky: true, [#if p.nr != none { [Tab. #p.nr.] } #if p.title != none { p.title }]) }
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
