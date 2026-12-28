#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind { (("ethics", meta.at("anonymous_ethics", default: "")), ("data-availability", meta.at("anonymous_data_availability", default: "")), ("competing-interests", meta.at("anonymous_competing_interests", default: "")), ("consent", meta.at("anonymous_consent", default: ""))).filter(x => x.last() != "").fold(slots, (acc, pair) => acc + ((pair.first()): text(pair.last()))) } else { slots }
  show: oni-academic-defaults
  show: oni-figures.with(layout: p => {
    oni-figure-layout(p)
    if p.kind == image {
      let alt = p.body.at("alt", default: none)
      if alt not in (none,"") and alt.replace(regex("[[:space:]]+")," ")!=number-text(p.title).replace(regex("[[:space:]]+")," ") { block(width: 100%, above: 4pt, align(left, [Alt text: #alt])) }
    }
  })
  let s(k) = slots.at(k, default: none)
  let g(k, d: "") = meta.at(k, default: d)
  let has(c) = c not in (none, "", [], [ ], ())
  let mode = g("document_mode", d: "manuscript")
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let orgs = authors.map(units).flatten().dedup()
  let mark(n) = str(n + 1)
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom + right)
  set text(font: latin-serif, size: 12pt, lang: "en", region: "GB", top-edge: 0.85em, bottom-edge: -0.15em)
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
  set math.equation(numbering: "(1)")
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  let section(k, title, fresh: false) = {
    if has(s(k)) {
      if fresh { pagebreak(weak: true) }
      let item = s(k)
      let pieces = item.at("children", default: (item,))
      if not pieces.any(el => el.func() == heading and el.at("depth", default: 1) == 1) { heading(numbering: none, title) }
      item
      parbreak()
    }
  }
  let title-line() = {
    if has(meta.title) { block(width: 100%, below: 16pt, sticky: true, text(size: 14pt, weight: "bold", meta.title)) }
  }
  let title-page() = {
    title-line()
    if authors.len() > 0 {
      block(width: 100%, below: 10pt, {
        for (i, a) in authors.enumerate() {
          if i > 0 { [, ] }
          a.name
          let marks = units(a).map(u => mark(orgs.position(x => x == u)))
          if marks.len() > 0 { super(marks.join(",")) }
        }
      })
      for (i, u) in orgs.enumerate() { block(width: 100%, [#super(mark(i)) #u]) }
      for a in authors.filter(a => a.at("corresponding", default: false)) {
        [*Corresponding author:* #a.name]
        if has(a.at("email", default: "")) { [, #link("mailto:" + a.email, a.email)] }
        parbreak()
      }
    }
    if has(g("running_title")) { [*Running title:* #g("running_title")]; parbreak() }
    for (key, title) in (("word_count", "Word count"), ("table_count", "Tables"), ("figure_count", "Figures")) {
      if has(g(key)) { [*#title:* #g(key)]; parbreak() }
    }
    if named {
      if has(g("correspondence_address")) { [*Address:* #g("correspondence_address")]; parbreak() }
      if has(s("correspondence")) { s("correspondence"); parbreak() }
      if has(g("correspondence_phone")) { [*Telephone:* #g("correspondence_phone")]; parbreak() }
      if has(g("author_orcids")) { [*ORCID:* #g("author_orcids")]; parbreak() }
      section("funding", [Funding])
    }
    section("competing-interests", [Conflict of interest])
    section("data-availability", [Data availability])
    section("ethics", [Ethics approval])
    section("consent", [Consent statement])
    if meta.keywords_list.len() > 0 { block(width: 100%, above: 12pt, [*Keywords:* #meta.keywords_list.join("; ")]) }
  }
  let print-abstract() = {
    let pairs = (("abstract-background", "Background"), ("abstract-methods", "Methods"), ("abstract-results", "Results"), ("abstract-conclusions", "Conclusions"))
    if has(s("abstract")) or pairs.any(p => has(s(p.first()))) {
      heading(numbering: none)[Abstract]
      if has(s("abstract")) { s("abstract"); parbreak() }
      for (k, title) in pairs { if has(s(k)) { [*#title:* #s(k)]; parbreak() } }
    }
    section("plain-language-summary", [Plain language summary])
  }
  let print-body() = {
    section("introduction", [Introduction])
    section("methods", [Materials and Methods])
    section("results", [Results])
    if has(s("body")) { s("body"); parbreak() }
    section("discussion", [Discussion])
    section("conclusions", [Conclusions])
    section("permissions", [Permissions])
    section("trial-registration", [Clinical trial registration])
    if named { section("author-contributions", [Author contributions]); section("acknowledgements", [Acknowledgements]) }
    section("ai-disclosure", [Declaration of AI use])
  }
  let refs(fresh: false, header: true) = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      if fresh { pagebreak(weak: true) }
      if header { heading(numbering: none)[References] }
      if has(s("bibliography")) { render-bib(s("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 15.6pt) }
      else { s("bib_manual") }
    }
  }
  let defer-table(f) = context {
    let p = oni-parts(f)
    if p == none { return f }
    let n = f.counter.at(f.location()).first()
    [#metadata((body: p.body, title: p.title, translated: p.translated, note: p.note, number: numbering(f.numbering, n)))<journal-deferred-table>]
    align(left, [Table #numbering(f.numbering, n) follows the main text.])
  }
  let deferred-tables() = context {
    let items = query(<journal-deferred-table>).map(x => x.value)
    for item in items {
      pagebreak(weak: true)
      if item.number != none { block(width: 100%, sticky: true, above: 12pt, below: 5pt, [Table #item.number. #if item.title != none {item.title}]) }
      if item.at("translated", default: none) != none { block(width: 100%, sticky: true, below: 4pt, item.translated) }
      item.body
      if item.note != none { block(width: 100%, above: 5pt, item.note) }
    }
  }
  let supplied = ("appendix", "supplementary", "supplementary-references").any(k => has(s(k)))
  let supplement-content() = {
    set heading(numbering: "A.1")
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    show figure.where(kind: image): set figure(numbering: "S1")
    show figure.where(kind: table): set figure(numbering: "S1")
    section("appendix", [Supplementary material])
    section("supplementary", [Supporting information])
    section("supplementary-references", [Supplementary references])
  }
  let image-legend(f) = context {
    let p = oni-parts(f)
    if p == none { [Image supplied separately. Choose Export mode → Full preview to view it.] }
    else {
      block(width: 100%, above: 8pt, below: 8pt, {
        set align(left)
        if p.number != none { p.number; [. ] }
        if p.title != none { p.title } else { [Image supplied separately] }
        if p.note != none { parbreak(); p.note }
        let alt = p.body.at("alt", default: none)
        if alt not in (none,"") and alt.replace(regex("[[:space:]]+")," ")!=number-text(p.title).replace(regex("[[:space:]]+")," ") { parbreak(); [Alt text: #alt] }
        parbreak()
        text(style: "italic", [Original image is supplied separately. Choose Export mode → Full preview to view it.])
      })
    }
  }
  let mark-image(f) = context {
    let p = oni-parts(f)
    if p == none { return [Image supplied separately. Choose Export mode → Full preview to view it.] }
    let n = f.counter.at(f.location()).first()
    [#metadata((number: numbering(f.numbering, n), title: p.title, note: p.note, translated: p.translated, alt: p.body.at("alt", default: none)))<deferred-legend>]
    block(width: 100%, above: 8pt, below: 8pt, align(left, [Figure #numbering(f.numbering, n) is supplied separately. Find its caption in Figure legends. Choose Full preview to view the original.]))
  }
  let deferred-legends() = context {
    let items = query(<deferred-legend>).map(x => x.value)
    if items.len() > 0 or has(s("figure-legends")) or has(s("figures")) {
      pagebreak(weak: true)
      heading(numbering: none)[Figure legends]
      for item in items {
        block(width: 100%, above: 8pt, below: 8pt, align(left, {
          [Figure #item.number. #if item.title != none {item.title}]
          if item.translated != none { parbreak(); item.translated }
          if item.note != none { parbreak(); item.note }
          if has(item.alt) and item.alt.replace(regex("[[:space:]]+")," ")!=number-text(item.title).replace(regex("[[:space:]]+")," ") { parbreak(); [Alt text: #item.alt] }
        }))
      }
      if has(s("figure-legends")) { s("figure-legends"); parbreak() }
    }
  }
  if mode == "supplement" {
    title-line()
    if supplied { supplement-content() }
    else {
      if has(s("body")) { s("body"); parbreak() }
      section("tables", [Tables])
      section("figures", [Figures])
    }
    refs(header: not has(s("supplementary-references")))
  } else if mode == "figures-file" {
    section("figures", [Figures])
  } else if mode == "tables-file" {
    section("tables", [Tables])
  } else if mode == "graphical-abstract-file" {
    set page(paper: "a4", flipped: true, margin: 0.5in, numbering: none)
    show figure.where(kind: image): set figure(numbering: none)
    section("graphical-abstract", [Graphical abstract])
    section("graphical-abstract-text", [Graphical abstract text])
  } else {
    title-page()
    if ("abstract", "abstract-background", "abstract-objectives", "abstract-methods", "abstract-results", "abstract-conclusions").any(k => has(s(k))) or has(s("plain-language-summary")) or meta.keywords_list.len() > 0 {
      pagebreak(weak: true)
      print-abstract()
    }
    if ("body", "introduction", "methods", "results", "discussion", "conclusions", "acknowledgements", "funding", "ethics", "competing-interests", "data-availability", "author-contributions", "ai-disclosure", "permissions", "trial-registration", "consent", "tables").any(k => has(s(k))) {
      parbreak()
      if mode == "manuscript" {
        show figure.where(kind: image): set figure(alt: "Caption for image supplied separately.")
        show figure.where(kind: image): f => mark-image(f)
        show figure.where(kind: table): set figure(alt: "Table follows the main text.")
        show figure.where(kind: table): f => defer-table(f)
        show table: t => [#metadata((body: t, title: none, note: none, number: none))<journal-deferred-table>]
        print-body()
        if has(s("tables")) { s("tables") }
      } else {
        show figure.where(kind: table): set figure(alt: "Table follows the main text.")
        show figure.where(kind: table): f => defer-table(f)
        show table: t => [#metadata((body: t, title: none, note: none, number: none))<journal-deferred-table>]
        print-body()
        if has(s("tables")) { s("tables") }
      }
    }
    refs(fresh: true)
    if mode == "manuscript" {
      deferred-legends()
      if has(s("figures")) {
        show figure.where(kind: image): set figure(alt: "Caption for image supplied separately.")
        show figure.where(kind: image): f => image-legend(f)
        s("figures")
      }
      deferred-tables()
      if (has(s("graphical-abstract")) or has(s("graphical-abstract-text")) ) { block(width: 100%, above: 8pt, [Graphical abstract is submitted separately. Choose Export mode → Graphical abstract.]) }
      if supplied { block(width: 100%, above: 10pt, [Supporting information is submitted separately. Choose Export mode → Supplementary material. For an independently numbered reference list, create a separate supplement manuscript.]) }
    } else {
      section("figure-legends", [Figure legends], fresh: true)
      deferred-tables()
      section("figures", [Figures], fresh: true)
      if mode == "complete" and supplied { pagebreak(weak: true); supplement-content() }
      else if supplied { block(width: 100%, above: 10pt, [Supporting information is submitted separately. Choose Export mode → Supplementary material. For independently numbered references, create a separate supplement manuscript.]) }
      if mode == "complete" {
        show figure.where(kind: image): set figure(numbering: none)
        section("graphical-abstract", [Graphical abstract], fresh: true)
        section("graphical-abstract-text", [Graphical abstract text])
      } else if (has(s("graphical-abstract")) or has(s("graphical-abstract-text")) ) { [Graphical abstract is submitted separately. Choose Export mode → Graphical abstract.] }
    }
  }
}
