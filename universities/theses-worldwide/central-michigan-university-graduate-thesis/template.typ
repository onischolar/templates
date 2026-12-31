#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-acknowledgement": slots.at("ai-acknowledgement-blind", default: none))} else {slots}
  // Truncate the running title at a full Latin word; CJK grapheme boundaries remain valid.
  let short-word(v, n, suffix: "") = {
    let c = v.clusters()
    if c.len() <= n { return v }
    let word = regex("[\\p{Latin}\\p{N}\\p{M}]")
    let k = calc.max(0, n)
    let boundary = k
    if k > 0 and c.at(k - 1).match(word) != none and c.at(k).match(word) != none {
      while k > 0 and c.at(k - 1).match(word) != none { k -= 1 }
    }
    while k > 0 and c.at(k - 1).match(regex("^\\s$")) != none { k -= 1 }
    if k == 0 {
      // An overlong initial token is omitted rather than split.
      let rest = c.slice(boundary).join("").replace(regex("^\\S+\\s*"), "")
      if rest != "" and rest != v { short-word(rest, n, suffix: suffix) } else { "" }
    } else { c.slice(0, k).join("") + suffix }
  }

  show: oni-figures
  let has(x) = x not in (none, "", [], [ ], ())
  let m(k, d: "") = {
    let v = meta.at(k, default: d)
    if v == none { d } else { v }
  }
  let s(k) = slots.at(k, default: none)
  let named = not m("is_blind", d: false)
  let authors = if named { m("authors", d: ()).map(a => a.at("name", default: "")).filter(has) } else { () }
  let raw-head = upper(if has(m("running_head")) { m("running_head") } else { m("title") }).clusters()
  let short-head = short-word(raw-head.join(""), 50).clusters()
  let doc-kind = (thesis: "Thesis", dissertation: "Dissertation", "journal-articles": "Journal Articles", books: "Book(s)").at(m("document_type", d: "dissertation"), default: "Dissertation")
  let next() = pagebreak(weak: true)
  let lead = 15.6pt
  set document(title: m("title"), author: authors)
  set page(paper: "us-letter", margin: 1in, header-ascent: .5in, header: context {
    set text(font: latin-serif, size: 12pt)
    set par(first-line-indent: 0pt)
    let short = short-head
    let folio = counter(page).display("1")
    let limit = 468pt - measure(folio).width - 12pt
    while short.len() > 0 and measure(short.join("")).width > limit {
      short = short-word(short.join(""), short.len() - 1).clusters()
    }
    grid(columns: (1fr, auto), column-gutter: 1em, short.join(""), folio)
  })
  set text(font: latin-serif, size: 12pt, top-edge: 12pt, bottom-edge: 0pt, lang: "en", region: "US", fill: black)
  set par(leading: lead, spacing: lead, first-line-indent: (amount: .5in, all: true), justify: false)
  let flat(c) = {
    set par(first-line-indent: 0pt)
    c
  }
  align(center, flat({
    v(108pt)
    if has(m("title")) {
      strong(m("title"))
      parbreak()
    }
    if authors.len() > 0 {
      v(27.6pt)
      authors.join(", ")
      parbreak()
    }
    [Central Michigan University]
    if has(m("program")) { parbreak(); m("program") }
    parbreak()
    doc-kind
    if has(m("defense_date")) { parbreak(); m("defense_date") }
  }))
  let front-title(t, listed: true) = {
    set heading(numbering: none, outlined: listed)
    show heading: h => block(width: 100%, sticky: true, below: lead, align(center, text(weight: "bold", size: 12pt, h)))
    heading(t)
  }
  let front(t, c, listed: true) = if has(c) {
    next()
    front-title(t, listed: listed)
    c
  }
  if named {
    if has(s("copyright")) { next(); align(center, flat(s("copyright"))) }
    if has(s("dedication")) { next(); align(center, flat(s("dedication"))) }
    front([Acknowledgments], s("acknowledgements"))
  }
  if has(s("abstract")) {
    next()
    front-title([Abstract])
    flat(s("abstract"))
    if m("keywords_list", d: ()).len() > 0 {
      parbreak()
      [#emph[Keywords:] #m("keywords_list", d: ()).join(", ")]
    }
  }
  context if query(heading.where(outlined: true)).len() > 0 {
    next()
    front-title([Table of Contents], listed: false)
    set par(leading: 5pt, spacing: 5pt, first-line-indent: 0pt)
    show outline.entry.where(level: 1): set text(weight: "bold")
    show outline.entry.where(level: 1): it => block(above: 6pt, below: 0pt, it)
    outline(title: none, target: heading.where(outlined: true))
  }
  context if query(figure.where(kind: table)).len() > 0 {
    next()
    front-title([List of Tables])
    set par(leading: 5pt, spacing: 5pt, first-line-indent: 0pt)
    outline(title: none, target: figure.where(kind: table))
  }
  context if query(figure.where(kind: image)).len() > 0 {
    next()
    front-title([List of Figures])
    set par(leading: 5pt, spacing: 5pt, first-line-indent: 0pt)
    outline(title: none, target: figure.where(kind: image))
  }
  front([List of Abbreviations], s("abbreviations"))
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) or has(s("ai-acknowledgement")) or has(s("permissions")) {
    next()
    show: oni-academic-defaults
    set heading(numbering: none)
    show heading: set text(weight: "bold", size: 12pt)
    show heading.where(level: 1): set align(center)
    show heading.where(level: 2): set align(left)
    show heading.where(level: 3): set align(left)
    show heading.where(level: 3): set text(style: "italic")
    show heading.where(level: 1): set par(first-line-indent: 0pt)
    show heading.where(level: 2): set par(first-line-indent: 0pt)
    show heading.where(level: 3): set par(first-line-indent: 0pt)
    show heading.where(level: 1): set block(above: lead, below: lead, sticky: true)
    show heading.where(level: 2): set block(above: lead, below: lead, sticky: true)
    show heading.where(level: 3): set block(above: lead, below: lead, sticky: true)
    show heading.where(level: 4): h => [#strong(h.body). ]
    show heading.where(level: 5): h => [#strong(emph(h.body)). ]
    show quote.where(block: true): q => {
      set par(first-line-indent: 0pt)
      pad(left: .5in, q)
    }
    set figure(gap: 6pt)
    show figure: set align(left)
    show figure.where(kind: image): set figure.caption(position: top)
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.caption: it => context block(width: 100%, sticky: true, align(left, flat({
      strong([#it.supplement #it.counter.display(it.numbering)])
      linebreak()
      emph(it.body)
    })))
    show table.cell: set par(first-line-indent: 0pt, justify: false, leading: 3pt, spacing: 3pt)
    show footnote.entry: set text(size: 10pt, top-edge: 10pt)
    show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
    if has(s("body")) { oni-run-in-headings(s("body")) }
    if has(s("bibliography")) {
      next()
      front-title([References])
      render-bib(s("bibliography"), size: 12pt, leading: lead, entry-spacing: lead, hanging-indent: .5in)
    }
    let appendices = (("ai-acknowledgement", [AI Acknowledgment]), ("permissions", [Copyright Permissions])).filter(item => has(s(item.first())))
    let raw = s("appendix")
    let pieces = if raw == none { () } else if raw.has("children") { raw.children } else { (raw,) }
    let user-count = if has(raw) { calc.max(1, pieces.filter(x => x.func() == heading and x.at("depth", default: 1) == 1).len()) } else { 0 }
    let total = user-count + appendices.len()
    if has(s("appendix")) {
      let raw = s("appendix")
      let nodes = if raw.has("children") { raw.children } else { (raw,) }
      let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).at("depth", default: 1) == 1)
      let count = calc.max(1, cuts.len())
      let prefix = if cuts.len() > 0 { nodes.slice(0, cuts.first()) } else { () }
      for i in range(count) {
        next()
        let letter = numbering("A", i + 1)
        let source = if cuts.len() > 0 { nodes.at(cuts.at(i)) } else { none }
        let title = [Appendix#if total > 1 { [ #letter] }]
        let h = heading(level: 1, numbering: none, outlined: true, title)
        let tag = if source == none { none } else { source.at("label", default: none) }
        if i == 0 and prefix.len() > 0 { prefix.join() }
        if tag == none { h } else { [#h#tag] }
        if source != none { align(center, strong(flat(source.body))) }
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        set figure(numbering: n => [#letter#n])
        set math.equation(numbering: n => [(#letter#n)])
        let content = if source == none { raw } else { nodes.slice(cuts.at(i) + 1, cuts.at(i + 1, default: nodes.len())).join() }
        oni-run-in-headings(content)
      }
    }
    for (i, item) in appendices.enumerate() {
      next()
      front-title([Appendix#if total > 1 { [ #numbering("A", user-count + i + 1)] }])
      align(center, strong(flat(item.last())))
      s(item.first())
    }
  }
}
