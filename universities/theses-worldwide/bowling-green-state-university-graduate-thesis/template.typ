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
  let chair = if named { m("chair") } else { "" }
  let rep = if named { m("representative") } else { "" }
  let committee = if named { m("committee").split("\n").filter(has) } else { () }
  let doctoral = m("degree", d: "PhD") == "PhD"
  let degree-name = if has(m("degree_name")) { m("degree_name") } else if doctoral { "Doctor of Philosophy" } else { "Master of Arts" }
  let numbered = m("heading_mode", d: "sections") == "chapters"
  let next() = pagebreak(weak: true)
  let folio(style, running: false) = context {
    let first = if running { query(<bgsu-body-start>).first(default: none) } else { none }
    let displayed = if first == none { counter(page).display(style) } else { numbering(style, here().page() - first.location().page() + 1) }
    if running and has(m("running_head")) { grid(columns: (1fr, auto), align: (left, right), m("running_head"), displayed) }
    else { align(right, displayed) }
  }
  let mylang = m("lang_code", d: "en").split("-").first()
  set document(title: m("title"), author: authors)
  set page(paper: "us-letter", margin: 1in, numbering: none, header: none, footer: none)
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, top-edge: 12pt, bottom-edge: 0pt, lang: mylang, fill: black)
  set par(leading: 15.6pt, spacing: 15.6pt, first-line-indent: (amount: .5in, all: true), justify: false)
  let flat(c) = { set par(first-line-indent: 0pt); c }
  let front-title(t, listed: false, below: 15.6pt) = {
    set heading(numbering: none, outlined: listed, bookmarked: true)
    show heading: h => block(width: 100%, sticky: true, below: below, align(center, text(size: 12pt, weight: "regular", h.body)))
    heading(t)
  }
  page(numbering: none, footer: none, {
    counter(page).update(1)
    let crowded = authors.len() > 2 or committee.len() > 4 or m("title").len() > 145
    align(center, flat({
      v(if crowded { 40pt } else if doctoral { 80pt } else { 105pt })
      if has(m("title")) {
        show heading: h => block(width: 100%, align(center, text(size: 12pt, weight: "regular", h.body)))
        heading(numbering: none, outlined: false, bookmarked: true, upper(m("title")))
        parbreak()
      }
      if authors.len() > 0 {
        v(if crowded { 20pt } else { 62pt })
        names
        parbreak()
      }
      v(if crowded { 25pt } else { 70pt })
      if doctoral { [A Dissertation] } else { [A Thesis] }
      parbreak()
      set par(leading: 1.8pt, spacing: 1.8pt)
      [Submitted to the Graduate College of Bowling Green]
      linebreak()
      [State University in partial fulfillment of]
      linebreak()
      [the requirements for the degree of]
      v(27.6pt)
      degree-name
      if has(m("date")) { parbreak(); v(13.8pt); str(m("date")) }
    }))
    if has(chair) or has(rep) or committee.len() > 0 {
      pad(left: 50%, flat({
        set par(leading: 1.8pt, spacing: 1.8pt)
        v(13.8pt)
        [Committee:]
        for b in ((if has(chair) { [#chair, Committee Chair] } else { none }), (if doctoral and has(rep) { [#rep,#linebreak() Graduate Faculty Representative] } else { none })) {
          if has(b) { parbreak(); v(13.8pt); b }
        }
        for member in committee { parbreak(); v(13.8pt); member }
      }))
    }
  })
  if named and authors.len() > 0 and has(m("copyright_year")) {
    next()
    v(1fr)
    align(center, flat({
      [© #str(m("copyright_year"))]
      parbreak()
      names
      parbreak()
      [All Rights Reserved]
    }))
    v(40pt)
  }
  next()
  set page(numbering: "i", header: folio("i"), header-ascent: 8.7pt, footer: none)
  if has(s("abstract")) {
    front-title([ABSTRACT], below: 29.4pt)
    if has(chair) { flat([#chair, Committee Chair]); parbreak(); v(27.6pt) }
    set par(first-line-indent: (amount: .5in, all: true))
    s("abstract")
  }
  if named and has(s("frontispiece")) { next(); align(center, flat(s("frontispiece"))) }
  if named and has(s("dedication")) {
    next()
    v(4 * 27.6pt)
    align(center, flat(s("dedication")))
  }
  if named and has(s("acknowledgements")) {
    next()
    front-title([ACKNOWLEDGMENTS])
    set par(first-line-indent: (amount: .5in, all: true))
    s("acknowledgements")
  }
  context if query(heading.where(outlined: true)).len() > 0 {
    next()
    front-title([TABLE OF CONTENTS], below: 0pt)
    align(right, flat([Page]))
    set par(first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt)
    outline(title: none, indent: 36pt, target: heading.where(outlined: true))
  }
  for (kind, title) in ((image, [LIST OF FIGURES]), (table, [LIST OF TABLES])) {
    context {
      let starts = query(<bgsu-body-start>)
      let ends = query(<bgsu-body-end>)
      if starts.len() > 0 and ends.len() > 0 {
        let target = figure.where(kind: kind).after(starts.first().location()).before(ends.first().location())
        if query(target).len() > 0 {
          next()
          front-title(title, below: 0pt)
          grid(columns: (1fr, auto), align: (left, right), if kind == table { [Table] } else { [Figure] }, [Page])
          set par(first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt)
          show outline.entry: it => context {
            let n = counter(figure.where(kind: kind)).at(it.element.location()).first()
            link(it.element.location(), it.indented(str(n), it.inner()))
          }
          outline(title: none, target: target)
        }
      }
    }
  }
  if has(s("disclosure")) {
    next()
    front-title([DISCLOSURE STATEMENTS])
    set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 7pt)
    s("disclosure")
  }
  if has(s("preface")) { next(); front-title([PREFACE]); s("preface") }
  if has(s("abbreviations")) { next(); front-title([LIST OF ABBREVIATIONS]); s("abbreviations") }
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) {
    next()
    set page(numbering: "1", header: folio("1", running: true), footer: none)
    counter(page).update(1)
    show: oni-academic-defaults
    set heading(numbering: (..ns) => if ns.pos().len() == 1 { [CHAPTER #numbering("I", ns.pos().first()).] } else { numbering("1.1", ..ns.pos()) })
    show heading: set text(size: 12pt)
    show heading.where(level: 1): h => block(width: 100%, sticky: true, below: 15.6pt, align(center, text(size: 12pt, weight: "regular", h)))
    show heading.where(level: 2): set text(weight: "bold")
    show heading.where(level: 2): set block(sticky: true, above: 15.6pt, below: 15.6pt)
    show heading.where(level: 2): set align(center)
    show heading.where(level: 3): set text(weight: "bold")
    show heading.where(level: 3): set block(sticky: true, above: 15.6pt, below: 15.6pt)
    show heading.where(level: 3): set align(left)
    show heading.where(level: 4): h => [#strong(h.body). ]
    show heading.where(level: 5): h => [#strong(emph(h.body)). ]
    show heading.where(level: 6): set block(sticky: true, above: 15.6pt, below: 15.6pt)
    show heading.where(level: 6): set align(left)
    show quote.where(block: true): it => pad(left: .5in, it)
    set figure(gap: 8pt)
    show figure: set align(center)
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show figure.caption: set text(size: 12pt)
    show figure.caption: set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt)
    show table.cell: set text(size: 12pt)
    show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
    show footnote.entry: set text(size: 10pt, top-edge: 10pt)
    show footnote.entry: set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt)
    let plain(c) = if c.func() == text { c.at("text", default: "") } else { c.at("children", default: ()).map(plain).join() }
    let chapters(c, inside: false) = {
      for x in c.at("children", default: (c,)) {
        if x.func() == heading {
          let lv = x.at("depth", default: 1)
          let body = if lv == 1 { upper(x.body) } else { x.body }
          let free = lv != 1 or not numbered or inside or lower(plain(x.body)) in ("introduction", "conclusion")
          if lv == 1 { next() }
          let h = if free { heading(level: lv, numbering: none, outlined: x.at("outlined", default: true), body) } else { heading(level: lv, outlined: x.at("outlined", default: true), body) }
          let tag = x.at("label", default: none)
          if tag == none { h } else { [#h#tag] }
        } else { x }
      }
    }
    [#metadata(none)<bgsu-body-start>]
    if has(s("body")) { oni-run-in-headings(chapters(s("body"))) }
    [#metadata(none)<bgsu-body-end>]
    if has(s("bibliography")) {
      next()
      front-title(m("bibliography_title", d: "REFERENCES"), listed: true)
      render-bib(s("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 15.6pt, hanging-indent: .5in)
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
        let title = if source == none { [APPENDIX #letter] } else { [APPENDIX #letter. #upper(source.body)] }
        let h = heading(level: 1, numbering: none, title)
        let tag = if source == none { none } else { source.at("label", default: none) }
        if tag == none { h } else { [#h#tag] }
        if i == 0 and prefix.len() > 0 { prefix.join() }
        let payload = if source == none { raw } else { nodes.slice(cuts.at(i) + 1, cuts.at(i + 1, default: nodes.len())).join() }
        oni-run-in-headings(chapters(payload, inside: true))
      }
    }
  }
}
