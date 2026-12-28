#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-figures
  let has(v) = v not in (none, "", [], [ ], ())
  let m(k, d: "") = {
    let v = meta.at(k, default: d)
    if v == none { d } else { v }
  }
  let s(k) = slots.at(k, default: none)
  let named = not m("is_blind", d: false)
  let authors = if named { m("authors", d: ()).map(a => a.at("name", default: "")).filter(has) } else { () }
  let committee = if named { m("committee").split("\n").filter(has) } else { () }
  let code = m("degree", d: "PhD")
  let forms = (MA: ("Master of Arts", "M.A."), MFA: ("Master of Fine Arts", "M.F.A."), MM: ("Master of Music", "M.M."), MS: ("Master of Science", "M.S."), MSE: ("Master of Science in Engineering", "M.S.E."), EdS: ("Specialist in Education", "Ed.S."), EdD: ("Doctor of Education", "Ed.D."), PhD: ("Doctor of Philosophy", "Ph.D."))
  let degree = forms.at(code, default: forms.PhD)
  let doctoral = code in ("PhD", "EdD")
  let doc-kind = if doctoral { "dissertation" } else if code == "EdS" { "project" } else { "thesis" }
  let year = if has(m("date")) { m("date").split(" ").last(default: "") } else { "" }
  let lead = if m("spacing", d: "double") == "onehalf" { 8.7pt } else { 15.6pt }
  let font = if m("face", d: "serif") == "sans" { latin-sans } else { latin-serif }
  let next() = pagebreak(weak: true)
  let folio(style) = context align(center, counter(page).display(style))
  set document(title: m("title"), author: authors)
  set page(paper: "us-letter", margin: 1in, numbering: none, header: none, footer: none)
  set text(font: font, size: 12pt, top-edge: 12pt, bottom-edge: 0pt, lang: "en", region: "US", fill: black)
  set par(leading: lead, spacing: lead, first-line-indent: (amount: .5in, all: true), justify: false)
  let flat(c) = {
    set par(first-line-indent: 0pt, justify: false)
    c
  }
  let pyramid() = context {
    let words = upper(m("title")).split(" ").filter(has)
    let width(a, b) = measure(words.slice(a, b).join(" ")).width
    let cuts = ()
    let n = words.len()
    if n > 0 and width(0, n) <= 468pt { cuts = (0, n) }
    if cuts.len() == 0 and n > 1 {
      let found = range(1, n).filter(i => width(0, i) <= 468pt and width(i, n) <= width(0, i))
      if found.len() > 0 { cuts = (0, found.first(), n) }
    }
    if cuts.len() == 0 and n > 2 and n <= 26 {
      for i in range(1, n - 1) {
        if cuts.len() == 0 and width(0, i) <= 468pt {
          let found = range(i + 1, n).filter(j => width(i, j) <= width(0, i) and width(j, n) <= width(i, j))
          if found.len() > 0 { cuts = (0, i, found.first(), n) }
        }
      }
    }
    if cuts.len() > 0 {
      range(cuts.len() - 1).map(i => words.slice(cuts.at(i), cuts.at(i + 1)).join(" ")).join(linebreak())
    } else { upper(m("title")) }
  }
  if has(s("abstract")) {
    page(margin: (x: 1in, top: 1.25in, bottom: 1in), numbering: none, footer: none, {
      v(.5in)
      align(center, flat({
        set par(leading: 1.5pt, spacing: 1.5pt)
        if has(m("title")) { pyramid(); parbreak() }
        if authors.len() > 0 {
          v(27pt)
          [#authors.join(", "), #degree.last()]
          parbreak()
        }
        v(13.5pt)
        [Western Michigan University#if has(year) { [, #year] }]
      }))
      v(30pt)
      set par(leading: 15.6pt, spacing: 15.6pt)
      s("abstract")
    })
  }
  page(numbering: none, footer: none, {
    set par(leading: 1.5pt, spacing: 1.5pt, first-line-indent: 0pt)
    let crowded = authors.len() > 2 or committee.len() > 5
    align(center, {
      v(.75in)
      if has(m("title")) { pyramid(); parbreak() }
      if authors.len() > 0 {
        v(if crowded { 45pt } else { 78pt })
        [by]
        v(13.5pt)
        authors.join(", ")
        parbreak()
      }
      v(if crowded { 55pt } else { 132pt })
      [A #doc-kind submitted to the Graduate College]
      linebreak()
      [in partial fulfillment of the requirements]
      linebreak()
      [for the degree of #degree.first()]
      if has(m("department")) { linebreak(); m("department") }
      linebreak()
      [Western Michigan University]
      if has(m("date")) { linebreak(); m("date") }
    })
    if committee.len() > 0 {
      v(if crowded { 45pt } else { 132pt })
      [#if doctoral { [Doctoral Committee:] } else if code == "EdS" { [Specialist Project Committee:] } else { [Thesis Committee:] }]
      v(13.5pt)
      pad(left: .5in, committee.join(linebreak()))
    }
  })
  if named and authors.len() > 0 {
    page(numbering: none, footer: none, {
      v(1fr)
      align(center, flat({
        set par(leading: 1.5pt, spacing: 1.5pt)
        [Copyright by]
        linebreak()
        authors.join(", ")
        if has(year) { linebreak(); year }
      }))
      v(1fr)
    })
  }
  let front-title(t, listed: true) = {
    set heading(numbering: none, outlined: listed)
    show heading: h => block(width: 100%, sticky: true, below: 27pt, align(center, text(size: 12pt, h)))
    heading(t)
  }
  let front-section(t, cont, mark, payload, listed: true, start: none) = {
    page(margin: (x: 1in, top: 1.75in, bottom: if mark == <wm-ack> { 1in } else { 1.2in }), numbering: "i", footer: folio("i"), footer-descent: 0pt, header-ascent: .36in, header: context {
      let start = query(mark).first(default: none)
      if start != none and here().page() > start.location().page() {
        align(center, flat(cont))
      }
    }, {
      if start != none { counter(page).update(start) }
      [#metadata(none)#mark]
      front-title(t, listed: listed)
      payload
    })
  }
  let has-ack = named and has(s("acknowledgements"))
  let ack-mark = <wm-ack>
  let contents-mark = <wm-contents>
  if has-ack {
    front-section([ACKNOWLEDGMENTS], [Acknowledgments—Continued], ack-mark, {
      set par(leading: 15.6pt, spacing: 15.6pt, first-line-indent: (amount: .5in, all: true))
      s("acknowledgements")
      if authors.len() > 0 {
        v(27pt)
        pad(left: 50%, flat(authors.join(", ")))
      }
    }, start: 2)
  }
  context if query(heading.where(outlined: true)).len() > 0 {
    front-section([TABLE OF CONTENTS], [Table of Contents—Continued], contents-mark, {
      set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
      show outline.entry.where(level: 1): it => block(above: 9pt, below: 0pt, it)
      outline(title: none, indent: 27pt, target: heading.where(outlined: true))
    }, listed: false, start: if has-ack { none } else { 2 })
  }
  for (kind, title, cont, mark) in ((table, [LIST OF TABLES], [List of Tables—Continued], <wm-tables>), (image, [LIST OF FIGURES], [List of Figures—Continued], <wm-figures>)) {
    context if query(figure.where(kind: kind)).len() > 1 {
      front-section(title, cont, mark, {
        set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
        show outline.entry: it => block(above: 6pt, below: 0pt, it)
        outline(title: none, target: figure.where(kind: kind))
      })
    }
  }
  if has(s("abbreviations")) { front-section([LIST OF ABBREVIATIONS], [List of Abbreviations—Continued], <wm-abbrev>, s("abbreviations")) }
  if has(s("acronyms")) { front-section([LIST OF ACRONYMS], [List of Acronyms—Continued], <wm-acronyms>, s("acronyms")) }
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) {
    next()
    let top-folio = m("folio_position", d: "bottom") == "top"
    set page(numbering: "1", header: if top-folio { context {
      let first = query(<wm-body-start>).first(default: none)
      align(right, if first == none { counter(page).display("1") } else { numbering("1", here().page() - first.location().page() + 1) })
    } } else { none }, footer: if top-folio { none } else { folio("1") }, footer-descent: 0pt, header-ascent: 0pt)
    counter(page).update(1)
    show: oni-academic-defaults
    set heading(numbering: (..ns) => if ns.pos().len() == 1 { [Chapter #numbering("I", ns.pos().first())] } else { numbering("I.1", ..ns.pos()) })
    show heading: set text(weight: "bold", size: 12pt)
    show heading.where(level: 1): set par(first-line-indent: 0pt)
    show heading.where(level: 1): set block(sticky: true, above: lead + 12pt, below: lead)
    show heading.where(level: 2): set par(first-line-indent: 0pt)
    show heading.where(level: 2): set block(sticky: true, above: lead + 12pt, below: lead)
    show heading.where(level: 3): set par(first-line-indent: 0pt)
    show heading.where(level: 3): set block(sticky: true, above: lead + 12pt, below: lead)
    show heading.where(level: 4): set par(first-line-indent: 0pt)
    show heading.where(level: 4): set block(sticky: true, above: lead + 12pt, below: lead)
    show heading.where(level: 1): h => context {
      if h.numbering != none {
        next()
        align(center, {
          [CHAPTER #numbering("I", counter(heading).at(h.location()).first())]
          v(12pt)
          upper(h.body)
        })
        v(12pt)
      } else { align(center, h) }
    }
    show heading.where(level: 2): set align(center)
    show heading.where(level: 3): set align(left)
    show heading.where(level: 4): h => pad(left: .5in, h)
    show heading.where(level: 5): h => [#strong(h.body). ]
    show quote.where(block: true): q => {
      set par(leading: 1.5pt, spacing: 1.5pt, first-line-indent: 0pt)
      pad(left: .5in, right: .5in, q)
    }
    set figure(gap: 8pt)
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show figure.caption: set text(font: font, size: 12pt)
    show figure.caption: set par(leading: 1.5pt, spacing: 1.5pt, first-line-indent: 0pt)
    show table.cell: set text(size: 11pt, top-edge: 11pt)
    show table.cell: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
    show footnote.entry: set text(size: 10pt, top-edge: 10pt)
    show footnote.entry: set par(leading: 1.5pt, spacing: 1.5pt, first-line-indent: 0pt)
    let capital-chapters(c) = {
      let nodes = if c.has("children") { c.children } else { (c,) }
      for x in nodes {
        if x.func() == heading and x.at("depth", default: 1) == 1 {
          let h = heading(level: 1, outlined: x.at("outlined", default: true), upper(x.body))
          let tag = x.at("label", default: none)
          if tag == none { h } else { [#h#tag] }
        } else { x }
      }
    }
    [#metadata(none)<wm-body-start>]
    if has(s("body")) { oni-run-in-headings(capital-chapters(s("body")), levels: (5,)) }
    if has(s("bibliography")) {
      next()
      front-title([REFERENCES])
      render-bib(s("bibliography"), size: 12pt, leading: 1.5pt, entry-spacing: lead, hanging-indent: .5in)
    }
    if has(s("appendix")) {
      let raw = s("appendix")
      let nodes = if raw.has("children") { raw.children } else { (raw,) }
      let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).at("depth", default: 1) == 1)
      let total = calc.max(1, cuts.len())
      let prefix = if cuts.len() > 0 { nodes.slice(0, cuts.first()) } else { () }
      for i in range(total) {
        next()
        let letter = numbering("A", i + 1)
        let source = if cuts.len() > 0 { nodes.at(cuts.at(i)) } else { none }
        let label-text = [Appendix#if total > 1 { [ #letter] }]
        let h = heading(level: 1, numbering: none, outlined: true, if source == none { label-text } else { [#label-text: #source.body] })
        let tag = if source == none { none } else { source.at("label", default: none) }
        if i == 0 and prefix.len() > 0 { prefix.join() }
        v(1fr)
        align(center, {
          show heading: it => {
            label-text
            if source != none { parbreak(); flat(source.body) }
          }
          if tag == none { h } else { [#h#tag] }
        })
        v(1fr)
        next()
        let material = if source == none { raw } else { nodes.slice(cuts.at(i) + 1, cuts.at(i + 1, default: nodes.len())).join() }
        counter(heading).update((i + 1, 0))
        set heading(numbering: "A.1")
        oni-run-in-headings(material, levels: (5,))
      }
    }
  }
}
