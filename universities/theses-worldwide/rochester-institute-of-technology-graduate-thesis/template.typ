#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-figures
  let has(v) = v not in (none, "", [], [ ], ())
  let m(k, d: "") = { let v = meta.at(k, default: d); if v == none { d } else { v } }
  let s(k) = slots.at(k, default: none)
  let named = not m("is_blind", d: false)
  let authors = if named { m("authors", d: ()).map(a => a.at("name", default: "")).filter(has) } else { () }
  let names = authors.join(", ")
  let committee = if named { m("committee").split("\n").filter(has) } else { () }
  let doctoral = m("degree", d: "PhD") == "PhD"
  let doc-kind = if doctoral { "dissertation" } else { "thesis" }
  let degree-name = if has(m("degree_name")) { m("degree_name") } else if doctoral { "Doctor of Philosophy" } else { "Master of Science" }
  let sans = ("Arial",) + latin-sans
  let serif = ("Times New Roman",) + latin-serif
  let next() = pagebreak(weak: true)
  let folio(style) = context align(center, counter(page).display(style))
  let leading = if m("spacing", d: "double") == "onehalf" {8.7pt} else {15.6pt}
  set document(title: m("title"), author: authors)
  set page(paper: "us-letter", margin: 1in, numbering: none, header: none, footer: none)
  set text(font: sans, size: 12pt, lang: "en", region: "US", top-edge: 12pt, bottom-edge: 0pt, fill: black)
  set par(leading: 12pt, spacing: 12pt, first-line-indent: 0pt, justify: false)
  let flat(c) = { set par(first-line-indent: 0pt); c }
  let cover-title() = if has(m("title")) { text(size: 16pt, weight: "bold", m("title")) }
  let front-title(t, listed: false) = {
    set heading(numbering: none, outlined: listed, bookmarked: true)
    show heading: h => block(width: 100%, sticky: true, below: 12pt, text(size: 12pt, weight: "bold", h.body))
    heading(t)
  }
  if m("export_mode", d: "manuscript") == "signature" {
    set page(margin: (x: .65in, top: .8in, bottom: .6in))
    align(center, {
      text(size: 14pt, weight: "bold", "Rochester Institute of Technology")
      if has(m("college")) { parbreak(); strong(m("college")) }
      if has(m("department")) { parbreak(); strong(m("department")) }
    })
    v(22pt)
    strong([Student Name:])
    if authors.len() > 0 { [ #names] }
    v(15pt)
    strong([Thesis/Dissertation Title:])
    if has(m("title")) { parbreak(); m("title") }
    v(38pt)
    text(size: 14pt, weight: "bold", [Committee Approval])
    for (i, person) in committee.enumerate() {
      block(width: 100%, breakable: false, {
        v(25pt)
        line(length: 100%, stroke: .7pt)
        v(4pt)
        grid(columns: (1fr, 90pt), column-gutter: 20pt, align: (left + top, left + top), person, [Date])
        if i == 0 { [Committee Chair / Title] } else { [Advisor / Title] }
      })
    }
  } else {
    page(numbering: none, footer: none, {
      counter(page).update(1)
      let crowded = m("title").len() > 150 or authors.len() > 2
      align(center, {
        v(if crowded { 32pt } else { 51pt })
        cover-title()
        if authors.len() > 0 {
          v(if crowded { 25pt } else { 45pt })
          [by]
          parbreak()
          names
        }
        v(if crowded { 62pt } else { 92pt })
        [A #doc-kind submitted in partial fulfillment of the requirements for the degree of]
        parbreak()
        degree-name
        if has(m("department")) { parbreak(); str(m("department")) }
        if has(m("college")) { parbreak(); [In the #m("college")] }
        parbreak()
        [at the Rochester Institute of Technology#if has(m("campus")) { [, #m("campus")] }]
        if has(m("date")) { v(if crowded { 85pt } else { 150pt }); str(m("date")) }
      })
    })
    if named and committee.len() > 0 {
      next()
      align(center, {
        v(117pt)
        cover-title()
        if authors.len() > 0 { parbreak(); [by]; parbreak(); names }
      })
      v(115pt)
      [The #doc-kind was examined and approved by:]
      v(8pt)
      set par(leading: 4pt, spacing: 4pt)
      for person in committee { person; parbreak() }
    }
    next()
    set page(numbering: "i", footer: folio("i"), footer-descent: 0pt)
    if has(s("abstract")) {
      front-title([Abstract])
      set par(leading: 15.6pt, spacing: 15.6pt, first-line-indent: 0pt)
      s("abstract")
    }
    if named and has(s("dedication")) { next(); front-title([Dedication]); s("dedication") }
    if named and has(s("acknowledgements")) { next(); front-title([Acknowledgments]); s("acknowledgements") }
    if has(s("ai-disclosure")) { next(); front-title([AI Disclosure Statement]); s("ai-disclosure") }
    context if query(heading.where(outlined: true)).len() > 0 {
      next()
      front-title([Table of Contents])
      set par(leading: 15.6pt, spacing: 15.6pt)
      outline(title: none, indent: .25in, target: heading.where(outlined: true))
    }
    for (kind, title) in ((table, [List of Tables]), (image, [List of Figures])) {
      context if query(figure.where(kind: kind)).len() > 0 {
        next()
        front-title(title)
        set par(leading: 6pt, spacing: 6pt)
        outline(title: none, target: figure.where(kind: kind))
      }
    }
    if has(s("abbreviations")) { next(); front-title([List of Abbreviations]); s("abbreviations") }
    if has(s("body")) or has(s("bibliography")) or has(s("appendix")) {
      next()
      set page(numbering: "1", footer: folio("1"))
      counter(page).update(1)
      set text(font: if m("font_style", d: "serif") == "sans" { sans } else { serif })
      set par(leading: leading, spacing: leading, first-line-indent: (amount: .5in, all: true))
      show: oni-academic-defaults
      set heading(numbering: "1.1")
      show heading: set text(size: 12pt, weight: "bold")
      show heading: set par(first-line-indent: 0pt)
      show heading: set block(sticky: true, above: leading + 12pt, below: leading)
      show heading.where(level: 1): h => context { next(); block(width: 100%, sticky: true, below: leading, h) }
      show quote.where(block: true): it => {
        set par(leading: 2pt, spacing: 2pt, first-line-indent: 0pt)
        pad(left: .5in, right: .5in, it)
      }
      set figure(gap: 8pt)
      show figure.where(kind: table): set figure.caption(position: top)
      show figure.where(kind: image): set figure.caption(position: bottom)
      show figure.caption: set text(size: 12pt)
      show figure.caption: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
      show table.cell: set text(size: 11pt, top-edge: 11pt)
      show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
      show footnote.entry: set text(size: 10pt, top-edge: 10pt)
      show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
      if has(s("body")) { s("body") }
      if has(s("bibliography")) {
        next()
        front-title([References], listed: true)
        render-bib(s("bibliography"), size: 12pt, leading: 2pt, entry-spacing: leading, hanging-indent: .5in)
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
          let title = if source == none { [Appendix #letter] } else { [Appendix #letter. #source.body] }
          let h = heading(level: 1, numbering: none, title)
          let tag = if source == none { none } else { source.at("label", default: none) }
          if tag == none { h } else { [#h#tag] }
          if i == 0 and prefix.len() > 0 { prefix.join() }
          let payload = if source == none { raw } else { nodes.slice(cuts.at(i) + 1, cuts.at(i + 1, default: nodes.len())).join() }
          counter(heading).update((i + 1, 0))
          set heading(numbering: "A.1")
          payload
        }
      }
    }
  }
}
