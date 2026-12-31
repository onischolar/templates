#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: none)
  let g(k) = meta.at(k, default: "")
  let has(x) = x not in (none, [], "", [ ])
  let named = not meta.is_blind
  let cz = meta.lang_code in ("cs", "sk")
  let T(en, cs) = if cz { cs } else { en }
  let au = meta.authors
  let mode = meta.at("export_part", default: "main")
  set document(title: meta.title, author: if named { au.map(a => a.name) } else { () })
  set page(paper: "a4", margin: 25mm)
  set text(font: ("Arial",) + latin-sans, size: 11pt, top-edge: 1em, bottom-edge: 0pt, lang: meta.lang_code)
  set par(justify: true, leading: 1.65pt, spacing: 7.65pt, first-line-indent: 0pt)
  set heading(numbering: none)
  show heading: set text(size: 11pt, weight: "bold")
  show heading: set block(above: 12pt, below: 7.65pt, sticky: true)
  show heading.where(level: 2): set text(size: 11pt, style: "italic")
  show heading.where(level: 3): set text(size: 11pt, weight: "regular", style: "italic")
  show heading.where(level: 4): set text(size: 11pt, weight: "regular", style: "italic")
  show figure.where(kind: image): set figure(supplement: T([Figure], [Obr.]))
  show figure.where(kind: table): set figure(supplement: T([Table], [Tab.]))
  show figure: set align(left)
  show figure: set block(above: 6pt, below: 6pt)
  set table(align: left + top)
  show: oni-figures.with(layout: p => {
    let caption = block(width: 100%, sticky: p.kind == table, {
      set par(justify: false)
      if p.number != none { [#p.number – #p.title] } else { p.title }
      if p.translated != none { parbreak(); p.translated }
    })
    if p.kind == table { caption; v(6pt); p.body }
    else { p.body; v(6pt); caption }
    if p.note != none { v(3pt); p.note }
    p.footnotes
  })
  show ref: it => context {
    let e = it.element
    if meta.is_blind and e != none and e.func() == figure and e.kind == image {
      highlight(fill: yellow, it)
    } else { it }
  }
  let field(label, value) = if has(value) { heading(numbering: none, label); value }
  let title() = {
    block(width: 100%, below: 8pt, text(weight: "bold", size: 11pt, meta.title))
    if has(g("title_en")) { block(width: 100%, text(weight: "bold", g("title_en"))) }
  }
  let author-page() = if named {
    for a in au {
      block(width: 100%, {
        strong(a.name)
        if has(a.at("affiliation", default: "")) { linebreak(); a.affiliation }
        if has(a.at("email", default: "")) { linebreak(); a.email }
      })
    }
    s("author-note")
    field(T("Acknowledgements", "Poděkování"), s("acknowledgements"))
    field(T("Funding", "Financování"), s("funding"))
  }
  let abstract-part() = {
    if cz {
      field("Abstrakt", s("abstract"))
      let kw = meta.keywords_list
      if has(g("keywords_cs")) { kw += g("keywords_cs").split(regex("\\s*[,;]\\s*")).filter(has) }
      if kw.len() > 0 { block(width: 100%, [*Klíčová slova:* #kw.dedup().join(" – ")]) }
      if has(s("abstract-en")) or has(g("keywords_en")) {
        set text(lang: "en")
        field("Abstract", s("abstract-en"))
        if has(g("keywords_en")) { block(width: 100%, [*Keywords:* #g("keywords_en")]) }
      }
      if has(s("abstract-cs")) { field("Abstrakt", s("abstract-cs")) }
    } else {
      field("Abstract", s("abstract"))
      if meta.keywords_list.len() > 0 { block(width: 100%, [*Keywords:* #meta.keywords_list.join(" – ")]) }
      field("Abstract", s("abstract-en"))
      if has(g("keywords_en")) { block(width: 100%, [*Keywords:* #g("keywords_en")]) }
      if has(s("abstract-cs")) or has(g("keywords_cs")) {
        set text(lang: "cs")
        field("Abstrakt", s("abstract-cs"))
        if has(g("keywords_cs")) { block(width: 100%, [*Klíčová slova:* #g("keywords_cs")]) }
      }
    }
  }
  if mode == "title" or mode == "complete" {
    title()
    author-page()
    if mode == "complete" { pagebreak(weak: true) }
  }
  if mode != "title" {
    title()
    if named and mode == "main" { author-page() }
    abstract-part()
    field(T("Introduction", "Úvod"), s("introduction"))
    s("body")
    field(T("Conclusion", "Závěr"), s("conclusion"))
    field(T("Statement on the use of artificial intelligence", "Prohlášení o využití umělé inteligence"), s("ai-declaration"))
    if has(s("bibliography")) {
      heading(numbering: none, T("References", "Literatura"))
      render-bib(s("bibliography"), size: 11pt, leading: 1.65pt, entry-spacing: 6pt)
    }
    field(T("Statistical sources", "Statistické zdroje"), s("statistical-sources"))
    if has(s("summary-en")) { set text(lang: "en"); field("Summary", s("summary-en")) }
    if has(s("summary-cs")) { set text(lang: "cs"); field("Shrnutí", s("summary-cs")) }
    s("figure-legends")
    if has(s("appendix")) {
      counter(heading).update(0)
      let word = T("Appendix", "Příloha")
      set heading(numbering: (..ns) => [#word #numbering("A.1", ..ns.pos())])
      s("appendix")
    }
  }
}
