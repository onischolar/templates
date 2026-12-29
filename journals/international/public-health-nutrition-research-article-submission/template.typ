#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let get(k, d: "") = meta.at(k, default: d)
  let mode = get("document_mode", d: "complete")
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name)).map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).dedup()
  let orgs = authors.map(units).flatten().dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 20mm, numbering: none, header: context {
    let first = query(<phn-abstract-start>).at(0, default: none)
    if first != none and here().page() >= first.location().page() {
      align(right, str(here().page() - first.location().page() + 1))
    }
  })
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, lang: "en", region: "GB", hyphenate: false, top-edge: 0.85em, bottom-edge: -0.15em)
  set par(first-line-indent: 0pt, justify: false, leading: 8.7pt, spacing: 8.7pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 14pt, below: 8.7pt, sticky: true)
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
  set footnote.entry(separator: none, clearance: 0pt, gap: 0pt) if mode == "figures-file"
  show footnote.entry: e => if mode != "figures-file" { e }
  let para(x) = if has(x) {
    x
    parbreak()
  }
  let field(k, label) = if has(get(k)) {
    para([*#label:* #get(k)])
  }
  let section(k, title) = if has(s(k)) {
    let item = s(k)
    if not item.at("children", default: (item,)).any(el => el.func() == heading and el.at("depth", default: 1) == 1) {
      heading(numbering: none, title)
    }
    para(item)
  }
  let title-line() = if has(meta.title) { block(width: 100%, sticky: true, below: 12pt, text(size: 14pt, weight: "bold", meta.title)) }
  let print-authors() = {
    if authors.len() > 0 {
      block(width: 100%, below: 8pt, {
        for (i, a) in authors.enumerate() {
          if i > 0 { [, ] }
          a.name
          let marks = units(a).map(u => str(orgs.position(x => x == u) + 1))
          if marks.len() > 0 { super(marks.join(",")) }
        }
      })
      for (i, u) in orgs.enumerate() {
        [#super(str(i + 1)) #u]
        parbreak()
      }
      let contacts = authors.filter(a => a.at("corresponding", default: false))
      if contacts.len() == 0 { contacts = authors.filter(a => has(a.at("email", default: ""))) }
      if contacts.len() > 0 {
        let a = contacts.first()
        [*Corresponding author:* #a.name]
        let e = a.at("email", default: "")
        if has(e) { [, #link("mailto:" + e, e)] }
        parbreak()
      }
    }
    field("correspondence_address", "Corresponding author address")
    para(s("correspondence"))
  }
  let target(kind, n) = label("phn-display-" + (if kind == table { "table" } else { "image" }) + "-" + str(n))
  let hidden = mode == "figures-file"
  let collect(f) = context {
    let parts = oni-parts(f)
    let item = (
      origin: f.location(),
      kind: f.kind,
      n: counter(figure.where(kind: f.kind)).at(f.location()).first(),
      body: if parts == none { f.body } else { parts.body },
      title: if parts == none { if f.caption == none { none } else { f.caption.body } } else { parts.title },
      translated: if parts == none { none } else { parts.translated },
      note: if parts == none { none } else { parts.note },
      footnotes: if parts == none { none } else { parts.footnotes },
    )
    pdf.artifact([#metadata(item)<phn-deferred>])
    if not hidden { block(width: 100%, above: 5pt, below: 5pt, [#f.supplement #item.n here — #if f.kind == table { [see tables after References.] } else { [see Figure legends after References and the separate Figures file.] }]) }
  }
  let bare(t) = if not hidden {
    pdf.artifact([#metadata((origin: none, kind: table, n: none, body: t, title: none, translated: none, note: none, footnotes: none))<phn-deferred>])
    pdf.artifact(block(width: 100%, above: 5pt, below: 5pt, [Uncaptioned table — see tables after References.]))
  }
  show ref: r => context {
    let f = r.element
    if f != none and f.func() == figure and f.kind in (image, table) and query(<phn-deferred>).any(x => x.value.origin == f.location()) {
      let n = counter(figure.where(kind: f.kind)).at(f.location()).first()
      let prefix = if r.supplement == auto { f.supplement } else { r.supplement }
      link(target(f.kind, n), [#if prefix != none {[#prefix ]}#numbering(f.numbering, n)])
    } else { r }
  }
  let anchor(item) = [#metadata(none)#target(item.kind, item.n)]
  let replay(kind) = context {
    show table: set par.line(numbering: none)
    let items = query(<phn-deferred>).map(x => x.value).filter(x => x.kind == kind)
    if kind == image and not hidden and (items.len() > 0 or has(s("figure-legends"))) { heading(numbering: none)[Figure legends] }
    for (i,item) in items.enumerate() {
      if hidden and i > 0 { pagebreak(weak: true) }
      if item.n != none and not hidden { anchor(item) }
      if hidden { align(center, item.body) }
      if item.title != none { block(width: 100%, sticky: kind == table, below: 5pt, [#if kind==table{[Table]}else{[Fig.]} #item.n. #item.title]) }
      if kind == table { item.body }
      if item.translated != none { block(width: 100%, item.translated) }
      if item.note != none { block(width: 100%, item.note) }
      item.footnotes
      if kind == image and not hidden { block(width: 100%, above: 5pt, [Upload the original artwork separately; choose Export mode → Figures file to view its proof.]) }
      parbreak()
    }
    if kind == image and not hidden { s("figure-legends") }
    if hidden and items.len() == 0 { [Upload the original figure files separately.] }
  }
  let print-abstract() = {
    let fields = (
      ("abstract-objective", "Objective"),
      ("abstract-design", "Design"),
      ("abstract-setting", "Setting"),
      ("abstract-participants", "Participants"),
      ("abstract-results", "Results"),
      ("abstract-conclusions", "Conclusions"),
    )
    if has(s("abstract")) or has(s("abstract-background")) or has(s("abstract-methods")) or fields.any(x => has(s(x.first()))) or has(s("abstract-conclusion")) {
      heading(numbering: none)[Abstract]
      para(s("abstract"))
      if has(s("abstract-background")) { [*Background:* #s("abstract-background")]; parbreak() }
      for (k, label) in fields {
        if has(s(k)) or (k == "abstract-design" and has(s("abstract-methods"))) {
          [*#label:* #if has(s(k)) {s(k)} #if k == "abstract-design" and has(s("abstract-methods")) {s("abstract-methods")}]
          parbreak()
        }
      }
      if has(s("abstract-conclusion")) { [*Conclusions:* #s("abstract-conclusion")]; parbreak() }
    }
    if meta.keywords_list.len() > 0 { block(width: 100%, above: 9pt, [*Keywords:* #meta.keywords_list.join("; ")]) }
  }
  let title-details() = {
    title-line()
    if named {
      print-authors()
      field("short_title", "Short title")
      for (k,label) in (
        ("acknowledgements", [Acknowledgements]),
        ("funding", [Financial support]),
        ("competing-interests", [Declaration of interest]),
        ("conflict-of-interest", [Declaration of interest]),
        ("author-contributions", [Authorship]),
        ("credit", [CRediT authorship contribution statement]),
        ("ethics", [Ethical standards disclosure]),
        ("ai-disclosure", [AI disclosure]),
      ) { section(k,label) }
    }
  }
  let refs(header: true) = if has(s("bibliography")) or has(s("bib_manual")) {
    if header { pagebreak(weak: true); heading(numbering: none)[References] }
    if has(s("bibliography")) {
      render-bib(s("bibliography"), size: 12pt, leading: 8.7pt, entry-spacing: 8.7pt)
    } else { s("bib_manual") }
  }
  let print-main() = {
    print-abstract()
    section("introduction", [Introduction])
    if has(s("methods")) or has(s("ai-methods-disclosure")) {
      heading(numbering:none)[Methods]
      para(s("methods"))
      if has(s("ai-methods-disclosure")) {heading(level:2,numbering:none)[AI use in methods];s("ai-methods-disclosure");parbreak()}
    }
    section("results", [Results])
    para(s("body"))
    section("discussion", [Discussion])
    section("conclusions", [Conclusions])
    section(if named{"data-availability"}else{"anonymous-data-availability"}, [Data availability])
  }
  let artwork-source() = {
    print-main()
    s("tables")
    s("figures")
  }
  let capture() = {
    show figure.where(kind: image).or(figure.where(kind: table)): f => if not hidden or f.kind == image { collect(f) }
    show table: bare
    if hidden {
      show selector(text).or(heading, math.equation, raw, ref, list, enum, parbreak, quote, line, rect): none
      show footnote: _ => []
      pdf.artifact(artwork-source())
    } else { artwork-source() }
  }
  let print-appendix() = if has(s("appendix")) {
    heading(numbering: none)[Supplementary material]
    para(s("appendix"))
  }
  let present-body = ("abstract", "abstract-objective", "abstract-background", "abstract-design", "abstract-setting", "abstract-participants", "abstract-methods", "abstract-results", "abstract-conclusions", "abstract-conclusion",
    "introduction", "methods", "ai-methods-disclosure", "results", "body", "discussion", "conclusions", "data-availability", "anonymous-data-availability",
    "bibliography", "bib_manual", "appendix", "supplementary-references", "tables", "figure-legends", "figures").any(k => has(s(k)))
  if mode == "title-page" {
    title-details()
  } else if mode == "supplement" {
    title-line()
    if has(s("appendix")) { print-appendix() } else {
      if has(s("body")) { s("body") }
      if has(s("figures")) { s("figures") }
      if has(s("tables")) { s("tables") }
    }
    if has(s("supplementary-references")) { section("supplementary-references", [References]) }
    refs(header: not has(s("supplementary-references")))
  } else if mode == "figures-file" {
    capture()
    show footnote: f => [ (Note: #f.body)]
    replay(image)
    section("figure-legends", [Figure legends])
  } else {
    if named { title-details(); if present-body { pagebreak(weak: true) } }
    if present-body or mode != "complete" or not named {
      [#metadata(none)<phn-abstract-start>]
      set par.line(numbering: n => text(size: 9pt, str(n)), numbering-scope: "document", number-margin: left, number-align: right, number-clearance: 5pt) if get("line_numbers", d: true)
      show raw: set par.line(numbering: none)
      show figure: set par.line(numbering: none)
      show footnote.entry: set par.line(numbering: none)
        if not present-body and has(meta.title) { title-line() }
      if mode == "revision" {
        capture()
        refs()
        replay(table)
        replay(image)
      } else {
        print-main()
        if mode == "complete" { print-appendix(); section("supplementary-references", [Supplementary references]) }
        refs()
        section("tables", [Tables])
        section("figure-legends", [Figure legends])
        section("figures", [Figures])
      }
      if mode != "complete" and (has(s("appendix")) or has(s("supplementary-references"))) { block(width: 100%, above: 5pt, [Supplementary material is not included in this manuscript. Choose Export mode → Supplementary material to export it.]) }
    }
  }
}
