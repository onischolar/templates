#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let slots = if meta.is_blind { (("ethics", meta.at("anonymous_ethics", default: "")), ("data-availability", meta.at("anonymous_data_availability", default: "")), ("competing-interests", meta.at("anonymous_competing_interests", default: "")), ("consent", meta.at("anonymous_consent", default: ""))).filter(x => x.last() != "").fold(slots, (acc, pair) => acc + ((pair.first()): text(pair.last()))) } else { slots }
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
  let mark(n) = str(n + 1)
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom + right)
  set text(font: latin-serif, size: 12pt, lang: "en", region: "US", top-edge: 0.85em, bottom-edge: 0.15em)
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

    if named {
      if has(g("correspondence_address")) { [*Address:* #g("correspondence_address")]; parbreak() }
      if has(s("correspondence")) { s("correspondence"); parbreak() }
      if has(g("correspondence_phone")) { [*Telephone:* #g("correspondence_phone")]; parbreak() }
      section("author-contributions", [Author contributions])
      section("acknowledgements", [Acknowledgments])
      section("funding", [Funding])
    }
    section("competing-interests", [Conflict of interest])
    section("data-availability", [Data availability])
    section("ethics", [Ethics approval])
    section("consent", [Consent statement])
    section("trial-registration", [Clinical trial registration])
  }
  let print-abstract() = {
    if has(s("abstract")) {
      heading(numbering: none)[Abstract]
      if has(s("abstract")) { s("abstract"); parbreak() }

    }
    if meta.keywords_list.len() > 0 { block(width: 100%, above: 12pt, [*Keywords:* #meta.keywords_list.join("; ")]) }
    
  }
  let print-body() = {
    section("introduction", [Introduction])
    section("methods", [Materials and Methods])
    
    section("results", [Results])
    if has(s("body")) { s("body"); parbreak() }
    section("discussion", [Discussion])
    section("conclusions", [Conclusions])



    if has(s("permissions")) { if mode == "complete" { section("permissions", [Permissions]) } else { [Permissions documents are submitted separately.]; parbreak() } }


    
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
  let supplied = ("supplementary", "supplementary-references").any(k => has(s(k)))
  let full-supplement = has(s("appendix")) or supplied
  let main-appendix() = {
    set heading(numbering: "A.1", supplement: [Appendix])
    counter(heading).update(0)
    section("appendix", [Appendix])
  }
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
  // A separate artwork proof uses the same source order and figure counters as the manuscript.
  let artwork-capture(kind) = {
    show figure.where(kind: image).or(figure.where(kind: table)): f => context {
      if f.kind == kind {
        let parts = oni-parts(f)
        let num = if f.numbering == none { none } else { numbering(f.numbering, ..f.counter.at(f.location())) }
        let artwork = (
          kind: f.kind,
          number: num,
          supplement: f.supplement,
          body: if parts == none { f.body } else { parts.body },
          title: if parts == none { if f.caption == none { none } else { f.caption.body } } else { parts.title },
          translated: if parts == none { none } else { parts.translated },
          note: if parts == none { none } else { parts.note },
          footnotes: if parts == none { none } else { parts.footnotes },
        )
        pdf.artifact([#metadata(artwork)<oni-proof-art>])
      }
    }
    show table: t => if kind == table {
      pdf.artifact([#metadata((kind: table, number: none, supplement: none, body: t, title: none, translated: none, note: none, footnotes: none))<oni-proof-art>])
    }
    show selector(text).or(heading, math.equation, raw, ref, list, enum, parbreak, quote, line, rect): none
    show footnote: f => context { pdf.artifact([#metadata(f.location())<oni-proof-source-note>]) }
    pdf.artifact({
      s("introduction")
      s("methods")
      s("results")
      s("body")
      s("discussion")
      s("conclusions")
      s("tables")
      s("figures")
      main-appendix()
    })
  }
  show footnote.entry: e => context if mode not in ("figures-file", "tables-file") or not query(<oni-proof-source-note>).any(x => x.value == e.note.location()) { e }
  let artwork-proof(kind) = {
    set footnote.entry(separator: none)
    context {
      let items = query(<oni-proof-art>).map(x => x.value)
      if items.len() > 0 { heading(numbering: none, if kind == table { [Tables] } else { [Figures] }) }
      for (i, item) in items.enumerate() {
        if i > 0 { pagebreak(weak: true) }
        let caption = if has(item.title) or has(item.number) {
          block(width: 100%, sticky: kind == table, above: 6pt, below: 6pt, [#if has(item.supplement) { item.supplement; [ ] }#if has(item.number) { item.number; [. ] }#item.title])
        } else { none }
        if kind == table { caption; item.body } else { align(center, item.body); caption }
        if has(item.translated) { block(width: 100%, item.translated) }
        if has(item.note) { block(width: 100%, item.note) }
        if has(item.footnotes) { item.footnotes }
      }
    }
    if kind == image { section("figure-legends", [Figure legends]) }
    artwork-capture(kind)
  }
  if mode == "supplement" {
    title-line()
    if full-supplement { supplement-content() }
    else {
      if has(s("body")) { s("body"); parbreak() }
      section("tables", [Tables])
      section("figures", [Figures])
    }
    refs(header: not has(s("supplementary-references")))
  } else if mode == "permissions-file" {
    title-line()
    section("permissions", [Permissions])
  } else if mode == "figures-file" {
    artwork-proof(image)
  } else if mode == "tables-file" {
    artwork-proof(table)

  } else {
    title-page()
    if has(s("abstract")) or meta.keywords_list.len() > 0 {
      parbreak()
      print-abstract()
    }
    if ("body", "introduction", "methods", "results", "discussion", "conclusions", "acknowledgements", "funding", "ethics", "competing-interests", "data-availability", "author-contributions", "ai-disclosure", "permissions", "trial-registration", "consent").any(k => has(s(k))) {
      parbreak()
      print-body()
    }
    refs(fresh: true)
    
      section("tables", [Tables], fresh: true)
      section("figure-legends", [Figure legends], fresh: true)
      section("figures", [Figures], fresh: true)
      if has(s("appendix")) { pagebreak(weak: true); main-appendix() }
      if supplied {
        if mode == "complete" { pagebreak(weak: true); section("supplementary", [Supporting information]); section("supplementary-references", [Supplementary references]) }
        else { [Supporting information is submitted separately.] }
      }


  }
}
