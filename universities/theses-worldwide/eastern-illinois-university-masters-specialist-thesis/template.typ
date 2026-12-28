#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, d: "") = meta.at(k, default: d)
  let at(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let name = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let kind = if get("document_kind") == "specialist" { "Specialist’s Thesis" } else { "Master’s Thesis" }
  set document(title: meta.title, author: if has(name) { (name,) } else { () })
  set page(paper: "us-letter", margin: (left: 1.5in, right: 1in, top: 1in, bottom: 1in))
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: 12pt, bottom-edge: 0pt)
  set par(leading:15.6pt,spacing:15.6pt, justify: false, first-line-indent: 0pt)
  set heading(numbering: none, outlined: false)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt)
  show heading: set block(above: 18pt, below: 12pt, sticky: true)
  {
    set align(center)
    v(48pt)
    strong(meta.title)
    v(24pt)
    if has(name) { [by]; parbreak(); name }
    v(36pt)
    [#kind]
    parbreak()
    [Submitted in Partial Fulfillment of the Requirements for the Degree]
    if has(get("degree")) { parbreak(); get("degree") }
    if has(get("department")) { parbreak(); get("department") }
    v(24pt)
    [The Graduate School]
    parbreak()
    [Eastern Illinois University]
    parbreak()
    [Charleston, Illinois]
    if has(get("date")) { parbreak(); get("date") }
  }
  pagebreak(weak: true)
  set page(numbering: "i", footer: context align(center, counter(page).display("i")), footer-descent: 18pt)
  if has(get("copyright_year")) {
    align(center + horizon)[Copyright #get("copyright_year") by #name]
    pagebreak(weak: true)
  }
  let front(title, body, listed: true) = {
    pagebreak(weak: true)
    heading(numbering: none, outlined: listed, title)
    body
  }
  show heading.where(level: 1): set align(center)
  set par(first-line-indent: (amount: .5in, all: true))
  if has(at("abstract")) { front([Abstract], { set par(first-line-indent: 0pt); at("abstract") }) }
  if has(at("dedication")) and not meta.is_blind { front([Dedication], at("dedication")) }
  if has(at("acknowledgements")) and not meta.is_blind { front([Acknowledgments], at("acknowledgements")) }
  context {
    if query(heading.where(outlined: true)).len() > 0 {
      front([Table of Contents], {
        set par(first-line-indent: 0pt, leading:15.6pt,spacing:15.6pt)
        outline(title: none, depth: 3, indent: .5in)
      }, listed: false)
    }
    for (title, kind) in (([List of Figures], image), ([List of Tables], table)) {
      if query(figure.where(kind: kind)).len() > 0 {
        front(title, {
          set par(first-line-indent: 0pt, leading:15.6pt,spacing:15.6pt)
          outline(title: none, target: figure.where(kind: kind))
        })
      }
    }
  }
  pagebreak(weak: true)
  counter(page).update(1)
  set page(numbering: "1", footer: context align(center, counter(page).display("1")), footer-descent: 18pt)
  counter(heading).update(0)
  set heading(numbering: "1.1", outlined: true, supplement: [Section])
  show heading.where(level: 1): set heading(numbering: "1.", supplement: [Chapter])
  show heading.where(level: 1): h => {
    if h.numbering != none { pagebreak(weak: true) }
    align(center, block(width: 100%, h))
  }
  show heading.where(level: 2): set text(weight: "bold")
  show heading.where(level: 3): set text(weight: "bold", style: "italic")
  show heading.where(level: 4): set text(weight: "bold")
  show quote.where(block: true): set par(first-line-indent: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt)
  set figure(numbering: "1", gap: 6pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  show figure.caption: set align(left)
  show figure.caption: set block(width: 100%)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show table: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  set table(align: left + top)
  at("body")
  if has(at("bibliography")) {
    front([References], {
      set par(first-line-indent: 0pt, leading:15.6pt,spacing:15.6pt)
      render-bib(at("bibliography"), hanging-indent: .5in, leading: 15.6pt, entry-spacing: 15.6pt)
    })
  }
  if has(at("appendix")) {
    pagebreak(weak: true)
    counter(heading).update(0)
    show heading.where(level: 1): set heading(numbering: n => [Appendix #numbering("A", n):], supplement: [Appendix])
    show heading.where(level: 2): set heading(numbering: "A.1", supplement: [Section])
    show heading.where(level: 3): set heading(numbering: "A.1.1", supplement: [Section])
    at("appendix")
  }
}
