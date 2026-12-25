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
  let degree = val("degree", fallback: "Maestro")
  let doctor = degree in ("Doctor", "Doctora")
  let work = if doctor { "Tesis" } else { val("work_type", fallback: "Tesis") }
  let pitch = 20.7pt
  let lead = 8.7pt
  let next() = pagebreak(weak: true)
  let centered(c, size: 14pt, family: ("Arial",)+latin-sans, weight: "regular", style: "normal") = block(width: 100%, above: 0pt, below: 0pt, {
    set text(font: family, size: size, weight: weight, style: style, hyphenate: false)
    set par(justify: false, first-line-indent: 0pt, leading: 7pt, spacing: 7pt)
    align(center, c)
  })
  let front(c, outlined: true) = {
    show heading: h => h.body
    block(width: 100%, above: 0pt, below: pitch, sticky: true, {
      set par(first-line-indent: 0pt, justify: false)
      align(center, strong(heading(level: 1, numbering: none, outlined: outlined, c)))
    })
  }
  set document(title: meta.title, author: authors)
  set text(font: latin-sans, size: 12pt, lang: "es", region: "PE", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, first-line-indent: (amount: 36pt, all: true), leading: lead, spacing: lead)
  show link: set text(fill: black)
  set page(paper: "a4", margin: 1in, header: none, footer: none, numbering: none)
  {
    centered([PONTIFICIA UNIVERSIDAD#linebreak()CATÓLICA DEL PERÚ], size: 20pt, weight: "bold")
    v(22pt)
    centered([Escuela de Posgrado], size: 20pt, weight: "bold")
    if has("university-logo") {
      v(15pt)
      set figure(numbering: none, outlined: false)
      show figure: f => f.body
      show image: set image(width: 55mm, height: 55mm, fit: "contain")
      align(center, slot("university-logo"))
      v(15pt)
    } else { v(1fr) }
    centered(meta.title, size: 16pt)
    v(1fr)
    centered([#work para #if doctor { [optar] } else { [obtener] } el grado académico de #degree #if val("degree_name") != "" { [en #val("degree_name")] } que presenta:])
    if named and authors.len() > 0 {
      v(1fr)
      for a in authors { centered(a, family: ("Georgia",)+latin-serif, weight: "bold", style: "italic") }
    }
    if named and val("supervisor") != "" {
      v(1fr)
      centered([#val("advisor_title", fallback: "Asesor"):])
      v(9pt)
      centered(val("supervisor"), family: ("Georgia",)+latin-serif, weight: "bold", style: "italic")
    }
    if named and val("cosupervisor") != "" {
      v(10pt)
      centered([Coasesor(a):])
      centered(val("cosupervisor"), family: ("Georgia",)+latin-serif, weight: "bold", style: "italic")
    }
    v(1fr)
    centered([#val("city", fallback: "Lima")#if val("year") != "" { [, #val("year")] }], size: 16pt)
  }
  next()
  if named and has("similarity-report") {
    front([Informe de Similitud], outlined: false)
    set text(size: 12pt)
    set par(first-line-indent: 0pt, leading: 5pt, spacing: 8pt)
    set table(align: left + top)
    slot("similarity-report")
    next()
  }
  let folio(fmt) = context align(center, text(size: 11pt, counter(page).display(fmt)))
  set page(numbering: "i", footer: folio("i"), footer-descent: 12pt)
  if named and has("dedication") {
    front([Dedicatoria])
    slot("dedication")
    next()
  }
  if named and has("acknowledgements") { front([Agradecimientos]); slot("acknowledgements"); next() }
  if has("abstract") {
    front([Resumen])
    set par(first-line-indent: 0pt)
    slot("abstract")
    if meta.keywords != "" { parbreak(); [*Palabras clave:* #meta.keywords] }
    next()
  }
  if has("abstract-en") {
    front([Abstract])
    set text(lang: "en", region: "US")
    set par(first-line-indent: 0pt)
    slot("abstract-en")
    if val("keywords_en") != "" { parbreak(); [*Keywords:* #val("keywords_en")] }
    next()
  }
  show outline.entry: set outline.entry(fill: none)
  context if query(heading.where(outlined: true)).len() > 0 {
    front([Índice])
    set par(first-line-indent: 0pt, justify: false, leading: 5pt, spacing: 6pt)
    align(right, [Pág.])
    outline(title: none, depth: 5, indent: 1em)
    next()
  }
  context {
    if query(figure.where(kind: table, outlined: true)).len() > 0 {
      front([Índice de tablas])
      set par(first-line-indent: 0pt, justify: false, leading: 4pt, spacing: 5pt)
      outline(title: none, target: figure.where(kind: table, outlined: true))
      next()
    }
    if query(figure.where(kind: image, outlined: true)).len() > 0 {
      front([Índice de figuras])
      set par(first-line-indent: 0pt, justify: false, leading: 4pt, spacing: 5pt)
      outline(title: none, target: figure.where(kind: image, outlined: true))
      next()
    }
  }
  set page(numbering: "1", footer: folio("1"))
  counter(page).update(1)
  counter(heading).update(0)
  let heading-number(..ns) = {
    let n = ns.pos()
    if n.len() == 1 { [CAPÍTULO #numbering("I", n.first())] } else { numbering("1.1.", ..n) }
  }
  let num(h) = context if h.numbering != none { numbering(h.numbering, ..counter(heading).at(h.location())) }
  set heading(numbering: heading-number, supplement: [Sección])
  show heading.where(level: 1): set heading(supplement: [])
  show heading.where(level: 1): h => {
    next()
    block(width: 100%, above: 0pt, below: pitch, sticky: true, {
      set par(justify: false, first-line-indent: 0pt, leading: lead)
      if h.numbering != none { strong(num(h)); linebreak() }
      strong(upper(h.body))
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
  set figure(numbering: "1", gap: lead)
  show figure.where(kind: table): set figure(supplement: [Tabla])
  show figure.where(kind: image): set figure(supplement: [Figura])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: top)
  show figure.caption: c => context block(width: 100%, sticky: true, {
    set text(size: 12pt)
    set par(justify: false, first-line-indent: 0pt, leading: lead)
    align(left, [
      #if c.numbering != none { strong[#c.supplement #c.counter.display(c.numbering)]; linebreak() }
      #emph(c.body)
    ])
  })
  show figure: set block(above: pitch, below: pitch)
  set table(align: left + top)
  show table.cell: set text(size: 11pt)
  show table.cell: set par(justify: false, first-line-indent: 0pt, leading: 4pt)
  set math.equation(numbering: "(1)", supplement: [Ecuación])
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(justify: false, leading: 3pt, first-line-indent: 0pt)
  if has("introduction") { let intro-content=slot("introduction")
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and it.depth==1)
    if intro-titled{for item in intro-nodes{
      if item.func()==heading and item.depth==1{{set heading(numbering:none);item}}else{item}
    }}else{heading(level:1,numbering:none)[Introducción];intro-content}; counter(heading).update(0) }
  if has("body") { slot("body") }
  if has("conclusions") { heading(level: 1, numbering: none)[Conclusiones]; slot("conclusions") }
  if has("recommendations") { heading(level: 1, numbering: none)[Recomendaciones]; slot("recommendations") }
  if has("bibliography") or has("bib_manual") {
    heading(level: 1, numbering: none)[Referencias bibliográficas]
    if has("bibliography") { render-bib(slot("bibliography"), size: 12pt, leading: lead, entry-spacing: lead, hanging-indent: 36pt) }
    else { set par(first-line-indent: 0pt); slot("bib_manual") }
  }
  if has("appendix") {
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: [Anexo])
    show heading.where(level: 1): set heading(supplement: [Anexo])
    show heading.where(level: 1): h => {
      next()
      counter(figure.where(kind: table)).update(0)
      counter(figure.where(kind: image)).update(0)
      counter(math.equation).update(0)
      block(width: 100%, above: 0pt, below: pitch, sticky: true, strong[Anexo #num(h). #h.body])
    }
    show figure.where(kind: table): set figure(numbering: n => [#numbering("A", counter(heading).get().first())#n])
    show figure.where(kind: image): set figure(numbering: n => [#numbering("A", counter(heading).get().first())#n])
    set math.equation(numbering: n => [(#numbering("A", counter(heading).get().first())#n)])
    let a = slot("appendix")
    let tops = a.fields().at("children", default: (a,)).filter(x => x.func() == heading and x.depth == 1)
    if tops.len() == 0 { heading(level: 1)[Material complementario] }
    a
  }
}
