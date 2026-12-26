#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let val(k, fallback: "") = {
    let v = meta.at(k, default: fallback)
    if v in (none, "") { fallback } else { v }
  }
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors.map(a => a.name) } else { () }
  let degree = if val("degree") == "doctoral" { "Doctor" } else { "Magíster" }
  let degree-title = degree + if val("degree_name") != "" { " " + val("degree_name") } else { "" }
  let lead = 8.7pt
  let pitch = 20.7pt
  let next() = pagebreak(weak: true)
  let centered(c, leading: 5pt) = block(width: 100%, above: 0pt, below: 0pt, {
    set par(justify: false, first-line-indent: 0pt, leading: leading, spacing: 4pt)
    align(center, c)
  })
  let top-unit() = {
    let logo = if has("university-logo") {
      set figure(numbering: none, outlined: false)
      show figure: f => f.body
      show image: set image(width: 24mm, height: 24mm, fit: "contain")
      slot("university-logo")
    } else { [] }
    grid(columns: (if has("university-logo") { 26mm } else { 0pt }, 1fr), column-gutter: 3mm,
      align: (left+top, left+top), logo, {
        set par(justify: false, first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
        [PONTIFICIA UNIVERSIDAD CATÓLICA DE CHILE]
        if val("faculty") != "" { parbreak(); upper(val("faculty")) }
        if val("unit") != "" { parbreak(); upper(val("unit")) }
      })
  }
  let front(c, outlined: true) = {
    show heading: h => h.body
    block(width: 100%, above: 0pt, below: pitch, sticky: true, {
      set par(justify: false, first-line-indent: 0pt)
      align(center, heading(level: 1, numbering: none, outlined: outlined, upper(c)))
    })
  }
  let names() = {
    set par(justify: false, first-line-indent: 0pt, leading: 5pt)
    if named and authors.len() > 0 {
      centered([POR])
      v(10pt)
      for a in authors { centered(upper(a)) }
    }
  }
  let dateplace() = {
    if val("month") != "" and val("year") != "" { centered([#val("month"), #val("year")]) }
    else { centered(val("year")) }
    centered(val("city"))
  }
  let titleblock() = {
    set text(hyphenate: false)
    centered(upper(meta.title), leading: 15.6pt)
    if val("subtitle") != "" { v(9pt); centered(val("subtitle"), leading: 15.6pt) }
  }
  let copy = [© #if val("year") != "" { [#val("year"), ] }#authors.join(", ")]
  set document(title: meta.title, author: authors)
  set text(font: latin-serif, size: 12pt, lang: "es", region: "CL", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, first-line-indent: (amount: 0pt, all: true), leading: lead, spacing: lead)
  show link: set text(fill: black)
  set page(paper: "us-letter", margin: (top: 40mm, left: 40mm, right: 25mm, bottom: 25mm), header: none, footer: none, numbering: none)
  {
    top-unit()
    v(1fr)
    titleblock()
    v(1fr)
    names()
    v(20pt)
    let receiving = val("unit", fallback: val("faculty"))
    set par(justify: false, leading: lead, first-line-indent: 0pt)
    align(center, block(width: 85%, [Tesis presentada #if receiving != "" { [a la #receiving de la] } else { [a la] } Pontificia Universidad Católica de Chile, para optar al grado académico de #degree-title]))
    v(1fr)
    if named and val("supervisor") != "" { centered([Profesor Guía: #val("supervisor")]) }
    if named and val("cosupervisor") != "" and not has("grades") { centered([Profesor Co-Guía: #val("cosupervisor")]) }
    if named and val("committee") != "" and not has("grades") {
      centered([Comisión informante:])
      for n in val("committee").split(regex("; *")) { centered(n) }
    }
    v(1fr)
    dateplace()
    if named and authors.len() > 0 { centered(copy) }
  }
  next()
  let folio(fmt) = context align(center, move(dx: -7.5mm, counter(page).display(fmt)))
  set page(numbering: "i", footer: folio("i"), footer-descent: 12pt)
  if named and authors.len() > 0 {
    set par(first-line-indent: 0pt, leading: lead, spacing: lead)
    copy
    parbreak()
    if val("copyright_policy") == "academic" {
      [Se autoriza la reproducción total o parcial, con fines académicos, por cualquier medio o procedimiento, incluyendo la cita bibliográfica del documento.]
    } else if val("copyright_policy") == "restricted" {
      [Ninguna parte de esta tesis puede reproducirse o transmitirse sin permiso escrito del autor, por ningún medio ni procedimiento.]
    } else {
      centered([AUTORIZACIÓN PARA LA REPRODUCCIÓN DE LA TESIS])
      centered([(Seleccione una opción)])
      v(pitch)
      [□ a) Ninguna parte de esta tesis puede reproducirse o transmitirse sin permiso escrito del autor, por ningún medio ni procedimiento.]
      parbreak()
      [□ b) Se autoriza la reproducción total o parcial, con fines académicos, por cualquier medio o procedimiento, incluyendo la cita bibliográfica del documento.]
    }
    v(35pt)
    grid(columns: (1fr, 1fr), align: (left+top, left+top), column-gutter: 20pt,
      [Fecha: #val("authorization_date")], [#line(length: 95%) \ Firma],
      [], [Dirección: #val("address")],
      [], [E-mail / teléfono: #val("contact")])
    next()
  }
  if named and has("grades") {
    top-unit()
    v(1fr)
    titleblock()
    v(1fr)
    names()
    v(1fr)
    front([Calificaciones])
    for n in (val("supervisor"), val("cosupervisor"), ..val("committee").split(regex("; *"))) {
      if n != "" {
        grid(columns: (1fr, 40mm), align: (left+top, right+top), n, line(length: 35mm))
        v(5pt)
      }
    }
    slot("grades")
    v(1fr)
    dateplace()
    next()
  }
  if named and has("dedication") {
    show heading: h => []
    heading(level: 1, numbering: none)[Dedicatoria]
    v(1fr)
    align(right, block(width: 70%, {
      set par(justify: false, first-line-indent: 0pt)
      slot("dedication")
    }))
    next()
  }
  if named and has("acknowledgements") { front([Agradecimientos]); slot("acknowledgements"); next() }
  context if query(heading.where(outlined: true)).len() > 0 {
    front([Tabla de contenido], outlined: false)
    set par(justify: false, first-line-indent: 0pt, leading: 4pt, spacing: 5pt)
    align(right, [Página])
    outline(title: none, depth: 5, indent: auto)
    next()
  }
  context {
    if query(figure.where(kind: table, outlined: true)).len() > 0 {
      front([Índice de tablas])
      set par(justify: false, first-line-indent: 0pt, leading: 4pt, spacing: 6pt)
      outline(title: none, target: figure.where(kind: table, outlined: true))
      next()
    }
    if query(figure.where(kind: image, outlined: true)).len() > 0 {
      front([Índice de figuras])
      set par(justify: false, first-line-indent: 0pt, leading: 4pt, spacing: 6pt)
      outline(title: none, target: figure.where(kind: image, outlined: true))
      next()
    }
  }
  if has("abstract") {
    front([Resumen])
    if named { centered(authors.join(", ")); v(8pt) }
    slot("abstract")
    if meta.keywords != "" { parbreak(); [*Palabras clave:* #meta.keywords] }
    next()
  }
  if has("abstract-en") {
    set text(lang: "en", region: "US")
    front([Abstract])
    if named { centered(authors.join(", ")); v(8pt) }
    slot("abstract-en")
    if val("keywords_en") != "" { parbreak(); [*Keywords:* #val("keywords_en")] }
    next()
  }
  set page(numbering: "1", footer: folio("1"))
  counter(page).update(1)
  counter(heading).update(0)
  let heading-number(..ns) = {
    let n = ns.pos()
    if n.len() == 1 { numbering("I.", n.first()) } else { numbering("1.1.", ..n) }
  }
  let num(h) = context if h.numbering != none { numbering(h.numbering, ..counter(heading).at(h.location())) }
  set heading(numbering: heading-number, supplement: [Capítulo])
  show heading.where(level: 1): h => {
    next()
    if h.numbering != none {
      counter(figure.where(kind: table)).update(0)
      counter(figure.where(kind: image)).update(0)
      counter(math.equation).update(0)
    }
    block(width: 100%, above: 0pt, below: pitch, sticky: true, {
      set par(justify: false, first-line-indent: 0pt, leading: 5pt)
      strong[#num(h) #upper(h.body)]
    })
  }
  show heading.where(level: 2): h => block(width: 100%, above: lead, below: pitch, sticky: true, {
    set par(justify: false, first-line-indent: 0pt)
    strong[#num(h) #h.body]
  })
  show heading.where(level: 3): h => block(width: 100%, above: lead, below: pitch, sticky: true, {
    set par(justify: false, first-line-indent: 0pt)
    strong[#num(h) #h.body]
  })
  show heading.where(level: 4): set block(above: lead, below: pitch, sticky: true)
  show heading.where(level: 4): set text(size: 12pt, weight: "bold")
  show heading.where(level: 5): set block(above: lead, below: pitch, sticky: true)
  show heading.where(level: 5): set text(size: 12pt, weight: "bold")
  set figure(gap: pitch, numbering: "1")
  show figure.where(kind: table): set figure(supplement: [Tabla], numbering: n => [#counter(heading).get().first().#n])
  show figure.where(kind: image): set figure(supplement: [Figura], numbering: n => [#counter(heading).get().first()-#n])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: c => context block(width: 100%, sticky: true, {
    set text(size: 11pt)
    set par(justify: false, first-line-indent: 0pt, leading: 4pt)
    align(center, [#if c.numbering != none { [#c.supplement #c.counter.display(c.numbering): ] }#c.body])
  })
  show figure: set block(above: pitch, below: pitch)
  set table(align: left + top)
  show table.cell: set text(size: 11pt)
  show table.cell: set par(justify: false, first-line-indent: 0pt, leading: 4pt)
  set math.equation(numbering: n => [(#counter(heading).get().first().#n)], supplement: [Ecuación])
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 3pt, first-line-indent: 0pt)
  show quote.where(block: true): set par(leading: 3pt)
  set par(first-line-indent: (amount: 18pt, all: true))
  show heading:set par(first-line-indent:0pt)
  if has("introduction") { let slot-nodes=if slot("introduction").has("children"){slot("introduction").children}else{(slot("introduction"),)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if not slot-has-title{heading(level: 1)[Introducción]};slot("introduction") }
  if has("body") { slot("body") }
  if has("conclusions") { {
    let section-content = slot("conclusions")
    let section-nodes = if section-content.has("children") { section-content.children } else { (section-content,) }
    let section-titled = section-nodes.any(it => it.func() == heading and (it.fields().at("level", default: auto) == 1 or (it.fields().at("level", default: auto) == auto and it.fields().at("depth", default: 1) == 1)))
    if not section-titled { heading(level: 1)[Conclusiones] }; section-content
  } }
  if has("glossary") { heading(level: 1, numbering: none)[Glosario]; slot("glossary") }
  if has("bibliography") or has("bib_manual") {
    heading(level: 1, numbering: none)[Bibliografía]
    if has("bibliography") { render-bib(slot("bibliography"), size: 12pt, leading: lead, entry-spacing: lead, hanging-indent: 24pt) } else {
      set par(first-line-indent: 0pt, leading: lead, spacing: lead)
      slot("bib_manual")
    }
  }
  if has("appendix") {
    heading(level: 1, numbering: none)[Anexos]
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: [Anexo])
    show heading.where(level: 1): h => {
      counter(figure.where(kind: table)).update(0)
      counter(figure.where(kind: image)).update(0)
      counter(math.equation).update(0)
      block(width: 100%, above: pitch, below: pitch, sticky: true, strong[Anexo #num(h). #h.body])
    }
    show figure.where(kind: table): set figure(numbering: n => [#numbering("A", counter(heading).get().first()).#n])
    show figure.where(kind: image): set figure(numbering: n => [#numbering("A", counter(heading).get().first())-#n])
    set math.equation(numbering: n => [(#numbering("A", counter(heading).get().first()).#n)])
    let a = slot("appendix")
    let tops = a.fields().at("children", default: (a,)).filter(x => x.func() == heading and x.depth == 1)
    if tops.len() == 0 { heading(level: 1)[Material complementario] }
    a
  }
}
