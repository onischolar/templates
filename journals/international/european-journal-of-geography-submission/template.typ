#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(key) = slots.at(key, default: none)
  let has(v) = v != none and v != []
  let named = not meta.is_blind
  let section(title,key) = {
    if has(s(key)) {
      heading(numbering: none)[#title]
      s(key)
    }
  }
  set document(title: meta.title, author: if named { meta.authors.map(a => a.name) } else { () })
  set page(paper: "a4", margin: (top: 25mm, bottom: 19mm, x: 12.7mm),
    header-ascent: 7mm, header: context {
      set text(font: ("Calibri Light",) + latin-sans, size: 9pt)
      align(right)[European Journal of Geography #h(5pt) • #counter(page).display()]
    })
  set text(font: ("Calibri Light",) + latin-sans, size: 11pt, lang: meta.lang_code, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: 1.65pt, spacing: 1.65pt, first-line-indent: (amount: 7.5mm, all: false))
  set heading(numbering: "1.1.")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 9pt, below: 4pt, sticky: true)
  show heading.where(level: 1): set text(font: ("Calibri",) + latin-sans, weight: "bold", size: 12pt)
  show heading.where(level: 1): set block(above: 12pt, below: 3pt, sticky: true)
  show heading.where(level: 2): set text(size: 12pt, style: "italic", weight: "regular")
  show heading.where(level: 3): set text(size: 11pt, style: "italic", weight: "regular")
  show heading.where(level: 4): set heading(numbering: none)
  show heading.where(level: 4): set text(size: 11pt, style: "italic", weight: "regular")
  show heading.where(level: 5): set heading(numbering: none)
  show heading.where(level: 5): set text(size: 11pt, style: "italic", weight: "regular")
  show footnote.entry: set text(size: 9pt)
  show figure: set block(above: 6pt, below: 6pt)
  show figure: set align(left)
  show: oni-figures.with(layout: p => {
    let cap = if p.number != none { [#strong[#p.number.] #p.title] } else { p.title }
    let caption = block(width: 100%, sticky: p.kind == table, {
      set text(size: 11pt)
      set par(first-line-indent: 0pt)
      if p.kind == table { align(center, cap) }
      else {
        layout(size => context {
          if measure(cap).width <= size.width { align(center, cap) }
          else { set par(justify: true); cap }
        })
      }
      if p.translated != none { parbreak(); p.translated }
    })
    if p.kind == table { p.words; caption; v(6pt); align(center, p.body) }
    else { align(center, p.body); v(6pt); caption }
    if p.note != none {
      block(width: 100%, above: 4pt, align(left, text(size: 9pt, style: "italic", p.note)))
    }
    p.footnotes
  })
  block(width: 100%, below: 4pt, text(size: 10pt, meta.at("article_type", default: "Research Article")))
  block(width: 100%, above: 0pt, below: 12pt, {
    set par(first-line-indent: 0pt, justify: false)
    text(font: ("Calibri",) + latin-sans, size: 19pt, weight: "bold", meta.title)
  })
  if named and meta.authors.len() > 0 {
    block(width: 100%, below: 18pt, {
      set par(first-line-indent: 0pt, justify: false)
      let affs = meta.authors.map(a => a.at("affiliation_list", default: ()).map(f => f.name)).flatten().filter(f => f != "").dedup()
      let authors = meta.authors.map(a => {
        let indices = a.at("affiliation_list", default: ()).map(f => affs.position(x => x == f.name)).filter(i => i != none)
        [#a.name#if indices.len() > 0 { super(indices.map(i => str(i + 1)).join(",")) }#if a.at("email", default: "") != "" { super[✉] }]
      })
      text(font: ("Calibri",) + latin-sans, size: 11pt, weight: "bold", authors.join(", ", last: " & "))
      for (i, aff) in affs.enumerate() {
        linebreak()
        text(size: 9pt, [#super(str(i + 1)) #aff])
      }
      let emails = meta.authors.map(a => a.at("email", default: "")).filter(e => e != "").dedup()
      if emails.len() > 0 { linebreak(); text(size: 9pt, [✉ Correspondence: #emails.join("; ")]) }
    })
  }
  if has(s("abstract")) {
    block(width: 100%, below: 4pt, {
      set par(first-line-indent: 0pt)
      [*Abstract:* #s("abstract")]
    })
  }
  if meta.keywords_list.len() > 0 {
    block(width: 100%, above: 5pt, below: 6pt, [*Keywords:* #meta.keywords_list.join("; ")])
  }
  section([Highlights], "highlights")
  slots.body
  let statement(title, key) = {
    if has(s(key)) { block(width: 100%, [#strong[#title:] #s(key)]) }
  }
  if named { statement([Funding], "funding") }
  statement([Data Availability Statement], "data-availability")
  if named { statement([Acknowledgments], "acknowledgements") }
  statement([Conflicts of Interest], "conflict-of-interest")
  if named { statement([Author Contributions], "author-contributions") }
  statement([Ethics Statement], "ethics")
  statement([Supplementary Materials], "supplement")
  if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering: (..ns) => [Appendix #numbering("A.1", ..ns.pos())])
    show heading.where(level: 1): it => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      it
    }
    let app-number(n) = [#numbering("A", counter(heading).get().first())#n]
    set figure(numbering: app-number)
    set math.equation(numbering: n => [(#app-number(n))])
    s("appendix")
  }
  if has(s("bibliography")) {
    heading(numbering: none)[References]
    render-bib(s("bibliography"))
  }
}
