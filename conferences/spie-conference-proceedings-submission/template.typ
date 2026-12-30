#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let authors = if meta.is_blind { () } else { meta.authors }
  let aff(a) = a.affiliation_list.map(u => if u.at("name_en", default: "") != "" { u.name_en } else { u.name }).filter(x => x != "").dedup()
  let units = authors.map(aff).flatten().dedup()
  let optm = meta.at("optm_a4", default: false) == true
  let a4 = optm or meta.at("paper", default: "us-letter") == "a4"
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: if a4 { "a4" } else { "us-letter" }, margin: if a4 {
    (top: 25.4mm, bottom: 49.4mm, left: 19.25mm, right: 19.25mm)
  } else {
    (top: 1in, bottom: 1.25in, left: .875in, right: .875in)
  })
  set text(font: latin-serif, size: 10pt, lang: "en", region: "US", top-edge: .8em, bottom-edge: .2em)
  set par(first-line-indent: (amount: 14pt, all: false), leading: 4pt, spacing: 10pt, justify: true)
  set heading(numbering: "1.1")
  show heading: set text(size: 11pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 14pt, below: 9pt, sticky: true)
  show heading.where(level: 1): h => context {
    block(width: 100%, align(center, if h.numbering == none { upper(h.body) } else { [#numbering(h.numbering, ..counter(heading).at(h.location())). #upper(h.body)] }))
  }
  show heading.where(level: 2): set block(above: 9pt, below: 6pt, sticky: true)
  show heading.where(level: 2): set text(size: if optm { 10pt } else { 11pt })
  show heading.where(level: 3): set text(size: 10pt)
  show heading.where(level: 3): set block(above: 9pt, below: 6pt, sticky: true)
  show heading.where(level: 4): set text(size: 10pt)
  show heading.where(level: 4): set block(above: 9pt, below: 6pt, sticky: true)
  show heading.where(level: 5): set text(size: 10pt)
  show heading.where(level: 5): set block(above: 9pt, below: 6pt, sticky: true)
  show heading.where(level: 6): set text(size: 10pt)
  show heading.where(level: 6): set block(above: 9pt, below: 6pt, sticky: true)
  set figure(gap: 6pt)
  show figure: set block(above: 5mm, below: 5mm)
  show figure.where(kind: table): set figure.caption(position: top)
  set table(inset: (x: 4pt, y: 3pt), align: (x, y) => if x == 0 { left + top } else { center + top })
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  show figure.caption: set text(size: 9pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 3.6pt, spacing: 3.6pt)
  show figure.caption: c => context {
    let label = if c.numbering == none { [] } else { strong[#c.supplement #c.counter.display(c.numbering).] }
    let cap = [#label #c.body]
    block(width: 100%, above: 0pt, below: if c.kind == table { 5pt } else { 0pt }, sticky: c.kind == table, {
      if optm { align(left, block(width: 100%, inset: (left: 1.25em), { set par(justify: true); cap })) }
      else { layout(sz => if measure(box(cap)).width <= sz.width { align(center, cap) } else { set par(justify: true); cap }) }
    })
  }
  set math.equation(numbering: "(1)")
  set footnote(numbering: "*")
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3.6pt, spacing: 3.6pt)
  let author(a) = {
    let contact = ("department", "address", "location", "email", "phone", "fax", "present_address", "note", "orcid").map(k => a.at(k, default: "")).filter(v => v not in (none, ""))
    let ids = aff(a).map(x => numbering("a", units.position(y => y == x) + 1)).join(",")
    [#a.name#if contact.len() > 0 { footnote([#a.name: #contact.join("; ")]) }#if ids != "" { super(ids) }]
  }
  block(width: 100%, sticky: true, {
    set par(first-line-indent: 0pt, justify: false, leading: 4pt, spacing: 4pt)
    align(center, text(size: 16pt, weight: "bold", meta.title))
  })
  if authors.len() > 0 {
    v(10pt)
    block(width: 100%, {
      set text(size: 12pt)
      set par(first-line-indent: 0pt, justify: false, leading: 4.4pt, spacing: 4.4pt)
      align(center, {
        authors.map(author).join([, ], last: [ and ])
        if units.len() > 0 {
          linebreak()
          units.enumerate().map(((i, u)) => [#super(numbering("a", i + 1))#h(2pt)#u]).join(linebreak())
        }
      })
    })
  }
  if "abstract" in slots {
    v(15pt, weak: true)
    heading(numbering: none, outlined: false)[Abstract]
    block({
      set par(first-line-indent: 0pt)
      slots.abstract
    })
  }
  if meta.keywords_list.len() > 0 {
    block({
      set par(first-line-indent: 0pt, justify: false)
      [*Keywords:* #meta.keywords_list.join(", ")]
    })
  }
  if optm { counter(footnote).update(0) }
  set footnote(numbering: if optm { "1" } else { "*" })
  slots.body
  if "appendix" in slots {
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: [Appendix])
    show heading.where(level: 1): h => context {
      block(width: 100%, align(center, [APPENDIX #numbering(h.numbering, ..counter(heading).at(h.location())). #upper(h.body)]))
    }
    slots.appendix
  }
  if "acknowledgements" in slots and not meta.is_blind {
    heading(numbering: none)[Acknowledgments]
    slots.acknowledgements
  }
  if slots.bibliography != none {
    heading(numbering: none)[References]
    render-bib(slots.bibliography, size: 10pt, leading: 4pt, entry-spacing: 4pt)
  }
}
