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
  let committee = if named { m("committee").split("\n").filter(has).map(row => row.split("|").map(str.trim)) } else { () }
  let code = m("degree", d: "PhD")
  let degree = if code == "MFA" { "Master of Fine Arts in Creative Writing" } else if has(m("degree_name")) { m("degree_name") } else if code == "PhD" { "Doctor of Philosophy" } else { "Master's degree" }
  let doc-kind = if code == "PhD" { "dissertation" } else { "thesis" }
  let next() = pagebreak(weak: true)
  let folio(style) = context align(center, move(dx: -18pt, counter(page).display(style)))
  let fnt = ("Times New Roman",) + latin-serif
  let margins = (left: 1.5in, right: 1in, top: 1in, bottom: 1in)
  set document(title: m("title"), author: authors)
  set page(paper: "us-letter", margin: margins, numbering: none, header: none, footer: none)
  set text(font: fnt, size: 12pt, lang: "en", region: "US", top-edge: 12pt, bottom-edge: 0pt, fill: black)
  set par(leading: 15.6pt, spacing: 15.6pt, first-line-indent: (amount: .5in, all: true), justify: false)
  let flat(c) = { set par(first-line-indent: 0pt); c }
  let front-title(t, listed: false, below: 27.6pt) = {
    set heading(numbering: none, outlined: listed)
    show heading: h => block(width: 100%, sticky: true, below: below, align(center, text(size: 12pt, weight: "regular", h.body)))
    heading(t)
  }
  page(numbering: none, footer: none, {
    counter(page).update(1)
    align(center, flat({
      if has(m("title")) { upper(m("title")); parbreak() }
      v(48pt)
      if authors.len() > 0 { upper(names); parbreak() }
      let prior = if named { m("prior_degrees").split("\n\n").filter(has) } else { () }
      for part in prior {
        v(44pt)
        set par(leading: 1.8pt, spacing: 1.8pt)
        part.split("\n").join(linebreak())
        parbreak()
      }
      v(1fr)
      set par(leading: 1.8pt, spacing: 1.8pt)
      [submitted in partial fulfillment of requirements for the degree]
      linebreak()
      upper(degree)
      linebreak()
      [at the]
      if code == "MFA" { linebreak(); [NORTHEAST OHIO MFA]; linebreak(); [and] }
      linebreak()
      [CLEVELAND STATE UNIVERSITY]
      if has(m("date")) { linebreak(); str(m("date")) }
      v(70pt)
    }))
  })
  if named and authors.len() > 0 and has(m("copyright_year")) {
    next()
    v(1fr)
    align(center, flat([© COPYRIGHT BY #upper(names) #str(m("copyright_year"))]))
    v(1fr)
  }
  if named and (committee.len() > 0 or has(m("department")) or has(m("defense_date"))) {
    next()
    align(center, flat({
      set par(leading: 1.8pt, spacing: 1.8pt)
      [We hereby approve this #doc-kind]
      parbreak()
      [For]
      if authors.len() > 0 { parbreak(); line(length: 60%, stroke: .5pt); v(4pt); names; parbreak() }
      v(10pt)
      [Candidate for the #degree degree]
      parbreak()
      [for the Department of]
      if code == "MFA" { linebreak(); [English, the Northeast Ohio MFA Program] } else if has(m("department")) { linebreak(); str(m("department")) }
      parbreak()
      [and]
      linebreak()
      [CLEVELAND STATE UNIVERSITY'S]
      linebreak()
      [College of Graduate Studies by]
      for (i, fields) in committee.enumerate() {
        v(20pt)
        block(breakable: false, {
          line(length: 70%, stroke: .5pt)
          v(5pt)
          fields.first()
          linebreak()
          if i == 0 { [Chairperson of the Committee] } else { [Committee Member] }
          v(15pt)
          if fields.len() > 1 and has(fields.at(1)) { fields.at(1) } else { [Department & Date] }
        })
      }
      if has(m("defense_date")) { v(20pt); line(length: 70%, stroke: .5pt); v(5pt); str(m("defense_date")); linebreak(); [Student's Date of Defense] }
    }))
  }
  if named and has(s("dedication")) { next(); front-title([DEDICATION]); set par(first-line-indent: (amount: 36pt, all: true)); s("dedication") }
  if named and has(s("acknowledgements")) { next(); front-title([ACKNOWLEDGMENT]); set par(first-line-indent: (amount: 36pt, all: true)); s("acknowledgements") }
  next()
  set page(numbering: "i", footer: folio("i"), footer-descent: 20pt)
  if has(s("abstract")) {
    align(center, flat({
      if has(m("title")) { upper(m("title")); parbreak() }
      if authors.len() > 0 { upper(names); parbreak() }
    }))
    front-title([ABSTRACT], listed: true, below: 15.6pt)
    set par(first-line-indent: (amount: 36pt, all: true))
    s("abstract")
  }
  context if query(heading.where(outlined: true)).len() > 0 {
    next()
    front-title([TABLE OF CONTENTS])
    align(right, flat([Page]))
    set par(first-line-indent: 0pt, leading: 13.8pt, spacing: 13.8pt)
    let heads = heading.where(outlined: true)
    let starts = query(<csu-chapters-start>)
    let ends = query(<csu-chapters-end>)
    if starts.len() > 0 and ends.len() > 0 {
      outline(title: none, indent: 27pt, target: heads.before(starts.first().location()))
      if query(heads.after(starts.first().location()).before(ends.first().location())).len() > 0 {
        block(sticky: true, [CHAPTER])
        pad(left: 27pt, {
          show outline.entry: it => context {
            let el = it.element
            let prefix = if it.level == 1 and el.numbering != none { numbering("I.", counter(heading).at(el.location()).first()) } else { it.prefix() }
            link(el.location(), it.indented(prefix, it.inner()))
          }
          outline(title: none, indent: 27pt, target: heads.after(starts.first().location()).before(ends.first().location()))
        })
      }
      outline(title: none, indent: 27pt, target: heads.after(ends.first().location()))
    } else {
      outline(title: none, indent: 27pt, target: heads)
    }
  }
  for (kind, title) in ((table, [LIST OF TABLES]), (image, [LIST OF FIGURES])) {
    context if query(figure.where(kind: kind)).len() > 0 {
      next()
      front-title(title, listed: true)
      grid(columns: (1fr, auto), align: (left, right), if kind == table { [Table] } else { [Figure] }, [Page])
      set par(first-line-indent: 0pt, leading: 13.8pt, spacing: 13.8pt)
      show outline.entry: it => context {
        let n = counter(figure.where(kind: kind)).at(it.element.location()).first()
        let style = if kind == table and m("table_numbers", d: "roman") == "roman" { "I." } else { "1." }
        link(it.element.location(), it.indented(numbering(style, n), it.inner()))
      }
      outline(title: none, target: figure.where(kind: kind))
    }
  }
  if has(s("abbreviations")) { next(); front-title([NOMENCLATURE], listed: true); s("abbreviations") }
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) or has(s("index")) {
    next()
    set page(numbering: "1", footer: folio("1"), footer-descent: 20pt)
    counter(page).update(1)
    show: oni-academic-defaults
    set heading(numbering: (..ns) => if ns.pos().len() == 1 { [Chapter #numbering("I", ns.pos().first())] } else { numbering("1.1", ..ns.pos()) })
    show heading: set text(size: 12pt)
    show heading.where(level: 1): h => context {
      if h.numbering != none {
        next()
        v(2in)
        block(width: 100%, sticky: true, below: 28pt, align(center, text(size: 12pt, weight: "regular", {
          [CHAPTER #numbering("I", counter(heading).at(h.location()).first())]
          parbreak()
          h.body
        })))
      } else { block(width: 100%, sticky: true, below: 27.6pt, align(center, text(size: 12pt, weight: "regular", h.body))) }
    }
    show heading.where(level: 2): set block(sticky: true, above: 27.6pt, below: 15.6pt)
    show heading.where(level: 3): set block(sticky: true, above: 27.6pt, below: 15.6pt)
    show heading.where(level: 4): h => [#strong(h.body). ]
    show heading.where(level: 5): h => [#strong(emph(h.body)). ]
    show quote.where(block: true): it => {
      set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt)
      pad(left: .5in, right: .5in, it)
    }
    show figure.where(kind: table): set figure(numbering: if m("table_numbers", d: "roman") == "roman" { "I" } else { "1" })
    set figure(gap: 8pt)
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show figure.caption: set text(size: 12pt)
    show figure.caption: set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt)
    show table.cell: set text(size: 11pt, top-edge: 11pt)
    show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
    show footnote.entry: set text(size: 10pt, top-edge: 10pt)
    show footnote.entry: set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt)
    let chapters(c) = {
      for x in c.at("children", default: (c,)) {
        if x.func() == heading and x.at("depth", default: 1) == 1 {
          let h = heading(level: 1, outlined: x.at("outlined", default: true), upper(x.body))
          let tag = x.at("label", default: none)
          if tag == none { h } else { [#h#tag] }
        } else { x }
      }
    }
    [#metadata(none)<csu-chapters-start>]
    if has(s("body")) { oni-run-in-headings(chapters(s("body"))) }
    [#metadata(none)<csu-chapters-end>]
    if has(s("bibliography")) {
      next()
      front-title([REFERENCES], listed: true)
      render-bib(s("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 15.6pt, hanging-indent: .5in)
    }
    if has(s("appendix")) {
      let raw = s("appendix")
      let nodes = raw.at("children", default: (raw,))
      let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).at("depth", default: 1) == 1)
      let count = calc.max(1, cuts.len())
      next()
      v(1fr)
      front-title(if count > 1 { [APPENDICES] } else { [APPENDIX] }, listed: true)
      v(1fr)
      next()
      let prefix = if cuts.len() > 0 { nodes.slice(0, cuts.first()) } else { () }
      for i in range(count) {
        next()
        let source = if cuts.len() > 0 { nodes.at(cuts.at(i)) } else { none }
        let letter = numbering("A", i + 1)
        let title = if source == none { [APPENDIX #letter] } else { [#letter. #upper(source.body)] }
        let h = heading(level: 1, numbering: none, title)
        let tag = if source == none { none } else { source.at("label", default: none) }
        if tag == none { h } else { [#h#tag] }
        if i == 0 and prefix.len() > 0 { prefix.join() }
        let payload = if source == none { raw } else { nodes.slice(cuts.at(i) + 1, cuts.at(i + 1, default: nodes.len())).join() }
        counter(heading).update((i + 1, 0))
        set heading(numbering: "A.1")
        oni-run-in-headings(payload)
      }
    }
    if has(s("index")) { next(); front-title([INDEX], listed: true); s("index") }
  }
}
