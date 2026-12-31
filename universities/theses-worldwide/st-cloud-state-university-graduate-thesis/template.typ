#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let get(k, d: "") = meta.at(k, default: d)
  let at(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let phd = get("document_kind") == "dissertation"
  let kind = if phd { "Dissertation" } else { "Thesis" }
  let name = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let named = not meta.is_blind
  let member-list = get("committee").split(";").filter(s => s != "")
  set document(title: meta.title, author: if has(name) { (name,) } else { () })
  set page(paper: "us-letter", margin: 1in)
  set text(font: latin-sans, size: 12pt, lang: "en", top-edge: 12pt, bottom-edge: 0pt)
  set par(leading: 15.6pt, spacing: 15.6pt, justify: false, first-line-indent: 0pt)
  {
    set align(center)
    strong(meta.title)
    if has(name) { parbreak(); [by]; parbreak(); name }
    v(1fr)
    [A #kind]
    parbreak()
    [Submitted to the Graduate Faculty of]
    parbreak()
    [St. Cloud State University]
    parbreak()
    [in Partial Fulfillment of the Requirements]
    if has(get("degree")) { parbreak(); [for the Degree of]; parbreak(); get("degree") }
    if has(get("department")) { parbreak(); [in #get("department")] }
    v(1fr)
    if has(get("date")) { get("date") }
    v(24pt)
    if named and (has(get("advisor")) or member-list.len() > 0) {
      set par(leading: 4pt, spacing: 4pt)
      [#kind Committee:]
      if has(get("advisor")) { parbreak(); [#get("advisor"), Chairperson] }
      for member in member-list { parbreak(); member }
    }
    v(30pt)
  }
  pagebreak(weak: true)
  set page(numbering: "1", header: context {
    if get("page_number_position") != "bottom" { align(right, counter(page).display("1")) }
  }, footer: context {
    if get("page_number_position") == "bottom" { align(center, counter(page).display("1")) }
  }, header-ascent: 0pt, footer-descent: 0pt)
  if named and has(get("copyright_year")) {
    align(center + horizon, [© #get("copyright_year") #if has(get("copyright_holder")) { get("copyright_holder") } else { name }])
    pagebreak(weak: true)
  }
  set heading(numbering: none, outlined: false)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt)
  show heading: set block(above: 12pt, below: 12pt, sticky: true)
  let front(t, b, listed: false) = {
    pagebreak(weak: true)
    align(center, block(width: 100%, heading(numbering: none, outlined: listed, t)))
    b
  }
  if has(at("abstract")) {
    front([Abstract], {
      set par(leading: 4pt, spacing: 4pt)
      at("abstract")
    })
  }
  if named and has(at("preface")) { front([Preface], at("preface")) }
  if named and has(at("acknowledgements")) { front([Acknowledgments], at("acknowledgements")) }
  if named and has(at("dedication")) { pagebreak(weak: true); at("dedication") }
  if has(at("ai-declaration")) { front([AI Use Statement], at("ai-declaration"), listed: true) }
  context {
    if query(heading.where(outlined: true)).len() > 0 {
      front([Table of Contents], {
        grid(columns: (1fr, auto), [Chapter], [Page])
        outline(title: none, depth: 3, indent: .35in)
      })
    }
    for (title, k) in (([List of Tables], table), ([List of Figures], image)) {
      if query(figure.where(kind: k)).len() > 0 {
        front(title, {
          align(right, [Page])
          outline(title: none, target: figure.where(kind: k))
        }, listed: true)
      }
    }
  }
  pagebreak(weak: true)
  set par(first-line-indent: (amount: .5in, all: true))
  set heading(outlined: true, numbering: none)
  show heading.where(level: 1): set heading(numbering: n => [Chapter #n:], supplement: [Chapter])
  show heading.where(level: 1): h => {
    pagebreak(weak: true)
    counter(figure.where(kind: table)).update(0)
    counter(figure.where(kind: image)).update(0)
    align(center, block(width: 100%, h))
  }
  show heading.where(level: 2): set align(center)
  show heading.where(level: 3): set align(left)
  show heading.where(level: 4): h => [#h.body. ]
  show heading.where(level: 5): h => emph([#h.body. ])
  show heading.where(level: 4): set heading(outlined: false)
  show heading.where(level: 5): set heading(outlined: false)
  set figure(numbering: n => [#counter(heading).get().first().#n])
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  set figure(gap: 10pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  show figure.caption: set align(left)
  show figure.caption: set block(width: 100%)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show table: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  set table(align: left + top)
  oni-run-in-headings(at("body"))

  if has(at("bibliography")) or has(at("bib_manual")) {
    heading(level: 1, numbering: none, [References])
    set par(first-line-indent: 0pt, leading: 4pt, spacing: 12pt)
    if has(at("bibliography")) {
      render-bib(at("bibliography"), hanging-indent: .5in, leading: 4pt, entry-spacing: 12pt)
    } else if has(at("bib_manual")) { at("bib_manual") }
  }
  if has(at("appendix")) {
    counter(heading).update(0)
    show heading.where(level: 1): set heading(numbering: n => [Appendix #numbering("A", n):], supplement: [Appendix])
    set figure(numbering: n => numbering("A.1", calc.max(1, counter(heading).get().first()), n))
    at("appendix")
  }
}
