#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: [])
  let year = g("conferral_year")
  let degree = if g("degree_name") == "" { "Doctor of Philosophy" } else { g("degree_name") }
  let doctoral = degree.starts-with("Doctor ")
  let copyright = "copyright" in slots
  let next() = pagebreak(weak: true)
  let one(c, spacing: 0pt) = {
    set par(leading: 2pt, spacing: spacing, first-line-indent: 0pt)
    c
  }
  let line(t) = block(t)
  let part(t, c, outlined: true) = {
    next()
    heading(numbering: none, outlined: outlined)[#t]
    c
  }
  let opt(t, k, outlined: true) = {
    if k in slots { part(t, s(k), outlined: outlined) }
  }
  let media-list(t, k) = context {
    let target = figure.where(kind: k)
    if query(target).any(x => x.outlined) { part(t, one(outline(title: none, target: target))) }
  }
  // A Markdown list in the figure-alternatives slot corresponds to the numbered figures.
  // The author may instead place distinct alternative text on each native image or figure.
  let entries(c) = if c.func() in (list.item, enum.item) { (c.body,) }
    else if c.func() in (list, enum) { c.children }
    else if c.has("children") { c.children.map(entries).flatten() } else { () }
  let plain(c) = if c.has("text") { c.text } else if c.has("children") {
    c.children.map(plain).join()
  } else if c.has("body") { plain(c.body) } else { "" }
  let alternatives = entries(s("figure-alternatives")).map(plain)
  set document(title: meta.title, author: names)
  set page(paper: "us-letter", margin: 1in, numbering: none, number-align: center + bottom, footer-descent: 6pt)
  set text(font: latin-serif + zh-serif, lang: meta.lang_code, size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: false, leading: 12pt, spacing: 12pt)
  show heading: set text(size: 12pt, weight: "bold")
  show quote.where(block: true): c => one(c)
  show list: c => one(c)
  show enum: c => one(c)
  show terms: c => one(c)
  show table: c => one(c)
  show figure.caption: c => block(width: 100%, above:0pt, below:0pt, sticky:c.kind==table, align(left, one(text(size:11pt,c))))
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: "illustration"): set figure(supplement: [Illustration])
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 2pt)
  set footnote.entry(gap: 10pt)
  show figure.where(kind: image): f => context {
    let n = counter(figure.where(kind: image)).at(f.location()).first()
    let alt = alternatives.at(n - 1, default: "")
    if alt != "" and f.alt == none {
      show image.where(alt: none): set image(alt: alt)
      f
    } else { f }
  }

  if copyright {
    if named { align(center + horizon, [Copyright #year #names.join(", ")]) }
    else { align(center + horizon, [Copyright #year]) }
    next()
  }
  v(23pt)
  align(center, {
    line(strong(meta.title))
    v(2pt)
    if named and names.len() > 0 { line[by]; line(names.join(", ")) }
    v(1fr)
    line(if doctoral { "Dissertation" } else { "Thesis" })
    v(2pt)
    stack(dir: ttb, spacing: 2pt,
      [Submitted in partial fulfillment of the requirements],
      [for the degree of #degree#if g("major") != "" [ in #g("major")]],
      ..if g("concentration") != "" { ([with a concentration in #g("concentration")],) } else { () },
      ..if g("minor") != "" { ([with a minor in #g("minor")],) } else { () },
      [in the Graduate College of the], [University of Illinois Urbana-Champaign, #year])
    v(10pt)
    line[Urbana, Illinois]
  })
  if named and "committee" in slots {
    v(29pt)
    let c = g("committee_heading")
    line[#if doctoral [Doctoral Committee] else if c == "" [Adviser] else [#c]:]
    pad(left: .5in, one(s("committee")))
  }
  v(.83fr)
  next()
  set page(numbering: "1")
  counter(page).update(if copyright { 3 } else { 2 })
  let abstract-without-notes(c) = {
    if c.func() == footnote {
      [ (Footnote omitted from the abstract in this format; move it to the main text.)]
    } else if c.has("children") {
      c.children.map(abstract-without-notes).join()
    } else if c.func() in (strong, emph, underline, strike, box, block, link, text, quote) and c.has("body") {
      let fields = c.fields()
      let original = fields.remove("body")
      let cleaned = abstract-without-notes(original)
      if cleaned == original {c} else {c.func()(..fields, cleaned)}
    } else {c}
  }
  part("Abstract", {
    set text(lang: "en")
    show figure.where(kind: image): set figure(alt:"Figure omitted from the abstract.")
    show figure.where(kind: table): set figure(alt:"Table omitted from the abstract.")
    show figure.where(kind: image): _ => block(width:100%, above:4pt, below:4pt, [Figure omitted from the abstract in this format. Move it to the main text.]); show figure.where(kind: table): _ => block(width:100%, above:4pt, below:4pt, [Table omitted from the abstract in this format. Move it to the main text.])
    show image: _ => block(width:100%, above:4pt, below:4pt, [Figure omitted from the abstract in this format. Move it to the main text.])
    let omitted-raw-table=label("oni-abstract-raw-table-0")
    show table: _ => [#metadata(none)#omitted-raw-table]
    abstract-without-notes(s("abstract"))
    context if query(omitted-raw-table).len()>0 {
      block(width:100%, above:4pt, below:4pt, [Uncaptioned table omitted from the abstract in this format. Move it to the main text.])
    }
  }, outlined: false)
  if named {
    opt("Acknowledgments", "acknowledgements", outlined: false)
    opt("Dedication", "dedication", outlined: false)
  }
  part("Table of Contents", one(outline(title: none, depth: 2, indent: 14pt)), outlined: false)
  opt("List of Symbols", "symbols")
  opt("List of Abbreviations", "abbreviations")
  if "approved-figure-list" in slots { media-list("List of Figures", image) }
  if "approved-table-list" in slots { media-list("List of Tables", table) }
  next()
  {
    set par(first-line-indent:(amount:36pt,all:true))
    show heading:set par(first-line-indent:0pt)
    show table.cell:set par(first-line-indent:0pt)
    show figure.caption:set par(first-line-indent:0pt)
    show footnote.entry:set par(first-line-indent:0pt)
    show quote.where(block:true):set par(first-line-indent:0pt)
    set heading(numbering: "1.1")
    show heading.where(level: 1): h => { next(); h }
    if "chapter-references" in slots {
      show heading.where(level: 2): h => {
        if h.body in ([References], [Bibliography]) { align(left, text(weight: "bold", h.body)) }
        else { h }
      }
      slots.body
    } else { slots.body }
  }
  opt("Figures", "grouped-figures")
  opt("Tables", "grouped-tables")
  opt("Figures and Tables", "grouped-figures-and-tables")
  if "rotated-figure" in slots {
    next()
    align(center + horizon, rotate(-90deg, reflow: true,
      block(width: 8.5in, height: 6.45in, s("rotated-figure"))))
  }
  if "multipage-figure" in slots {
    next()
    s("multipage-figure")
    for key in ("figure-continued", "figure-continued-two", "figure-continued-three") {
      if key in slots {
        next()
        block(context [Figure #counter(figure.where(kind: image)).display("1") (cont.)])
        s(key)
      }
    }
  }
  if "supplementary-materials" in slots {
    part("Supplementary Materials", {
      show figure.where(kind: image): set figure(supplement: [Supplementary Figure])
      show figure.where(kind: table): set figure(supplement: [Supplementary Table])
      s("supplementary-materials")
    })
  }
  opt("Endnotes", "endnotes")
  if slots.bibliography not in (none, [], [ ]) {
    part(if "bibliography-heading" in slots { "Bibliography" } else { "References" },
      render-bib(slots.bibliography, leading: 2pt))
  }
  if "appendix" in slots {
    let body = s("appendix")
    let xs = body.fields().at("children", default: (body,))
    let root(x) = x.func() == heading and x.fields().at("depth", default: 1) == 1
    let first = xs.position(root)
    let count = xs.filter(root).len()
    next()
    counter(heading).update(0)
    set heading(numbering: (..ns) => {
      let n = ns.pos().filter(x => x > 0)
      if n.len() == 1 { if count > 1 { [Appendix #numbering("A", n.first()):] } else { [Appendix:] } }
      else { numbering("A.1", ..n) }
    })
    show heading.where(level: 1): h => { next(); h }
    if first == none { heading([Appendix], level: 1, numbering: none); body }
    else {
      let intro = xs.slice(0, first)
      if intro.len() > 0 and repr(intro.last().func()) == "context" { intro.pop() }
      xs.at(first); intro.join(); xs.slice(first + 1).join()
    }
  }
}
