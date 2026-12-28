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
  let named = not meta.is_blind
  let member-list = get("committee").split(";").filter(s => s != "")
  set document(title: meta.title, author: if has(name) { (name,) } else { () })
  let chaptered = get("thesis_style") != "manuscript"
  set page(paper: "us-letter", margin: (left: 1.5in, right: 1in, top: 1in, bottom: 1in))
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: 12pt, bottom-edge: 0pt)
  set par(leading: 12pt, spacing: 12pt, justify: false, first-line-indent: 0pt)
  {
    set align(center)
    [UNIVERSITY OF WISCONSIN-LA CROSSE]
    parbreak()
    [Graduate Studies]
    v(1fr)
    upper(meta.title)
    v(1fr)
    [A #if chaptered { [Chapter] } else { [Manuscript] } Style #kind Submitted in Partial Fulfillment of the Requirements for the Degree#if has(get("degree")) { [ of #get("degree")] }]
    v(1fr)
    if has(name) { name }
    v(1fr)
    if has(get("college")) { get("college"); parbreak() }
    if has(get("concentration")) { get("concentration"); parbreak() }
    if has(get("date")) { get("date") }
    v(24pt)
  }
  pagebreak()
  {
    set align(center)
    upper(meta.title)
    if has(name) { v(20pt); [By #name] }
    v(30pt)
    align(left, [We recommend acceptance of this #lower(kind) in partial fulfillment of the candidate's requirements#if has(get("degree")) { [ for the degree of #get("degree")] }.])
    v(20pt)
    align(left, [The candidate has completed the oral defense of the #lower(kind).])
    let sign(n, role) = {
      v(42pt)
      grid(columns: (1fr, 90pt), column-gutter: 18pt, align: (left, left),
        block(width: 100%, { line(length: 100%); if has(n) { n; parbreak() }; role }),
        block(width: 100%, { line(length: 100%); [Date] }))
    }
    sign(if named { get("advisor") } else { "" }, [#kind Committee Chairperson])
    if named and member-list.len() > 0 {
      align(left, [On behalf of the committee members named below:])
      for member in member-list { align(left, member); parbreak() }
    }
    v(1fr)
    [#kind accepted]
    v(-4pt)
    sign(if named { get("graduate_dean") } else { "" }, [Dean of Graduate & Extended Learning])
  }
  pagebreak(weak: true)
  counter(page).update(3)
  set page(numbering: "i", footer-descent: 50%, footer: context align(center, counter(page).display("i")))
  set heading(numbering: none, outlined: false)
  show heading: set text(size: 12pt, weight: "regular")
  show heading: set par(first-line-indent: 0pt)
  show heading: set block(above: 12pt, below: 12pt, sticky: true)
  let front(t, b, listed: false) = {
    pagebreak(weak: true)
    align(center, block(width: 100%, heading(numbering: none, outlined: listed, t)))
    b
  }
  if has(at("abstract")) {
    front([ABSTRACT], {
      set par(first-line-indent: 0pt, leading: 3pt, spacing: 12pt)
      let abstract-name = if named and has(get("abstract_name")) { get("abstract_name") } else { name }
      if has(abstract-name) { abstract-name; if not abstract-name.ends-with(".") { [.] }; h(3pt) }
      [#underline(meta.title).]
      h(3pt)
      let award = if has(get("degree_abbr")) { get("degree_abbr") } else { get("degree") }
      if has(award) { award; if has(get("department")) { [ in #get("department")] }; [,]; h(3pt) }
      if has(get("date")) { [#get("date"),]; h(3pt) }
      context {
        let markers = query(metadata.where(value: "uwl-document-end"))
        let amount = if markers.len() > 0 { markers.first().location().page() } else { 0 }
        str(amount) + "pp."
      }
      if named and has(get("advisor")) { [ (#get("advisor"))] }
      parbreak()
      at("abstract")
    })
  }
  if named and has(at("acknowledgements")) {
    front([ACKNOWLEDGMENTS], {
      set par(first-line-indent: (amount: .5in, all: true))
      at("acknowledgements")
    })
  }
  context {
    if query(heading.where(outlined: true)).len() > 0 {
      front([TABLE OF CONTENTS], {
        align(right, [PAGE])
        set par(first-line-indent: 0pt, leading: 12pt, spacing: 12pt)
        outline(title: none, depth: 4, indent: .3in)
      })
    }
    for (title, k) in (([LIST OF TABLES], table), ([LIST OF FIGURES], image)) {
      if query(figure.where(kind: k)).len() >= 3 {
        front(title, {
          align(right, [PAGE])
          outline(title: none, target: figure.where(kind: k))
        }, listed: true)
      }
    }
    let appendices = query(heading.where(level: 1, supplement: [Appendix]))
    if appendices.len() >= 3 {
      front([LIST OF APPENDICES], {
        align(right, [PAGE])
        outline(title: none, target: heading.where(level: 1, supplement: [Appendix]))
      }, listed: true)
    }
  }
  pagebreak(weak: true)
  counter(page).update(1)
  set page(numbering: "1", footer: context {
    if not query(metadata.where(value: "uwl-appendix-cover")).any(m => m.location().page() == here().page()) {
      align(center, counter(page).display("1"))
    }
  })
  set par(first-line-indent: (amount: .5in, all: true))
  set heading(outlined: true, numbering: none, supplement: [Section])
  show heading: set text(weight: "bold")
  show heading.where(level: 1): set heading(numbering: if chaptered { n => [CHAPTER #numbering("I", n)] } else { none }, supplement: [Chapter])
  show heading.where(level: 1): h => {
    pagebreak(weak: true)
    v(1in, weak: false)
    align(center, block(width: 100%, {
      if h.numbering != none {
        context counter(heading).display(h.numbering)
        parbreak()
      }
      upper(h.body)
    }))
  }
  show heading.where(level: 2): set align(center)
  show heading.where(level: 3): set align(left)
  show heading.where(level: 4): set text(style: "italic")
  show heading.where(level: 4): set align(left)
  show heading.where(level: 5): set heading(outlined: false)
  show heading.where(level: 6): set heading(outlined: false)
  show heading.where(level: 5): h => [#h.body. ]
  show heading.where(level: 6): h => emph([#h.body. ])
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  set figure(gap: 10pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  show figure.caption: set align(left)
  show figure.caption: set block(width: 100%)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show table: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  set table(align: left + top)
  oni-run-in-headings(at("body"), levels: (5, 6))

  if has(at("bib_manual")) or has(at("bibliography")) {
    heading(level: 1, numbering: none, [REFERENCES])
    set par(first-line-indent: 0pt, leading: 4pt, spacing: 12pt)
    if has(at("bibliography")) {
      render-bib(at("bibliography"), hanging-indent: .5in, leading: 4pt, entry-spacing: 12pt)
    } else if has(at("bib_manual")) { at("bib_manual") }
  }
  if has(at("appendix")) {
    pagebreak(weak: true)
    counter(heading).update(0)
    show heading.where(level: 1): set heading(numbering: n => [APPENDIX #numbering("A", n)], supplement: [Appendix])
    show heading.where(level: 1): h => {
      pagebreak(weak: true)
      metadata("uwl-appendix-cover")
      align(center + horizon, block(width: 100%, {
        context counter(heading).display(h.numbering)
        parbreak()
        upper(h.body)
      }))
      pagebreak(weak: true)
    }
    at("appendix")
  }
  metadata("uwl-document-end")
}
