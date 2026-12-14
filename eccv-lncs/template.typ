#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let filled(value) = value != none and value != "" and value != [] and value != ()
  let blind = meta.at("is_blind", default: false)
  let title = meta.at("title", default: "")
  let paper-id = meta.at("paper_id", default: none)
  let authors = meta.at("authors", default: ())
  if blind or not filled(authors) { authors = () }
  set document(title: if filled(title) { title } else { none },
    author: authors.map(a => a.at("name", default: "")).filter(filled))
  set page(width: if blind { 146mm } else { 8.5in },
    height: if blind { 217mm } else { 11in }, columns: 1,
    margin: if blind { 12mm } else {
      (left: 1in + 63pt, right: 8.5in - 1in - 63pt - 122mm,
        top: 1in + 44pt, bottom: 11in - 1in - 44pt - 193mm)
    }, numbering: none, footer: none, header: context {
      if counter(page).get().first() > 1 { align(center,
        text(size: 9pt, [ECCV 2026#if blind { [ Submission] }#if filled(paper-id) { [ #paper-id] } #h(1fr) #counter(page).display()])) }
    }, header-ascent: if blind { 5mm } else { 16pt })
  set text(font: if meta.at("is_cjk", default: false) { zh-serif } else { latin-serif },
    size: 10pt, lang: meta.at("lang_code", default: "en"),
    top-edge: 0.8em, bottom-edge: -0.2em, hyphenate: true)
  set par(justify: true, leading: 2pt, spacing: 0pt, first-line-indent: 15pt)
  set heading(numbering: "1.1")
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 18pt, below: 9pt)
  show heading.where(level: 2): set text(size: 10pt)
  show heading.where(level: 2): set block(above: 15pt, below: 7pt)
  show heading.where(level: 3): set heading(numbering: none)
  show heading.where(level: 3): set text(size: 10pt)
  show heading.where(level: 4): set heading(numbering: none)
  show heading.where(level: 4): set text(size: 10pt, weight: "regular", style: "italic")
  set math.equation(numbering: "(1)")
  set figure(supplement: [Fig.])
  show figure.where(kind: table): set figure(supplement: [Table])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set block(breakable: true)
  show figure.caption: set text(size: 9pt)
  show figure.caption: set par(leading: 2pt, first-line-indent: 0pt)
  show figure: set par.line(numbering: none)
  show table: set par(leading: 2pt, first-line-indent: 0pt)
  set table(inset: (x: 0.35em, y: 0.3em))
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par.line(numbering: none)
  show link: it => {
    show regex("\\S{30,}"): token => token.text.clusters().chunks(8).map(part => part.join("")).join(sym.zws)
    it
  }
  set par.line(numbering: if blind { n => text(font: latin-sans, size: 7pt, fill: rgb("4865a9"),
    if n < 10 { "00" + str(n) } else if n < 100 { "0" + str(n) } else { str(n) })
  } else { none }, number-clearance: 4.5mm)

  {
    set par(first-line-indent: 0pt, justify: false, leading: 2pt)
    if filled(title) { align(center, block(above: 0pt, below: 8mm,
      text(size: 14pt, weight: "bold", [#title]))) }
    if blind { align(center, [Anonymous ECCV 2026 Submission]); if filled(paper-id) { align(center, block(above: 3.5mm, text(size: 9pt, [Paper ID #paper-id]))) } }
    let byline = ()
    // Authors at the same institution share one number.
    let places = authors.map(a => a.at("affiliation", default: none)).filter(filled).dedup()
    let emails = authors.map(a => a.at("email", default: none)).filter(filled)
    let affiliations = places.enumerate().map(((k, place)) => par(text(size: 9pt, [#super(str(k + 1)) #place])))
    if emails.len() > 0 { affiliations.push(par(text(size: 9pt, emails.map(e => link("mailto:" + e, e)).join("; ")))) }
    for author in authors {
      let name = author.at("name", default: none)
      let place = author.at("affiliation", default: none)
      let mark = if filled(place) { super(typographic: false, size: 0.6em, baseline: -0.4em, str(places.position(p => p == place) + 1)) } else { [] }
      if filled(name) { byline.push([#name#mark]) }
    }
    if byline.len() > 0 { align(center, block(below: 3.5mm, [#byline.join(", ")])) }
    align(center, affiliations.join())
  }
  for (key, label) in (("abstract", "Abstract"), ("abstract-en", "Abstract (English)")) {
    let value = slots.at(key, default: none)
    if filled(value) {
      block(inset: (x: 10mm), above: 12pt, below: 12pt, {
        set text(size: 9pt)
        set par(first-line-indent: 0pt, leading: 2pt)
        [#strong(label + ".") #value]
      })
    }
  }
  for (key, label) in (("keywords_list", "Keywords"), ("keywords_en_list", "Keywords (English)")) {
    let words = meta.at(key, default: ())
    if not filled(words) { words = () }
    words = words.filter(filled)
    if words.len() > 0 { block(inset: (x: 10mm), below: 12pt,
      text(size: 9pt, [#strong(label + ":") #words.join(" · ")])) }
  }
  slots.at("body", default: [])
  if filled(slots.at("acknowledgements", default: none)) and not blind {
    heading(numbering: none, [Acknowledgements])
    slots.acknowledgements
  }
  if filled(slots.at("bibliography", default: none)) {
    heading(numbering: none, [References])
    render-bib(slots.bibliography, size: 9pt, leading: 2pt, entry-spacing: 0pt)
  }
  if filled(slots.at("appendix", default: none)) {
    heading(numbering: none, [Appendix])
    slots.appendix
  }
}
