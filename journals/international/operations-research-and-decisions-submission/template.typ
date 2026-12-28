#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: none)
  let g(k) = meta.at(k, default: "")
  let has(x) = x not in (none, [], "", [ ])
  let named = not meta.is_blind
  let au = meta.authors
  set document(title: meta.title, author: if named { au.map(a => a.name) } else { () })
  let short-title = g("running_title")
  let short-authors = g("short_authors")
  let short-title = if has(short-title) { short-title } else if meta.title.len() <= 80 { meta.title } else { "" }
  let short-authors = if has(short-authors) { short-authors } else if au.len() > 0 {
    au.first().name + if au.len() > 1 { " et al." } else { "" }
  } else { "" }
  set page(paper: "a4", margin: (left: 52.2pt, right: 44.9pt, top: 62pt, bottom: 82.5pt), header: context {
    let n = counter(page).get().first()
    if n > 1 {
      set text(size: 10pt)
      stack(dir: ttb, spacing: 3pt,
        grid(columns: (1fr, 6fr, 1fr),
          align(left, if calc.even(n) { str(n) }),
          align(center, if calc.even(n) { if named and has(short-authors) { short-authors } } else { text(style: "italic", short-title) }),
          align(right, if calc.odd(n) { str(n) })
        ),
        line(length: 100%, stroke: 0.4pt)
      )
    }
  })
  set text(font: latin-serif, size: 12pt, top-edge: 1em, bottom-edge: 0pt, lang: meta.lang_code)
  set par(justify: true, leading: 5.04pt, spacing: 5.04pt, first-line-indent: 15pt)
  set heading(numbering: "1.1.")
  show heading: set par(first-line-indent: 0pt)
  show heading: set block(above: 16pt, below: 12pt, sticky: true)
  show heading: set text(font: latin-sans, weight: "bold", size: 12pt)
  show heading.where(level: 1): set text(size: 16pt)
  show heading.where(level: 2): set text(size: 14pt)
  set footnote.entry(separator: line(length: 30%, stroke: 0.4pt))
  show footnote.entry: set text(size: 10pt)
  show figure: set align(center)
  set figure(gap: 6pt)
  show figure: set block(above: 8pt, below: 8pt)
  show figure.caption: it => context {
    block(width: 100%, sticky: it.kind == table, align(center, {
      set text(size: 10pt)
      set par(first-line-indent: 0pt, justify: false)
      if it.numbering == none { it.body } else { [#strong[#it.supplement #it.counter.display(it.numbering).] #it.body] }
    }))
  }
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  set table(align: center + horizon)
  show table.cell: set text(size: 10pt)
  block(width: 100%, above: 23pt, below: 49pt, align(center, {
    text(size: 12pt, weight: "bold")[OPEN ACCESS]
    parbreak()
    v(8pt)
    text(size: 17pt, weight: "bold")[Operations Research and Decisions]
    parbreak()
    v(7pt)
    text(size: 12pt, weight: "bold", link("https://ord.pwr.edu.pl")[www.ord.pwr.edu.pl])
  }))
  block(width: 100%, below: 18pt, align(left, text(size: 20pt, meta.title)))
  if named and au.len() > 0 {
    let affiliations = au.map(a => a.at("affiliation", default: "")).filter(has).dedup()
    block(width: 100%, below: 12pt, {
      set text(size: 13pt)
      set par(first-line-indent: 0pt, justify: false)
      au.map(a => {
        let aff = a.at("affiliation", default: "")
        [#a.name#if has(aff) { super(str(affiliations.position(v => v == aff) + 1)) }#if has(a.at("orcid", default: "")) { [ #text(size: 9pt, [ORCID: #a.orcid])] }]
      }).join("  ")
    })
    block(width: 100%, below: 15pt, {
      set text(size: 9pt, style: "italic")
      set par(first-line-indent: 0pt, leading: 5.2pt, justify: false)
      for (i, aff) in affiliations.enumerate() { [#super(str(i + 1))#aff]; parbreak() }
      for a in au {
        if has(a.at("email", default: "")) { [#a.name — #a.email]; parbreak() }
      }
    })
  }
  if named and has(s("author-note")) { block(width: 100%, text(size: 9pt, style: "italic", s("author-note"))) }
  if has(s("abstract")) {
    block(width: 100%, {
      set text(size: 10pt)
      set par(first-line-indent: 0pt, leading: 4.17pt, spacing: 4pt)
      line(length: 100%, stroke: 0.5pt)
      parbreak()
      strong[Abstract]
      parbreak()
      line(length: 100%, stroke: 0.5pt)
      parbreak()
      s("abstract")
      parbreak()
      line(length: 100%, stroke: 0.5pt)
    })
  }
  if meta.keywords_list.len() > 0 {
    block(width: 100%, below: 12pt, {
      set text(size: 10pt)
      set par(first-line-indent: 0pt, justify: false)
      [*Keywords:* #emph(meta.keywords_list.join(", "))]
      parbreak()
      line(length: 100%, stroke: 0.5pt)
    })
  }
  if has(s("introduction")) { heading(level: 1)[Introduction]; s("introduction") }
  s("body")
  if has(s("conclusion")) { heading(level: 1)[Conclusions]; s("conclusion") }
  if named {
    for (k, title) in (("acknowledgements", "Acknowledgement"), ("funding", "Funding")) {
      if has(s(k)) {
        heading(level: 2, numbering: none, title)
        { set text(size: 10pt); s(k) }
      }
    }
  }
  if has(s("bibliography")) {
    heading(level: 2, numbering: none)[References]
    render-bib(s("bibliography"), size: 9pt, leading: 1.8pt, entry-spacing: 1pt)
  }
  if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering: (..ns) => [Appendix #numbering("A.1", ..ns.pos())])
    s("appendix")
  }
}
