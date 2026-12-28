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
  let field(k, label) = {
    if has(get(k)) {
      [*#label:* #get(k)]
      parbreak()
    }
  }
  let section(k, title) = {
    if has(s(k)) {
      let item = s(k)
      let pieces = item.at("children", default: (item,))
      if not pieces.any(el => el.func() == heading and el.at("depth", default: 1) == 1) {
        heading(numbering: none, title)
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
    if has(s("correspondence")) { s("correspondence"); parbreak() }
  }
  let target(kind, n) = label("phn-display-" + (if kind == table { "table" } else { "image" }) + "-" + str(n))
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
    )
    [#metadata(item)<phn-deferred>]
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
  let legend(item) = {
    if item.title != none {
      block(width: 100%, sticky: true, [Fig. #item.n. #item.title])
    }
    if item.translated != none { block(width: 100%, sticky: true, item.translated) }
    if item.note != none { block(width: 100%, sticky: true, item.note) }
  }
  let tail-tables() = context {
    let tables = query(<phn-deferred>).map(x => x.value).filter(x => x.kind == table)
    for item in tables {
      anchor(item)
      show figure.where(kind: table): set block(breakable: true)
      figure(item.body, kind: table, supplement: [Table], caption: item.title, numbering: _ => str(item.n), placement: none, gap: 8pt)
      if item.translated != none { item.translated }
      if item.note != none { item.note }
    }
    counter(figure.where(kind: table)).update(tables.len())
  }
  let tail-legends() = context {
    let images = query(<phn-deferred>).map(x => x.value).filter(x => x.kind == image)
    if images.len() > 0 or has(s("figure-legends")) {
      heading(numbering: none)[Figure legends]
      for item in images { anchor(item); legend(item); block(width: 100%, above: 5pt, [Source artwork is not included in the revised manuscript. Upload the original separately; choose Export mode → Complete preview to view it.]) }
      if has(s("figure-legends")) { s("figure-legends"); if has(s("figures")) { block(width: 100%, above: 5pt, [Artwork is separate; choose Export mode → Figures file to view the figures.]) } }
    }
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
      if has(s("abstract")) { s("abstract"); parbreak() }
      if has(s("abstract-background")) { [*Background:* #s("abstract-background")]; parbreak() }
      for (k, label) in fields {
        if has(s(k)) or (k == "abstract-design" and has(s("abstract-methods"))) {
          [*#label:* #if has(s(k)) {s(k)} #if k == "abstract-design" and has(s("abstract-methods")) {s("abstract-methods")}]
          parbreak()
        }
      }
      if has(s("abstract-conclusion")) { [*Conclusions:* #s("abstract-conclusion")]; parbreak() }
    }
    if meta.keywords_list.len() > 0 {
      block(width: 100%, above: 9pt, [*Keywords:* #meta.keywords_list.join("; ")])
    }
  }
  let title-details() = {
    title-line()
    if named {
      print-authors()
      field("short_title", "Short title")
      section("acknowledgements", [Acknowledgements])
      section("funding", [Financial support])
      section("competing-interests", [Declaration of interest])
      section("conflict-of-interest", [Declaration of interest])
      section("author-contributions", [Authorship])
      section("credit", [CRediT authorship contribution statement])
      section("ethics", [Ethical standards disclosure])
      section("ai-disclosure", [AI disclosure])
    }
  }
  let refs(header: true) = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      if header { pagebreak(weak: true); heading(numbering: none)[References] }
      if has(s("bibliography")) {
        render-bib(s("bibliography"), size: 12pt, leading: 8.7pt, entry-spacing: 8.7pt)
      } else { s("bib_manual") }
    }
  }
  let print-main() = {
    print-abstract()
    section("introduction", [Introduction])
    if has(s("methods")) or has(s("ai-methods-disclosure")) {
      heading(numbering:none)[Methods]
      if has(s("methods")) {s("methods");parbreak()}
      if has(s("ai-methods-disclosure")) {heading(level:2,numbering:none)[AI use in methods];s("ai-methods-disclosure");parbreak()}
    }
    section("results", [Results])
    if has(s("body")) { s("body"); parbreak() }
    section("discussion", [Discussion])
    section("conclusions", [Conclusions])
    section(if named{"data-availability"}else{"anonymous-data-availability"}, [Data availability])
  }
  let print-appendix() = {
    if has(s("appendix")) {
      heading(numbering: none)[Supplementary material]
      s("appendix")
      parbreak()
    }
  }
  let present-body = ("abstract", "abstract-objective", "abstract-background", "abstract-design", "abstract-methods", "abstract-results", "body", "bibliography", "appendix").any(k => has(s(k)))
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
    if has(s("figures")) { section("figures", [Figures]) }
    else { [Upload the original figure files separately. To export a figure proof, place the artwork in the Figures slot.] }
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
        {
          show figure.where(kind: image): collect
          show figure.where(kind: table): collect
          print-main()
          if has(s("figures")) and not has(s("figure-legends")) { s("figures") }
        }
        refs()
        tail-tables()
        if has(s("tables")) { s("tables") }
        tail-legends()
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
