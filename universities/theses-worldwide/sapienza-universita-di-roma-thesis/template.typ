#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k) = meta.at(k, default: "")
  let sl(k) = slots.at(k, default: [])
  let has(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name).join(", ") } else { "" }
  let doctor = get("degree") == "dottorato"
  let master = get("degree") == "magistrale"
  let pitch = if get("line_spacing") == "single" { 14.4pt } else { 21.6pt }
  let serif = ("Palatino Linotype",) + latin-serif
  let sans = ("Arial",) + latin-sans
  let burgundy = rgb("#822433")
  let programme-label = if doctor { "Corso di dottorato in" } else if master { "Corso di laurea magistrale in" } else { "Corso di laurea in" }
  let degree-label = if doctor { "Tesi di dottorato di ricerca" } else if master { "Tesi di laurea magistrale" } else { "Tesi di laurea" }
  set document(title: meta.title, author: if named { meta.authors.map(a => a.name) } else { () })
  set text(font: serif, size: 12pt, lang: "it", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, leading: pitch - 12pt, spacing: pitch - 12pt, justify: false)
  let field(label, value, weight: "regular", fill: black) = if has(value) {
    block(width: 100%, text(weight: weight, fill: fill)[#label #value])
  }
  {
    set text(font: sans, size: 10pt)
    set par(leading: 4pt, spacing: 4pt, justify: false, first-line-indent: 0pt)
    set page(paper: "a4", margin: (left: 40mm, right: 20mm, top: 20mm, bottom: 20mm), numbering: none)
    if get("outer_cover") == true {
      v(135pt)
      block(width: 100%, text(size: 28pt, fill: burgundy, meta.title))
      v(95pt)
      if named {
        grid(columns: (1fr, 1fr), gutter: 12pt, align: left+top,
          [#if doctor { [Dottorando] } else { [Laureando] } #linebreak() #names],
          [#if doctor { [Tutor] } else { [Relatore] } #linebreak() #get("supervisor")],
        )
      }
      v(1fr)
      text(size: 12pt, fill: burgundy)[Sapienza Università di Roma]
      pagebreak()
    }
    text(size: 12pt, weight: "bold", fill: burgundy)[Sapienza Università di Roma]
    v(3fr)
    block(width: 100%, text(size: 20pt, fill: burgundy, meta.title))
    v(1.55fr)
    block(width: 100%, {
      set text(size: 11pt)
      field("Facoltà di", get("faculty"), weight: "bold", fill: burgundy)
      field("Dipartimento di", get("department"), weight: "bold", fill: burgundy)
      field(programme-label, get("programme"), weight: "bold", fill: burgundy)
      if doctor { field("Ciclo", get("cycle"), weight: "bold") }
      block(text(size: 10pt, degree-label))
    })
    if named {
      v(9pt)
      block(width: 100%, text(weight: "bold", names))
      if not doctor { field("Matricola", get("matricola"), weight: "bold") }
      v(10pt)
      grid(columns: (1fr, 1fr), gutter: 14pt, align: left+top,
        if has(get("supervisor")) { [#if doctor { [Tutor] } else { [Relatore] } #linebreak() #get("supervisor")] },
        if has(get("co_supervisor")) { [#if doctor { [Cotutor] } else { [Correlatore] } #linebreak() #get("co_supervisor")] },
      )
    }
    v(40pt)
    field("A.A.", get("academic_year"))
  }
  pagebreak(weak: true)
  set page(paper: "a4", margin: (x: 20mm, top: 20mm, bottom: 24mm), numbering: "1", number-align: right+bottom, footer-descent: 1em)
  counter(page).update(1)
  let appendix-mode = state("sapienza-appendix", false)
  set heading(numbering: "1.1")
  show heading: set text(font: sans, size: 12pt, weight: "bold")
  show heading.where(level:1): set text(size: 16pt)
  show heading.where(level:2): set text(size: 14pt)
  show heading: set par(justify: false, first-line-indent: 0pt, leading: pitch - 12pt, spacing: pitch - 12pt)
  show heading: set block(sticky: true, above: pitch, below: pitch - 12pt)
  show figure: set block(above: pitch - 12pt, below: pitch - 12pt)
  show figure.where(kind:image): set figure(supplement: [Figura], numbering: n => [#if appendix-mode.get() { numbering("A", calc.max(1, counter(heading).get().at(0, default: 1))) } else { counter(heading).get().at(0, default: 1) }.#n])
  show figure.where(kind:table): set figure(supplement: [Tabella], numbering: n => [#if appendix-mode.get() { numbering("A", calc.max(1, counter(heading).get().at(0, default: 1))) } else { counter(heading).get().at(0, default: 1) }.#n])
  show figure.where(kind:table): set figure.caption(position: top)
  show figure.caption: set text(font: serif, size: 10pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  show figure.caption: set align(center)
  set math.equation(numbering: n => [(#if appendix-mode.get() { numbering("A", calc.max(1, counter(heading).get().at(0, default: 1))) } else { counter(heading).get().at(0, default: 1) }.#n)], supplement: [Equazione], number-align: right)
  show heading.where(level:1): it => {
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    it
  }
  set table(align: left+top)
  show table.cell: set text(size: 10pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(leading: 4pt, spacing: 4pt, first-line-indent: 0pt)
  let section(t, c, listed: false) = {
    pagebreak(weak:true)
    heading(numbering:none, outlined:listed)[#t]
    c
  }
  if has(sl("dedication")) and named { section("Dedica", sl("dedication")) }
  if has(sl("abstract")) { section("Riassunto", sl("abstract")) }
  if has(sl("abstract-en")) { section("Abstract", sl("abstract-en")) }
  if named and has(sl("acknowledgements")) { section("Ringraziamenti", sl("acknowledgements")) }
  context {
    if query(heading.where(outlined:true)).len() > 0 { section("Indice", outline(title:none)) }
  }
  pagebreak(weak:true)
  let prose(c) = {
    set par(first-line-indent: (amount: 5mm, all: true))
    c
  }
  prose(sl("body"))
  if has(sl("appendix")) {
    pagebreak(weak:true)
    appendix-mode.update(true)
    counter(heading).update(0)
    heading(numbering:none)[Appendice]
    set heading(numbering: "A.1", supplement: [Appendice])
    prose(sl("appendix"))
  }
  if has(sl("bibliography")) { section("Bibliografia", render-bib(sl("bibliography"), size:10pt, leading:4pt), listed:true) }
}
