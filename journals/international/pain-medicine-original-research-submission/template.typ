#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("competing-interests", "competing-interests-blind"), ("consent", "consent-blind"), ("data-availability", "data-availability-blind"), ("ethics", "ethics-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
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
  set text(font: latin-serif, size: 12pt, lang: "en", region: "US", top-edge: 0.85em, bottom-edge: -0.15em)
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
  show table.cell: set par(first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt)
  set math.equation(numbering: "(1)")
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  let section(k, title, fresh: false, level: 1) = {
    if has(s(k)) {
      if fresh { pagebreak(weak: true) }
      let item = s(k)
      let pieces = item.at("children", default: (item,))
      if not pieces.any(el => el.func() == heading and el.at("depth", default: 1) == 1) { heading(level: level, numbering: none, title) }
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
      let degrees = str(g("author_degrees")).split(regex(";\\s*"))
      block(width: 100%, below: 10pt, {
        for (i, a) in authors.enumerate() {
          if i > 0 { [, ] }
          a.name
          let degree = degrees.at(i, default: "")
          if has(degree) { [, #degree] }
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
      if has(g("correspondence_phone")) { [*Telephone:* #g("correspondence_phone")]; parbreak() }
      for a in authors.filter(a => a.at("corresponding", default: false) and has(a.at("orcid", default: ""))) {
        [*ORCID:* #a.orcid]
        parbreak()
      }
      section("correspondence", [Correspondence])
    }
    if has(g("running_title")) { [*Running title:* #g("running_title")]; parbreak() }
    section("trial-registration", [Trial registration])
  }
  let print-abstract() = {
    let pairs = (("abstract-background", "Background"), ("abstract-objectives", "Objective"), ("abstract-design", "Design"), ("abstract-setting", "Setting"), ("abstract-subjects", "Subjects"), ("abstract-methods", "Methods"), ("abstract-results", "Results"), ("abstract-conclusions", "Conclusions"))
    if has(s("abstract")) or pairs.any(p => has(s(p.first()))) {
      heading(numbering: none)[Abstract]
      set par(spacing: 15.6pt)
      if has(s("abstract")) { s("abstract"); parbreak() }
      for (k, title) in pairs { if has(s(k)) { [*#title:* #s(k)]; parbreak() } }
    }
    if meta.keywords_list.len() > 0 { block(width: 100%, above: 12pt, [*Keywords:* #meta.keywords_list.join("; ")]) }
  }
  let method-notes(level: 2) = {
    section("ethics", [Ethics approval], level: level)
    section("consent", [Informed consent], level: level)
    section("ai-disclosure", [AI disclosure], level: level)
  }
  let print-body() = {
    let body = s("body")
    let method-titles = ([Methods], [METHODS], [Materials and Methods], [Materials and methods], [Material and Methods], [Patients and Methods], [Patients and methods])
    let is-method(el) = el.func() == heading and el.at("body", default: none) in method-titles
    let is-discussion(el) = el.func() == heading and el.at("body", default: none) in ([Discussion], [DISCUSSION])
    let has-method = has(body) and body.at("children", default: (body,)).any(is-method)
    let has-discussion = has(body) and body.at("children", default: (body,)).any(is-discussion)
    let significance() = if has(s("clinical-significance")) { s("clinical-significance"); parbreak() }
    section("introduction", [Introduction])
    section("methods", [Methods])
    if has(s("methods")) { method-notes() }
    section("results", [Results])
    if has(body) {
      let level = none
      let inserted = false
      let discussion-level = none
      let significance-inserted = false
      for el in body.at("children", default: (body,)) {
        if level != none and el.func() == heading and el.depth <= level and not inserted {
          method-notes(level: level + 1)
          inserted = true
        }
        if discussion-level != none and el.func() == heading and el.depth <= discussion-level and not significance-inserted {
          significance()
          significance-inserted = true
        }
        el
        if is-method(el) and level == none and not has(s("methods")) { level = el.depth }
        if is-discussion(el) and discussion-level == none and not has(s("discussion")) { discussion-level = el.depth }
      }
      if level != none and not inserted { method-notes(level: level + 1) }
      if discussion-level != none and not significance-inserted { significance() }
      parbreak()
    }
    if not has(s("methods")) and not has-method { method-notes(level: 1) }
    section("discussion", [Discussion])
    if has(s("discussion")) or not has-discussion { significance() }
    section("conclusions", [Conclusions])
    if named { section("acknowledgements", [Acknowledgments]); section("author-contributions", [Author contributions]) }
    section("data-availability", [Data availability])
    if named { section("funding", [Funding]) }
    section("competing-interests", [Declarations of Interest])
  }
  let refs(header: true, fresh: false) = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      if fresh { pagebreak(weak: true) }
      if header { heading(numbering: none)[References] }
      if has(s("bibliography")) { render-bib(s("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 15.6pt) }
      else { s("bib_manual") }
    }
  }
  let supplied = ("appendix", "supplementary", "supplementary-references").any(k => has(s(k)))
  let supplement-content() = {
    set heading(numbering: "A.1")
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    show figure.where(kind: image): set figure(supplement: [Supplementary Figure], numbering: "1")
    show figure.where(kind: table): set figure(supplement: [Supplementary Table], numbering: "1")
    section("appendix", [Supplementary material])
    section("supplementary", [Supporting information])
    section("supplementary-references", [Supplementary references])
  }
  let supplement-file() = {
    title-line()
    if supplied { supplement-content() }
    else {
      if has(s("body")) { s("body"); parbreak() }
      section("figures", [Figures])
      section("tables", [Tables])
    }
    refs(header: not has(s("supplementary-references")))
  }
  let figures-file() = {
    {
      show selector(text).or(heading, math.equation, raw, ref, list, enum, parbreak, quote, line, rect): _ => []
      show footnote: f => context { pdf.artifact([#metadata(f.location())<pm-hidden-note>]) }
      show figure.where(kind: table): _ => []
      show table: _ => []
      show figure.where(kind: image): f => context {
        let p = oni-parts(f)
        let body = if p == none { f.body } else { p.body }
        pdf.artifact([#metadata(body)<pm-image-file>])
      }
      for key in ("abstract", "abstract-background", "abstract-objectives", "abstract-design", "abstract-setting", "abstract-subjects", "abstract-methods", "abstract-results", "abstract-conclusions", "introduction", "methods", "results", "body", "discussion", "conclusions", "figures", "figure-legends") {
        if has(s(key)) { s(key) }
      }
    }
    context for (i, body) in query(<pm-image-file>).map(m => m.value).enumerate() {
      if i > 0 { pagebreak(weak: true) }
      align(center, body)
    }
  }
  set footnote.entry(separator: none) if mode == "figures-file"
  show footnote.entry: e => context {
    if not query(<pm-hidden-note>).any(m => m.value == e.note.location()) { e }
  }
  let cover-file() = if named { title-line(); section("cover-letter", [Cover letter]) }
  if mode == "title-page" { title-page() }
  else if mode == "cover-letter" { cover-file() }
  else if mode == "supplement" { supplement-file() }
  else if mode == "figures-file" { figures-file() }
  else if mode == "infographic-file" {
    show figure.where(kind: image): set figure(numbering: none)
    section("infographic", [Infographic])
  } else {
    title-page()
    if has(s("abstract")) or ("abstract-background", "abstract-objectives", "abstract-design", "abstract-setting", "abstract-subjects", "abstract-methods", "abstract-results", "abstract-conclusions").any(k => has(s(k))) { pagebreak(weak: true) }
    print-abstract()
    print-body()
    refs(fresh: true)
    section("tables", [Tables], fresh: true)
    section("table-legends", [Table legends], fresh: true)
    section("figures", [Figures], fresh: true)
    section("figure-legends", [Figure legends], fresh: true)
    if supplied {
      if mode == "complete" { pagebreak(weak: true); supplement-content() }
      else { [Supplementary material is submitted separately. Choose Export mode → Supplementary material. For independent reference numbering, create a separate supplement manuscript.] }
    }
    if has(s("infographic")) {
      if mode == "complete" {
        show figure.where(kind: image): set figure(numbering: none)
        section("infographic", [Infographic], fresh: true)
      } else { [Infographics are separate submissions, not graphical abstracts. Choose Export mode → Separate infographic.] }
    }
    if named and has(s("cover-letter")) {
      if mode == "complete" { section("cover-letter", [Cover letter], fresh: true) }
      else { [Cover letter is submitted separately. Choose Export mode → Cover letter.] }
    }
  }
}
