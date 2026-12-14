#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let filled(value) = value != none and value != "" and value != [] and value != ()
  let blind = meta.at("is_blind", default: false)
  let title = meta.at("title", default: "")
  let authors = if blind { () } else { meta.at("authors", default: ()) }
  if not filled(authors) { authors = () }
  set document(title: if filled(title) { title } else { none },
    author: authors.map(a => a.at("name", default: "")).filter(filled))
  set page(paper: "a4", margin: (x: 15mm, y: 25mm), columns: 2,
    numbering: none, header: none, footer: none)
  set columns(gutter: 5mm)
  set text(font: if meta.at("is_cjk", default: false) { zh-serif } else { latin-serif }, size: 10pt,
    lang: meta.at("lang_code", default: "en"), top-edge: 0.8em, bottom-edge: -0.2em, hyphenate: true)
  set par(justify: true, leading: 2pt, spacing: 8pt, first-line-indent: 0pt)
  set heading(numbering: "1.1")
  show heading: set text(font: latin-serif, size: 10pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 1em, below: 0.5em)
  show heading.where(level: 1): set text(size: 10pt)
  show heading.where(level: 2): set text(size: 10pt)
  show heading.where(level: 3): set text(style: "italic")
  set math.equation(numbering: "(1)")
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set block(breakable: true)
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.caption: set text(font: latin-serif, size: 10pt)
  show figure.caption: set par(leading: 2pt, first-line-indent: 0pt, justify: false)
  show figure: set par.line(numbering: none)
  show table: set par(leading: 2pt, first-line-indent: 0pt)
  set table(inset: (x: 0.35em, y: 0.3em))
  show footnote.entry: set par.line(numbering: none)
  show link: it => {
    show regex("\\S{30,}"): token => token.text.clusters().chunks(8).map(part => part.join("")).join(sym.zws)
    it
  }

  set text(hyphenate: false)
  set heading(outlined: false)
  show heading.where(level: 1): upper
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set text(weight: "regular", style: "italic")
  show figure.where(kind: table): it => {
    show figure.caption: underline
    it
  }

  let summaries = {
    line(length: 100%, stroke: 0.5pt)
    v(8pt)
    for (key, label) in (("abstract", "Abstract"), ("abstract-en", "Abstract (English)")) {
      let value = slots.at(key, default: none)
      if filled(value) {
        set par(first-line-indent: 0pt)
        block(above: 0.8em, below: 0.4em, strong(label))
        block(breakable: true, value)
      }
    }
    for (key, label) in (("keywords_list", "Keywords"), ("keywords_en_list", "Keywords (English)")) {
      let words = meta.at(key, default: ())
      if not filled(words) { words = () }
      words = words.filter(filled)
      if words.len() > 0 { block[#strong(label + ":") #words.join("; ")] }
    }
    v(8pt)
    line(length: 100%, stroke: 0.5pt)
  }

  let front = {
    v(10mm)
    set par(first-line-indent: 0pt, justify: false)
    if filled(title) { align(center, block(above: 0pt, below: 0.8em,
      text(font: latin-serif, size: 14pt, weight: "bold", [#title]))) }
    let byline = ()
    // Authors at the same institution share one number.
    let places = authors.map(a => a.at("affiliation", default: none)).filter(filled).dedup()
    let emails = authors.map(a => a.at("email", default: none)).filter(filled)
    let affiliations = places.enumerate().map(((k, place)) => par(text(size: 10pt, [#super(str(k + 1)) #place])))
    if emails.len() > 0 { affiliations.push(par(text(size: 10pt, emails.map(e => e).join("; ")))) }
    for author in authors {
      let name = author.at("name", default: none)
      let place = author.at("affiliation", default: none)
      let mark = if filled(place) { super(typographic: false, size: 0.6em, baseline: -0.4em, str(places.position(p => p == place) + 1)) } else { [] }
      if filled(name) { byline.push([#name#mark]) }
    }
    if byline.len() > 0 { block(text(size: 10pt, [#byline.join(", ")])) }
    affiliations.join()

    summaries
  }
  context {
    let height = measure(front, width: 150mm).height
    if height > 247mm - 20pt {
      set page(columns: 1)
      align(center, block(width: 150mm, front))
    } else if height > 0pt {
      place(top + left, scope: "parent", float: true, clearance: 1em, block(width: 100%, align(center, block(width: 150mm, front))))
    }
  }
  slots.at("body", default: [])

  if filled(slots.at("acknowledgements", default: none)) and not blind {
    heading(numbering: none, [Acknowledgements])
    slots.acknowledgements
  }
  if filled(slots.at("bibliography", default: none)) {
    heading(numbering: none, [References])
    render-bib(slots.bibliography, size: 10pt, leading: 2pt, entry-spacing: 2pt)
  }
  if filled(slots.at("appendix", default: none)) {
    heading(numbering: none, [Appendix])
    slots.appendix
  }
}
