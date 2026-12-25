#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let field(k, fallback: "") = {
    let v = meta.at(k, default: fallback)
    if v in (none, "") { fallback } else { v }
  }
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors.map(x => x.name) } else { () }
  let blue = rgb("365f91")
  let blue2 = rgb("4f81bd")
  let lead = 4.7pt
  let pitch = 15.7pt
  let next() = pagebreak(weak: true)
  let coverline(c, size: 14pt) = block(width: 100%, above: 0pt, below: 0pt, align(center, text(font: ("Cambria",) + latin-serif, size: size, weight: "bold", c)))
  let front(c, outlined: false) = {
    show heading: h => h.body
    block(width: 100%, above: 0pt, below: 18pt, sticky: true, align(center, text(font: ("Cambria",) + latin-serif, size: 14pt, weight: "bold", fill: blue, heading(level: 1, numbering: none, outlined: outlined, upper(c)))))
  }
  let logo(k, w, h) = {
    if has(k) {
      set figure(numbering: none, outlined: false)
      show figure: f => f.body
      show image: set image(width: w, height: h, fit: "contain")
      align(center, slot(k))
    }
  }
  set document(title: meta.title, author: authors)
  set text(font: ("Calibri",) + latin-sans, size: 11pt, lang: "es", region: "CO", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, justify: true, leading: lead, spacing: 10pt)
  show link: set text(fill: black)
  set page(paper: "us-letter", margin: (x: 30mm, y: 25mm), header: none, footer: none, numbering: none)
  {
    v(54pt)
    coverline([TESIS DE MAESTRÍA])
    v(38pt)
    coverline(meta.title)
    v(1fr)
    for a in authors { coverline(a) }
    v(1fr)
    if named and field("supervisor") != "" { coverline([Asesor: #field("supervisor")], size: 13pt) }
    if named and field("cosupervisor") != "" { v(10pt); coverline([Coasesor: #field("cosupervisor")], size: 13pt) }
    v(1fr)
    logo("cover-logo", 75mm, 26mm)
    v(22pt)
    set par(justify: false, leading: 6pt, spacing: 6pt)
    for s in ([UNIVERSIDAD DE LOS ANDES], [FACULTAD DE INGENIERÍA], [DEPARTAMENTO DE INGENIERÍA CIVIL Y AMBIENTAL], [MAESTRÍA EN INGENIERÍA CIVIL], [BOGOTÁ D.C.], field("year")) {
      coverline(s, size: 12pt)
      v(5pt)
    }
  }
  next()
  if named and has("acknowledgements") {
    v(85pt)
    front([Agradecimientos])
    slot("acknowledgements")
    next()
  }
  if named and has("dedication") {
    v(85pt)
    front([Dedicatoria])
    slot("dedication")
    next()
  }
  let header() = context {
    set text(font: ("Cambria",) + latin-serif, size: 9pt)
    set par(justify: false, leading: 1.5pt, spacing: 0pt)
    let title = field("running_title", fallback: meta.title)
    let words = title.split(" ")
    let clipped = false
    while words.len() > 1 and measure(words.join(" ") + if clipped { "…" } else { "" }).width > 500pt {
      let _ = words.pop()
      clipped = true
    }
    let title = words.join(" ") + if clipped { "…" } else { "" }
    align(right, field("thesis_code"))
    grid(columns: (if has("cover-logo") { 88pt } else { 0pt }, 1fr, if has("ciacua-logo") { 42pt } else { 0pt }),
      column-gutter: 4pt, align: (center+horizon, left+top, center+horizon),
      logo("cover-logo", 88pt, 31pt),
      [Universidad de los Andes \ Departamento de Ingeniería Civil y Ambiental \ Centro de Investigaciones en Acueductos y Alcantarillados – CIACUA \ #emph(title)],
      logo("ciacua-logo", 42pt, 34pt))
    v(4pt)
    line(length: 100%, stroke: .5pt)
  }
  let foot(fmt) = context {
    set text(font: ("Calibri",) + latin-sans, size: 11pt)
    set par(justify: false, leading: 2pt, spacing: 0pt)
    line(length: 100%, stroke: .5pt)
    grid(columns: (1fr, auto, 1fr), align: (left+top, center+top, right+top), column-gutter: 6pt,
      if named { field("running_author", fallback: if authors.len() > 0 { authors.first() + if authors.len() > 1 { " y otros" } else { "" } } else { "" }) } else { [] }, [Tesis II], counter(page).display(fmt))
  }
  set page(margin: (x: 30mm, top: 122pt, bottom: 25mm), numbering: "i", header-ascent: 11pt, footer-descent: 10pt, header: header(), footer: foot("i"))
  counter(page).update(1)
  context if query(heading.where(outlined: true)).len() > 0 {
    front([Tabla de contenido])
    set par(justify: false, leading: lead, spacing: 7pt)
    outline(title: none, depth: 3, indent: auto)
    next()
  }
  context {
    if query(figure.where(kind: image, outlined: true)).len() > 0 {
      front([Índice de figuras])
      set par(justify: false, leading: lead, spacing: 4pt)
      outline(title: none, target: figure.where(kind: image, outlined: true))
      next()
    }
    if has("graph-index") { front([Índice de gráficas]); slot("graph-index"); next() }
    if query(figure.where(kind: table, outlined: true)).len() > 0 {
      front([Índice de tablas])
      set par(justify: false, leading: lead, spacing: 4pt)
      outline(title: none, target: figure.where(kind: table, outlined: true))
      next()
    }
    let eqs = query(math.equation.where(block: true)).filter(e => e.numbering != none)
    if eqs.len() > 0 {
      front([Índice de ecuaciones])
      set par(justify: false, leading: lead, spacing: 4pt)
      for e in eqs {
        let loc = e.location()
        let values = counter(math.equation).at(loc)
        let num = if e.numbering != "1" { [#counter(heading).at(loc).first().#values.first()] } else { numbering(e.numbering, ..values) }
        block(width: 100%, link(loc, [Ecuación #num #box(width: 1fr, repeat[.]) #counter(page).at(loc).first()]))
      }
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
  set page(numbering: "1", footer: foot("1"))
  counter(page).update(1)
  counter(heading).update(0)
  let num(h) = context if h.numbering != none { numbering(h.numbering, ..counter(heading).at(h.location())) }
  set heading(numbering: "1.1", supplement: [Sección])
  show heading.where(level: 1): h => {
    next()
    block(width: 100%, above: 12pt, below: 18pt, sticky: true, {
      set text(font: ("Cambria",) + latin-serif, size: 14pt, weight: "bold", fill: blue)
      set par(justify: false, leading: 4pt)
      [#num(h) #upper(h.body)]
    })
  }
  show heading.where(level: 2): h => block(width: 100%, above: 15pt, below: 6pt, sticky: true, {
    set text(font: ("Cambria",) + latin-serif, size: 13pt, weight: "bold", fill: blue2)
    set par(justify: false, leading: 4pt)
    [#num(h) #h.body]
  })
  show heading.where(level: 3): h => block(width: 100%, above: 12pt, below: 6pt, sticky: true, {
    set text(font: ("Cambria",) + latin-serif, size: 11pt, weight: "bold", fill: blue2)
    set par(justify: false, leading: 4pt)
    [#num(h) #h.body]
  })
  show heading.where(level: 4): set text(font: ("Cambria",) + latin-serif, size: 11pt, weight: "bold", fill: blue2)
  show heading.where(level: 4): set block(above: 8pt, below: 6pt, sticky: true)
  show heading.where(level: 5): set text(font: ("Cambria",) + latin-serif, size: 11pt, weight: "bold")
  show heading.where(level: 5): set block(above: 8pt, below: 6pt, sticky: true)
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [Figura])
  show figure.where(kind: table): set figure(supplement: [Tabla])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: c => context block(width: 100%, sticky: true, {
    set text(size: 10pt)
    set par(justify: false, leading: 3pt)
    align(center, [#if c.numbering != none { [#c.supplement #c.counter.display(c.numbering). ] }#c.body])
  })
  show figure: set block(above: 10pt, below: 10pt)
  set table(align: left + top)
  show table.cell: set text(size: 10pt)
  show table.cell: set par(justify: false, first-line-indent: 0pt, leading: 3pt)
  set math.equation(numbering: "1", supplement: [Ecuación])
  show footnote.entry: set text(size: 9pt)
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
  if has("bibliography") or has("bib_manual") {
    heading(level: 1)[Referencias]
    if has("bibliography") { render-bib(slot("bibliography"), size: 11pt, leading: lead, entry-spacing: 10pt, hanging-indent: 19pt) } else { slot("bib_manual") }
  }
  if has("appendix") {
    heading(level: 1)[Anexos]
    counter(heading).update(0)
    set heading(numbering: (..ns) => [Anexo #numbering("1.1", ..ns.pos())], supplement: none)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      block(width: 100%, above: 12pt, below: 18pt, sticky: true, text(font: ("Cambria",) + latin-serif, size: 14pt, weight: "bold", fill: blue, [#num(h). #h.body]))
    }
    show figure.where(kind: image): set figure(numbering: n => [#counter(heading).get().first().#n])
    show figure.where(kind: table): set figure(numbering: n => [#counter(heading).get().first().#n])
    set math.equation(numbering: n => [#counter(heading).get().first().#n])
    let a = slot("appendix")
    let tops = a.fields().at("children", default: (a,)).filter(x => x.func() == heading and x.depth == 1)
    if tops.len() == 0 { heading(level: 1)[Material complementario] }
    a
  }
}
