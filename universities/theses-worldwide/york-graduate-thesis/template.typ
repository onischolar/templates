#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  // Same-language abstract aliases share one section; keep both distinct texts.
  let same-abstract-key = if meta.at("lang_code", default: "en") == "en" { "abstract_en" } else { none }
  if same-abstract-key != none {
    let primary-abstract = slots.at("abstract", default: none)
    let language-abstract = slots.at(same-abstract-key, default: none)
    if language-abstract not in (none, [], [ ], "") {
      slots.insert("abstract", if primary-abstract in (none, [], [ ], "") or primary-abstract == language-abstract {
        language-abstract
      } else {
        [#primary-abstract #parbreak() #language-abstract]
      })
      slots.insert(same-abstract-key, none)
    }
  }

  show: oni-academic-defaults
  show: oni-figures
  let m(k, d: "") = {
    let x = meta.at(k, default: d)
    if x == none { d } else { x }
  }
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let named = not m("is_blind", d: false)
  let names = if named { m("authors", d: ()).map(a => a.at("name", default: "")).filter(has) } else { () }
  let degree = m("degree", d: "PhD")
  if degree == "Other" { degree = m("other_degree") }
  if m("aegrotat") == "yes" and has(degree) { degree = "Aegrotat " + degree }
  let lead = 8.7pt
  let print-mode = m("page_layout") == "print"
  set document(title: m("title"), author: names)
  set text(font: latin-sans, size: 12pt, lang: "en", region: "GB", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set page(paper: "a4", margin: if print-mode { (left: 40mm, right: 15mm, top: 20mm, bottom: 20mm) } else { 25mm }, numbering: none)
  set par(leading: lead, spacing: lead, justify: false, first-line-indent: 0pt)
  let fresh() = pagebreak(weak: true)
  let start = m("start_page", d: "1")
  if start.match(regex("^[0-9]+$")) != none { counter(page).update(calc.max(1, int(start))) }
  align(center, {
    set text(size: 24pt, weight: "bold")
    set par(leading: 8pt, spacing: 8pt)
    v(4mm)
    if has(m("title")) { block(width: 100%, m("title")) }
    if has(m("subtitle")) { m("subtitle"); parbreak() }
    if has(m("volume_number")) and has(m("volumes")) { text(size: 16pt, [Volume #m("volume_number") of #m("volumes")]); parbreak() }
    v(1fr)
    if names.len() > 0 {
      names.join(", ")
      if has(m("qualifications")) { [ #m("qualifications")] }
    }
    v(1fr)
    if has(degree) {
      if has(m("partner")) { [#m("partnership") #degree] } else { degree }
    }
    v(1fr)
    [University of York]
    if has(m("partner")) { parbreak(); [and #m("partner")] }
    v(0.45fr)
    if has(m("department")) { m("department") }
    v(0.45fr)
    if has(m("submission_date")) { m("submission_date") }
    v(1fr)
  })
  fresh()
  set page(numbering: "1", number-align: center + bottom)
  let front-title(x, centred: false) = {
    set heading(numbering: none, outlined: true)
    show heading: it => block(width: 100%, sticky: true, above: 0pt, below: 18pt, align(if centred { center } else { left }, text(size: 24pt, weight: if centred { "regular" } else { "bold" }, it.body)))
    heading(x)
  }
  let front(x, body) = if has(body) {
    fresh()
    front-title(x)
    body
  }
  front([Abstract], s("abstract"))
  front([Abstract (English)], s("abstract_en"))
  if has(s("body")) or has(s("abstract")) or has(s("bibliography")) or has(s("appendix")) or has(s("declaration")) {
    fresh()
    front-title([List of Contents], centred: true)
    outline(title: none, target: heading.where(outlined: true), indent: 1.5em)
  }
  context for (kind, title) in ((table, [List of Tables]), (image, [List of Figures])) {
    if query(figure.where(kind: kind, outlined: true)).any(f => f.caption != none) {
      fresh()
      front-title(title)
      outline(title: none, target: figure.where(kind: kind, outlined: true), indent: 0pt)
    }
  }
  front([List of Illustrations], s("illustrations"))
  front([List of Accompanying Material], s("accompanying_material"))
  front([Preface], s("preface"))
  if named {
    front([Acknowledgements], s("acknowledgements"))
    if m("declaration_confirm") == "confirm" or has(s("declaration")) or has(s("publications")) {
      fresh()
      front-title([Declaration])
      if has(m("partner")) { [This thesis is submitted for a #m("partnership") #degree of the University of York and #m("partner").]; parbreak() }
      if m("declaration_confirm") == "confirm" {
        [I declare that this thesis is a presentation of original work and I am the sole author. This work has not previously been presented for a degree or other qualification at this University or elsewhere. All sources are acknowledged as references.]
      }
      if has(s("declaration")) { parbreak(); s("declaration") }
      if has(s("publications")) { parbreak(); s("publications") }
    }
  }
  if has(s("body")) or has(s("appendix")) or has(s("bibliography")) or has(s("glossary")) or has(s("abbreviations")) or has(s("index")) or has(s("bibliography_extra")) {
    fresh()
    counter(heading).update(0)
    set par(spacing:lead + (12pt+lead)/2)
    set heading(numbering: "1.1")
    show heading:set block(sticky:true,above:lead + (12pt+lead),below:lead)
    show heading.where(level: 1): it => {
      fresh()
      block(width: 100%, sticky: true, above: 0pt, below: lead, text(size: 16pt, weight: "bold", it))
    }
    show heading.where(level: 2): set text(size: 14pt, weight: "bold")
    show heading.where(level: 2): set block(above: lead + (12pt+lead) - 2pt)
    show heading.where(level: 3): set text(size: 12pt, weight: "bold")
    show heading.where(level: 4): set text(size: 12pt, weight: "bold", style: "italic")
    set figure(gap: 6pt)
    show figure: set par(spacing: 6pt)
    show figure.caption: set text(size: 11pt)
    show figure.caption: set par(leading: 3pt, justify: false)
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show table.cell: set text(size: 11pt)
    show table.cell: set par(leading: 3pt, spacing: 3pt, justify: false)
    show footnote.entry: set text(size: 11pt)
    show footnote.entry: set par(leading: 0pt, spacing: 0pt)
    if has(s("body")) { s("body") }
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering: (..ns) => if ns.pos().len() == 1 { "Appendix " + numbering("A", ns.pos().first()) } else { numbering("A.1", ..ns.pos()) })
      show heading.where(level: 1): set heading(supplement: [Appendix])
      s("appendix")
    }
    if has(s("abbreviations")) { heading(numbering: none, [List of Abbreviations]); s("abbreviations") }
    if has(s("glossary")) { heading(numbering: none, [Glossary]); s("glossary") }
    if has(s("bibliography")) {
      heading(numbering: none, [References])
      render-bib(s("bibliography"), size: 12pt, leading: lead, entry-spacing: lead, hanging-indent: .5in)
    }
    if has(s("bibliography_extra")) { heading(numbering: none, [Bibliography]); s("bibliography_extra") }
    if has(s("index")) { heading(numbering: none, [Index]); s("index") }
  }
}
