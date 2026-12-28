#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, d: "") = meta.at(k, default: d)
  let at(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let phd = get("document_kind") == "dissertation"
  let kind = if phd { "Dissertation" } else { "Thesis" }
  let name = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  set document(title: meta.title, author: if has(name) { (name,) } else { () })
  set page(paper: "us-letter", margin: 1in)
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, lang: "en", top-edge: 12pt, bottom-edge: 0pt)
  set par(leading: 12pt, spacing: 12pt, justify: false, first-line-indent: 0pt)
  set heading(numbering: none, outlined: false)
  show heading: set block(above: 18pt, below: 12pt, sticky: true)
  show heading: set text(size: 12pt, weight: "regular")
  show heading: set par(first-line-indent: 0pt)
  {
    set align(center)
    v(1fr)
    upper(meta.title)
    v(8pt)
    line(length: 2in)
    v(8pt)
    [A #kind]
    parbreak()
    [Presented to]
    parbreak()
    [The College of Graduate and Professional Studies]
    if has(get("department")) { parbreak(); get("department") }
    parbreak()
    [Indiana State University]
    parbreak()
    [Terre Haute, Indiana]
    v(8pt)
    line(length: 2in)
    v(8pt)
    [In Partial Fulfillment]
    parbreak()
    [of the Requirements for the Degree]
    if has(get("degree")) { parbreak(); get("degree") }
    v(8pt)
    line(length: 2in)
    v(8pt)
    if has(name) { [by]; parbreak(); name }
    if has(get("date")) { parbreak(); get("date") }
    if has(get("copyright_year")) { parbreak(); [© #name #get("copyright_year")] }
    v(1fr)
  }
  if not phd and has(at("vita")) and not meta.is_blind {block(width:100%,above:6pt,below:6pt,[The vita is included in the dissertation format. Select Dissertation if it is your degree requirement.])}
  if phd and has(at("vita")) and not meta.is_blind {
    pagebreak(weak: true)
    align(center)[CURRICULUM VITAE]
    v(12pt)
    at("vita")
  }
  pagebreak(weak: true)
  counter(page).update(2)
  set page(numbering: "i", footer: context align(center, counter(page).display("i")), footer-descent: 0pt)
  let front(title, body, listed: true) = {
    pagebreak(weak: true)
    {
      show heading: h => align(center, h.body)
      heading(numbering: none, outlined: listed, title)
    }
    body
  }
  if not meta.is_blind and (has(at("committee-members")) or has(get("advisor")) or has(get("committee"))) {
    front([COMMITTEE MEMBERS], {
      if has(at("committee-members")) { at("committee-members") } else {
        if has(get("advisor")) { [Committee Chair: #get("advisor")]; parbreak() }
        for member in get("committee").split(";").filter(x => x != "") {
          [Committee Member: #member]
          parbreak()
        }
      }
    })
  }
  set par(first-line-indent: (amount: .5in, all: true))
  if has(at("abstract")) { front([ABSTRACT], at("abstract")) }
  if has(at("preface")) { front([PREFACE], at("preface")) }
  if has(at("acknowledgements")) and not meta.is_blind { front([ACKNOWLEDGEMENTS], at("acknowledgements")) }
  context {
    if query(heading.where(outlined: true)).len() > 0 {
      front([TABLE OF CONTENTS], {
        set par(first-line-indent: 0pt, leading: 4pt, spacing: 8pt)
        show outline.entry.where(level: 1): e => {
          if e.element.numbering != none and e.element.supplement == [Chapter] {
            link(e.element.location(), e.indented(none, [#upper(e.body()) #box(width: 1fr, e.fill) #e.page()]))
          } else { e }
        }
        outline(title: none, depth: 2, indent: .5in)
      }, listed: false)
    }
    for (caption, kind) in (([LIST OF TABLES], table), ([LIST OF FIGURES], image)) {
      if query(figure.where(kind: kind)).len() > 0 {
        front(caption, {
          set par(first-line-indent: 0pt, leading: 4pt, spacing: 8pt)
          show outline.entry: e => link(e.element.location(), e.indented([#e.prefix().], [#e.body() #box(width: 1fr, repeat([.], gap: .08em)) #e.page()]))
          outline(title: none, target: figure.where(kind: kind))
        })
      }
    }
  }
  pagebreak(weak: true)
  counter(page).update(1)
  set page(numbering: "1", footer: context align(center, counter(page).display("1")), footer-descent: 0pt)
  counter(heading).update(0)
  set heading(numbering: "1.1", outlined: true, supplement: [Section])
  show heading.where(level: 1): set heading(numbering: "1", supplement: [Chapter])
  show heading.where(level: 1): h => {
    if h.numbering == none { align(center, h) } else if h.supplement == [Appendix] {
      pagebreak(weak: true)
      align(center, block(width: 100%, h))
    } else {
      pagebreak(weak: true)
      v(72pt)
      align(center, block(width: 100%, {
        [CHAPTER #context counter(heading).display("1")]
        v(36pt)
        upper(h.body)
      }))
    }
  }
  show heading.where(level: 2): set text(weight: "bold")
  show heading.where(level: 3): set text(weight: "bold")
  show heading.where(level: 4): set text(weight: "bold", style: "italic")
  show quote.where(block: true): set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
  show footnote.entry: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
  set figure(numbering: "1", gap: 6pt, supplement: auto)
  show figure.caption: set text(size: 12pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.where(kind: table): set figure.caption(position: top, separator: [. ])
  show figure.where(kind: image): set figure.caption(position: bottom, separator: [. ])
  show table: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  set table(align: left + top)
  at("body")
  if has(at("bibliography")) {
    front([REFERENCES], {
      set par(first-line-indent: 0pt, leading: 3pt, spacing: 12pt)
      render-bib(at("bibliography"), hanging-indent: .5in, leading: 3pt, entry-spacing: 12pt)
    })
  }
  if has(at("appendix")) {
    pagebreak(weak: true)
    counter(heading).update(0)
    show heading.where(level: 1): set heading(numbering: n => [APPENDIX #numbering("A", n):], supplement: [Appendix])
    show heading.where(level: 2): set heading(numbering: "A.1", supplement: [Section])
    show heading.where(level: 3): set heading(numbering: "A.1.1", supplement: [Section])
    at("appendix")
  }
}
