#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let field(k, fallback: "") = {
    let x = meta.at(k, default: fallback)
    if x in (none, "") { fallback } else { x }
  }
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors.map(x => x.name) } else { () }
  let lead = 8pt
  let pitch = 19pt
  let next() = pagebreak(weak: true)
  let odd() = {
    next()
    metadata("unal-blank")
    pagebreak(to: "odd", weak: true)
    metadata("unal-start")
  }
  let blank() = {
    let p = here().page()
    query(metadata.where(value: "unal-blank")).any(x => x.location().page() == p) and not query(metadata.where(value: "unal-start")).any(x => x.location().page() == p)
  }
  let current = state("unal-current", [])
  let head(fmt) = context if not blank() {
    set text(size: 11pt)
    set par(first-line-indent: 0pt, justify: false, leading: 2pt, spacing: 2pt)
    let n = counter(page).display(fmt)
    let h = query(heading.where(level: 1)).filter(x => x.location().page() <= here().page()).last(default: none)
    let label = if h == none { current.get() } else { h.body }
    if calc.odd(here().page()) {
      grid(columns: (1fr, auto), column-gutter: 6pt, align: (left, right), label, n)
    } else {
      grid(columns: (auto, 1fr), column-gutter: 6pt, align: (left, right), n, field("running_title", fallback: meta.title))
    }
    line(length: 100%, stroke: .5pt)
  }
  let centre(c, size: 11pt, weight: "regular", below: 0pt) = block(width: 100%, above: 0pt, below: below, {
    set text(size: size, weight: weight)
    set par(first-line-indent: 0pt, justify: false, leading: 4pt, spacing: 4pt)
    align(center, c)
  })
  let affiliation() = {
    centre([Universidad Nacional de Colombia])
    if field("faculty") != "" { centre(field("faculty")) }
    centre(if field("city") == "" { [Colombia] } else { [#field("city"), Colombia] })
    centre(field("year"))
  }
  set document(title: meta.title, author: authors)
  set text(font: latin-sans, size: 11pt, lang: "es", region: "CO", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, first-line-indent: 0pt, leading: lead, spacing: pitch + lead)
  show link: set text(fill: black)
  set page(paper: "us-letter", margin: (inside: 36mm, outside: 25.4mm, top: 25.4mm, bottom: 25.4mm), numbering: none, header: none, footer: none)
  {
    if has("university-logo") {
      set figure(numbering: none, outlined: false)
      show figure: f => f.body
      show image: set image(width: 42mm, height: 40mm, fit: "contain")
      align(center, slot("university-logo"))
    } else { centre([Universidad Nacional de Colombia], size: 14pt, weight: "bold") }
    v(1fr)
    centre(meta.title, size: 24pt, weight: "bold")
    v(1fr)
    if authors.len() > 0 { centre(authors.join(", "), size: 16pt, weight: "bold") }
    v(2fr)
    affiliation()
    v(1fr)
  }
  odd()
  {
    centre(meta.title, size: 24pt, weight: "bold")
    v(1fr)
    if authors.len() > 0 { centre(authors.join(", "), size: 16pt, weight: "bold") }
    v(1fr)
    centre(if field("degree") == "research" { [Trabajo de investigación presentado como requisito parcial para optar al título de:] } else { [Tesis presentada como requisito parcial para optar al título de:] }, below: 7pt)
    if field("degree_name") != "" { centre(field("degree_name"), weight: "bold") } else { centre(if field("degree") == "doctoral" { [Doctor/a] } else { [Magíster] }, weight: "bold") }
    if named {
      for (label, value) in (([Director/a:], field("supervisor")), ([Codirector/a:], field("cosupervisor"))) {
        if value != "" { v(12pt); centre(label); centre(value) }
      }
    }
    for (label, value) in (([Línea de Investigación:], field("research_line")), ([Grupo de Investigación:], field("research_group"))) {
      if value != "" { v(12pt); centre(label); centre(value) }
    }
    v(1fr)
    affiliation()
  }
  next()
  if named and has("dedication") {
    v(100pt)
    align(right, block(width: 55%, emph(slot("dedication"))))
    next()
  }
  if named and has("declaration") {
    v(100pt)
    text(size: 18pt, weight: "bold")[Declaración de obra original]
    parbreak()
    slot("declaration")
    next()
  }
  set page(numbering: "I", header-ascent: 12pt, header: head("I"))
  let front(c, outlined: true, size: 18pt, above: 100pt) = {
    current.update(c)
    show heading: h => h.body
    v(above)
    block(width: 100%, above: 0pt, below: 10pt, sticky: true, text(size: size, weight: "bold", heading(level: 1, numbering: none, outlined: outlined, c)))
  }
  if named and has("acknowledgements") {
    front([Agradecimientos], outlined: false, size: 20pt)
    slot("acknowledgements")
    odd()
  }
  if has("abstract") {
    front([Resumen])
    centre(meta.title, weight: "bold", below: pitch)
    slot("abstract")
    if meta.keywords != "" { parbreak(); [*Palabras clave:* #meta.keywords] }
    next()
  }
  if has("abstract-en") {
    set text(lang: "en", region: "US")
    front([Abstract])
    if field("title_en") != "" { centre(field("title_en"), weight: "bold", below: pitch) }
    slot("abstract-en")
    if field("keywords_en") != "" { parbreak(); [*Keywords:* #field("keywords_en")] }
    next()
  }
  context if query(heading.where(outlined: true)).len() > 0 {
    front([Contenido], outlined: false, size: 20pt)
    align(right, text(weight: "bold")[Pág.])
    set par(leading: 2pt, spacing: 3pt, justify: false)
    show outline.entry: e => {
      let h = e.element
      let prefix = if h.depth == 1 and h.supplement == [Anexo] and h.numbering != none { [#e.prefix(). Anexo: ] } else { e.prefix() }
      link(h.location(), e.indented(prefix, [#e.body() #box(width: 1fr, e.fill) #e.page()]))
    }
    outline(title: none, depth: 4, indent: auto)
    next()
  }
  context {
    if query(figure.where(kind: image, outlined: true)).len() > 0 {
      front([Lista de figuras], size: 20pt)
      align(right, text(weight: "bold")[Pág.])
      set par(leading: 2pt, spacing: 3pt)
      outline(title: none, target: figure.where(kind: image, outlined: true))
      next()
    }
    if query(figure.where(kind: table, outlined: true)).len() > 0 {
      front([Lista de tablas], size: 20pt)
      align(right, text(weight: "bold")[Pág.])
      set par(leading: 2pt, spacing: 3pt)
      outline(title: none, target: figure.where(kind: table, outlined: true))
      next()
    }
  }
  if has("abbreviations") {
    front([Lista de símbolos y abreviaturas], size: 20pt)
    slot("abbreviations")
    next()
  }
  odd()
  counter(page).update(1)
  set page(numbering: "1", header: head("1"))
  let chap = state("unal-chapter", 0)
  let appendix = state("unal-appendix", false)
  let hnum(h) = context if h.numbering != none { numbering(h.numbering, ..counter(heading).at(h.location())) }
  set heading(numbering: "1.1", supplement: [Capítulo])
  show heading.where(level: 4): set heading(numbering: none)
  show heading.where(level: 5): set heading(numbering: none)
  show heading.where(level: 6): set heading(numbering: none)
  show ref: r => {
    let e = r.element
    if r.form == "normal" and e != none and e.func() == heading and e.numbering == none { link(r.target, e.body) } else { r }
  }
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 1): h => {
    odd()
    current.update(h.body)
    if h.numbering != none {
      chap.update(x => x + 1)
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    v(100pt)
    block(width: 100%, above: 0pt, below: 24pt, sticky: true, text(size: 20pt, weight: "bold")[#if h.numbering != none { [#hnum(h). ] }#if h.supplement == [Anexo] and h.numbering != none { [Anexo: ] }#h.body])
  }
  show heading.where(level: 2): h => block(width: 100%, above: 20pt, below: 10pt, sticky: true, text(size: 16pt, weight: "bold")[#hnum(h) #h.body])
  show heading.where(level: 3): h => block(width: 100%, above: 20pt, below: 10pt, sticky: true, text(size: 14pt, weight: "bold")[#hnum(h) #h.body])
  show heading.where(level: 4): h => block(width: 100%, above: 20pt, below: 10pt, sticky: true, [▪ #h.body])
  let number-chapter(n) = [#if appendix.get() { numbering("A", chap.get()) } else { str(calc.max(1, chap.get())) }-#n]
  set figure(numbering: number-chapter, gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [Figura])
  show figure.where(kind: table): set figure(supplement: [Tabla])
  set figure.caption(separator: [: ], position: top)
  show figure.caption: c => block(width: 100%, above: 0pt, below: 0pt, sticky: true, {
    set par(first-line-indent: 0pt, justify: true, leading: 4pt)
    set text(size: 11pt)
    align(left, c)
  })
  show figure: set block(above: lead, below: lead)
  set table(align: left + top, stroke: .5pt)
  show table.cell: set par(first-line-indent: 0pt, justify: false, leading: 3pt, spacing: 3pt)
  show table.cell: set text(size: 10pt)
  // The original header cells repeat normally. Their first continuation row adds
  // the identification above the grid, without a second/nested table.
  show figure.where(kind: table): f => context {
    let t = f.body.fields().at("children", default: (f.body,)).first()
    let hd = t.fields().at("children", default: ()).first(default: none)
    if f.caption == none or hd == none or hd.func() != table.header { f }
    else {
      let n = t.columns.len()
      let equal = t.columns.all(x => x == auto)
      let available = 612pt - 72pt - 36mm
      let w = if equal { available } else { measure(t, width: available).width }
      set table(stroke: (_, y) => if y == 0 { (top: none, bottom: .5pt, left: none, right: none) } else { .5pt })
      show table.cell: cell => context {
        let header = cell.y == 0
        let cont = header and here().page() > f.location().page()
        let num = numbering(f.numbering, ..f.caption.counter.at(f.location()))
        let cap = block(width: w, above: 0pt, below: 0pt, text(size: 11pt)[*#f.supplement #num:* (Continuación)])
        let gap = if cont { measure(cap, width: w).height + 8pt } else { 0pt }
        block(width: if equal { w * cell.colspan / n } else { auto }, above: 0pt, below: 0pt, {
          if header and cell.x == 0 {
            if cont { place(top + left, pdf.artifact(cap)) }
            place(top + left, dy: gap, line(length: w, stroke: .5pt))
          }
          if cont { v(gap, weak: false) }
          align(if cell.align == auto { left + top } else { cell.align }, cell)
        })
      }
      f
    }
  }
  set math.equation(numbering: n => [(#if appendix.get() { numbering("A", chap.get()) } else { str(calc.max(1, chap.get())) }.#n)], supplement: [Ecuación])
  show footnote.entry: set text(size: 9pt)
  if has("introduction") {
    let intro-content=slot("introduction")
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if intro-titled{for it in intro-nodes{
      if it.func()==heading and it.depth==1{{set heading(numbering:none);it}}else{it}
    }}else{heading(level: 1, numbering: none)[Introducción];intro-content}
    counter(heading).update(0)
  }
  if has("body") { slot("body") }
  if has("conclusions") { {
    let section-content = slot("conclusions")
    let section-nodes = if section-content.has("children") { section-content.children } else { (section-content,) }
    let section-titled = section-nodes.any(it => it.func() == heading and (it.fields().at("level", default: auto) == 1 or (it.fields().at("level", default: auto) == auto and it.fields().at("depth", default: 1) == 1)))
    if not section-titled { heading(level: 1)[Conclusiones y recomendaciones] }; section-content
  } }
  if has("appendix") {
    appendix.update(true)
    chap.update(0)
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: [Anexo])
    let a = slot("appendix")
    let h = a.fields().at("children", default: (a,)).filter(x => x.func() == heading and x.depth == 1)
    if h.len() == 0 { heading(level: 1)[Anexo] }
    a
  }
  if has("bibliography") or has("bib_manual") {
    heading(level: 1, numbering: none)[Bibliografía]
    if has("bibliography") { render-bib(slot("bibliography"), size: 11pt, leading: lead, entry-spacing: lead, hanging-indent: 20pt) } else { slot("bib_manual") }
  }
}
