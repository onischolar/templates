#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let filled(value) = value != none and value != "" and value != [] and value != ()
  let blind = meta.at("is_blind", default: false)
  let paper-id = meta.at("paper_id", default: none)
  let title = meta.at("title", default: "")
  let authors = meta.at("authors", default: ())
  if blind or not filled(authors) { authors = () }
  set document(title: if filled(title) { title } else { none },
    author: authors.map(a => a.at("name", default: "")).filter(filled))
  set page(paper: "us-letter", margin: (x: 0.7in, top: 0.7in, bottom: 1in),
    columns: 2, numbering: "1", header: none,
    footer: context if blind { align(center, text(size: 9pt, counter(page).display())) })
  set columns(gutter: 0.1in)
  set text(font: if meta.at("is_cjk", default: false) { zh-serif } else { latin-serif },
    size: 10pt, lang: meta.at("lang_code", default: "en"),
    top-edge: 0.8em, bottom-edge: -0.2em, hyphenate: true)
  set par(justify: true, leading: 2pt, spacing: 0pt, first-line-indent: 10pt)
  set heading(numbering: (..numbers) => {
    let n = numbers.pos()
    if n.len() == 1 { numbering("I.", n.last()) }
    else if n.len() == 2 { numbering("A.", n.last()) }
    else { numbering("1)", n.last()) }
  })
  show heading: set text(size: 10pt, weight: "regular")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 12pt, below: 6pt)
  show heading.where(level: 1): set text(size: 12pt)
  show heading.where(level: 1): it => align(center, smallcaps(it))
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(style: "italic")
  set math.equation(numbering: "(1)")
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set block(breakable: true)
  show figure.caption: set text(size: 9pt)
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.where(kind: table): set figure(numbering: "I")
  show figure.caption: set par(leading: 2pt, first-line-indent: 0pt, justify: false)
  show figure: set par.line(numbering: none)
  show table: set par(leading: 2pt, first-line-indent: 0pt)
  set table(inset: (x: 0.35em, y: 0.3em))
  show footnote.entry: set text(size: 8pt)
  show footnote.entry: set par.line(numbering: none)
  show link: it => {
    show regex("\\S{30,}"): token => token.text.clusters().chunks(8).map(part => part.join("")).join(sym.zws)
    it
  }
  set par.line(numbering: none, number-clearance: 5pt)

  let front = {
    set par(first-line-indent: 0pt, justify: false, leading: 3pt)
    if filled(title) { align(center, block(above: 0pt, below: 12pt,
      text(font: latin-serif, size: 24pt, weight: "regular", [#title]))) }
    if blind { align(center, block(below: 10pt, [HPCA — Confidential Draft#if filled(paper-id) [ — Paper #paper-id]])) }
    let byline = ()
    // Authors at the same institution share one number.
    let places = authors.map(a => a.at("affiliation", default: none)).filter(filled).dedup()
    let emails = authors.map(a => a.at("email", default: none)).filter(filled)
    let affiliations = places.enumerate().map(((k, place)) => par(text(size: 10pt, [#super(str(k + 1)) #place])))
    if emails.len() > 0 { affiliations.push(par(text(size: 10pt, emails.map(e => link("mailto:" + e, e)).join("; ")))) }
    for author in authors {
      let name = author.at("name", default: none)
      let place = author.at("affiliation", default: none)
      let mark = if filled(place) { super(typographic: false, size: 0.6em, baseline: -0.4em, str(places.position(p => p == place) + 1)) } else { [] }
      if filled(name) { byline.push([#name#mark]) }
    }
    if byline.len() > 0 { align(center, block(text(font: latin-serif, size: 11pt, [#byline.join(", ")]))) }
    align(center, affiliations.join())
  }
  context {
    let height = measure(front, width: 7.1in).height
    if height > 9.3in - 18pt {
      set page(columns: 1)
      front
    } else if height > 0pt {
      place(top + left, scope: "parent", float: true, clearance: 12pt, block(width: 100%, front))
    }
  }
  for (key, label) in (("abstract", "Abstract"), ("abstract-en", "Abstract (English)")) {
    let value = slots.at(key, default: none)
    if filled(value) {
      block(breakable: true, {
        set text(size: 9pt, weight: "bold")
        set par(first-line-indent: 0pt, leading: 2pt)
        [#emph(label) — #value]
      })
    }
  }
  for (key, label) in (("keywords_list", "Index Terms"), ("keywords_en_list", "Keywords (English)")) {
    let words = meta.at(key, default: ())
    if not filled(words) { words = () }
    words = words.filter(filled)
    if words.len() > 0 { block[#strong(label + ":") #words.join(", ")] }
  }
  slots.at("body", default: [])
  if filled(slots.at("acknowledgements", default: none)) and not blind {
    heading(numbering: none, [Acknowledgements])
    slots.acknowledgements
  }
  if filled(slots.at("bibliography", default: none)) {
    heading(numbering: none, [References])
    render-bib(slots.bibliography, size: 8pt, leading: 2pt, entry-spacing: 0pt)
  }
  if filled(slots.at("appendix", default: none)) {
    heading(numbering: none, [Appendix])
    slots.appendix
  }
}
