#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(v) = v not in (none, "", [], (), [ ])
  let s(k) = slots.at(k, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let affs = authors.map(units).flatten().dedup(key: u => u.name)
  let marks(a) = units(a).map(u => str(affs.position(v => v.name == u.name) + 1)).join(",")
  let mode = g("document_part", d: "manuscript")
  let heading-label(t, level: 1) = heading(level: level, numbering: none, t)
  let field(t, v, level: 1) = if has(v) { heading-label(t, level: level); v }
  let private-field(k) = if named { s(k) } else { s(k + "-blind") }
  set document(title: meta.title, author: authors.map(a => a.name), keywords: meta.keywords_list)
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: center)
  set text(font: latin-serif, size: 12pt, top-edge: .85em, bottom-edge: -.15em)
  set par(leading: 4pt, spacing: 6pt, justify: true, first-line-indent: (amount: 1em, all: false))
  set heading(numbering: "1.1.")
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 12pt, below: 6pt, sticky: true)
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(size: 11pt, weight: "regular", style: "italic")
  set math.equation(numbering: "(1)")
  set figure(gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [Figure])
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [. ])
  show figure.caption: set par(first-line-indent: 0pt, justify: false)
  show figure.caption: c => context {
    if c.numbering != none { strong[#c.supplement #c.counter.display(c.numbering).]; h(.35em) }
    c.body
  }
  show table: set text(size: 12pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
  // Table-local letter notes are placed directly after the table, not at page foot.
  show footnote.entry: f => context {
    if not query(<mf-table-note>).any(m => m.value.loc == f.note.location()) { f }
  }
  let local-table(body) = context {
    let start = here()
    counter("mf-table-note").update(0)
    {
      show footnote: f => {
        counter("mf-table-note").step()
        context {
          let mark = numbering("a", counter("mf-table-note").get().first())
          [#super(mark)#metadata((mark: mark, loc: f.location(), body: f.body))<mf-table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<mf-table-note>).after(start).before(here())) {
        block(width: 100%, above: 4pt, text(size: 10pt)[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout: p => {
    if p.kind == table {
      p.words
      if p.above { p.captions; v(6pt, weak: true) }
      local-table(p.body)
      if not p.above { p.captions }
      if p.note != none { block(above: 4pt, p.note) }
    } else { oni-figure-layout(p) }
  })
  let title-page() = {
    set par(first-line-indent: 0pt, justify: false, leading: 4pt, spacing: 6pt)
    align(center, block(width: 100%, below: 10pt, text(size: 16pt, weight: "bold", meta.title)))
    if authors.len() > 0 {
      align(center, block(width: 100%, authors.map(a => [
        #a.name#if has(marks(a)) { super(marks(a)) }#if a.at("corresponding", default: false) { super("*") }
      ]).join([, ])))
      for (i, u) in affs.enumerate() {
        let addr = if has(u.at("name_en", default: "")) { u.name_en } else { u.name }
        align(center, block(width: 100%, [#super(str(i + 1)) #addr]))
      }
      for a in authors {
        if has(a.at("email", default: "")) or has(a.at("orcid", default: "")) {
          block(width: 100%, text(size: 11pt)[#if a.at("corresponding", default: false) { [*Corresponding author:* ] }#a.name#if has(a.at("email", default: "")) { [, #link("mailto:" + a.email, a.email)] }#if has(a.at("orcid", default: "")) { [; ORCID #a.orcid] }])
        }
        if has(a.at("note", default: "")) { block(width: 100%, text(size: 11pt)[#a.name: #a.note]) }
      }
      for k in ("title-note", "author-note", "present-address") {
        if has(s(k)) { block(width: 100%, text(size: 11pt, s(k))) }
      }
    }
  }
  let refs() = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading-label([References])
      if has(s("bibliography")) { render-bib(s("bibliography"), size: 12pt, leading: 4pt, entry-spacing: 4pt) }
      else { s("bib_manual") }
    }
  }
  let supplement() = {
    title-page()
    heading-label([Supplementary Information])
    block(width: 100%, [Materials Futures])
    s("supplementary-caption")
    s("supplementary-information")
    s("supplementary-references")
    refs()
  }
  if mode == "supplement" {
    supplement()
  } else if mode == "cover-letter" {
    title-page()
    heading-label([Cover letter])
    if named { s("cover-letter") }
  } else {
    title-page()
    field([Abstract], s("abstract"))
    let keys = meta.keywords_list
    if keys.len() > 0 {
      block(width: 100%, above: 6pt, below: 12pt, [*Keywords:* #keys.join(" · ")])
    }
    s("body")
    field([Figures], s("figures"))
    field([Tables], s("tables"))
    heading-label([Future Perspectives])
    s("future-perspectives")
    if named and ("acknowledgements", "funding", "author-contributions").any(k => has(s(k))) {
      heading-label([Acknowledgements])
      s("acknowledgements")
      field([Funding], s("funding"), level: 2)
      field([Authors’ contributions], s("author-contributions"), level: 2)
    }
    field([Conflicts of Interests], private-field("competing-interests"))
    heading-label([Data availability])
    private-field("data-availability")
    field([Materials availability], private-field("materials-availability"), level: 2)
    field([Code availability], private-field("code-availability"), level: 2)
    field([Ethics approval], private-field("ethics"), level: 2)
    field([Consent for publication], private-field("consent-publication"), level: 2)
    field([AI use disclosure], private-field("ai-declaration"), level: 2)
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(supplement: [Appendix], numbering: (..ns) => {
        let n = ns.pos()
        if n.len() == 1 { [Appendix #numbering("A", n.first())] }
        else { numbering("A.1", ..n) }
      })
      s("appendix")
    }
    if has(s("supplementary-information")) or has(s("supplementary-caption")) or has(s("supplementary-references")) {
      heading-label([Supplementary Information])
      s("supplementary-caption")
      if mode == "complete" {
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        s("supplementary-information")
        s("supplementary-references")
      } else {
        [Supplementary information is supplied separately.]
      }
    }
    refs()
    if named and has(s("cover-letter")) {
      if mode == "complete" { heading-label([Cover letter]); s("cover-letter") }
      else { [Cover letter is supplied separately.] }
    }
  }
}
