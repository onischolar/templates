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
  set page(paper: "us-letter", margin: 1in, columns: 2,
    numbering: "1", header: none,
    footer: context align(center, text(size: 9pt, counter(page).display())))
  set columns(gutter: 4.2mm)
  set text(font: if meta.at("is_cjk", default: false) { zh-serif } else { latin-serif },
    size: 10pt, lang: meta.at("lang_code", default: "en"),
    top-edge: 0.8em, bottom-edge: -0.2em, hyphenate: true)
  set par(justify: true, leading: 2pt, spacing: 0pt, first-line-indent: 1em)
  set heading(numbering: (..numbers) => { let ns = numbers.pos(); numbering(if ns.len() == 1 { "I." } else if ns.len() == 2 { "A." } else { "1." }, ns.last()) })
  show heading: set text(font: latin-serif, size: 10pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 1em, below: 0.5em)
  show heading.where(level: 3): set text(style: "italic", weight: "regular")
  set math.equation(numbering: "(1)")
  show figure.where(kind: table): it => { set figure.caption(position: top); it }
  show figure.where(kind: table): set block(breakable: true)
  show figure.caption: set text(size: 8pt)
  show figure.caption: set par(leading: 2pt, first-line-indent: 0pt, justify: false)
  show figure: set par.line(numbering: none)
  show table: set par(leading: 2pt, first-line-indent: 0pt)
  set table(inset: (x: 0.35em, y: 0.3em))
  show footnote.entry: set par.line(numbering: none)
  show link: it => {
    show regex("\\S{30,}"): token => token.text.clusters().chunks(8).map(part => part.join("")).join(sym.zws)
    it
  }
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): set text(weight: "regular")
  show heading.where(level: 2): set text(weight: "regular", style: "italic")
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.where(kind: table): set figure(numbering: "I")

  let summaries = {
    set text(size: 9pt)
    set par(first-line-indent: 0pt, leading: 2pt)
    for (key, label) in (("abstract", "Abstract"), ("abstract-en", "Abstract (English)")) {
      let value = slots.at(key, default: none)
      if filled(value) {
        block(above: 0.8em, below: 0.4em, strong(label))
        block(breakable: true, strong(value))
      }
    }
    for (key, label) in (("keywords_list", "Keywords"), ("keywords_en_list", "Keywords (English)")) {
      let words = meta.at(key, default: ())
      if not filled(words) { words = () }
      words = words.filter(filled)
      if words.len() > 0 { block[#strong(label + ":") #words.join("; ")] }
    }
  }
  let front = {
    set par(first-line-indent: 0pt, justify: false, leading: 0.4em)
    set par.line(numbering: none)
    if filled(title) { align(center, block(above: 0pt, below: 0.8em,
      text(font: latin-serif, size: 24pt, weight: "regular", [#title]))) }
    let byline = ()
    // Authors at the same institution share one number.
    let places = authors.map(a => a.at("affiliation", default: none)).filter(filled).dedup()
    let emails = authors.map(a => a.at("email", default: none)).filter(filled)
    let affiliations = places.enumerate().map(((k, place)) => par(text(size: 8pt, style: "normal", [#super(str(k + 1)) #place])))
    if emails.len() > 0 { affiliations.push(par(text(size: 8pt, style: "normal", emails.map(e => e).join("; ")))) }
    for author in authors {
      let name = author.at("name", default: none)
      let place = author.at("affiliation", default: none)
      let mark = if filled(place) { super(typographic: false, size: 0.6em, baseline: -0.4em, str(places.position(p => p == place) + 1)) } else { [] }
      if filled(name) { byline.push([#name#mark]) }
    }
    if byline.len() > 0 { align(center, block(text(size: 11pt, [#byline.join(", ")]))) }
    align(center, affiliations.join())
  }
  context {
    let height = measure(front, width: 6.5in).height
    if height > 9in - 2 * text.size {
      set page(columns: 1)
      front
    } else if height > 0pt {
      place(top + left, scope: "parent", float: true, clearance: 1em, block(width: 100%, front))
    }
  }
  summaries
  slots.at("body", default: [])
  if filled(slots.at("acknowledgements", default: none)) and not blind {
    heading(numbering: none, [Acknowledgements])
    slots.acknowledgements
  }
  if filled(slots.at("bibliography", default: none)) {
    heading(numbering: none, [References])
    render-bib(slots.bibliography, size: 8pt, leading: 2pt, entry-spacing: 2pt)
  }
  if filled(slots.at("appendix", default: none)) {
    pagebreak(weak: true)
    heading(numbering: none, [Appendix])
    slots.appendix
  }
}
