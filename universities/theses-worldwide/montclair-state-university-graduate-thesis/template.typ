#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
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
    let x = meta.at(k, default: d)
    if x == none { d } else { x }
  }
  let s(k) = slots.at(k, default: none)
  let master = m("document_type", d: "doctoral") == "masters"
  let articles = m("document_type", d: "doctoral") == "articles"
  let named = not m("is_blind", d: false)
  let authors = if named { m("authors", d: ()).map(x => x.at("name", default: "")).filter(has) } else { () }
  let degree = m("degree")
  let chair = if named { m("chair") } else { "" }
  let committee = if named { m("committee").split("\n").filter(has) } else { () }
  let certifier = if named { m("certifier") } else { "" }
  let doc-name = if master { "Thesis" } else { "Dissertation" }
  let lead = 15.6pt
  let next() = pagebreak(weak: true)
  let head = upper(if has(m("running_head")) { m("running_head") } else { m("title") }).clusters()
  let short = short-word(head.join(""), 50).clusters()
  let flat(c) = {
    set par(first-line-indent: 0pt, justify: false)
    c
  }
  set document(title: m("title"), author: authors)
  set page(paper: "us-letter", margin: 1in, header-ascent: .5in, header: context {
    set text(font: ("Times New Roman",) + latin-serif, size: 12pt)
    set par(first-line-indent: 0pt)
    let h = short
    let number = counter(page).display("1")
    let limit = 468pt - measure(number).width - 12pt
    while h.len() > 0 and measure(h.join("")).width > limit {
      h = short-word(h.join(""), h.len() - 1).clusters()
    }
    grid(columns: (1fr, auto), column-gutter: 12pt, h.join(""), number)
  })
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, top-edge: 12pt, bottom-edge: 0pt, lang: "en", region: "US", fill: black)
  set par(leading: lead, spacing: lead, first-line-indent: (amount: .5in, all: true), justify: false)
  let front-title(t, listed: true) = {
    set heading(numbering: none, outlined: listed)
    show heading: h => block(width: 100%, sticky: true, below: lead, align(center, text(weight: "bold", size: 12pt, h)))
    heading(t)
  }
  let front(t, c) = if has(c) {
    next()
    front-title(t)
    c
  }
  let abstract-page() = if has(s("abstract")) {
    next()
    front-title([Abstract])
    flat(s("abstract"))
    if m("keywords_list", d: ()).len() > 0 {
      parbreak()
      [#emph[Keywords:] #m("keywords_list", d: ()).join(", ")]
    }
  }
  let title-page() = {
    next()
    align(center, flat({
      v(84pt)
      if has(m("title")) { strong(m("title")); parbreak() }
      v(27.6pt)
      [A #upper(doc-name)]
      linebreak()
      [Submitted to the Faculty of Montclair State University]
      linebreak()
      [in partial fulfillment of the requirements]
      if has(degree) { linebreak(); [for the degree of #degree] }
      if authors.len() > 0 {
        v(27.6pt)
        authors.join(", ")
        parbreak()
      }
      [Montclair State University]
      linebreak()
      [Upper Montclair, NJ]
      if has(m("date")) { parbreak(); m("date") }
    }))
  }
  let signature-page() = if named and (has(chair) or committee.len() > 0 or has(certifier)) {
    next()
    {
      set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
      align(center, {
        [MONTCLAIR STATE UNIVERSITY]
        linebreak()
        [THE GRADUATE CENTER]
        v(18pt)
        strong([#upper(doc-name) APPROVAL])
        v(24pt)
        [We hereby approve the #doc-name]
        if has(m("title")) { parbreak(); upper(m("title")) }
        if authors.len() > 0 { parbreak(); [of]; parbreak(); authors.join(", ") }
        if has(degree) { parbreak(); [Candidate for the Degree:]; parbreak(); degree }
      })
      v(24pt)
      let signature(name, role: none) = block(width: 100%, breakable: false, {
        v(31pt)
        line(length: 95%, stroke: .5pt)
        v(4pt)
        name
        if role != none { linebreak(); role }
      })
      grid(columns: (1fr, 1fr), column-gutter: 23pt, align: left + top,
        {
          if has(m("program")) { [Graduate Program:]; parbreak(); m("program") }
          if has(certifier) { v(18pt); [Certified by:]; signature(certifier) }
          if has(m("date")) { v(14pt); signature([Date]) }
        },
        {
          [#doc-name Committee:]
          if has(chair) { signature(chair, role: if master { [Thesis Sponsor] } else { [Dissertation Chair] }) }
          for member in committee { signature(member) }
        },
      )
    }
  }
  if master {
    abstract-page()
    signature-page()
    title-page()
  } else {
    title-page()
    signature-page()
  }
  if named and has(s("copyright")) {
    next()
    align(center, flat({ v(1fr); s("copyright"); v(1fr) }))
  }
  if not master and not articles { abstract-page() }
  if named {
    front([Acknowledgements], s("acknowledgements"))
    front([Dedication], s("dedication"))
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
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) or has(s("articles")) or has(s("supplementary")) or (articles and has(s("abstract"))) {
    next()
    show: oni-academic-defaults
    set heading(numbering: none)
    show heading: set text(size: 12pt, weight: "bold")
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
    show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
    show footnote.entry: set text(size: 10pt, top-edge: 10pt)
    show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
    if articles and has(s("body")) { front-title([Summarizing Report]) }
    if has(s("body")) { oni-run-in-headings(s("body")) }
    if has(s("bibliography")) {
      next()
      front-title(if articles { [Summarizing Report References] } else { [References] })
      render-bib(s("bibliography"), size: 12pt, leading: lead, entry-spacing: lead, hanging-indent: .5in)
    }
    if articles { abstract-page() }
    if has(s("articles")) {
      next()
      oni-run-in-headings(s("articles"))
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
        let h = heading(level: 1, numbering: none, outlined: true, [Appendix#if total > 1 { [ #letter] }])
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
    front([Supplementary Figures and Illustrations], s("supplementary"))
  }
}
