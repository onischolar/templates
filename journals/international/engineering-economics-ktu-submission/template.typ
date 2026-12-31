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
  set page(paper: "a4", margin: (top: 20mm, bottom: 25mm, x: 18mm), numbering: "1")
  set text(font: ("Times New Roman",) + latin-serif, size: 10pt, top-edge: 1em, bottom-edge: 0pt, lang: meta.lang_code)
  set par(justify: true, leading: 1.5pt, spacing: 1.5pt, first-line-indent: (amount: 6mm, all: true))
  set heading(numbering: none)
  show heading: set text(size: 10pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt)
  show heading: set block(above: 12pt, below: 6pt, sticky: true)
  show heading.where(level: 2): set text(size: 10pt, style: "italic")
  show heading.where(level: 3): set text(size: 10pt, style: "italic", weight: "regular")
  show heading.where(level: 4): set text(size: 10pt, style: "italic", weight: "regular")
  show figure: set block(above: 6pt, below: 6pt)
  show: oni-figures.with(layout: p => {
    let cap = block(width: 100%, sticky: p.kind == table, {
      set text(size: 9pt)
      set par(first-line-indent: 0pt)
      if p.kind == table {
        if p.number != none { align(right, p.number) }
        parbreak()
        align(center, strong(p.title))
      } else { align(center, [#if p.number != none { strong[#p.number.] } #p.title]) }
      if p.translated != none { parbreak(); p.translated }
    })
    if p.kind == table { p.words; cap; v(6pt); p.body }
    else { p.body; v(6pt); cap }
    if p.note != none { block(width: 100%, above: 4pt, text(size: 9pt, p.note)) }
    p.footnotes
  })
  show table: set text(size: 9pt)
  show footnote.entry: set text(size: 9pt)
  let title() = block(width: 100%, below: 14pt, text(size: 14pt, weight: "bold", meta.title))
  let authors() = if named and au.len() > 0 {
    set par(first-line-indent: 0pt)
    let affs = au.map(a => a.at("affiliation_list", default: ()).map(x => x.name)).flatten().filter(x => x != "").dedup()
    text(size: 12pt, weight: "bold", au.map(a => {
      let ids = a.at("affiliation_list", default: ()).map(x => affs.position(f => f == x.name)).filter(x => x != none)
      [#a.name#if ids.len() > 0 { super(ids.map(i => str(i + 1)).join(",")) }]
    }).join(", "))
    parbreak()
    for (i, aff) in affs.enumerate() {
      text(style: "italic", [#super(str(i + 1)) #aff])
      for a in au.filter(a => a.at("affiliation_list", default: ()).any(f => f.name == aff)) {
        if has(a.at("email", default: "")) { linebreak(); text(style: "italic", [E-mail: #a.email]) }
      }
      parbreak()
    }
    let corr = au.find(a => a.at("corresponding", default: false))
    if corr != none { [*Corresponding author:* #corr.name #if has(corr.at("email", default: "")) { [, #corr.email] }] }
    if has(s("correspondence")) { parbreak(); s("correspondence") }
  }
  let ai() = {
    heading(numbering: none)[Declaration of generative AI and AI-assisted technologies in the writing process]
    if has(s("ai-declaration")) { s("ai-declaration") }
    else if g("ai_status") == "none" { [No generative AI or AI-assisted technologies were used in the writing process.] }
  }
  let private() = if named {
    heading(numbering: none)[Competing Interests]
    if has(s("competing-interests")) { s("competing-interests") }
    else if g("conflict_status") == "none" { [The authors declare no competing interests.] }
    field([Acknowledgements], "acknowledgements")
    field([Funding], "funding")
    field([Authors' biographies], "author-biography")
  }
  let abs() = {
    set par(first-line-indent: 0pt)
    if has(s("abstract")) { text(style: "italic", s("abstract")); parbreak() }
    if meta.keywords_list.len() > 0 { text(style: "italic", [*Keywords:* #meta.keywords_list.join(", ")]) }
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
    title()
    authors()
    ai()
    private()
    if mode == "complete" { pagebreak(weak: true) }
  }
  if mode != "title" {
    // Page columns, not a columns box: real figures can span and long tables can break.
    set page(columns: 2)
    set columns(gutter: 6mm)
    place(top, scope: "parent", float: true, {
      title()
      abs()
    })
    if mode == "main" { authors() }
    field([Introduction], "introduction")
    s("body")
    field([Conclusions], "conclusion")
    ai()
    if mode == "main" { private() }
    if has(s("bibliography")) or has(s("appendix")) {
      set page(columns: 1, margin: (top: 20mm, bottom: 17.5mm, x: 18mm))
      if has(s("bibliography")) {
        heading(numbering: none)[References]
        set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 3mm)
        render-bib(s("bibliography"), entry-spacing: 3mm)
      }
      appendix()
    }
  }
}
