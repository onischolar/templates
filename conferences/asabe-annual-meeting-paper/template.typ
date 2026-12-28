#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], [ ])
  let authors = if meta.is_blind { () } else { meta.authors }
  let affiliations(a) = a.at("affiliation_list", default: ()).map(u => if u.at("name_en", default: "") != "" { u.name_en } else { u.name }).filter(u => u != "").dedup()
  let units = authors.map(affiliations).flatten().dedup()
  let marks(a) = affiliations(a).map(u => str(units.position(x => x == u) + 1)).join(",")
  let sec(k, title, lev: 1) = {
    if has(s(k)) {
      heading(level: lev, numbering: none, outlined: false, title)
      s(k)
    }
  }
  let bib(size: 10pt, lead: 3pt) = {
    if has(s("bibliography")) {
      heading(level: 1, numbering: none, outlined: false)[References]
      render-bib(s("bibliography"), size: size, leading: lead, entry-spacing: lead, hanging-indent: 12pt)
    }
  }

  let index = g("include_index", d: false) and not meta.is_blind
  let no = g("paper_number")
  set document(title: if has(meta.title) { meta.title } else { "ASABE AIM paper" }, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: (top: 36pt, bottom: 48.25pt, x: 59.75pt), numbering: none)
  set text(font: ("Times New Roman",) + latin-serif, size: 10pt, lang: "en", top-edge: 0.8em, bottom-edge: -0.2em)
  set par(first-line-indent: (amount: 12pt, all: true), leading: 2pt, spacing: 2pt, justify: true)

  set heading(numbering: none)
  show heading: set par(first-line-indent: 0pt, leading: 2pt, spacing: 3pt, justify: false)
  show heading: set block(above: 12pt, below: 6pt, sticky: true)
  show heading.where(level: 1): set text(size: 14pt, weight: "bold")
  show heading.where(level: 2): set text(size: 12pt, weight: "bold")
  show heading.where(level: 3): set text(size: 12pt, weight: "bold", style: "italic")
  show heading.where(level: 4): set text(size: 12pt, weight: "regular", style: "italic")
  show heading.where(level: 2): set block(above: 11pt, below: 6pt)
  show heading.where(level: 3): set block(above: 6pt, below: 4pt)
  show heading.where(level: 4): set block(above: 6pt, below: 4pt)
  set figure(gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [Figure])
  show figure.where(kind: table): set figure(supplement: [Table])
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [. ])
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt, spacing: 3pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption: set text(size: 10pt, weight: "bold")
  show figure.caption.where(position: top): set block(sticky: true)
  show table: set text(size: 8pt)
  show table: set par(leading: 2pt, spacing: 3pt, first-line-indent: 0pt)
  set table(inset: (x: 3pt, y: 4pt))
  set math.equation(numbering: "(1)")
  show footnote.entry: set text(size: 8pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)

  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set text(size: 10pt)
  show heading.where(level: 3): set text(size: 10pt)
  show heading.where(level: 4): set text(size: 10pt)
  show figure.caption: set text(size: 8pt, weight: "bold")
  if index and authors.len() > 0 {
    block(width: 100%, above: 0pt, below: 6pt, text(size: 12pt, weight: "bold")[Indexing Boxes])
    for (i, a) in authors.enumerate() {
      block(above: 6pt, below: 3pt, sticky: true, text(weight: "bold", [Author #(i + 1)]))
      grid(columns: (29%, 71%), stroke: 0.5pt, inset: 4pt, align: left + top,
        [Full name], a.name,
        [Affiliation], affiliations(a).join("; "),
        [E-mail], a.at("email", default: ""),
        [Contact author?], if a.at("corresponding", default: false) { "Yes" } else { "No" },
        [ORCID], a.at("orcid", default: ""),
      )
    }
    if has(no) { block(above: 8pt, [Paper number: #no]) }
    pagebreak(weak: true)
    counter(page).update(1)
  }
  set page(footer: context align(right,text(size:8pt,counter(page).display("1"))))
  if has(meta.title) {
    grid(columns: (1fr, 1fr), gutter: 8pt, align: left + top,
      image("asabe-logo.jpeg", width: 95%, alt: "American Society of Agricultural and Biological Engineers"),
      {
        set par(first-line-indent: 0pt, leading: 2pt, spacing: 3pt, justify: false)
        block(above: 12pt, below: 3pt, text(size: 14pt, weight: "bold", style: "italic")[An ASABE Meeting Presentation])
        if has(g("paper_doi")) and not meta.is_blind { block(text(size: 11pt, weight: "bold", style: "italic", [DOI: #g("paper_doi")])) }
        if has(no) and not meta.is_blind { block(text(size: 11pt, weight: "bold", style: "italic", [Paper Number: #no])) }
      },
    )
    v(12pt)
  }
  if has(meta.title) {
    block(width: 100%, inset: (x: 36pt), above: 5pt, below: 18pt, align(center, text(size: 16pt, weight: "bold", meta.title)))
  }
  if authors.len() > 0 {
    block(width: 100%, below: 4pt, align(center, text(size: 11pt, weight: "bold", authors.map(a => [#a.name#if marks(a) != "" { super(marks(a)) }]).join(", "))))
    for (i, u) in units.enumerate() {
      block(width: 100%, below: 3pt, align(center, text(size: 9pt, [#super(str(i + 1)) #u])))
    }
  }
  if has(meta.title) {
    block(width: 100%, above: 12pt, below: 6pt, align(center, text(size: 12pt, weight: "bold")[
      Written for presentation at the#linebreak()
      #g("meeting_year", d: "2027") ASABE Annual International Meeting#linebreak()
      Sponsored by ASABE#linebreak()
      #g("meeting_location", d: "New Orleans, Louisiana, USA")#linebreak()
      #g("meeting_dates", d: "July 18–21, 2027")
    ]))
  }
  if has(s("prior-presentation")) and not meta.is_blind { block(above: 3pt, below: 3pt, text(size: 10pt, s("prior-presentation"))) }
  if has(s("abstract")) {
    block(above: 6pt, below: 3pt, {
      set par(first-line-indent: 0pt)
      [*Research overview.* #emph(s("abstract"))]
    })
  }
  if meta.keywords_list.len() > 0 { block(above: 3pt, below: 18pt, [*Keywords.* #emph(meta.keywords_list.join(", "))]) }
  if not meta.is_blind and has(s("presentation-notice")) {
    place(bottom, float: true, clearance: 6pt, block(width: 100%, stroke: .5pt, inset: 4pt, {
      set text(size: 8pt)
      set par(leading: 2pt, first-line-indent: 0pt, spacing: 3pt)
      s("presentation-notice")
    }))
  }
  s("body")

    if not meta.is_blind {
      sec("acknowledgements", [Acknowledgements])
      sec("funding", [Funding])
      sec("author-contributions", [Author Contributions])
    }
    sec("competing-interests", [Competing Interests])
    sec("data-availability", [Data Availability])

  bib(size: 9pt, lead: 2pt)
  sec("nomenclature", [Nomenclature])
  if has(s("appendix")) { s("appendix") }

}
