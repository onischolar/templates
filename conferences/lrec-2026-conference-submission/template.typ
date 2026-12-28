#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let s(k) = slots.at(k, default: none)
  let m(k, default: "") = {
    let value = meta.at(k, default: default)
    if value == none { default } else { value }
  }
  let blind = m("is_blind", default: false)
  let authors = if blind { () } else { m("authors", default: ()) }
  let fonts = ("Arial",) + latin-sans
  let units = authors.map(a => {
    let listed = a.at("affiliation_list", default: ()).map(u => u.at("name", default: "")).filter(has)
    if listed.len() > 0 { listed } else if has(a.at("affiliation", default: "")) { (a.affiliation,) } else { () }
  })
  let orgs = units.flatten().dedup()
  set document(title: m("title"), author: authors.map(a => a.at("name", default: "")))
  set page(paper: "a4", columns: 2, margin: 25mm, numbering: none, header: none, footer: none)
  set columns(gutter: 6mm)
  set text(font: fonts, size: 10pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, first-line-indent: (amount: 1em, all: false), leading: 1pt, spacing: 1pt)
  set heading(numbering: "1.1.")
  show heading: set text(weight: "bold")
  show heading: set par(justify: false, first-line-indent: 0pt, leading: 1pt)
  show heading: set block(sticky: true, above: 6pt, below: 3pt)
  show heading.where(level: 1): set text(size: 12pt)
  show heading.where(level: 1): set block(above: 12pt, below: 3pt)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set text(size: 11pt)
  set footnote.entry(clearance: 5pt, gap: 2pt)
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 1pt)
  set footnote.entry(separator: line(length: 5cm, stroke: .4pt))
  set figure(numbering: "1", gap: 5pt)
  set figure.caption(separator: [: ])
  show figure.caption: set text(size: 10pt)
  show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: 1pt)
  show figure.caption: set align(center)
  show figure.where(kind: table): set figure.caption(position: bottom)
  show figure: set block(above: 7pt, below: 7pt)
  let header = {
    set par(first-line-indent: 0pt, justify: false, leading: 1pt, spacing: 1pt)
    v(5mm)
    if has(m("title")) {
      align(center, text(size: 14pt, weight: "bold", m("title")))
      v(12pt)
    }
    if authors.len() > 0 {
      align(center, text(size: 12pt, weight: "bold", authors.enumerate().map(((i, a)) => {
        let indices = units.at(i).map(u => str(orgs.position(x => x == u) + 1))
        [#a.at("name", default: "")#if indices.len() > 0 {super(indices.join(","))}]
      }).join([, ])))
      if orgs.len() > 0 {
        align(center, orgs.enumerate().map(((i, unit)) => [#super(str(i + 1)) #unit]).join(linebreak()))
      }
      let emails = authors.map(a => a.at("email", default: "")).filter(has).dedup()
      if emails.len() > 0 { align(center, emails.join(", ")) }
      v(8pt)
    }
    if has(s("abstract")) {
      align(center, text(size: 10pt, weight: "bold", "Abstract"))
      block(width: 100%, text(size: 9pt, s("abstract")))
    }
    let words = m("keywords_list", default: ())
    if words.len() > 0 {
      block(width: 100%, above: 5pt, text(size: 9pt, [*Keywords:* #words.join(", ")]))
    }
  }
  place(top, scope: "parent", float: true, clearance: 11pt, block(width: 100%, header))
  if has(s("body")) { s("body") }
  if has(s("limitations")) { heading(numbering: none, [Limitations]); s("limitations") }
  if has(s("ethics")) { heading(numbering: none, [Ethics Statement]); s("ethics") }
  if not blind and has(s("acknowledgements")) { heading(numbering: none, [Acknowledgements]); s("acknowledgements") }
  if has(s("bibliography")) {
    heading(numbering: none, [Bibliographical References])
    render-bib(s("bibliography"),size:10pt,leading:1pt,hanging-indent:3.5mm,entry-spacing:1pt)
  }
  if has(s("language-resources")) {
    heading(numbering: none, [Language Resource References])
    set par(hanging-indent: 3.5mm)
    s("language-resources")
  }
  if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: [Appendix])
    s("appendix")
  }
}
