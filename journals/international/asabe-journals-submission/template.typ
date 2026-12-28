#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {
    let review-slots = slots
    for (original, anonymous) in (("data-availability", "anonymous-data-availability"),) {
      let _ = review-slots.remove(original, default: none)
      if anonymous in slots { review-slots.insert(original, slots.at(anonymous)) }
    }
    review-slots
  } else { slots }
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

  let working = not meta.is_blind
  set document(title: if has(meta.title) { meta.title } else { "ASABE manuscript" }, author: if working { authors.map(a => a.name) } else { () })
  set page(paper: "us-letter", margin: (top: 36pt, bottom: 60pt, x: 60pt), numbering: none,
    footer: context {
      set text(size: 9pt)
      [ASABE Journal Template January 2023 #h(1fr)#counter(page).display("1")]
    })
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, top-edge: 1em, bottom-edge: 0pt, lang: "en")
  set par(first-line-indent: (amount: 12pt, all: true), leading: 12pt, spacing: 12pt, justify: true)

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

  // Set line-number scope in outer document, not conditional group.
  set par.line(numbering: if g("line_numbers", d: true) { "1" } else { none }, numbering-scope: "document", number-align: right, number-clearance: 6pt)
  show figure: set par.line(numbering: none)
  show table: set par.line(numbering: none)
  show heading: set par.line(numbering: none)
  show heading.where(level: 1): set text(weight: "bold", size: 14pt)
  let asabe-smallcaps(c) = {
    show regex("[a-z]+"): r => text(size: .8em, upper(r.text))
    c
  }
  show heading.where(level: 1): asabe-smallcaps
  show heading.where(level: 2): asabe-smallcaps
  show heading.where(level: 1): set block(above: 22pt, below: 6pt)
  show figure.caption: set align(left)
  show figure.caption: set block(width: 100%)
  if has(meta.title) {
    block(width: 100%, above: 0pt, below: 12pt, align(center, text(size: 18pt, asabe-smallcaps(meta.title))))
  }
  if working and authors.len() > 0 {
    block(width: 100%, below: 6pt, align(center, authors.map(a => a.name).join(", ")))
    for u in units { block(width: 100%, align(center, text(size: 11pt, u))) }
    for a in authors.filter(a => a.at("email", default: "") != "") { block(width: 100%, align(center, text(size: 10pt, a.email))) }
  }
  if has(s("highlights")) {
    block(width: 100%, fill: rgb("#d9d9d9"), inset: 5pt, above: 4pt, below: 8pt, {
      set text(size: 10pt)
      set par(first-line-indent: 0pt, leading: 1pt, spacing: 3pt)
      text(weight: "bold")[Highlights]
      parbreak()
      s("highlights")
    })
  }
  if has(s("abstract")) {
    block(above: 12pt, below: 3pt, {
      set par(first-line-indent: 0pt)
      [*Abstract.* #emph(s("abstract"))]
    })
  }
  if meta.keywords_list.len() > 0 {
    block(above: 3pt, below: 12pt, [*Keywords.* #meta.keywords_list.join(", ")])
  }
  s("body")
  if working {
    sec("acknowledgements", [Acknowledgements])
    sec("funding", [Funding])
    sec("author-contributions", [Author Contributions])
  }
  if working { sec("competing-interests", [Competing Interests]) }
  sec("data-availability", [Data Availability])
  bib(size: 11pt, lead: 11pt)
  sec("nomenclature", [Nomenclature])
  if has(s("appendix")) { s("appendix") }
}
