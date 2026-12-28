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
  let mode = meta.at("export_part", default: "main")
  let title-page = mode == "title-page"
  let full = mode == "complete"
  let jel = meta.at("jel_codes", default: "")
  set document(title: meta.title, author: if named { meta.authors.map(a => a.name) } else { () })
  set page(paper: "a4", margin: 25.4mm, numbering: "1")
  set text(font: latin-serif, size: 12pt, lang: meta.lang_code, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: 15.6pt, spacing: 15.6pt)
  set heading(numbering: none)
  show heading: set par(first-line-indent: 0pt)
  show heading: set block(above: 15.6pt, below: 15.6pt, sticky: true)
  show heading: set text(size: 12pt, weight: "regular")
  show heading.where(level: 1): set text(weight: "bold")
  show heading.where(level: 2): set text(style: "italic")
  show figure: set block(above: 8pt, below: 8pt)
  show figure: set align(left)
  show: oni-figures.with(layout: p => {
    let cap = block(width: 100%, sticky: p.kind == table, {
      set text(size: 11pt)
      align(left, if p.number != none { [#p.number: #p.title] } else { p.title })
      if p.translated != none { parbreak(); p.translated }
    })
    if p.kind == table { p.words; cap; v(6pt); p.body }
    else { p.body; v(6pt); cap }
    if p.note != none { block(width: 100%, above: 5pt, p.note) }
    p.footnotes
  })
  let endnote-counter = counter("zireb-endnote")
  set footnote.entry(separator: [], clearance: 0pt, gap: 0pt, indent: 0pt)
  show footnote.entry: it => []
  show footnote: it => context {
    endnote-counter.step()
    context {
      let i = endnote-counter.get().first()
      [#metadata((index: i, body: it.body))<zireb-endnote>#link(label("zireb-endnote-" + str(i)), super(str(i)))]
    }
  }
  let endnotes() = context {
    let entries = query(<zireb-endnote>).map(e => e.value)
    if entries.len() > 0 or has(s("notes")) {
      heading(numbering: none)[Endnotes]
      for e in entries {
        block(width: 100%, [#metadata(none)#label("zireb-endnote-" + str(e.index))#super(str(e.index)) #e.body])
      }
      s("notes")
    }
  }
  let title = align(center, text(size: 14pt, weight: "bold", meta.title))
  let byline = {
    if named and meta.authors.len() > 0 {
      for a in meta.authors {
        block(width: 100%, align(center, {
          strong(a.name)
          if a.at("affiliation", default: "") != "" { linebreak(); a.affiliation }
          if a.at("email", default: "") != "" { linebreak(); a.email }
        }))
      }
    }
  }
  if title-page or full {
    title
    byline
    if named { section([Acknowledgments], "acknowledgements"); section([Funding], "funding") }
    if full { pagebreak(weak: true) }
  }
  if not title-page {
    title
    if not full { byline }
    if has(s("abstract")) { heading(numbering: none)[Abstract]; s("abstract") }
    if meta.keywords_list.len() > 0 {
      block(width: 100%, [*Keywords:* #meta.keywords_list.join(", ")])
    }
    if jel != "" { block(width: 100%, [*JEL classification:* #jel]) }
    slots.body
  if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering: (..ns) => [Appendix #numbering("A.1", ..ns.pos())])
    s("appendix")
  }
    if named and not full { section([Acknowledgments], "acknowledgements"); section([Funding], "funding") }
    section([Disclosure Statement], "conflict-of-interest")
    section([Data Availability], "data-availability")
    endnotes()
  if has(s("bibliography")) {
    heading(numbering: none)[References]
    render-bib(s("bibliography"))
  }
  }
}
