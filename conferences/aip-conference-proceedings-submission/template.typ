#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let authors = if meta.is_blind { () } else { meta.authors }
  let aff(a) = a.affiliation_list.map(u => if u.at("name_en", default: "") != "" { u.name_en } else { u.name }).filter(x => x != "").dedup()
  let units = authors.map(aff).flatten().dedup()
  let emails = authors.filter(a => a.at("email", default: "") != "")
  let author(a) = {
    let ids = if units.len() <= 1 { () } else { aff(a).map(x => str(units.position(y => y == x) + 1)) }
    let e = emails.position(u => u.name == a.name and u.email == a.at("email", default: ""))
    let marks = ids + if e != none { (numbering("a)", e + 1),) } else { () }
    [#a.name#if marks.len() > 0 { super(marks.join(", ")) }]
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: (top: 1in, left: 1in, bottom: 1.18in, right: 1in))
  set text(font: latin-serif, size: 10pt, lang: "en", region: "US", top-edge: .8em, bottom-edge: .2em)
  set par(first-line-indent: (amount: 14.4pt, all: true), leading: 3.55pt, spacing: 3.55pt, justify: true)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 12pt, below: 12pt, sticky: true)
  show heading.where(level: 1): h => block(width: 100%, above: 12pt, below: 12pt, sticky: true, align(center, upper(h.body)))
  show heading.where(level: 2): h => block(width: 100%, above: 12pt, below: 12pt, sticky: true, align(center, h.body))
  show heading.where(level: 3): set text(size: 10pt, weight: "regular", style: "italic")
  show heading.where(level: 3): h => block(width: 100%, above: 12pt, below: 12pt, sticky: true, align(center, h.body))
  show heading.where(level: 4): set text(size: 10pt, weight: "regular", style: "italic")
  show heading.where(level: 4): h => block(width: 100%, above: 12pt, below: 12pt, sticky: true, align(center, h.body))
  show heading.where(level: 5): set text(size: 10pt, weight: "regular", style: "italic")
  show heading.where(level: 5): h => block(width: 100%, above: 12pt, below: 12pt, sticky: true, align(center, h.body))
  show heading.where(level: 6): set text(size: 10pt, weight: "regular", style: "italic")
  show heading.where(level: 6): h => block(width: 100%, above: 12pt, below: 12pt, sticky: true, align(center, h.body))
  set table(align: (x, y) => if x == 0 { left + top } else { center + top }, inset: (x: 4pt, y: 2pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 3.55pt, spacing: 3.55pt)
  set figure(gap: 6pt)
  show figure: set block(above: 11.6pt, below: 11.6pt)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [. ])
  show figure.caption: set text(size: 9pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 3.2pt, spacing: 3.2pt, justify: false)
  show figure.caption: c => context {
    let n = if c.numbering == none { [] } else { strong[#upper(c.supplement) #c.counter.display(c.numbering).] }
    block(width: 100%, above: 0pt, below: if c.kind == table { 4pt } else { 0pt }, sticky: c.kind == table, align(center, [#n #c.body]))
  }
  set math.equation(numbering: "(1)")
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  // Word title's reserved initial space shown in current-format sample; later pages keep normal 1-inch top.
  v(60pt)
  block(width: 100%, sticky: true, {
    set text(size: 18pt, weight: "bold")
    set par(first-line-indent: 0pt, leading: 6.2pt, spacing: 6.2pt, justify: false)
    align(center, meta.title)
  })
  if authors.len() > 0 {
    v(12pt)
    block(width: 100%, {
      set par(first-line-indent: 0pt, justify: false, leading: 5pt, spacing: 5pt)
      align(center, text(size: 14pt, authors.map(author).join([, ], last: [ and ])))
    })
    if units.len() > 0 {
      v(12pt)
      block(width: 100%, {
        set text(size: 10pt, style: "italic")
        set par(first-line-indent: 0pt, leading: 3.55pt, spacing: 3.55pt, justify: false)
        align(center, units.enumerate().map(((i, u)) => [#if units.len() > 1 { super(str(i + 1)) }#u]).join(linebreak()))
      })
    }
    if emails.len() > 0 {
      v(11.5pt)
      block(width: 100%, {
        set text(size: 10pt, style: "italic")
        set par(first-line-indent: 0pt, leading: 3.55pt, spacing: 3.55pt, justify: false)
        align(center, emails.enumerate().map(((i, a)) => [#super(numbering("a)", i + 1)) #if a.at("corresponding", default: false) {[Corresponding author: ]}#a.email]).join(linebreak()))
      })
    }
  }
  if "abstract" in slots {
    v(15pt)
    block({
      set text(size: 9pt)
      set par(first-line-indent: 0pt, leading: 3.2pt, spacing: 3.2pt, justify: true)
      pad(x: .2in, [*Abstract.* #slots.abstract])
    })
    v(8pt, weak: true)
  }
  slots.body
  if "appendix" in slots { slots.appendix }
  if "acknowledgements" in slots and not meta.is_blind {
    heading[ACKNOWLEDGMENTS]
    slots.acknowledgements
  }
  if slots.bibliography != none {
    heading[REFERENCES]
    render-bib(slots.bibliography, size: 10pt, leading: 3.55pt, entry-spacing: 3.55pt)
  }
}
