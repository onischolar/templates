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
  let degree = m("degree", d: "Doctor of Philosophy")
  if degree == "Other" { degree = m("other_degree") }
  let lead = if m("line_spacing", d: "1.5") == "2" { 15.6pt } else { 8.7pt }
  let abs-lead = if m("abstract_spacing", d: "1.5") == "1" { 0pt } else { 6pt }
  let nonempty = has(s("body")) or has(s("abstract")) or has(s("bibliography")) or has(s("appendix"))
  set document(title: m("title"), author: names)
  set text(font: latin-sans, size: 12pt, fill: black, lang: "en", region: "GB", top-edge: 1em, bottom-edge: 0pt)
  set page(paper: "a4", margin: (left: 25mm, right: 25mm, top: 15mm, bottom: 15mm), numbering: none)
  set par(justify: false, leading: lead, spacing: lead, first-line-indent: 0pt)
  let fresh() = pagebreak(weak: true)
  let uri(value, base) = if value.starts-with("https://") or value.starts-with("http://") { value } else { base + value }
  if named and nonempty and m("stage", d: "final") == "final" {
    {
      set par(leading: 5pt, spacing: 10pt)
      pad(left: 10mm, {
        if m("cover_logo", d: "yes") == "yes" and has(s("cover-logo")) {
          show image: set image(alt: "University of Southampton")
          show figure.where(kind: image): set figure(numbering: none, outlined: false)
          show figure.where(kind: image): it => it.body
          s("cover-logo")
        } else {
          text(size: 16pt, weight: "bold", [University of Southampton])
        }
        v(30mm)
        block(sticky: true, below: 12pt, text(size: 18pt, [University of Southampton Research Repository]))
        [Copyright © and Moral Rights for this thesis and, where applicable, any accompanying data are retained by the author and/or other copyright owners. A copy can be downloaded for personal non-commercial research or study, without prior permission or charge. This thesis and the accompanying data cannot be reproduced or quoted extensively from without first obtaining permission in writing from the copyright holder/s. The content of the thesis and accompanying research data (where applicable) must not be changed in any way or sold commercially in any format or medium without the formal permission of the copyright holder/s.]
        parbreak()
        [When referring to this thesis and any accompanying data, full bibliographic details must be given, e.g.]
        parbreak()
        text("Thesis: Author (Year of Submission) \"Full thesis title\", University of Southampton, name of the University Faculty or School or Department, PhD Thesis, pagination.")
        parbreak()
        text("Data: Author (Year) Title. URI [dataset]")
      })
    }
    fresh()
  }
  counter(figure.where(kind: image)).update(0)
  set page(numbering: "1", number-align: center + bottom)
  counter(page).update(1)
  align(center, {
    set par(leading: 4pt, spacing: 4pt)
    v(8mm)
    text(size: 18pt, weight: "bold", underline(link("https://www.southampton.ac.uk/")[University of Southampton]))
    v(1fr)
    if has(m("faculty")) { m("faculty"); parbreak() }
    if has(m("school")) { m("school") }
    v(1fr)
    if has(m("title")) { block(width: 100%, text(size: 14pt, weight: "bold", m("title"))) }
    if has(m("subtitle")) { text(weight: "bold", m("subtitle")); parbreak() }
    if has(m("thesis_doi")) { [DOI: #underline(link(uri(m("thesis_doi"), "https://doi.org/"), m("thesis_doi")))]; parbreak() }
    if has(m("volume_number")) and has(m("volumes")) { [Volume #m("volume_number") of #m("volumes")] }
    v(1fr)
    if names.len() > 0 {
      [by]; parbreak()
      text(weight: "bold", names.join(", "))
      if has(m("qualifications")) { [ #m("qualifications")] }
      parbreak()
    }
    if named and has(m("orcid")) { [ORCID ID #underline(link(uri(m("orcid"), "https://orcid.org/"), m("orcid")))] }
    v(1fr)
    if has(degree) { [Thesis for the degree of #degree]; parbreak() }
    v(1fr)
    if has(m("submission_date")) { m("submission_date") }
    v(2fr)
  })
  fresh()
  let front-title(x, listed: true) = {
    set heading(numbering: none, outlined: listed)
    show heading: it => block(width: 100%, sticky: true, above: 0pt, below: lead, text(size: 14pt, weight: "bold", it.body))
    heading(x)
  }
  let front(x, body) = if has(body) {
    fresh()
    front-title(x)
    body
  }
  let abstr(title, body, english: false) = if has(body) {
    fresh()
    align(center, {
      set par(leading: 4pt, spacing: 8pt)
      text(size: 14pt, weight: "bold", [University of Southampton])
      parbreak()
      {
        set heading(numbering: none, outlined: true)
        show heading: it => block(sticky: true, text(size: 16pt, weight: "bold", underline(it.body)))
        heading(title)
      }
      if has(m("faculty")) { m("faculty"); parbreak() }
      if has(m("school")) { m("school"); parbreak() }
      if has(degree) { underline([Thesis for the degree of #degree]); parbreak() }
      if has(m("title")) { m("title"); parbreak() }
      if names.len() > 0 { [by #names.join(", ")] }
      if english and has(m("thesis_language")) { parbreak(); [Language of thesis: #m("thesis_language")] }
    })
    {
      set par(leading: abs-lead, spacing: abs-lead + 3pt)
      body
    }
  }
  abstr([Abstract], s("abstract"))
  abstr([Abstract (English)], s("abstract_en"), english: true)
  context if query(heading.where(outlined: true)).len() > 0 {
    fresh()
    front-title([Table of Contents], listed: false)
    outline(title: none, target: heading.where(outlined: true), indent: 1.5em)
  }
  context for (kind, title) in ((table, [List of Tables]), (image, [List of Figures])) {
    if query(figure.where(kind: kind, outlined: true)).any(f => f.caption != none) {
      fresh()
      front-title(title)
      outline(title: none, target: figure.where(kind: kind, outlined: true), indent: 0pt)
    }
  }
  front([List of Accompanying Material], s("accompanying_material"))
  if named {
    front([Research Thesis: Declaration of Authorship], s("declaration"))
    if has(s("acknowledgements")) or m("editorial_help") == "confirm" {
      fresh()
      front-title([Acknowledgements])
      if has(s("acknowledgements")) { s("acknowledgements") }
      if m("editorial_help") == "confirm" {
        parbreak()
        [With the oversight of my main supervisor, editorial advice has been sought. No changes of intellectual content were made as a result of this advice.]
      }
    }
  }
  front([Definitions and Abbreviations], s("abbreviations"))
  if has(s("body")) or has(s("appendix")) or has(s("glossary")) or has(s("bibliography")) or has(s("bibliography_extra")) {
    fresh()
    counter(heading).update(0)
    set heading(numbering: "1.1")
    set par(spacing: lead + (lead + 12pt) / 2)
    show heading: set block(sticky: true, above: lead + ((lead + 12pt) / 2), below: lead)
    show heading.where(level: 1): it => {
      fresh()
      block(width: 100%, sticky: true, above: 0pt, below: lead, text(size: 16pt, weight: "bold", it))
    }
    show heading.where(level: 2): set text(size: 14pt, weight: "bold")
    show heading.where(level: 2): set block(above: lead - 2pt + ((lead + 12pt) / 2))
    show heading.where(level: 3): set text(size: 12pt, weight: "bold")
    show heading.where(level: 4): set text(size: 12pt, weight: "bold")
    set page(header: context {
      let h = query(heading.where(level: 1)).filter(x => x.location().page() <= here().page())
      if h.len() > 0 { align(center, text(size: 9pt, h.last().body)) }
    })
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
      {
        counter(heading).update(0)
        set heading(numbering: (..ns) => if ns.pos().len() == 1 { "Appendix " + numbering("A", ns.pos().first()) } else { numbering("A.1", ..ns.pos()) })
        show heading.where(level: 1): set heading(supplement: [Appendix])
        s("appendix")
      }
    }
    if has(s("glossary")) {
      heading(numbering: none, [Glossary])
      s("glossary")
    }
    if has(s("bibliography")) {
      heading(numbering: none, [List of References])
      render-bib(s("bibliography"), size: 12pt, leading: lead, entry-spacing: lead, hanging-indent: .5in)
    }
    if has(s("bibliography_extra")) {
      heading(numbering: none, [Bibliography])
      s("bibliography_extra")
    }
  }
}
