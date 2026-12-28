#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let val(k, fallback: "") = {
    let v = meta.at(k, default: fallback)
    if v in (none, "") { fallback } else { v }
  }
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [], [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors.map(a => a.name) } else { () }
  let degree = val("degree", fallback: "Maestría Académica")
  let professional = degree == "Maestría Profesional"
  let program = val("programme")
  let field = val("degree_name")
  let pitch = if val("spacing", fallback: "1.5") == "2" { 27.6pt } else { 20.7pt }
  let lead = pitch - 12pt
  let next() = pagebreak(weak: true)
  let centered(c) = block(width: 100%, above: 0pt, below: 0pt, {
    set par(justify: false, first-line-indent: 0pt)
    align(center, c)
  })
  let front(c, visible: true) = {
    show heading: h => h.body
    block(width: 100%, above: 0pt, below: lead, sticky: true, {
      set par(first-line-indent: 0pt, justify: false)
      if visible { align(center, strong(heading(level: 1, numbering: none, c))) }
      else {
        show heading: h => []
        heading(level: 1, numbering: none, c)
      }
    })
  }
  let prelim-folio = context {
    let n = here().page() - 1
    if n > 1 { align(center, text(size: 12pt, numbering("i", n))) }
  }
  set document(title: meta.title, author: authors,keywords:meta.keywords_list)
  set text(font: if val("family", fallback: "serif") == "sans" { latin-sans } else { latin-serif }, size: 12pt, lang: "es", region: "CR", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: lead, spacing: lead, first-line-indent: 0pt)
  show link: set text(fill: black)
  let margins = (left: if val("binding_margin", fallback: "3.5") == "4" { 4cm } else { 3.5cm }, right: 2.5cm, top: 3cm, bottom: 3cm)
  set page(paper: "us-letter", margin: margins, header: none, footer: none, numbering: none)
  // Required unnumbered blank leaf before title page in SEP regulation.
  pagebreak()
  {
    set par(justify: false, first-line-indent: 0pt, leading: lead, spacing: lead)
    centered([UNIVERSIDAD DE COSTA RICA#linebreak()SISTEMA DE ESTUDIOS DE POSGRADO])
    v(1fr)
    centered(upper(meta.title))
    v(1fr)
    centered([
      #if professional { [Trabajo final de investigación aplicada sometido a la consideración de la Comisión del Programa de Estudios de Posgrado] } else { [Tesis sometida a la consideración de la Comisión del Programa de Estudios de Posgrado] }
      #if program != "" { [ en #program] } para optar al grado y título de #degree
      #if field != "" { [ en #field] }
    ])
    v(1fr)
    if named { for a in authors { centered(upper(a)) } }
    v(1fr)
    centered([Ciudad Universitaria Rodrigo Facio, Costa Rica])
    centered(val("year"))
  }
  next()
  counter(page).update(2)
  set page(numbering: "i", footer: prelim-folio, footer-descent: 8pt)
  if named and has("dedication") {
    front([DEDICATORIA])
    s("dedication")
    next()
  }
  if named and has("acknowledgements") {
    front([AGRADECIMIENTOS])
    s("acknowledgements")
    next()
  }
  if named and authors.len() > 0 and val("approval_members") != "" {
    front([HOJA DE APROBACIÓN], visible: false)
    centered([
      “#if professional { [Este trabajo final de investigación aplicada fue aceptado] } else { [Esta tesis fue aceptada] }
      por la Comisión del Programa de Estudios de Posgrado
      #if program != "" { [ en #program] } de la Universidad de Costa Rica,
      como requisito parcial para optar al grado y título de #degree
      #if field != "" { [ en #field] }.”
    ])
    v(1fr)
    let sign(name, role) = block(width: 100%, sticky: true, {
      set par(justify: false, first-line-indent: 0pt, leading: 5pt, spacing: 4pt)
      align(center, {
        line(length: 76%, stroke: .5pt)
        linebreak()
        name
        linebreak()
        strong(role)
      })
    })
    for member in val("approval_members").split(";") {
      let pair = member.split("|")
      if pair.first() != "" {
        sign(pair.first(), pair.at(1, default: ""))
        v(1fr)
      }
    }
    for a in authors {
      sign(a, if professional { "Sustentante" } else { val("candidate_role", fallback: "Candidato/a") })
      v(5pt)
    }
    next()
  }
  context if query(heading.where(outlined: true)).any(h => h.body != [TABLA DE CONTENIDO]) {
    front([TABLA DE CONTENIDO])
    set par(justify: false, first-line-indent: 0pt, leading: 5pt, spacing: 6pt)
    outline(title: none, depth: 5, indent: 1em)
    next()
  }
  if has("abstract") {
    front([RESUMEN])
    set par(first-line-indent: 0pt, leading: if val("abstract_spacing", fallback: "same") == "single" { 1.8pt } else { lead })
    s("abstract")
    // SEP specifies only title and summary; keywords omitted unless requested by the local programme via abstract text.
    if val("show_keywords", fallback: "no") == "yes" and meta.keywords != "" { parbreak(); [Palabras clave: #meta.keywords] }
    next()
  }
  if has("abstract-en") {
    front([ABSTRACT])
    set text(lang: "en", region: "US")
    set par(first-line-indent: 0pt, leading: if val("abstract_spacing", fallback: "same") == "single" { 1.8pt } else { lead })
    s("abstract-en")
    if val("show_keywords", fallback: "no") == "yes" and val("keywords_en") != "" { parbreak(); [Keywords: #val("keywords_en")] }
    next()
  }
  if has("list-cuadros") {
    front([LISTA DE CUADROS])
    s("list-cuadros")
    next()
  }
  context {
    if query(figure.where(kind: table, outlined: true)).len() > 0 {
      front([LISTA DE TABLAS])
      set par(first-line-indent: 0pt, justify: false, leading: 5pt, spacing: 6pt)
      outline(title: none, target: figure.where(kind: table, outlined: true))
      next()
    }
    if query(figure.where(kind: image, outlined: true)).len() > 0 {
      front([LISTA DE FIGURAS])
      set par(first-line-indent: 0pt, justify: false, leading: 5pt, spacing: 6pt)
      outline(title: none, target: figure.where(kind: image, outlined: true))
      next()
    }
  }
  if has("list-illustrations") {
    front([LISTA DE ILUSTRACIONES])
    s("list-illustrations")
    next()
  }
  if has("abbreviations") {
    front([LISTA DE ABREVIATURAS])
    set table(align: left + top)
    s("abbreviations")
    next()
  }
  if has("preface") {
    front([PREFACIO])
    s("preface")
    next()
  }
  let main-folio = context {
    let start = query(<ucr-main-start>)
    if start.len() > 0 {
      let n = here().page() - start.first().location().page() + 1
      if n > 0 { align(right, str(n)) }
    }
  }
  set page(numbering: "1", header: main-folio, header-ascent: 5pt, footer: none)
  counter(page).update(1)
  [#metadata(none) <ucr-main-start>]
  counter(heading).update(0)
  set par(justify: true, first-line-indent: (amount: 0.5in, all: true), leading: lead, spacing: lead)
  let hnum(..ns) = {
    let n = ns.pos()
    if n.len() == 1 { [CAPÍTULO #numbering("I", n.first()).] } else { numbering("1.1", ..n) }
  }
  let num(h) = context if h.numbering != none { numbering(h.numbering, ..counter(heading).at(h.location())) }
  set heading(numbering: hnum, supplement: [Sección])
  show heading.where(level: 1): h => {
    next()
    if h.numbering != none {
      counter(figure.where(kind: table)).update(0)
      counter(figure.where(kind: image)).update(0)
      counter(math.equation).update(0)
    }
    block(width: 100%, above: 0pt, below: lead, sticky: true, {
      set par(first-line-indent: 0pt, justify: false, leading: lead)
      align(center, strong[#num(h) #upper(h.body)])
    })
  }
  show heading.where(level: 2): h => block(width: 100%, above: lead, below: lead, sticky: true, {
    set par(first-line-indent: 0pt, justify: false)
    strong[#num(h) #h.body]
  })
  show heading.where(level: 3): h => block(width: 100%, above: lead, below: lead, sticky: true, {
    set par(first-line-indent: 0pt, justify: false)
    strong(emph[#num(h) #h.body])
  })
  show heading.where(level: 4): set text(weight: "bold")
  show heading.where(level: 4): set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 5): set text(weight: "bold", style: "italic")
  show heading.where(level: 5): set block(above: lead, below: lead, sticky: true)
  set figure(numbering: n => [#counter(heading).get().first().#n], gap: 5pt)
  show figure.where(kind: table): set figure(supplement: [Tabla])
  show figure.where(kind: image): set figure(supplement: [Figura])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: c => context block(width: 100%, sticky: true, {
    set par(justify: false, first-line-indent: 0pt, leading: 5pt)
    align(left, [#strong[#c.supplement #c.counter.display(c.numbering).] #c.body])
  })
  show figure: set block(above: lead, below: lead)
  set table(align: left + top)
  show table.cell: set text(size: 11pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  set math.equation(numbering: n => [(#counter(heading).get().first().#n)], supplement: [Ecuación])
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  if has("introduction") { let slot-nodes=if s("introduction").has("children"){s("introduction").children}else{(s("introduction"),)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if not slot-has-title{heading(level: 1)[Introducción]};s("introduction") }
  if has("body") { s("body") }
  if has("conclusions") { {
    let section-content = s("conclusions")
    let section-nodes = if section-content.has("children") { section-content.children } else { (section-content,) }
    let section-titled = section-nodes.any(it => it.func() == heading and (it.fields().at("level", default: auto) == 1 or (it.fields().at("level", default: auto) == auto and it.fields().at("depth", default: 1) == 1)))
    if not section-titled { heading(level: 1)[Conclusiones] }; section-content
  } }
  if has("recommendations") { heading(level: 1)[Recomendaciones]; s("recommendations") }
  if has("bibliography") or has("bib_manual") {
    heading(level: 1, numbering: none)[Bibliografía]
    if has("bibliography") { render-bib(s("bibliography"), size: 12pt, leading: lead, entry-spacing: lead, hanging-indent: 0.5in) }
    else { set par(first-line-indent: 0pt); s("bib_manual") }
  }
  if has("appendix") {
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: [Anexo])
    show heading.where(level: 1): h => {
      next()
      counter(figure.where(kind: table)).update(0)
      counter(figure.where(kind: image)).update(0)
      counter(math.equation).update(0)
      block(width: 100%, above: 0pt, below: lead, sticky: true, {
        set par(first-line-indent: 0pt)
        align(center, strong[Anexo #num(h). #h.body])
      })
    }
    show figure.where(kind: table): set figure(numbering: n => [#numbering("A", counter(heading).get().first()).#n])
    show figure.where(kind: image): set figure(numbering: n => [#numbering("A", counter(heading).get().first()).#n])
    set math.equation(numbering: n => [(#numbering("A", counter(heading).get().first()).#n)])
    let a = s("appendix")
    let tops = a.fields().at("children", default: (a,)).filter(x => x.func() == heading and x.depth == 1)
    if tops.len() == 0 { heading(level: 1)[Material complementario] }
    a
  }
  next()
  set page(header: none, footer: none, numbering: none)
  // Final blank leaf required by the SEP regulation, art. 16(c).
  block(height: 1pt)[]
}
