#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: none)
  let g(k) = meta.at(k, default: "")
  let has(x) = x not in (none, [], "", [ ])
  let named = not meta.is_blind
  let au = meta.authors
  let mode = meta.at("export_part", default: "main")
  set document(title: meta.title, author: if named { au.map(a => a.name) } else { () })
  let field(title, key) = if has(s(key)) { heading(numbering: none, title); s(key) }
  set page(paper: "a4", margin: 25mm)
  set text(font: ("Century Gothic",) + latin-sans, size: 11pt, top-edge: 1em, bottom-edge: 0pt, lang: meta.lang_code)
  set par(justify: true, leading: 1.65pt, spacing: 1.65pt, first-line-indent: (amount: 12.7mm, all: false))
  set heading(numbering: none)
  show heading: set par(first-line-indent: 0pt)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 12pt, below: 5pt, sticky: true)
  show heading.where(level: 1): set text(size: 16pt)
  show heading.where(level: 2): set text(size: 14pt, style: "italic", weight: "regular")
  show heading.where(level: 3): set text(size: 12pt, style: "italic", weight: "regular")
  show heading.where(level: 4): set text(size: 11pt, style: "italic", weight: "regular")
  show figure: set align(left)
  show figure: set block(above: 10pt, below: 10pt)
  show figure.where(kind: image): set figure.caption(position: top)
  show: oni-figures.with(layout: p => {
    let cap = block(width: 100%, sticky: true, {
      set par(first-line-indent: 0pt)
      if p.number != none { emph(p.number); parbreak() }
      p.title
      if p.translated != none { parbreak(); p.translated }
    })
    cap
    v(6pt)
    p.body
    if p.note != none { block(width: 100%, above: 4pt, text(size: 10pt, p.note)) }
    p.footnotes
  })
  show table: set text(size: 10pt)
  show footnote.entry: set text(size: 9pt)
  let front() = {
    block(width: 100%, above: 0pt, below: 12pt, text(size: 21pt, weight: "bold", meta.title))
  }
  let authors() = if named {
    set par(first-line-indent: 0pt)
    for a in au {
      if has(a.name) { block(width: 100%, strong(a.name)) }
      if has(a.at("affiliation", default: "")) { block(width: 100%, a.affiliation) }
      if has(a.at("email", default: "")) { block(width: 100%, a.email) }
    }
  }
  let abs() = {
    let keys = ("abstract-background", "abstract-objectives", "abstract-method", "abstract-results", "abstract-conclusion")
    if has(s("abstract")) or keys.any(k => has(s(k))) {
      heading(numbering: none)[Abstract]
      set par(first-line-indent: 0pt)
      if has(s("abstract")) { s("abstract"); parbreak() }
      for (i, key) in keys.enumerate() {
        if has(s(key)) {
          [#strong(("Background:", "Objectives:", "Method/Approach:", "Results:", "Conclusion:").at(i)) #s(key)]
          parbreak()
        }
      }
    }
    if meta.keywords_list.len() > 0 { block(width: 100%, above: 6pt, [*Keywords:* #meta.keywords_list.join("; ")]) }
    if has(g("jel_codes")) { block(width: 100%, [*JEL classification:* #g("jel_codes")]) }
    block(width: 100%, [*Paper type:* #meta.at("paper_type", default: "Research article")])
  }
  let private() = if named {
    field([Acknowledgements], "acknowledgements")
    field([Funding], "funding")
    field([About the authors], "author-biography")
    field([Correspondence], "correspondence")
  }
  let appendix() = if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering: (..ns) => [Appendix #numbering("A.1", ..ns.pos())])
    show heading.where(level: 1): it => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      it
    }
    let nr(n) = [#numbering("A", counter(heading).get().first()).#n]
    show figure.where(kind: image): set figure(numbering: nr)
    show figure.where(kind: table): set figure(numbering: nr)
    set math.equation(numbering: n => [(#nr(n))])
    s("appendix")
  }
  if mode == "title" or mode == "complete" {
    front()
    authors()
    abs()
    private()
    if mode == "complete" { pagebreak(weak: true) }
  }
  if mode != "title" {
    front()
    if mode == "main" { authors() }
    abs()
    field([Introduction], "introduction")
    s("body")
    field([Conclusion], "conclusion")
    if mode == "main" { private() }
    field([Competing interests], "competing-interests")
    field([Data availability], "data-availability")
    field([Use of generative AI], "ai-declaration")
    appendix()
    if has(s("bibliography")) {
      heading(numbering: none)[References]
      set text(font: ("Times New Roman",) + latin-serif, size: 11pt)
      render-bib(s("bibliography"))
    }
  }
}
