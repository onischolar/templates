#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, d: "") = meta.at(k, default: d)
  let at(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let named = not meta.is_blind
  let name = if named and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  set document(title: meta.title, author: if has(name) { (name,) } else { () })

  let mode = get("document_kind", d: "thesis")
  let phd = mode != "thesis"
  let kind = if mode == "practice" { "dissertation in practice" } else if phd { "dissertation" } else { "thesis" }
  let members = get("committee").split(";").filter(s => s != "")
  set page(paper: "us-letter", margin: 1in)
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, lang: "en", top-edge: 12pt, bottom-edge: 0pt, hyphenate: false)
  set par(leading: 15.6pt, spacing: 15.6pt, first-line-indent: 0pt, justify: false)
  set heading(numbering: none, outlined: false)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt)
  show heading: set block(width: 100%, above: 12pt, below: 12pt, sticky: true)

  set figure(gap: 8pt)
  show figure: set block(above: 12pt, below: 12pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: top)
  show figure.caption: c => context {
    if c.kind in (table, image) {
      block(width: 100%, sticky: true, {
        set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
        align(left, [#strong[#c.supplement#if c.numbering != none { [ #c.counter.display(c.numbering)] }]#linebreak()#emph(c.body)])
      })
    } else { c }
  }

  show table: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  set table(align: left + top)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)

  {
    set align(center)
    upper(meta.title)
    v(1fr)
    if has(name) {
      [By]
      parbreak()
      name
      for degree in get("prior_degree").split(";").filter(s => s != "") { parbreak(); degree }
    }
    v(1fr)
    if not phd { set par(leading: 3pt, spacing: 3pt) }
    [A #kind submitted#if has(get("department")) { [ to the Department of #get("department")] }]
    if not phd {
      if has(get("college")) { parbreak(); get("college") }
      parbreak()
      [The University of West Florida]
    }
    parbreak()
    [in partial fulfillment of the requirements for the degree#if has(get("degree")) { [ of] }]
    if has(get("degree")) { parbreak(); get("degree") }
    if phd {
      parbreak()
      [UNIVERSITY OF WEST FLORIDA]
      if has(get("college")) { parbreak(); upper(get("college")) }
    }
    if has(get("date")) { parbreak(); get("date") }
    v(12pt)
  }
  if named and has(get("copyright_year")) {
    pagebreak(weak: true)
    align(center + horizon, [© #get("copyright_year") #name])
  }
  pagebreak(weak: true)
  {
    set par(leading: 4pt, spacing: 8pt)
    if not phd {
      align(center, strong([THESIS CERTIFICATION]))
      v(12pt)
      if has(name) { [#name defended this thesis#if has(get("defense_date")) { [ on #get("defense_date")] }.]; parbreak() }
      [The members of the thesis committee were:]
      v(8pt)
      if named {
        if has(get("advisor")) {
          grid(columns: (1fr, 1fr), align: (left, left), get("advisor"), [Committee Chair])
        }
        for m in members {
          grid(columns: (1fr, 1fr), align: (left, left), m, [Committee Member])
        }
      }
      v(18pt)
      [Accepted for the Department:]
      if named and has(get("department_chair")) { parbreak(); get("department_chair") }
      v(18pt)
      [The University of West Florida Office of Graduate Studies verifies the names of the committee members and certifies the thesis has been approved in accordance with university requirements.]
      if named and has(get("graduate_director")) { parbreak(); [#get("graduate_director"), Director of the Office of Graduate Studies] }
    } else {
      [The dissertation#if has(name) { [ of #name] }, titled #meta.title, is approved:]
      v(8pt)
      if named {
        for m in members { [#m, Committee Member]; parbreak() }
        if has(get("advisor")) { [#get("advisor"), Committee Chair]; parbreak() }
      }
      v(24pt)
      [Accepted for the Department#if has(get("department")) { [ of #get("department")] }:]
      if named and has(get("department_chair")) { parbreak(); get("department_chair") }
      v(24pt)
      [Accepted for#if has(get("college")) { [ #get("college")] } else { [ the College] }:]
      if named and has(get("college_dean")) { parbreak(); get("college_dean") }
      v(24pt)
      [Accepted for the University of West Florida:]
      if named and has(get("graduate_director")) { parbreak(); [#get("graduate_director"), Director of the Office of Graduate Studies] }
    }
  }
  pagebreak(weak: true)
  set page(numbering: "i", footer: context align(center, counter(page).display("i")), footer-descent: 50%)
  let front(t, b, listed: true) = {
    pagebreak(weak: true)
    align(center, block(width: 100%, heading(level: 1, numbering: none, outlined: listed, t)))
    b
  }
  if named and has(at("dedication")) { front([Dedication], at("dedication")) }
  if named and has(at("acknowledgements")) {
    front([Acknowledgments], {
      set par(first-line-indent: (amount: .5in, all: true))
      at("acknowledgements")
    })
  }
  context {
    if query(heading.where(outlined: true)).len() > 0 {
      front([Table of Contents], {
        set par(leading: 6pt, spacing: 6pt)
        outline(title: none, depth: 3, indent: 12pt)
      }, listed: false)
    }
  }
  if has(at("abbreviations")) { front([List of Abbreviations], at("abbreviations")) }
  context {
    for (t, k) in (([List of Tables], table), ([List of Figures], image)) {
      if query(figure.where(kind: k)).len() > 0 {
        front(t, {
          set par(leading: 6pt, spacing: 6pt)
          outline(title: none, target: figure.where(kind: k))
        })
      }
    }
  }
  if has(at("abstract")) {
    front([Abstract], {
      set par(first-line-indent: (amount: .5in, all: true))
      at("abstract")
    })
  }
  pagebreak(weak: true)
  counter(page).update(1)
  let start-page() = query(metadata.where(value: "uwf-chapter")).any(m => m.location().page() == here().page())
  set page(numbering: "1", footer: context {
    if get("pagination") != "mixed" or start-page() { align(center, counter(page).display("1")) }
  }, header: context {
    if get("pagination") == "mixed" and not start-page() { align(right, counter(page).display("1")) }
  }, footer-descent: 50%, header-ascent: 50%)
  set par(first-line-indent: (amount: .5in, all: true))
  set heading(numbering: none, outlined: true)
  show heading.where(level: 1): set heading(numbering: n => [Chapter #n:], supplement: [Chapter])
  show heading.where(level: 1): h => {
    pagebreak(weak: true)
    metadata("uwf-chapter")
    align(center, block(width: 100%, h))
  }
  show heading.where(level: 2): set align(left)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set heading(outlined: false)
  show heading.where(level: 5): set heading(outlined: false)
  show heading.where(level: 4): h => [#h.body. ]
  show heading.where(level: 5): h => emph([#h.body. ])
  show figure: set align(left)
  oni-run-in-headings(at("body"))
  if has(at("bibliography")) or has(at("bib_manual")) {
    heading(level: 1, numbering: none, [References])
    set par(first-line-indent: 0pt)
    if has(at("bibliography")) {
      render-bib(at("bibliography"), hanging-indent: .5in, leading: 12pt, entry-spacing: 12pt)
    } else if has(at("bib_manual")) { at("bib_manual") }
  }
  if has(at("appendix")) {
    heading(level: 1, numbering: none, [Appendices])
    counter(heading).update(0)
    show heading.where(level: 1): set heading(numbering: n => [Appendix #numbering("A", n):], supplement: [Appendix])
    // When a separate appendix title page is selected, add the break after its semantic title.
    show heading.where(level: 1): h => {
      pagebreak(weak: true)
      metadata("uwf-chapter")
      align(center, block(width: 100%, {
        context counter(heading).display(h.numbering)
        [ #h.body]
      }))
      if get("appendix_covers") == "yes" { pagebreak(weak: true) }
    }
    at("appendix")
  }
}
