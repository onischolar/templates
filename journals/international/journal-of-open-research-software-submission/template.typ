#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], [ ])
  let authors = if meta.is_blind { () } else { meta.authors }
  let affiliations(a) = a.at("affiliation_list", default: ()).map(u => if u.at("name_en", default: "") != "" { u.name_en } else { u.name }).filter(u => u != "").dedup()
  let units = authors.map(affiliations).flatten().dedup()
  let marks(a) = affiliations(a).map(u => str(units.position(x => x == u) + 1)).join(",")
  let sec(k, title, lev: 1) = {
    if has(s(k)) {
      heading(level: lev, numbering: none, outlined: false, title)
      s(k)
    }
  }
  let bib(size: 10pt, lead: 3pt) = {
    if has(s("bibliography")) {
      heading(level: 1, numbering: none, outlined: false)[References]
      render-bib(s("bibliography"), size: size, leading: lead, entry-spacing: lead, hanging-indent: 12pt)
    }
  }

  set document(title: if has(meta.title) { meta.title } else { "Software metapaper" }, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (top: 72pt, x: 89.85pt, bottom: 113.4pt), numbering: none)
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: 0.8em, bottom-edge: -0.2em)
  set par(first-line-indent: 0pt, leading: 3pt, spacing: 9pt, justify: false)
  set heading(numbering: none)
  show heading: set text(font: ("Arial",) + latin-sans, size: 13pt, weight: "bold")
  show heading: set block(above: 15pt, below: 8pt, sticky: true)
  show heading: set par(first-line-indent: 0pt, leading: 3pt, spacing: 4pt, justify: false)
  show heading.where(level: 2): set text(size: 12pt)
  show heading.where(level: 3): set text(size: 11pt)
  show heading.where(level: 4): set text(size: 11pt, style: "italic")
  set figure(gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [Figure])
  show figure.where(kind: table): set figure(supplement: [Table])
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [. ])
  show figure.caption: set text(size: 10pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 2.5pt, spacing: 3pt, justify: false)
  show figure.caption: set align(left)
  show figure.caption.where(position: top): set block(sticky: true)
  show table: set text(size: 10pt)
  show table: set par(leading: 2pt, spacing: 3pt)
  set table(inset: (x: 3pt, y: 4pt))
  set math.equation(numbering: "(1)")
  let notes = counter("jors-endnote")
  show footnote.entry: it => []
  set footnote.entry(separator: none, clearance: 0pt, gap: 0pt)
  show footnote: it => context {
    notes.step()
    context {
      let n = notes.get().first()
      [#metadata((n: n, body: it.body))<jors-note>#link(label("jors-note-" + str(n)), super(str(n)))]
    }
  }
  let print-notes() = context {
    let entries = query(<jors-note>).map(e => e.value)
    if entries.len() > 0 or has(s("notes")) {
      heading(level: 1, numbering: none, outlined: false)[Notes]
      for n in entries {
        block(width: 100%, below: 3pt, [#metadata(none)#label("jors-note-" + str(n.n))#super(str(n.n)) #n.body])
      }
      s("notes")
    }
  }

  if has(meta.title) or authors.len() > 0 or has(s("abstract")) {
    block(above: 0pt, below: 8pt, text(size: 12pt)[(1) Overview])
  }
  if has(meta.title) { block(width: 100%, below: 12pt, text(font: ("Arial",) + latin-sans, size: 14pt, weight: "bold", meta.title)) }
  if authors.len() > 0 {
    heading(numbering: none, outlined: false)[Paper Authors]
    for (i, a) in authors.enumerate() { block(width: 100%, below: 3pt, [#(i + 1). #a.name]) }
    if units.len() > 0 {
      heading(numbering: none, outlined: false)[Paper Author Roles and Affiliations]
      for (i, a) in authors.enumerate() {
        if affiliations(a).len() > 0 { block(width: 100%, below: 3pt, [#(i + 1). #affiliations(a).join("; ")]) }
      }
    }
  }
  if not meta.is_blind {
    let contact = g("correspondence")
    if has(contact) { block(above: 3pt, below: 7pt, [*Corresponding author:* #contact]) }
    else {
      for a in authors.filter(a => a.at("email", default: "") != "") {
        block(above: 3pt, below: 7pt, [*Corresponding author:* #a.name, #a.email])
      }
    }
  }
  sec("abstract", [Abstract])
  if meta.keywords_list.len() > 0 {
    heading(numbering: none, outlined: false)[Keywords]
    block(meta.keywords_list.join("; "))
  }
  sec("introduction", [Introduction])
  s("body")
  sec("implementation", [Implementation and architecture], lev: 2)
  sec("quality-control", [Quality control], lev: 2)
  let fields = (
    ("operating-system", [Operating system]),
    ("programming-language", [Programming language]),
    ("system-requirements", [Additional system requirements]),
    ("dependencies", [Dependencies]),
    ("contributors", [List of contributors]),
    ("archive-details", [Archive]),
    ("repository-details", [Code repository]),
    ("emulation", [Emulation environment]),
    ("software-language", [Language]),
  )
  if fields.any(((k, title)) => has(s(k))) {
    heading(numbering: none, outlined: false)[(2) Availability]
    for (k, title) in fields {
      if k != "contributors" or not meta.is_blind { sec(k, title, lev: 2) }
    }
  }
  sec("reuse-potential", [(3) Reuse potential])
  if not meta.is_blind {
    sec("acknowledgements", [Acknowledgements])
    sec("funding", [Funding statement])
  }
  sec("competing-interests", [Competing interests])
  print-notes()
  bib(size: 12pt, lead: 3pt)
  if has(s("appendix")) { s("appendix") }
}
