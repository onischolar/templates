#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let g(k, d: "") = meta.at(k, default: d)
  let has(c) = c not in (none, "", [], [ ], ())
  let mode = g("document_mode", d: "manuscript")
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let orgs = authors.map(units).flatten().dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: if mode == "figures-file" { none } else { "1" }, number-align: bottom + right)
  set text(font: ("Arial",) + latin-sans, size: 12pt, lang: "en", region: "US", top-edge: 0.85em, bottom-edge: -0.15em)
  set par(first-line-indent: 0pt, justify: false, leading: 15.6pt, spacing: 15.6pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 21pt, below: 15.6pt, sticky: true)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(style: "italic", weight: "regular")
  show heading.where(level: 4).or(heading.where(level: 5)).or(heading.where(level: 6)): set text(weight: "regular")
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [Figure])
  show figure.where(kind: table): set figure(supplement: [Table])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  set figure.caption(separator: [. ])
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  show figure.caption.where(position: top): set block(sticky: true, below: 4pt)
  show figure: set block(above: 12pt, below: 12pt)
  set table(align: left + top, inset: (x: 5pt, y: 5pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt)
  set footnote.entry(separator: none, clearance: 0pt, gap: 0pt) if mode == "figures-file"
  show footnote.entry: it => if mode == "figures-file" { [] } else { it }
  set math.equation(numbering: "(1)")
  set footnote(numbering: "a")
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  let section(k, title, fresh: false, level: 1) = {
    let item = s(k)
    if has(item) {
      if fresh { pagebreak(weak: true) }
      let pieces = item.at("children", default: (item,))
      if not pieces.any(el => el.func() == heading and el.at("depth", default: 1) == 1) { heading(level: level, numbering: none, title) }
      item
      parbreak()
    }
  }
  let title-line() = if has(meta.title) {
    block(width: 100%, below: 16pt, sticky: true, text(size: 14pt, weight: "bold", meta.title))
  }
  let title-page() = {
    title-line()
    if authors.len() > 0 {
      let degrees = str(g("author_degrees")).split(regex(";\\s*"))
      block(width: 100%, below: 10pt, {
        for (i, a) in authors.enumerate() {
          if i > 0 { [, ] }
          a.name
          if has(degrees.at(i, default: "")) { [, #degrees.at(i)] }
          let marks = units(a).map(u => str(orgs.position(x => x == u) + 1))
          if marks.len() > 0 { super(marks.join(",")) }
        }
      })
      for (i, u) in orgs.enumerate() { block(width: 100%, [#super(str(i + 1)) #u]) }
      for a in authors.filter(a => a.at("corresponding", default: false)) {
        [*Corresponding author:* #a.name]
        if has(a.at("email", default: "")) { [, #link("mailto:" + a.email, a.email)] }
        parbreak()
      }
    }
    if named {
      for (k, title) in (("correspondence_address", [Address]), ("correspondence_phone", [Telephone])) {
        if has(g(k)) { [*#title:* #g(k)]; parbreak() }
      }
      section("correspondence", [Correspondence])
    }
    section("trial-registration", [Clinical Trial Notation])
  }
  let authorship-page() = if named and ("author-contributions", "funding", "competing-interests").any(k => has(s(k))) {
    pagebreak(weak: true)
    heading(numbering: none)[Authorship Page]
    for (k, title) in (("author-contributions", [Authorship]), ("competing-interests", [Disclosure]), ("funding", [Funding])) { section(k, title, level: 2) }
  }
  let print-abstract() = {
    let pairs = (("abstract-background", "Background"), ("abstract-methods", "Methods"), ("abstract-results", "Results"), ("abstract-conclusions", "Conclusions"))
    if has(s("abstract")) or pairs.any(p => has(s(p.first()))) {
      pagebreak(weak: true)
      heading(numbering: none)[Abstract]
      if has(s("abstract")) { s("abstract"); parbreak() }
      for (k, title) in pairs { if has(s(k)) { [*#title:* #s(k)]; parbreak() } }
    }
    if meta.keywords_list.len() > 0 { [*Keywords:* #meta.keywords_list.join("; ")]; parbreak() }
  }
  let method-notes(level: 2) = for (k, title) in (("ethics", [Ethical approval]), ("consent", [Informed consent])) { section(k, title, level: level) }
  let print-body() = {
    let body = s("body")
    let method-titles = ([Methods], [METHODS], [Materials and Methods], [Materials and methods], [Material and Methods], [Patients and Methods], [Patients and methods])
    let is-method(el) = el.func() == heading and el.at("body", default: none) in method-titles
    let in-body = has(body) and body.at("children", default: (body,)).any(is-method)
    section("introduction", [Introduction])
    section("methods", [Materials and Methods])
    if has(s("methods")) { method-notes() }
    section("results", [Results])
    if has(body) {
      if in-body and not has(s("methods")) {
        let level = none
        let inserted = false
        for el in body.at("children", default: (body,)) {
          if level != none and el.func() == heading and el.depth <= level and not inserted {
            method-notes(level: level + 1)
            inserted = true
          }
          el
          if is-method(el) and level == none { level = el.depth }
        }
        if level != none and not inserted { method-notes(level: level + 1) }
      } else { body }
      parbreak()
    }
    if not has(s("methods")) and not in-body { method-notes(level: 1) }
    section("discussion", [Discussion])
    section("conclusions", [Conclusions])
    if named { section("acknowledgements", [Acknowledgments]) }
  }
  let refs(header: true, fresh: false) = if has(s("bibliography")) or has(s("bib_manual")) {
    if fresh { pagebreak(weak: true) }
    if header { heading(numbering: none)[References] }
    if has(s("bibliography")) { render-bib(s("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 15.6pt) }
    else { s("bib_manual") }
  }
  let supplied = ("appendix", "supplementary", "supplementary-references").any(k => has(s(k)))
  let supplement-content() = {
    set heading(numbering: "A.1")
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    show figure.where(kind: image): set figure(supplement: [Figure], numbering: "S1")
    show figure.where(kind: table): set figure(supplement: [Table], numbering: "S1")
    for (k, title) in (("appendix", [SDC, Materials and Methods]), ("supplementary", [SDC, Supporting Information]), ("supplementary-references", [Supplementary references])) { section(k, title) }
  }
  let supplement-file() = {
    title-line()
    if supplied { supplement-content() }
    else {
      if has(s("body")) { s("body"); parbreak() }
      for (k, title) in (("figures", [Figures]), ("tables", [Tables])) { section(k, title) }
    }
    refs(header: not has(s("supplementary-references")))
  }
  let defer-table(f) = context {
    let p = oni-parts(f)
    if p == none { return f }
    let n = f.counter.at(f.location()).first()
    [#metadata((body: p.body, title: p.title, translated: p.translated, note: p.note, number: numbering(f.numbering, n)))<journal-deferred-table>]
    align(left, [Table #numbering(f.numbering, n) follows the main text.])
  }
  let deferred-tables() = context {
    for item in query(<journal-deferred-table>).map(x => x.value) {
      pagebreak(weak: true)
      if item.number != none { block(width: 100%, sticky: true, above: 12pt, below: 5pt, [Table #item.number. #if item.title != none {item.title}]) }
      if item.at("translated", default: none) != none { block(width: 100%, sticky: true, below: 4pt, item.translated) }
      item.body
      if item.note != none { block(width: 100%, above: 5pt, item.note) }
    }
  }
  let mark-image(f) = context {
    let p = oni-parts(f)
    if p == none { return f }
    let n = if f.numbering == none { none } else { numbering(f.numbering, f.counter.at(f.location()).first()) }
    [#metadata((number: n, body: p.body, title: p.title, note: p.note, translated: p.translated, footnotes: p.footnotes))<deferred-legend>]
    if mode == "manuscript" { [Figure #if n != none {n} is uploaded separately. Choose Export mode → Figure proof to export it.] }
  }
  let deferred-images() = context {
    let items = query(<deferred-legend>).map(x => x.value)
    if mode == "manuscript" and (items.len() > 0 or has(s("figure-legends"))) {
      pagebreak(weak: true)
      heading(numbering: none)[Figure legends]
    }
    for (i, item) in items.enumerate() {
      if mode == "figures-file" {
        if i > 0 { pagebreak(weak: true) }
        item.body
      }
      block(width: 100%, above: 8pt, below: 8pt, align(left, {
        [Figure #if item.number != none { item.number }]
        if mode == "manuscript" {
          if has(item.title) { [. #item.title] }
          if has(item.translated) { parbreak(); item.translated }
          if has(item.note) { parbreak(); item.note }
          if has(item.footnotes) { parbreak(); item.footnotes }
          if has(item.body.at("alt", default: none)) and item.body.alt.replace(regex("[[:space:]]+")," ")!=number-text(item.title).replace(regex("[[:space:]]+")," ") { parbreak(); [Alt text: #item.body.alt] }
        }
      }))
    }
    if mode == "manuscript" and has(s("figure-legends")) { s("figure-legends") }
  }
  if mode == "title-page" { title-page(); authorship-page() }
  else if mode == "cover-letter" { if named { section("cover-letter", [Cover letter]) } }
  else if mode == "supplement" { supplement-file() }
  else if mode == "additional-file" {
    section("additional-information", [Additional Information])
    refs()
  } else if mode == "graphical-abstract-file" {
    set page(paper: "a4", flipped: true, margin: 0.5in, numbering: none)
    show figure.where(kind: image): set figure(numbering: none)
    section("graphical-abstract", [Visual abstract])
  } else if mode == "figures-file" {
    {
      show selector(text).or(raw).or(line).or(heading).or(footnote).or(ref).or(math.equation).or(table).or(figure.where(kind: table)): _ => []
      show figure: set figure(alt: "Graphic exported separately.")
      show figure.where(kind: image): f => pdf.artifact(mark-image(f))
      print-body()
      if has(s("figures")) { s("figures") }
    }
    deferred-images()
  }
  else {
    title-page()
    authorship-page()
    section("abbreviations", [Abbreviations], fresh: true)
    print-abstract()
    {
      show footnote: f => [#metadata("body-note")<transplant-body-note>#f]
      show figure.where(kind: table): set figure(alt: "Table follows the main text.")
      show figure.where(kind: table): f => defer-table(f)
      show table: t => pdf.artifact([#metadata((body: t, title: none, note: none, number: none))<journal-deferred-table>])
      if mode == "manuscript" {
        show figure.where(kind: image): set figure(alt: "Figure uploaded separately.")
        show figure.where(kind: image): f => mark-image(f)
        print-body()
        if has(s("figures")) { s("figures") }
      } else { print-body() }
      if has(s("tables")) { s("tables") }
    }
    context if query(<transplant-body-note>).len() > 0 {
      block(width: 100%, above: 6pt, [Body footnotes are not accepted by the journal. Their content is preserved here; incorporate the notes in the manuscript text before submitting.])
    }
    refs(fresh: true)
    deferred-tables()
    if mode == "manuscript" { deferred-images() }
    else { section("figure-legends", [Figure legends], fresh: true); section("figures", [Figures], fresh: true) }
    if supplied {
      if mode == "complete" { pagebreak(weak: true); supplement-content() }
      else { [Supporting information is submitted separately. Choose Export mode → Supplementary material. For independently numbered references, create a new supplement manuscript.] }
    }
    for (k, title) in (("additional-information", [Additional information]), ("graphical-abstract", [Visual abstract]), ("cover-letter", [Cover letter])) {
      if has(s(k)) and (k != "cover-letter" or named) {
        show figure.where(kind: image): set figure(numbering: none) if k == "graphical-abstract"
        if mode == "complete" { section(k, title, fresh: true) }
        else { [#title is submitted separately. Choose Export mode → #title.] }
      }
    }
  }
}
