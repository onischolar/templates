#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-figures
  let has(v) = v not in (none, "", [], [ ], ())
  let m(k, d: "") = { let v = meta.at(k, default: d); if v == none { d } else { v } }
  let s(k) = slots.at(k, default: none)
  let named = not m("is_blind", d: false)
  let authors = if named { m("authors", d: ()).map(a => a.at("name", default: "")).filter(has) } else { () }
  let names = authors.join(", ")
  let chairs = if named { m("chairs").split("\n").filter(has) } else { () }
  let members = if named { m("members").split("\n").filter(has) } else { () }
  let degree = m("degree", d: "PhD")
  let forms = (MA: ("Master of Arts", "M.A."), MFA: ("Master of Fine Arts", "M.F.A."), MM: ("Master of Music", "M.M."), MS: ("Master of Science", "M.S."), PhD: ("Doctor of Philosophy", "Ph.D."), EdD: ("Doctor of Education", "Ed.D."), DMA: ("Doctor of Musical Arts", "D.M.A."), OtherMaster: ("Master's degree", ""), OtherDoctor: ("Doctoral degree", ""))
  let form = forms.at(degree, default: forms.PhD)
  let doctorate = degree in ("PhD", "EdD", "DMA", "OtherDoctor")
  let doc-kind = if doctorate { "Dissertation" } else { "Thesis" }
  let degree-name = if has(m("degree_title")) { m("degree_title") } else { form.first() }
  let degree-abbr = if has(m("degree_abbr")) { m("degree_abbr") } else { form.last() }
  let co-chair = if chairs.len() > 1 { "Committee Co-Chair" } else { "Committee Chair" }
  let next() = pagebreak(weak: true)
  let folio(style) = context align(center, counter(page).display(style))
  let TNR = ("Times New Roman",) + latin-serif
  set document(title: m("title"), author: authors)
  set page(paper: "us-letter", margin: 1in, numbering: none, header: none, footer: none)
  set text(font: TNR, size: 12pt, lang: "en", region: "US", top-edge: 12pt, bottom-edge: 0pt)
  set par(leading: 15.6pt, spacing: 15.6pt, first-line-indent: (amount: 36pt, all: true), justify: false)
  let flat(c) = { set par(first-line-indent: 0pt); c }
  let front-title(t, listed: false, below: 28pt) = {
    set heading(numbering: none, outlined: listed)
    show heading: h => block(width: 100%, sticky: true, below: below, align(center, text(size: 12pt, weight: "regular", h.body)))
    heading(t)
  }
  if has(s("abstract")) {
    page(numbering: none, footer: none, {
      flat({
        set par(leading: 1.8pt, spacing: 1.8pt)
        if authors.len() > 0 {
          if has(m("abstract_author")) { upper(m("abstract_author")) } else { upper(names) }
          [. #degree-abbr ]
        }
        if has(m("title")) { [#m("title"). ] }
        if has(m("year")) { [(#m("year"))] }
        parbreak()
        if chairs.len() > 0 {
          let directed = chairs.join(" and ")
          [Directed by #directed#if not directed.ends-with(".") { [.] } ]
        }
        context if has(s("body")) { [#counter(page).final().first() pp.] }
      })
      parbreak()
      s("abstract")
    })
  }
  page(numbering: none, footer: none, {
    counter(page).update(1)
    set par(first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt)
    align(center, {
      if has(m("title")) { upper(m("title")); parbreak() }
      if authors.len() > 0 { v(44pt); [by]; parbreak(); names; parbreak() }
      v(26pt)
      set par(leading: 1.8pt, spacing: 1.8pt)
      [A #doc-kind]
      linebreak()
      [Submitted to]
      linebreak()
      [the Faculty of The Graduate School at]
      linebreak()
      [The University of North Carolina at Greensboro]
      linebreak()
      [in Partial Fulfillment]
      linebreak()
      [of the Requirements for the Degree]
      linebreak()
      degree-name
      v(70pt)
      [Greensboro]
      if has(m("year")) { parbreak(); v(13.8pt); str(m("year")) }
      if chairs.len() > 0 {
        v(40pt)
        [Approved by]
        for chair in chairs {
          v(22pt)
          line(length: 58%, stroke: .5pt)
          v(3pt)
          chair
          linebreak()
          co-chair
          parbreak()
        }
      }
    })
  })
  set page(numbering: "i", footer: folio("i"), footer-descent: 0pt)
  if named and has(s("dedication")) {
    next()
    front-title([DEDICATION])
    set par(first-line-indent: (amount: 36pt, all: true))
    s("dedication")
  }
  if named and (chairs.len() > 0 or members.len() > 0 or has(m("acceptance")) or has(m("defense"))) {
    next()
    front-title([APPROVAL PAGE])
    [This #lower(doc-kind) written by #names has been approved by the following committee of the Faculty of The Graduate School at The University of North Carolina at Greensboro.]
    v(56pt)
    let signrow(role, person) = {
      pad(left: 36pt, grid(columns: (231pt, 1fr), column-gutter: 12pt, align: (left + top, left + top), flat(role), flat({ line(length: 95%, stroke: .5pt); v(4pt); person })))
      v(18pt)
    }
    for chair in chairs { signrow(co-chair, chair) }
    for member in members { signrow([Committee Member], member) }
    v(1fr)
    flat({
      set par(leading: 1.8pt, spacing: 1.8pt)
      if has(m("acceptance")) { m("acceptance"); linebreak(); [Date of Acceptance by Committee]; parbreak(); v(10pt) }
      if has(m("defense")) { m("defense"); linebreak(); [Date of Final Oral Examination] }
    })
    v(42pt)
  }
  if named and has(s("acknowledgements")) {
    next()
    front-title([ACKNOWLEDGEMENTS])
    set par(first-line-indent: (amount: 36pt, all: true))
    s("acknowledgements")
  }
  context if query(heading.where(outlined: true)).len() > 0 {
    next()
    front-title([TABLE OF CONTENTS], below: 38pt)
    set par(first-line-indent: 0pt, leading: 13.8pt, spacing: 13.8pt)
    show outline.entry.where(level: 1): it => block(above: 13.8pt, below: 0pt, it)
    outline(title: none, indent: 10.8pt, target: heading.where(outlined: true))
  }
  for (kind, title) in ((table, [LIST OF TABLES]), (image, [LIST OF FIGURES])) {
    context if query(figure.where(kind: kind)).len() > 0 {
      next()
      front-title(title, listed: true, below: 38pt)
      set par(first-line-indent: 0pt, leading: 13.8pt, spacing: 13.8pt)
      outline(title: none, target: figure.where(kind: kind))
    }
  }
  if has(s("abbreviations")) { next(); front-title([LIST OF ABBREVIATIONS], listed: true); s("abbreviations") }
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) {
    next()
    set page(numbering: "1", footer: folio("1"))
    counter(page).update(1)
    show: oni-academic-defaults
    set heading(numbering: (..ns) => if ns.pos().len() == 1 { [CHAPTER #numbering("I", ns.pos().first()):] } else { none })
    show heading: set text(size: 12pt)
    show heading.where(level: 1): h => context {
      if h.numbering != none {
        next()
        block(width: 100%, sticky: true, below: 28pt, align(center, text(size: 12pt, weight: "regular", [CHAPTER #numbering("I", counter(heading).at(h.location()).first()): #h.body])))
      } else { block(width: 100%, sticky: true, below: 28pt, align(center, text(size: 12pt, weight: "regular", h.body))) }
    }
    show heading.where(level: 2): set text(weight: "bold")
    show heading.where(level: 2): set block(sticky: true, above: 27.6pt, below: 15.6pt)
    show heading.where(level: 2): set align(center)
    show heading.where(level: 3): set text(weight: "bold")
    show heading.where(level: 3): set block(sticky: true, above: 27.6pt, below: 15.6pt)
    show heading.where(level: 3): set align(left)
    show heading.where(level: 4): set text(weight: "bold", style: "italic")
    show heading.where(level: 4): set block(sticky: true, above: 27.6pt, below: 15.6pt)
    show heading.where(level: 4): set align(left)
    show heading.where(level: 5): h => [#strong(h.body). ]
    set figure(gap: 8pt)
    show figure.caption: set text(size: 12pt, weight: "regular")
    show figure.caption: set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt)
    show figure.caption: set align(left)
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show table.cell: set text(size: 11pt, top-edge: 11pt)
    show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
    show footnote.entry: set text(size: 10pt, top-edge: 10pt)
    show footnote.entry: set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt)
    let chapters(c) = {
      for x in c.at("children", default: (c,)) {
        if x.func() == heading {
          let level = x.at("depth", default: 1)
          let h = if level == 1 { heading(level: level, outlined: x.at("outlined", default: true), upper(x.body)) } else { heading(level: level, numbering: none, outlined: x.at("outlined", default: true), x.body) }
          let tag = x.at("label", default: none)
          if tag == none { h } else { [#h#tag] }
        } else { x }
      }
    }
    if has(s("body")) { oni-run-in-headings(chapters(s("body")), levels: (5,)) }
    if has(s("bibliography")) {
      next()
      front-title([REFERENCES], listed: true)
      render-bib(s("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 15.6pt, hanging-indent: 36pt)
    }
    if has(s("appendix")) {
      let raw = s("appendix")
      let nodes = raw.at("children", default: (raw,))
      let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).at("depth", default: 1) == 1)
      let count = calc.max(1, cuts.len())
      let prefix = if cuts.len() > 0 { nodes.slice(0, cuts.first()) } else { () }
      for i in range(count) {
        next()
        let source = if cuts.len() > 0 { nodes.at(cuts.at(i)) } else { none }
        let letter = numbering("A", i + 1)
        let title = if source == none { [APPENDIX #letter] } else { [APPENDIX #letter: #upper(source.body)] }
        let h = heading(level: 1, numbering: none, title)
        let tag = if source == none { none } else { source.at("label", default: none) }
        if tag == none { h } else { [#h#tag] }
        if i == 0 and prefix.len() > 0 { prefix.join() }
        let payload = if source == none { raw } else { nodes.slice(cuts.at(i) + 1, cuts.at(i + 1, default: nodes.len())).join() }
        oni-run-in-headings(chapters(payload), levels: (5,))
      }
    }
  }
}
