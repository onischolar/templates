#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let present(v) = v not in (none, "", [], [ ])
  let s(k) = slots.at(k, default: none)
  let title = meta.at("title", default: "")
  let authors = if meta.at("is_blind", default: false) { () } else { meta.at("authors", default: ()) }
  let aff(a) = a.at("affiliation_list", default: ()).map(u => u.name).filter(present).dedup()
  let units = authors.map(aff).flatten().dedup()
  let symbol(i) = numbering("a", i + 1)
  let corresponding = meta.at("corresponding_contact", default: "")
  let preferred = authors.find(a => a.at("corresponding", default: false) and present(a.at("email", default: "")))
  let contact = if present(corresponding) { corresponding } else if preferred != none { [#preferred.name, #preferred.email] } else { "" }
  let correspondent = if preferred != none { preferred.name } else if authors.len() > 0 { authors.first().name } else { "" }
  let orcids = authors.filter(a => present(a.at("orcid", default: "")))
  let serif = ("Times New Roman",) + latin-serif
  set document(title: title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (top: 55mm, bottom: 42mm, x: 43mm), numbering: none)
  set text(font: serif, size: 10pt, lang: "en", fill: black, top-edge: .8em, bottom-edge: .2em)
  set par(first-line-indent: (amount: 6.3mm, all: false), leading: 2pt, spacing: 2pt, justify: true)
  set heading(numbering: "1.1.")
  show heading: set text(size: 10pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 12pt, below: 6pt, sticky: true)
  show heading.where(level: 1): set block(above: 20pt, below: 8pt)
  show heading.where(level: 2): set text(weight: "regular", style: "italic")
  show heading.where(level: 3): set text(weight: "regular", style: "italic")
  show heading.where(level: 4): set text(weight: "regular", style: "italic")
  show heading.where(level: 5): set text(weight: "regular", style: "italic")
  show heading.where(level: 6): set text(weight: "regular", style: "italic")
  set footnote(numbering: "1")
  show footnote.entry: set text(size: 8pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt)
  set table(inset: (x: 2.5pt, y: 3pt), align: left + top)
  show table.cell: set text(size: 8pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt)
  set figure(gap: 5pt)
  show figure: set block(above: 12pt, below: 12pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 8pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt, justify: true)
  show figure.caption: c => context {
    let tag = if c.numbering == none { [] } else { strong[#c.supplement #c.counter.display(c.numbering).] }
    let full = [#tag #c.body]
    layout(size => block(width: 100%, sticky: c.kind == table, align(if measure(full).width <= size.width { center } else { left }, full)))
  }
  set math.equation(numbering: "(1)", number-align: right, supplement: [Eq.])
  show ref: r => if r.element != none and r.element.func() == math.equation and r.element.numbering != none {
    link(r.target, context [Eq. #numbering(r.element.numbering, ..counter(math.equation).at(r.element.location()))])
  } else { r }
  v(24pt)
  block(width: 100%, sticky: true, below: 16pt, {
    set text(size: 20pt, weight: "regular")
    set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
    align(center, title)
  })
  if authors.len() > 0 {
    block(width: 100%, below: 2pt, {
      set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
      align(center, authors.map(a => {
        let id = aff(a).map(u => symbol(units.position(x => x == u))).join(",")
        let note = a.name == correspondent and present(contact)
        [#a.name#if id != "" { super(id) }#if note{footnote([Corresponding author: #contact])}]
      }).join([, ], last: [ and ]))
    })
    for (i, u) in units.enumerate() {
      block(width: 100%, above: 0pt, below: 1pt, {
        set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
        align(center, [#super(symbol(i)) #emph(u)])
      })
    }
    if orcids.len() > 0 {
      block(width: 100%, {
        set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
        align(center, [ORCiD ID: #orcids.map(a => [#a.name #a.orcid]).join([, ])])
      })
    }
  }
  if present(s("abstract")) or meta.at("keywords_list", default: ()).len() > 0 {
    block(width: 100%, inset: (x: 15mm), above: 24pt, below: 10pt, {
      set text(size: 8pt)
      set par(first-line-indent: 0pt, leading: 2pt, spacing: 4pt, justify: true)
      if present(s("abstract")) { [#strong[Abstract.] #s("abstract")] }
      if meta.at("keywords_list", default: ()).len() > 0 {
        parbreak()
        [#strong[Keywords.] #meta.keywords_list.join(", ")]
      }
    })
  }
  s("body")
  if present(s("acknowledgements")) and not meta.at("is_blind", default: false) {
    heading(numbering: none)[Acknowledgements]
    s("acknowledgements")
  }
  if present(s("appendix")) {
    heading(numbering: none)[Appendix]
    {
      set heading(numbering: "A.1.")
      counter(heading).update(0)
      s("appendix")
    }
  }
  if present(s("bibliography")) or present(s("bib_manual")) or slots.at("bib_entries", default: ()).len() > 0 {
    heading(numbering: none)[References]
    render-bib(s("bibliography"), size: 8pt, leading: 1.5pt, entry-spacing: 2pt, hanging-indent: 1.6em)
  }
}
