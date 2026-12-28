#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-figures
  let has(c) = c not in (none, "", [], [ ], ())
  let vget(k, d: "") = {
    let v = meta.at(k, default: d)
    if v == none { d } else { v }
  }
  let slot(k) = slots.at(k, default: none)
  let named = not vget("is_blind", d: false)
  let names = if named { vget("authors", d: ()).map(a => a.at("name", default: "")).filter(has) } else { () }
  let award = vget("award", d: "PhD")
  let joint = award == "Joint PhD (La Trobe)"
  let degree = if award == "MPhil" { "Master of Philosophy" } else if award == "DBA" { "Doctor of Business Administration" } else if award == "EdD" { "Doctor of Education" } else if award == "DProf" { "Doctor of Professional Studies" } else { "Doctor of Philosophy" }
  let university = if joint { "Sheffield Hallam University and La Trobe University" } else { "Sheffield Hallam University" }
  let face = (vget("font", d: "Arial"),) + latin-sans
  let size = 12pt
  let lead = if vget("spacing", d: "1.5") == "double" { 15.6pt } else { 8.7pt }
  let pg = lead + 6pt
  set document(title: vget("title"), author: names)
  set text(font: face, size: size, fill: black, lang: "en", region: "GB", top-edge: 1em, bottom-edge: 0pt)
  set page(paper: "a4", margin: (left: 40mm, right: 20mm, top: 20mm, bottom: 20mm), numbering: none)
  set par(leading: lead, spacing: pg, justify: false, first-line-indent: 0pt)
  let next() = pagebreak(weak: true)
  if vget("output", d: "thesis") == "abstract" {
    set par(leading: 1.8pt, spacing: 3pt)
    if has(vget("title")) { align(center, text(size: 14pt, weight: "bold", vget("title"))); parbreak() }
    if names.len() > 0 { align(center, names.join(", ")); parbreak() }
    align(center, [#if joint {[Joint degree of ]}#degree])
    parbreak()
    align(center, university)
    v(12pt)
    if has(slot("abstract")) { heading(numbering: none, outlined: false)[Abstract]; slot("abstract") }
  } else {
    align(center, {
      set par(leading: 6pt, spacing: 6pt)
      v(0.72fr)
      if has(vget("title")) { text(size: 16pt, vget("title")); parbreak() }
      v(0.65fr)
      if names.len() > 0 { names.join(", "); parbreak() }
      v(0.95fr)
      [A thesis submitted in partial fulfilment of the requirements of]
      linebreak()
      university
      linebreak()
      [for the #if joint {[joint ]}degree of #degree]
      parbreak()
      if has(vget("collaborator")) { v(12pt); [Collaborating organisation: #vget("collaborator")] }
      v(1.15fr)
      if has(vget("submission_date")) { vget("submission_date") }
      v(0.35fr)
    })
    if named and not joint and (has(slot("partner-title")) or has(slot("partner-declaration"))) {block(width:100%,above:6pt,below:6pt,[Partner title and declaration are used for the joint PhD with La Trobe only. Select Joint PhD (La Trobe) in the degree settings.])}
    if joint and has(slot("partner-title")) {
      next()
      set par(leading: 6pt, spacing: 6pt)
      slot("partner-title")
    }
    next()
    set page(
      margin: (left: 40mm, right: 20mm, top: 20mm, bottom: 20mm + 24pt),
      numbering: none,
      footer-descent: 0pt,
      footer: context align(center, move(dx: -10mm, dy: 12pt, text(size: 12pt, counter(page).display("1")))),
    )
    let front-title(t, listed: true) = {
      set heading(numbering: none, outlined: listed)
      show heading: h => block(width: 100%, below: pg, sticky: true, text(size: 14pt, weight: "bold", h))
      heading(t)
    }
    let front(t, c, listed: true) = if has(c) {
      next()
      front-title(t, listed: listed)
      c
    }
    if named and (has(slot("declaration")) or has(slot("ethics")) or has(vget("word_count"))) {
      next()
      front-title([Candidate Declaration])
      set text(size: 12pt)
      set par(leading: 2pt, spacing: 4pt)
      if has(slot("declaration")) { slot("declaration"); parbreak() }
      if has(slot("ethics")) {
        set table(stroke: 0.5pt, inset: (x: 4pt, top: 4pt, bottom: 6pt), align: left + top)
        show table.cell: set align(left + top)
        slot("ethics")
        parbreak()
      }
      if has(vget("word_count")) { [5. The word count of the thesis is #vget("word_count").]; parbreak() }
      v(8pt)
      grid(
        columns: (27%, 73%),
        stroke: 0.5pt,
        inset: (x: 6pt, top: 4pt, bottom: 6pt),
        align: left + top,
        [Name], names.join(", "),
        [Date], vget("submission_date"),
        [Award], if joint { "Joint PhD" } else { award },
        [College], vget("college"),
        [Director of Studies], vget("director"),
      )
    }
    if joint and named { front([Partner Declaration], slot("partner-declaration")) }
    if has(slot("abstract")) {
      next()
      front-title([Abstract])
      set par(leading: 1.8pt, spacing: 3pt)
      slot("abstract")
    }
    context if query(heading.where(outlined: true)).len() > 0 {
      next()
      front-title([Table of Contents], listed: false)
      set par(leading: 4pt, spacing: 4pt)
      outline(title: none, target: heading.where(outlined: true))
    }
    if named { front([Acknowledgements], slot("acknowledgements")) }
    context if query(figure.where(kind: image)).len() > 0 {
      next()
      front-title([List of Figures])
      set par(leading: 4pt, spacing: 4pt)
      outline(title: none, target: figure.where(kind: image))
    }
    context if query(figure.where(kind: table)).len() > 0 {
      next()
      front-title([List of Tables])
      set par(leading: 4pt, spacing: 4pt)
      outline(title: none, target: figure.where(kind: table))
    }
    front([Abbreviations], slot("abbreviations"))
    if has(slot("body")) or has(slot("appendix")) or has(slot("bibliography")) {
      show: oni-academic-defaults
      next()
      set heading(numbering: "1.1")
      show heading: set par(first-line-indent: 0pt)
      show heading: set text(weight: "bold")
      show heading: set block(above: pg + 8pt, below: pg, sticky: true)
      show heading.where(level: 1): h => {
        if h.numbering != none { next() }
        block(width: 100%, below: pg, sticky: true, text(size: 14pt, h))
      }
      show heading.where(level: 3): set text(style: "italic")
      show quote.where(block: true): set par(leading: 1.8pt, spacing: 3pt, first-line-indent: 0pt)
      show figure: set par(first-line-indent: 0pt)
      set figure(gap: 6pt)
      show figure.where(kind: table): set figure.caption(position: top)
      show figure.where(kind: image): set figure.caption(position: bottom)
      show figure.caption: set text(size: 12pt)
      show figure.caption: set par(leading: 2pt, spacing: 2pt, first-line-indent: 0pt)
      show table.cell: set text(size: 12pt)
      show table.cell: set par(leading: 3pt, spacing: 3pt, justify: false, first-line-indent: 0pt)
      show footnote.entry: set text(size: 12pt)
      show footnote.entry: set par(leading: 1.8pt, spacing: 2pt)
      if has(slot("body")) { slot("body") }
      if has(slot("bibliography")) {
        next()
        front-title([References])
        render-bib(slot("bibliography"), size: 12pt, leading: 3pt, entry-spacing: 6pt)
      }
      if has(slot("appendix")) {
        next()
        counter(heading).update(0)
        set heading(numbering: "A.1", supplement: [Appendix])
        slot("appendix")
      }
    }
  }
}
