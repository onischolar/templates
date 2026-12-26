#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-figures
  let has(x) = x not in (none, "", [], [ ], ())
  let m(k, d: "") = {
    let v = meta.at(k, default: d)
    if v == none { d } else { v }
  }
  let s(k) = slots.at(k, default: none)
  let named = not m("is_blind", d: false)
  let authors = if named { m("authors", d: ()).map(a => a.at("name", default: "")).filter(has) } else { () }
  let committee = if named { m("committee").split("\n").filter(has) } else { () }
  let numbers = m("chapter_numbers", d: "arabic")
  let folio(style) = context align(center, counter(page).display(style))
  let next() = pagebreak(weak: true)
  let lead = 15.6pt
  let flat(c) = {
    set par(first-line-indent: 0pt, justify: false)
    c
  }
  set document(title: m("title"), author: authors)
  set page(paper: "us-letter", margin: 1in, numbering: "i", header: none, footer: none)
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, top-edge: 12pt, bottom-edge: 0pt, lang: "en", region: "US", fill: black)
  set par(leading: lead, spacing: lead, first-line-indent: (amount: .5in, all: true), justify: false)
  align(center, flat({
    v(79pt)
    if has(m("title")) {
      text(size: 14pt, weight: "bold", upper(m("title")))
      parbreak()
    }
    if authors.len() > 0 {
      v(27.6pt)
      [By]
      v(27.6pt)
      authors.join(", ")
      parbreak()
    }
    v(27.6pt)
    [A Dissertation Submitted in Partial Fulfillment of the Requirements for the Doctoral Degree in]
    if has(m("degree")) { parbreak(); upper(m("degree")) }
    if committee.len() > 0 {
      v(27.6pt)
      align(left, {
        [Dissertation Committee:]
        for member in committee {
          parbreak()
          member
        }
      })
    }
    v(27.6pt)
    [Kennesaw State University]
    if has(m("date")) { parbreak(); m("date") }
  }))
  let front-title(t, listed: true) = {
    set heading(numbering: none, outlined: listed)
    show heading: h => block(width: 100%, sticky: true, below: 27.6pt, align(center, text(weight: "bold", size: 14pt, h)))
    heading(t)
  }
  let front(t, c) = if has(c) {
    next()
    front-title(t)
    c
  }
  if named and has(s("dedication")) {
    next()
    front-title([DEDICATION])
    {
      set text(style: "italic")
      set par(leading: 0pt, spacing: 0pt)
      s("dedication")
    }
  }
  if named { front([ACKNOWLEDGEMENTS], s("acknowledgements")) }
  next()
  set page(numbering: "i", footer: folio("i"), footer-descent: .5in)
  if has(s("abstract")) {
    front-title([ABSTRACT])
    s("abstract")
    if m("keywords_list", d: ()).len() > 0 {
      parbreak()
      flat([#strong[Keywords] #linebreak() #m("keywords_list", d: ()).join(", ")])
    }
  }
  context if query(heading.where(outlined: true)).len() > 0 {
    next()
    front-title([TABLE OF CONTENTS], listed: false)
    set par(leading: 5pt, spacing: 5pt, first-line-indent: 0pt)
    show outline.entry.where(level: 1): set text(weight: "bold")
    show outline.entry.where(level: 1): it => block(above: 7pt, below: 0pt, it)
    outline(title: none, target: heading.where(outlined: true))
    if named and has(s("vita")) {
      let x = query(<ksu-vita>).first(default: none)
      if x != none { parbreak(); link(x.location(), [Vita]) }
    }
  }
  context if query(figure.where(kind: table)).len() > 0 {
    next()
    front-title([LIST OF TABLES])
    set par(leading: 5pt, spacing: 5pt, first-line-indent: 0pt)
    outline(title: none, target: figure.where(kind: table))
  }
  context if query(figure.where(kind: image)).len() > 0 {
    next()
    front-title([LIST OF FIGURES])
    set par(leading: 5pt, spacing: 5pt, first-line-indent: 0pt)
    outline(title: none, target: figure.where(kind: image))
  }
  front([LIST OF ABBREVIATIONS], s("abbreviations"))
  if has(s("body")) or has(s("appendix")) or has(s("bibliography")) or (named and has(s("vita"))) {
    next()
    set page(numbering: "1", footer: folio("1"), footer-descent: .5in)
    counter(page).update(1)
    show: oni-academic-defaults.with(continued: (page, last) => if page == 0 { none } else { [Continued#v(4pt)] }, repeat-caption: true)
    let fmt(n) = if numbers == "roman" { numbering("I", n) } else if numbers == "words" {
      let small = ("ZERO", "ONE", "TWO", "THREE", "FOUR", "FIVE", "SIX", "SEVEN", "EIGHT", "NINE", "TEN", "ELEVEN", "TWELVE", "THIRTEEN", "FOURTEEN", "FIFTEEN", "SIXTEEN", "SEVENTEEN", "EIGHTEEN", "NINETEEN")
      let tens = ("", "", "TWENTY", "THIRTY", "FORTY", "FIFTY", "SIXTY", "SEVENTY", "EIGHTY", "NINETY")
      if n < 20 { small.at(n) }
      else if n < 100 {
        let t = tens.at(calc.div-euclid(n, 10))
        let u = calc.rem-euclid(n, 10)
        if u == 0 { t } else { t + "-" + small.at(u) }
      } else { str(n) }
    } else { str(n) }
    set heading(numbering: (..ns) => if ns.pos().len() == 1 { [CHAPTER #fmt(ns.pos().first()):] } else { numbering("1.1", ..ns.pos()) })
    show heading: set text(size: 12pt, weight: "bold")
    show heading: set par(first-line-indent: 0pt)
    show heading: set block(sticky: true, above: 18pt, below: 9pt)
    show heading.where(level: 1): h => {
      if h.numbering != none { next() }
      block(width: 100%, sticky: true, below: 15.6pt, align(center, text(size: 14pt, weight: "bold", upper(h))))
    }
    show heading.where(level: 2): set par(leading: 2pt, spacing: 2pt)
    show heading.where(level: 3): set text(style: "italic")
    set figure(gap: 6pt)
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: image): set figure.caption(position: if m("caption_layout", d: "below") == "above" { top } else { bottom })
    show figure.caption: set text(size: 12pt, style: "italic")
    show figure.caption: set par(leading: 0pt, spacing: 0pt, first-line-indent: 0pt)
    show table.cell: set text(size: 11pt, top-edge: 11pt)
    show table.cell: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
    show footnote.entry: set text(size: 10pt, top-edge: 10pt)
    show footnote.entry: set par(leading: 2pt, spacing: 2pt, first-line-indent: 0pt)
    if has(s("body")) { s("body") }
    if has(s("appendix")) {
      next()
      counter(heading).update(0)
      set heading(numbering: (..ns) => if ns.pos().len() == 1 { [APPENDIX #numbering("A", ns.pos().first()):] } else { numbering("A.1", ..ns.pos()) })
      s("appendix")
    }
    if has(s("bibliography")) {
      next()
      front-title([REFERENCES])
      render-bib(s("bibliography"), size: 12pt, leading: lead, entry-spacing: lead, hanging-indent: .5in)
    }
    if named and has(s("vita")) {
      next()
      set page(numbering: none, footer: none)
      [#front-title([VITA], listed: false) <ksu-vita>]
      s("vita")
    }
  }
}
