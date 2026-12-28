#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let authors = if meta.is_blind { () } else { meta.authors }
  let aff(a) = a.affiliation_list.map(u => if u.at("name_en", default: "") != "" { u.name_en } else { u.name }).filter(x => x != "").dedup()
  let units = authors.map(aff).flatten().dedup()
  let mails = authors.filter(a => a.at("email", default: "") != "")
  let author(a) = {
    let ids = aff(a).map(x => str(units.position(y => y == x) + 1))
    let mark = if a.at("corresponding", default: false) { "*" } else { "" }
    [#a.name#if (ids.len() > 0 and units.len() > 1) or mark != "" { super(ids.join(",") + mark) }]
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  // The Word file: A4, 2268/1440/1531/1440 twips, no headers or folios.
  set page(paper: "a4", margin: (top: 113.4pt, bottom: 76.55pt, left: 72pt, right: 72pt))
  set text(font: ("Cambria",) + latin-serif, size: 11pt, lang: "en", region: "GB", top-edge: 0.8em, bottom-edge: 0.2em)
  set par(first-line-indent: (amount: 21.25pt, all: false), leading: 5.1pt, spacing: 5.1pt, justify: true)
  set heading(numbering: "1.1")
  show heading: set text(size: 11pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 23.2pt, below: 11.2pt, sticky: true)
  show heading.where(level: 1): h => context {
    block(width: 100%, above: 23.2pt, below: 11.2pt, sticky: true, if h.numbering == none { h.body } else { [#numbering(h.numbering, ..counter(heading).at(h.location())). #h.body] })
  }
  show heading.where(level: 2): set text(weight: "regular", style: "italic")
  show heading.where(level: 2): set block(above: 12pt, below: 5.1pt)
  show heading.where(level: 3): set text(weight: "regular", style: "italic")
  show heading.where(level: 3): set block(above: 12pt, below: 5.1pt)
  show heading.where(level: 4): set text(weight: "regular", style: "italic")
  show heading.where(level: 4): set block(above: 12pt, below: 5.1pt)
  show heading.where(level: 5): set text(weight: "regular", style: "italic")
  show heading.where(level: 5): set block(above: 12pt, below: 5.1pt)
  show heading.where(level: 6): set text(weight: "regular", style: "italic")
  show heading.where(level: 6): set block(above: 12pt, below: 5.1pt)
  set table(align: (x, y) => if x == 0 { left + top } else { center + top }, inset: (x: 4pt, y: 5pt))
  show table.cell: set text(size: 10pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.6pt, spacing: 4.6pt)
  set figure(gap: 6pt)
  show figure: set block(above: 9pt, below: 9pt)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [. ])
  show figure.caption: set text(size: 10pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.6pt, spacing: 4.6pt)
  show figure.caption: c => context {
    let num = if c.numbering == none { [] } else { strong[#c.supplement #c.counter.display(c.numbering).] }
    block(width: 100%, above: 0pt, below: if c.kind == table { 5pt } else { 0pt }, sticky: c.kind == table, align(left, [#num #c.body]))
  }
  set math.equation(numbering: "(1)")
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2.5pt, spacing: 2.5pt)
  block(width: 100%, sticky: true, {
    set text(font: ("Arial",) + latin-sans, size: 18pt, weight: "bold")
    set par(first-line-indent: 0pt, leading: 8pt, spacing: 8pt, justify: false)
    meta.title
  })
  if authors.len() > 0 {
    v(24pt)
    block(width: 100%, {
      set par(first-line-indent: 0pt, leading: 5.1pt, spacing: 5.1pt, justify: false)
      pad(left: 70.9pt, {
        block(text(weight: "bold", authors.map(author).join([, ], last: [ and ])))
        if units.len() > 0 {
          v(12pt)
          set text(size: 10pt)
          set par(leading: 4.6pt, spacing: 4.6pt)
          units.enumerate().map(((i, u)) => [#if units.len() > 1 { super(str(i + 1)); h(2pt) }#u]).join(linebreak())
        }
        if mails.len() > 0 {
          v(12pt)
          text(size: 10pt)[#if mails.any(a => a.at("corresponding", default: false)) { super("*") }E-mail: #mails.map(a => a.email).join("; ")]
        }
      })
    })
  }
  if "abstract" in slots {
    v(12pt)
    block(width: 100%, {
      set par(first-line-indent: 0pt, leading: 5.1pt, spacing: 5.1pt, justify: true)
      pad(left: 70.9pt, [*Abstract.* #slots.abstract])
    })
    v(10mm, weak: true)
  }
  slots.body
  if "acknowledgements" in slots and not meta.is_blind {
    heading(numbering: none)[Acknowledgments]
    slots.acknowledgements
  }
  if "appendix" in slots {
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: [Appendix])
    slots.appendix
  }
  if slots.bibliography != none {
    heading(numbering: none)[References]
    render-bib(slots.bibliography, size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt)
  }
}
