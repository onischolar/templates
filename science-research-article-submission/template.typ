#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let authors = if meta.is_blind { () } else { meta.authors }
  let units-raw = meta.at("affiliations", default: ()).map(x =>
    if repr(x).starts-with("\"") { x } else { x.name })
  let expand(u) = {
    if u == "" { () }
    else if u in units-raw { (u,) }
    else {
      let k = units-raw.sorted(key: x => 0 - x.len()).find(x => u.starts-with(x + ", "))
      if k == none { u.split(regex(";\\s*")).filter(x => x != "") }
      else { (k,) + expand(u.slice(k.len() + 2)) }
    }
  }
  let affiliations(a) = expand(a.at("affiliation", default: "")).dedup()
  let units = authors.map(affiliations).flatten().dedup()
  let n(u) = str(units.position(x => x == u) + 1)
  let contacts = authors.filter(a => a.at("corresponding", default: false))
  let calls = if meta.is_blind { [] } else {
    for a in contacts {
      let mail = a.at("email", default: "")
      if mail != "" { block(below: 9pt)[#super("*") Corresponding author. Email: #link("mailto:" + mail, mail)] }
    }
    if "equal-contribution" in slots { block(below: 9pt)[#super[†] #slots.at("equal-contribution")] }
  }
  let author-list(with-units: true) = authors.map(a => {
    let mark = if with-units { affiliations(a).map(n).join(",") } else { "" }
    if a.at("corresponding", default: false) { mark += "*" }
    if "equal-contribution" in slots and a.name in meta.at("equal_contributors", default: "").split(";") { mark += "†" }
    [#a.name#if mark != "" { super(mark) }]
  }).join(", ")
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom + center)
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 17pt, all: false), justify: true, leading: 9.7pt, spacing: 9pt)
  set heading(numbering: none)
  show heading: set block(sticky: true, above: 16pt, below: 6pt)
  show heading: set text(weight: "bold", size: 14.3pt)
  show heading.where(level: 2): set text(size: 12pt)
  show heading.where(level: 3): set text(size: 12pt, style: "italic")
  set math.equation(numbering: "(1)", number-align: right)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [: ])
  show figure.caption: set par(first-line-indent: 0pt, justify: true, leading: 7pt)
  show figure.caption: set align(left)
  show figure.caption: cap => {
    if cap.body.has("text") and "." in cap.body.text {
      let parts = cap.body.text.split(".")
      [#if cap.numbering != none { [#cap.supplement #cap.counter.display(cap.numbering)#cap.separator] }#strong(parts.first() + ".")#parts.slice(1).join(".")]
    } else { cap }
  }
  show table: set text(size: 11pt)
  show figure.where(kind: image): f => {
    show regex("\\([a-z]\\)"): token => upper(token.text)
    block(breakable: false, f)
  }
  set table(inset: (x: 3pt, y: 3pt))
  show regex("[!-~]{53,}"): s => s.text.clusters().chunks(10).map(x => x.join("")).join(sym.zws)
  v(53pt)
  align(center)[
    #block(below: 22pt, text(size: 20.7pt, weight: "bold", meta.title))
    #if authors.len() > 0 {
      block(below: 13pt, text(size: 14.3pt, author-list()))
      for u in units { block(below: 14pt, text(size: 11pt)[#super(n(u))#u]) }
      text(size: 11pt, calls)
    }
  ]
  if "abstract" in slots {
    v(16pt)
    pad(x: 20pt, slots.abstract)
    v(13pt)
  }
  slots.body
  if "main-figures" in slots or "main-tables" in slots {
    pagebreak(weak: true)
    slots.at("main-figures", default: [])
    slots.at("main-tables", default: [])
  }
  if slots.bib_entries.len() > 0 {
    pagebreak(weak: true)
    block(sticky: true, below: 10pt, text(size: 17.2pt, weight: "bold")[References and Notes])
    render-bib(slots.bibliography, size: 12pt, leading: 9.7pt, entry-spacing: 10pt)
  }
  let statement(k, title) = {
    if k in slots { block(above: 12pt)[#strong(title + ":") #slots.at(k)] }
  }
  if not meta.is_blind and ("acknowledgements" in slots or "funding" in slots or "author-contributions" in slots or "competing-interests" in slots) {
    heading(level: 1, outlined: false)[Acknowledgments]
    slots.at("acknowledgements", default: [])
    statement("funding", "Funding")
    statement("author-contributions", "Author contributions")
    statement("competing-interests", "Competing interests")
  }
  statement("data-availability", "Data and materials availability")
  if "supplement-list" in slots {
    heading(level: 1, outlined: false)[Supplementary materials]
    slots.at("supplement-list")
  }
  if "supplement-list" in slots or "materials-and-methods" in slots or "appendix" in slots {
    pagebreak(weak: true)
    set page(numbering: "S1")
    counter(page).update(1)
    align(center)[
      #block(below: 13pt, text(size: 17.2pt, weight: "bold")[Supplementary Materials for])
      #block(below: 12pt, text(size: 17.2pt, weight: "bold", meta.title))
      #if authors.len() > 0 { block(below: 6pt, author-list(with-units: false)); text(size: 11pt, calls) }
    ]
    if "supplement-list" in slots {
      block(above: 18pt, below: 6pt, strong[This PDF file includes:])
      slots.at("supplement-list")
    }
    if "separate-supplement" in slots {
      block(above: 18pt, below: 6pt, strong[Other Supplementary Materials for this manuscript:])
      slots.at("separate-supplement")
    }
    pagebreak(weak: true)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: "oni-subfigure")).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering: "S1")
    set math.equation(numbering: "(S1)")
    if "materials-and-methods" in slots {
      heading(level: 1, outlined: false)[Materials and Methods]
      slots.at("materials-and-methods")
    }
    slots.at("appendix", default: [])
  }
}
