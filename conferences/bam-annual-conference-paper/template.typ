#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let named=not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.affiliation_list.map(u => {
    let en = u.at("name_en", default: "")
    if has(en) { en } else { u.at("name", default: "") }
  }).filter(has).dedup()
  let title = meta.title
  let lead = 2.4pt
  set document(title: if has(title) { title } else { "Conference paper" }, author: authors.map(a => a.name))
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, top-edge: 12pt, bottom-edge: 0pt, lang: "en")
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom + center,
    header: if has(get("short_title")) { align(right, text(size: 10pt, get("short_title"))) })
  set par(first-line-indent: 0pt, leading: lead, spacing: 6pt, justify: false)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(width: 100%, above: 12pt, below: 6pt, sticky: true)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(weight: "regular", style: "italic")
  show heading.where(level: 5): set text(weight: "regular", style: "italic")
  show heading.where(level: 6): set text(weight: "regular", style: "italic")
  set figure(gap: 5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show figure.caption: set text(size: 12pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure: set block(above: 12pt, below: 12pt)
  set table(align: left + top)
  show table.cell: set par(first-line-indent: 0pt, leading: lead, spacing: 3pt)
  set math.equation(numbering: "(1)")
  show: oni-figures.with(layout: p => {
    if p.kind == table { p.captions; p.body }
    else { p.body; p.captions }
    if p.note != none { align(left, p.note) }
    p.footnotes
  })
  let title-line() = if has(title) {
    block(width: 100%, sticky: true, below: 12pt, align(center, text(weight: "bold", title)))
  }
  let field(label, value) = if has(value) {
    block(width: 100%, above: 6pt, below: 6pt, [#strong(label) #value])
  }
  let summary() = {
    title-line()
    if has(slot("abstract")) {
      block(width: 100%, sticky: true, below: 6pt, text(weight: "bold")[Summary])
      slot("abstract")
    }
    if not named { field([Track:], get("track")) }
    field([Word count:], get("word_count"))
  }
  let body-present = ("body", "development-plan", "session-format", "appendix", "bibliography").any(k => has(slot(k))) or (named and has(slot("acknowledgements")))
  if named {
    title-line()
    for a in authors {
      block(width: 100%, below: 6pt, align(center, {
        strong(a.name)
        if units(a).len() > 0 {
          linebreak()
          units(a).join("; ")
        }
        if has(a.at("email", default: "")) {
          linebreak()
          a.email
        }
      }))
    }
    if has(get("contact_address")) { align(center, get("contact_address")) }
    if has(slot("abstract")) or has(get("word_count")) or body-present {
      pagebreak(weak: true)
      summary()
    }
  } else { summary() }
  if body-present {
    pagebreak(weak: true)
    if named and has(slot("abstract")) == false and not has(get("word_count")) { title-line() }
    slot("body")
    if has(slot("development-plan")) {
      heading(numbering: none)[Development plan]
      slot("development-plan")
    }
    if has(slot("session-format")) {
      heading(numbering: none)[Session format]
      slot("session-format")
    }
    if has(slot("appendix")) {
      counter(heading).update(0)
      set heading(supplement: [Appendix], numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "Appendix " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
      let doc = slot("appendix")
      let nodes = doc.fields().at("children", default: (doc,))
      let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
      let part(body, letter) = {
        for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
        counter(math.equation).update(0)
        show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: n => letter + str(n))
        set math.equation(numbering: n => "(" + letter + str(n) + ")")
        body
      }
      if cuts.len() == 0 {
        heading(numbering: none)[Appendix A]
        counter(heading).update((1,))
        part(doc, "A")
      } else {
        for (i, start) in cuts.enumerate() {
          let stop = cuts.at(i + 1, default: nodes.len())
          nodes.at(start)
          let prefix = if i == 0 { nodes.slice(0, start) } else { () }
          part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
        }
      }
    }
    if named and has(slot("acknowledgements")) {
      heading(numbering: none)[Acknowledgements]
      slot("acknowledgements")
    }
    if has(slot("bibliography")) {
      heading(numbering: none)[References]
      render-bib(slot("bibliography"), size: 12pt, leading: lead, entry-spacing: 6pt, hanging-indent: .5in)
    }
  }
}
