#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, d: "") = meta.at(k, default: d)
  let at(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let kind = if get("document_kind") == "dissertation" { "dissertation" } else { "thesis" }
  let name = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  set document(title: meta.title, author: if has(name) { (name,) } else { () })
  set page(paper: "us-letter", margin: 1in)
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: 12pt, bottom-edge: 0pt)
  set par(leading: 12pt, spacing: 12pt, justify: false, first-line-indent: 0pt)
  set heading(numbering: none, outlined: false)
  show heading: set text(size: 12pt, weight: "regular")
  show heading: set par(first-line-indent: 0pt)
  show heading: set block(above: 18pt, below: 12pt, sticky: true)
  {
    set align(center)
    v(30pt)
    meta.title
    v(1fr)
    if has(name) { [by]; parbreak(); name }
    v(1fr)
    [Submitted in Partial Fulfillment of the Requirements]
    parbreak()
    [for the Degree of]
    if has(get("degree")) { parbreak(); get("degree") }
    if has(get("department")) {
      parbreak()
      [in the]
      parbreak()
      get("department")
      parbreak()
      [Program]
    }
    v(1fr)
    [YOUNGSTOWN STATE UNIVERSITY]
    if has(get("date")) { parbreak(); get("date") }
    v(24pt)
  }
  if not meta.is_blind {
    pagebreak(weak: true)
    {
      set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
      v(22pt)
      align(center, {
        meta.title
        if has(name) { parbreak(); name }
      })
      v(16pt)
      [I hereby release this #kind to the public. I understand that this #kind will be made available from the OhioLINK ETD Center and the Maag Library Circulation Desk for public access. I also authorize the University or other individuals to make copies of this #kind as needed for scholarly research.]
      if has(at("ai-statement")) {
        v(7pt)
        strong[AI USE STATEMENT]
        parbreak()
        at("ai-statement")
      }
      v(12pt)
      [Signature:]
      let sign(n, role) = {
        v(30pt)
        align(center, block(width: 88%, {
          line(length: 100%)
          grid(columns: (1fr, auto), align: (left, right),
            [#if has(n) { [#n, ] }#role], [Date])
        }))
      }
      sign(name, [Student])
      v(12pt)
      [Approvals:]
      sign(get("advisor"), if kind == "dissertation" { [Dissertation Advisor] } else { [Thesis Advisor] })
      let members = get("committee").split(";").filter(x => x != "")
      if members.len() == 0 { sign("", [Committee Member]); sign("", [Committee Member]) }
      for member in members { sign(member, [Committee Member]) }
      sign(get("graduate_dean"), [Dean of Graduate Studies])
    }
  }
  pagebreak(weak: true)
  counter(page).update(3)
  set page(numbering: "i", footer: context align(center, counter(page).display("i")), footer-descent: 7pt)
  if has(get("copyright_year")) {
    align(center + horizon, {
      [©]
      parbreak()
      if has(name) { name; parbreak() }
      get("copyright_year")
    })
    pagebreak(weak: true)
  }
  let front(title, body, listed: false) = {
    pagebreak(weak: true)
    heading(numbering: none, outlined: listed, title)
    body
  }
  show heading.where(level: 1): set align(center)
  set par(first-line-indent: (amount: .5in, all: true))
  if has(at("abstract")) { front([ABSTRACT], at("abstract"), listed: true) }
  if has(at("dedication")) and not meta.is_blind { front([Dedication], at("dedication"), listed: true) }
  if has(at("acknowledgements")) and not meta.is_blind { front([Acknowledgments], at("acknowledgements"), listed: true) }
  context {
    if query(heading.where(outlined: true)).len() > 0 {
      front([Table of Contents], {
        set par(first-line-indent: 0pt, leading: 3pt, spacing: 12pt)
        outline(title: none, depth: 3, indent: .5in)
      })
    }
    for (title, kind) in (([List of Tables], table), ([List of Figures], image)) {
      if query(figure.where(kind: kind)).len() > 0 {
        front(title, {
          set par(first-line-indent: 0pt, leading: 3pt, spacing: 12pt)
          outline(title: none, target: figure.where(kind: kind))
        }, listed: true)
      }
    }
  }
  pagebreak(weak: true)
  counter(page).update(1)
  set page(numbering: "1", footer: context align(center, counter(page).display("1")), footer-descent: 7pt)
  counter(heading).update(0)
  set heading(numbering: "1.1", supplement: [Section], outlined: true)
  show heading.where(level: 1): set heading(numbering: "1.", supplement: [Chapter])
  show heading.where(level: 1): h => {
    if h.numbering != none { pagebreak(weak: true) }
    align(center, block(width: 100%, h))
  }
  show heading.where(level: 2): set text(weight: "bold")
  show heading.where(level: 3): set text(weight: "bold")
  show heading.where(level: 4): set text(weight: "bold", style: "italic")
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  show quote.where(block: true): set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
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
      set par(first-line-indent: 0pt, leading: 3pt, spacing: 12pt)
      render-bib(at("bibliography"), hanging-indent: .5in, leading: 3pt, entry-spacing: 12pt)
    }, listed: true)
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
