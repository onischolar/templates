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
  set page(paper: "a4", margin: 25mm, columns: 2,
    numbering: "1", header: none, footer: context align(center, text(size: 9pt, counter(page).display())))
  set columns(gutter: 6mm)
  set text(font: if meta.at("is_cjk", default: false) { zh-serif } else { latin-serif }, size: 11pt,
    lang: meta.at("lang_code", default: "en"), top-edge: 0.8em, bottom-edge: -0.2em, hyphenate: true)
  set par(justify: true, leading: 2pt, spacing: 0pt, first-line-indent: 1em)
  set heading(numbering: "1.1")
  show heading: set text(font: latin-serif, size: 11pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 1em, below: 0.5em)
  show heading.where(level: 1): set text(size: 12pt)
  show heading.where(level: 2): set text(size: 11pt)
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

  show figure.where(kind: table): it => { set figure.caption(position: bottom); it }
  set par.line(numbering: if blind { "001" } else { none }, number-clearance: 6pt)
  set page(numbering: if blind { "1" } else { none },
    footer: context if blind { align(center, text(size: 9pt, counter(page).display())) })

  let summaries = {
    for (key, label) in (("abstract", "Abstract"), ("abstract-en", "Abstract (English)")) {
      let value = slots.at(key, default: none)
      if filled(value) {
        set text(size: 10pt)
        set par(first-line-indent: 0pt)
        block(above: 0.8em, below: 0.4em, strong(label))
        block(inset: (x: 6mm), breakable: true, value)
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

    set par(first-line-indent: 0pt, justify: false)
    if filled(title) { align(center, block(above: 0pt, below: 0.8em,
      text(font: latin-serif, size: 15pt, weight: "bold", [#title]))) }
    let byline = ()
    // Authors at the same institution share one number.
    let places = authors.map(a => a.at("affiliation", default: none)).filter(filled).dedup()
    let emails = authors.map(a => a.at("email", default: none)).filter(filled)
    let affiliations = places.enumerate().map(((k, place)) => par(text(size: 12pt, [#super(str(k + 1)) #place])))
    if emails.len() > 0 { affiliations.push(par(text(size: 12pt, emails.map(e => e).join("; ")))) }
    for author in authors {
      let name = author.at("name", default: none)
      let place = author.at("affiliation", default: none)
      let mark = if filled(place) { super(typographic: false, size: 0.6em, baseline: -0.4em, str(places.position(p => p == place) + 1)) } else { [] }
      if filled(name) { byline.push([#name#mark]) }
    }
    if byline.len() > 0 { block(text(size: 12pt, [#byline.join(", ")])) }
    affiliations.join()
    if blind { align(center, strong([Anonymous submission])) }

  }
  context {
    let height = measure(front, width: 160mm).height
    if height > 247mm - 20pt {
      set page(columns: 1)
      front
    } else if height > 0pt {
      place(top + left, scope: "parent", float: true, clearance: 12pt, block(width: 100%, block(height: calc.max(height, 50mm), front)))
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
    render-bib(slots.bibliography, size: 11pt, leading: 2pt, entry-spacing: 0pt)
  }
  if filled(slots.at("appendix", default: none)) {
    heading(numbering: none, [Appendix])
    slots.appendix
  }
}
