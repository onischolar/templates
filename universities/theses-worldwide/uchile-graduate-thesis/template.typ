#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let field(k, fallback: "") = {
    let v = meta.at(k, default: fallback)
    if v in (none, "") { fallback } else { v }
  }
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors.map(x => x.name) } else { () }
  let degree = if field("degree") == "doctoral" { "Doctor" } else { "Magíster" }
  let degree-full = degree + if field("degree_name") != "" { " " + field("degree_name") } else { "" }
  let lead = 15.6pt
  let pitch = 27.6pt
  let next() = pagebreak(weak: true)
  let centerline(c, bold: false, size: 12pt, leading: 5pt) = block(width: 100%, above: 0pt, below: 0pt, {
    set text(font: latin-serif, size: size, weight: if bold { "bold" } else { "regular" })
    set par(justify: false, first-line-indent: 0pt, leading: leading, spacing: 4pt)
    align(center, c)
  })
  let front(c, outlined: true) = {
    show heading: h => h.body
    block(width: 100%, above: 0pt, below: pitch, sticky: true, {
      set par(justify: false, first-line-indent: 0pt)
      align(center, strong(heading(level: 1, numbering: none, outlined: outlined, upper(c))))
    })
  }
  let coverhead() = {
    let logo = if has("university-logo") {
      set figure(numbering: none, outlined: false)
      show figure: f => f.body
      show image: set image(width: 23mm, height: 29mm, fit: "contain")
      slot("university-logo")
    } else { [] }
    grid(columns: (if has("university-logo") { 28mm } else { 0pt }, 1fr), align: (left+top, left+top), column-gutter: 5mm,
      logo, {
        set text(font: latin-serif, size: 11pt)
        set par(justify: false, first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
        [UNIVERSIDAD DE CHILE]
        if field("faculty") != "" { parbreak(); upper(field("faculty")) }
        if field("department") != "" { parbreak(); upper(field("department")) }
      })
  }
  set document(title: meta.title, author: authors)
  set text(font: latin-sans, size: 12pt, lang: "es", region: "CL", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, first-line-indent: (amount: 22pt, all: true), leading: lead, spacing: lead)
  show link: set text(fill: black)
  set page(paper: "us-letter", margin: (top: 40mm, left: 40mm, right: 25mm, bottom: 25mm), header: none, footer: none, numbering: none)
  {
    coverhead()
    v(1fr)
    centerline(upper(meta.title), bold: true, size: 13pt, leading: 15pt)
    if field("subtitle") != "" { v(6pt); centerline(field("subtitle")) }
    v(1fr)
    centerline([TESIS PARA OPTAR AL GRADO DE #upper(degree-full)], bold: true)
    v(15pt)
    for a in authors { centerline(upper(a), bold: true) }
    v(2fr)
    if named and field("supervisor") != "" { centerline([PROFESOR GUÍA:]); centerline(upper(field("supervisor"))) }
    if named and field("cosupervisor") != "" { v(8pt); centerline([PROFESOR CO-GUÍA:]); centerline(upper(field("cosupervisor"))) }
    if named and field("committee") != "" {
      v(14pt)
      centerline([MIEMBROS DE LA COMISIÓN:])
      for n in field("committee").split(regex("; *")) { centerline(upper(n)) }
    }
    if field("funding") != "" { v(10pt); centerline(field("funding"), size: 11pt) }
    v(1fr)
    centerline(upper(field("city")))
    centerline(field("year"))
  }
  next()
  let folio(fmt) = context {
    set text(size: 12pt)
    align(right, counter(page).display(fmt))
  }
  set page(numbering: "i", footer: folio("i"), footer-descent: 19pt)
  if has("ai-declaration") or field("ai_declaration") != "" {
    front([Declaración de uso de inteligencia artificial])
    if has("ai-declaration") { slot("ai-declaration") } else { field("ai_declaration") }
    next()
  }
  if named and has("grades") {
    coverhead()
    v(1fr)
    centerline(upper(meta.title), bold: true)
    if field("subtitle") != "" { centerline(field("subtitle")) }
    v(1fr)
    for a in authors { centerline(upper(a)) }
    v(1fr)
    front([Calificaciones])
    if field("supervisor") != "" {
      grid(columns: (1fr, 43mm), align: (left+top, right+top), [Profesor guía: #field("supervisor")], line(length: 40mm))
    }
    slot("grades")
    v(1fr)
    centerline(field("city"))
    centerline(field("year"))
    next()
  }
  if named and has("dedication") { front([Dedicatoria]); slot("dedication"); next() }
  if named and has("acknowledgements") { front([Agradecimientos]); slot("acknowledgements"); next() }
  if field("license") != "" { front([Licencia]); field("license"); next() }
  context if query(heading.where(outlined: true)).len() > 0 {
    front([Tabla de contenido], outlined: false)
    set par(justify: false, first-line-indent: 0pt, leading: 3pt, spacing: 4pt)
    outline(title: none, depth: 5, indent: auto)
    next()
  }
  context {
    if query(figure.where(kind: image, outlined: true)).len() > 0 {
      front([Índice de ilustraciones])
      set par(justify: false, first-line-indent: 0pt, leading: 3pt, spacing: 4pt)
      outline(title: none, target: figure.where(kind: image, outlined: true))
      next()
    }
    if query(figure.where(kind: table, outlined: true)).len() > 0 {
      front([Índice de cuadros])
      set par(justify: false, first-line-indent: 0pt, leading: 3pt, spacing: 4pt)
      outline(title: none, target: figure.where(kind: table, outlined: true))
      next()
    }
  }
  if has("abstract") {
    front([Resumen])
    slot("abstract")
    if meta.keywords != "" { parbreak(); [*Palabras clave:* #meta.keywords] }
    next()
  }
  if has("abstract-en") {
    set text(lang: "en", region: "US")
    front([Abstract])
    slot("abstract-en")
    if field("keywords_en") != "" { parbreak(); [*Keywords:* #field("keywords_en")] }
    next()
  }
  set page(numbering: "1", footer: folio("1"))
  counter(page).update(1)
  counter(heading).update(0)
  let num(h) = context if h.numbering != none { numbering(h.numbering, ..counter(heading).at(h.location())) }
  set heading(numbering: "1.1", supplement: [Capítulo])
  show heading.where(level: 1): h => {
    next()
    v(pitch)
    block(width: 100%, above: 0pt, below: pitch, sticky: true, {
      set par(justify: false, first-line-indent: 0pt)
      align(center, strong[#num(h) #upper(h.body)])
    })
  }
  show heading: set text(size: 12pt)
  show heading.where(level: 2): h => block(width: 100%, above: lead, below: lead, sticky: true, {
    set par(justify: false, first-line-indent: 0pt)
    strong[#num(h) #h.body]
  })
  show heading.where(level: 3): h => block(width: 100%, above: lead, below: lead, sticky: true, {
    set par(justify: false, first-line-indent: 0pt)
    strong[#num(h) #h.body]
  })
  show heading.where(level: 4): set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 5): set block(above: lead, below: lead, sticky: true)
  set figure(numbering: "1", gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [Figura])
  show figure.where(kind: table): set figure(supplement: [Cuadro])
  show figure.where(kind: image): set figure.caption(position: top)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: c => context block(width: 100%, sticky: true, {
    set text(size: 11pt)
    set par(justify: false, first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
    align(left, [#if c.numbering != none { [#c.supplement #c.counter.display(c.numbering). ] }#c.body])
  })
  show image: i => block(stroke: .5pt, i)
  show figure: set block(above: lead, below: lead)
  set table(align: left + top, stroke: .5pt)
  show table.cell: set text(size: 11pt)
  show table.cell: set par(justify: false, first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  set math.equation(numbering: "(1)", supplement: [Ecuación])
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 3pt, spacing: 4pt, first-line-indent: 0pt)
  show quote.where(block: true): set par(leading: 4pt)
  if has("introduction") { let slot-nodes=if slot("introduction").has("children"){slot("introduction").children}else{(slot("introduction"),)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if not slot-has-title{heading(level: 1)[Introducción]};slot("introduction") }
  if has("body") { slot("body") }
  if has("conclusions") { heading(level: 1, numbering: none)[Conclusiones]; slot("conclusions") }
  if has("glossary") { heading(level: 1, numbering: none)[Glosario]; slot("glossary") }
  if has("bibliography") or has("bib_manual") {
    heading(level: 1, numbering: none)[Bibliografía]
    if has("bibliography") { render-bib(slot("bibliography"), size: 12pt, leading: 3pt, entry-spacing: pitch, hanging-indent: 22pt) } else {
      set par(first-line-indent: 0pt, leading: 3pt, spacing: pitch)
      slot("bib_manual")
    }
  }
  if has("appendix") {
    heading(level: 1, numbering: none)[Anexos]
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: [Anexo])
    set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      block(width: 100%, above: lead, below: lead, sticky: true, strong[#h.supplement #num(h). #h.body])
    }
    show figure.where(kind: image): set figure(numbering: n => [#numbering("A", counter(heading).get().first()).#n])
    show figure.where(kind: table): set figure(numbering: n => [#numbering("A", counter(heading).get().first()).#n])
    set math.equation(numbering: n => [(#numbering("A", counter(heading).get().first()).#n)])
    let a = slot("appendix")
    let tops = a.fields().at("children", default: (a,)).filter(x => x.func() == heading and x.depth == 1)
    if tops.len() == 0 { heading(level: 1)[Material complementario] }
    a
  }
}
