#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(if meta.is_blind and k=="ai-disclosure" {"ai-disclosure-blind"} else {k}, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let get(k, d: "") = meta.at(k, default: d)
  let mode = get("document_mode", d: "complete")
  let named = not meta.is_blind and mode in ("complete","manuscript","title-page")
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name)).map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).dedup()
  let orgs = authors.map(units).flatten().dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 25.4mm, numbering: "1", number-align: right + top)
  set text(font: latin-serif, size: 12pt, lang: meta.lang_code, top-edge: 0.85em, bottom-edge: 0.15em)
  set par(first-line-indent: 0pt, justify: false, leading: 6pt, spacing: 8pt)
  set heading(numbering: "1.1")
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 12pt, below: 7pt, sticky: true)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(style: "italic", weight: "regular")
  show heading.where(level: 4): set text(weight: "regular")
  set figure(gap: 5pt, numbering: "1")
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.where(kind: table): set figure(supplement: [Table])
  set figure.caption(separator: [. ])
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  show figure.caption.where(position: top): set block(sticky: true, below: 4pt)
  show figure: set block(above: 12pt, below: 12pt)
  set table(align: left + top, inset: (x: 4pt, y: 4pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set block(above: 10pt, below: 10pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3.5pt, spacing: 4pt)
  let field(k, label) = {
    if has(get(k)) {
      [*#label:* #get(k)]
      parbreak()
    }
  }
  let section(k, title, number: none) = {
    if has(s(k)) {
      let item = s(k)
      let pieces = item.at("children", default: (item,))
      if not pieces.any(el => el.func() == heading and el.at("depth", default: 1) == 1) {
        heading(numbering: number, title)
      }
      item
      parbreak()
    }
  }
  let title-line() = {
    if has(meta.title) {
      block(width: 100%, sticky: true, below: 12pt, text(size: 14pt, weight: "bold", meta.title))
    }
  }
  let print-authors() = {
    if authors.len() > 0 {
      block(width: 100%, below: 8pt, {
        for (i, a) in authors.enumerate() {
          if i > 0 { [, ] }
          a.name
          let marks = units(a).map(u => numbering("a", orgs.position(x => x == u) + 1))
          if marks.len() > 0 { super(marks.join(",")) }
        }
      })
      for (i, u) in orgs.enumerate() {
        [#super(numbering("a", i + 1)) #u]
        parbreak()
      }
      let contacts = authors.filter(a => a.at("corresponding", default: false))
      if contacts.len() == 0 {
        contacts = authors.filter(a => has(a.at("email", default: "")))
      }
      if contacts.len() > 0 {
        let a = contacts.first()
        [*Corresponding author:* #a.name]
        let e = a.at("email", default: "")
        if has(e) { [, #link("mailto:" + e, e)] }
        parbreak()
      }
    }
    field("correspondence_address", "Corresponding author address")
    if has(s("correspondence")) { s("correspondence"); parbreak() }
  }
  let print-abstract() = {
    if ("abstract", "abstract-background", "abstract-objective", "abstract-methods", "abstract-results", "abstract-conclusions", "abstract-conclusion").any(k => has(s(k))) {
      heading(numbering: none)[Abstract]
      if has(s("abstract")) { s("abstract"); parbreak() }
      if has(s("abstract-background")) or has(s("abstract-objective")) {
        [*Background:* #if has(s("abstract-background")) {s("abstract-background")} #if has(s("abstract-objective")) {s("abstract-objective")}]
        parbreak()
      }
      for (k, title) in (("abstract-methods", "Methods"), ("abstract-results", "Results"), ("abstract-conclusions", "Conclusions"), ("abstract-conclusion", "Conclusions")) {
        if has(s(k)) {
          [*#title:* #s(k)]
          parbreak()
        }
      }
    }
    if has(get("trial_registration")) {
      [*Trial registration:* #get("trial_registration")]
      parbreak()
    }
    if meta.keywords_list.len() > 0 {
      block(width: 100%, above: 9pt, [*Keywords:* #meta.keywords_list.join("; ")])
    }
  }
  context {
    if query(figure.where(kind: image)).len() + query(figure.where(kind: table)).len() > 7 {
      block(width: 100%, inset: 5pt, stroke: 0.5pt, [*Original article draft — up to seven figures and tables combined.*])
    }
  }
  let title-details() = {
    title-line()
    if named {
      print-authors()
      section("acknowledgements", [Acknowledgments])
      section("funding", [Funding])
      section("competing-interests", [Declaration of competing interests])
      section("conflict-of-interest", [Conflict of interest])
      section("author-contributions", [Author contributions])
      section("credit", [CRediT authorship contribution statement])
    }
  }
  let collect-image(f) = context {
    let p = oni-parts(f)
    let n = if f.numbering == none { none } else { numbering(f.numbering, ..f.counter.at(f.location())) }
    pdf.artifact([#metadata((
      n: n,
      supplement: f.supplement,
      body: if p == none { f.body } else { p.body },
      title: if p == none { if f.caption == none { none } else { f.caption.body } } else { p.title },
      translated: if p == none { none } else { p.translated },
      note: if p == none { none } else { p.note },
      footnotes: if p == none { none } else { p.footnotes },
    ))<proof-image>])
  }
  let capture-images(content) = {
    show figure.where(kind: image): collect-image
    show image: it => pdf.artifact([#metadata((n: none, supplement: none, body: it, title: none, translated: none, note: none, footnotes: none))<proof-image>])
    show figure.where(kind: table).or(table): none
    show selector(text).or(heading, math.equation, raw, ref, list, enum, parbreak, quote, line, rect): none
    show footnote: f => context { pdf.artifact([#metadata(f.location())<proof-source-note>]) }
    pdf.artifact(content)
  }
  set footnote.entry(separator: none) if mode == "figures-file"
  show footnote.entry: e => context if mode != "figures-file" or not query(<proof-source-note>).any(m => m.value == e.note.location()) { e }
  let replay-images() = context {
    let items = query(<proof-image>).map(m => m.value)
    if items.len() > 0 { heading(numbering: none)[Figures] }
    for item in items {
      align(center, item.body)
      if item.n != none or item.title != none {
        block(width: 100%, above: 5pt, below: 5pt, [
          #if item.n != none { [#item.supplement #item.n. ] }
          #item.title
        ])
      }
      if item.translated != none { block(width: 100%, item.translated) }
      if item.note != none { block(width: 100%, item.note) }
      item.footnotes
      parbreak()
    }
    if items.len() == 0 and not has(s("figure-legends")) { [No figures are present in the manuscript. Tables remain in the manuscript.] }
  }
  let proof-legends() = {
    show figure.where(kind: image).or(figure.where(kind: table),table,image): none
    section("figure-legends", [Figure legends])
  }
  let print-appendix() = {
  if has(s("appendix")) { context {
    let saved-headings = counter(heading).get()
    let saved-images = counter(figure.where(kind: image)).get().first()
    let saved-tables = counter(figure.where(kind: table)).get().first()
    let saved-equations = counter(math.equation).get().first()
    let ap = s("appendix")
    let pieces = ap.at("children", default: (ap,))
    let starts = range(pieces.len()).filter(i => pieces.at(i).func() == heading and pieces.at(i).at("depth", default: 1) == 1)
    for i in range(calc.max(1, starts.len())) {
      let letter = numbering("A", i + 1)
      let first = if i == 0 { 0 } else { starts.at(i) }
      let last = starts.at(i + 1, default: pieces.len())
      counter(heading).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(figure.where(kind: image)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement: [Appendix], numbering: (..n) => if n.pos().len() == 1 { letter } else { letter + "." + n.pos().slice(1).map(str).join(".") })
        show heading.where(level: 1): h => block(width: 100%, sticky: true, strong([Appendix #letter. #if h.body != [Appendix] {h.body}]))
        show figure.where(kind: table): set figure(numbering: n => numbering("A.1", i + 1, n))
        show figure.where(kind: image): set figure(numbering: n => numbering("A.1", i + 1, n))
        set math.equation(numbering: n => [(#numbering("A.1", i + 1, n))])
        if starts.len() == 0 { heading(level: 1, [Appendix]) }
        pieces.slice(first, last).join()
      }
    }
    counter(figure.where(kind: image)).update(saved-images)
    counter(figure.where(kind: table)).update(saved-tables)
    counter(math.equation).update(saved-equations)
    counter(heading).update(saved-headings)
  } }
  }
  let figure-source() = {
    print-abstract()
    section("introduction", [Introduction], number: "1.1")
    section("methods", [Methods], number: "1.1")
    section("results", [Results], number: "1.1")
    if has(s("body")) { s("body"); parbreak() }
    section("discussion", [Discussion], number: "1.1")
    section("conclusions", [Conclusions], number: "1.1")
    section(if not meta.is_blind {"ethics"} else {"anonymous-ethics"}, [Ethics approval])
    section("data-availability", [Data availability])
    section("ai-disclosure", [Declaration of generative AI and AI-assisted technologies])
    print-appendix()
    s("tables")
    s("figure-legends")
    s("figures")
  }
  if mode == "title-page" {
    title-details()
  } else if mode == "figures-file" {
    capture-images(figure-source())
    replay-images()
    proof-legends()
  } else {
    if named {
      title-details()
      if ("abstract", "abstract-background", "abstract-objective", "abstract-methods", "abstract-results", "body", "bibliography").any(k => has(s(k))) {
        pagebreak(weak: true)
      }
    }
    if mode != "complete" or not named or ("abstract", "abstract-background", "abstract-objective", "abstract-methods", "abstract-results", "body", "bibliography").any(k => has(s(k))) { title-line() }
    print-abstract()
  section("introduction", [Introduction], number: "1.1")
  section("methods", [Methods], number: "1.1")
  section("results", [Results], number: "1.1")
  if has(s("body")) { s("body"); parbreak() }
  section("discussion", [Discussion], number: "1.1")
  section("conclusions", [Conclusions], number: "1.1")
  section(if not meta.is_blind {"ethics"} else {"anonymous-ethics"}, [Ethics approval])
  section("data-availability", [Data availability])
  section("ai-disclosure", [Declaration of generative AI and AI-assisted technologies])
  print-appendix()
  if has(s("bibliography")) or has(s("bib_manual")) {
    heading(numbering: none)[References]
    if has(s("bibliography")) {
      render-bib(s("bibliography"), size: 12pt, leading: 6pt, entry-spacing: 8pt)
    } else { s("bib_manual") }
  }
  section("tables", [Tables])
  section("figure-legends", [Figure legends])
  section("figures", [Figures])
  }
}
