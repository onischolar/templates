#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let authors = meta.authors
  let cor = authors.filter(a => a.at("corresponding", default: false) and has(a.at("email", default: "")))
  set document(title: meta.title, author: if named { authors.map(a => a.name) } else { () })
  set page(paper: "a4", margin: (top: 35mm, bottom: 20mm, left: 20mm, right: 20mm), numbering: "1", number-align: bottom + center)
  set text(font: ("Times New Roman",) + latin-serif, size: 11pt, lang: "en", region: "GB", top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: 1.65pt, spacing: 3pt, first-line-indent: (amount: 6mm, all: true))
  set heading(numbering: "1.1")
  show heading: set block(above: 11pt, below: 5pt, sticky: true)
  show heading: set text(size: 11pt, weight: "regular", style: "italic")
  show heading.where(level: 1): set text(size: 12pt, weight: "bold", style: "normal")
  show heading.where(level: 3): set heading(numbering: none)
  show heading.where(level: 4): set heading(numbering: none)
  show heading.where(level: 5): set heading(numbering: none)
  show heading.where(level: 6): set heading(numbering: none)
  set math.equation(numbering: "(1)")
  set figure(gap: 5pt)
  set figure.caption(separator: [. ])
  show figure.caption: set text(size: 11pt, style: "italic")
  show figure.caption: set par(first-line-indent: 0pt, leading: 1.65pt)
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set align(center)
  show figure: set block(above: 8pt, below: 8pt)
  show figure.where(kind: table): set block(breakable: true)
  set table(align: left + top)
  let field(title, value, numbered: false) = if has(value) {
    heading(numbering: if numbered { "1.1" } else { none }, title)
    value
  }
  let cor-note = cor.len() > 0 or (has(s("author-note")) and authors.len() > 0)
  set footnote(numbering: n => if named and cor-note {
    if n == 1 { "*" } else { str(n - 1) }
  } else { str(n) })
  block(width: 100%, align(center, {
    set par(justify: false, first-line-indent: 0pt)
    text(size: 16pt, weight: "bold", hyphenate: false, upper(meta.title))
  }))
  if named {
    let aff = authors.map(a => a.at("affiliation", default: "")).filter(has).dedup()
    block(width: 100%, above: 14pt, below: 14pt, align(center, {
      set text(weight: "bold", size: 11pt)
      set par(justify: false, first-line-indent: 0pt)
      authors.map(a => {
        a.name
        let n = aff.position(x => x == a.at("affiliation", default: ""))
        if n != none { super(str(n+1)) }
        if cor-note and a.name == if cor.len() > 0 { cor.first().name } else { authors.first().name } {
          footnote({
            for b in cor {
              [Corresponding author: #b.name, #b.email]
              parbreak()
            }
            s("author-note")
          })
        }
      }).join(" – ")
    }))
    for (i, a) in aff.enumerate() {
      block(width: 100%, text(size: 10pt, [#super(str(i+1)) #a]))
    }
    if not cor-note { s("author-note") }
  }
  if has(s("abstract")) or meta.keywords_list.len() > 0 {
    set text(size: 10pt)
    set par(justify: true, first-line-indent: 0pt, leading: 1.5pt, spacing: 3pt)
    block(above: 10pt, below: 11pt, grid(
      columns: (66mm, 5mm, 1fr),
      align: left + top,
      {
        if meta.keywords_list.len() > 0 {
          strong(emph[Keywords:])
          parbreak()
          for k in meta.keywords_list { k; parbreak() }
        }
      }, [],
      {
        if has(s("abstract")) {
          strong(emph[Abstract:])
          parbreak()
          s("abstract")
        }
      },
    ))
  }
  field("Nomenclature", s("abbreviations"))
  field("Introduction", s("introduction"), numbered: true)
  s("body")
  field("Conclusion", s("conclusion"), numbered: true)
  if named { field("Acknowledgement", s("acknowledgements")); field("Funding", s("funding")) }
  if has(s("bibliography")) {
    heading(numbering: none)[References]
    render-bib(s("bibliography"), size: 11pt, leading: 1.65pt, entry-spacing: 3pt)
  }
  if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering: (..ns) => [Appendix #numbering("A.1", ..ns.pos())])
    s("appendix")
  }
}
