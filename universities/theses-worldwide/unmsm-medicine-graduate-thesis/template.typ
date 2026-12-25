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
  let master = val("degree") != "doctoral"
  let named = not meta.is_blind
  let authors = if named { meta.authors.map(a => a.name) } else { () }
  let family = if master { latin-sans } else { latin-serif }
  let degree = if master { "Magíster" } else { "Doctor" }
  let field = val("degree_name", fallback: if master { "Docencia e Investigación en Salud" } else { "Medicina" })
  let pitch = 20.7pt
  let lead = 8.7pt
  let next() = pagebreak(weak: true)
  let centerline(c, size: 14pt, bold: false, leading: 5pt) = block(width: 100%, above: 0pt, below: 0pt, {
    set text(size: size, weight: if bold { "bold" } else { "regular" }, hyphenate: false)
    set par(justify: false, first-line-indent: 0pt, leading: leading, spacing: leading)
    align(center, c)
  })
  set document(title: meta.title, author: authors)
  set text(font: latin-serif, size: 12pt, lang: "es", region: "PE", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, first-line-indent: 0pt, leading: lead, spacing: lead)
  show link: set text(fill: black)
  set page(paper: "a4", margin: (top: 25mm, right: 25mm, bottom: 25mm, left: 30mm), header: none, footer: none, numbering: none)
  {
    if has("university-logo") {
      set figure(numbering: none, outlined: false)
      show figure: f => f.body
      show image: set image(width: 20mm, height: 22mm, fit: "contain")
      align(center, slot("university-logo"))
    }
    v(1fr)
    centerline([Universidad Nacional Mayor de San Marcos], size: 18pt, bold: true)
    v(3pt)
    centerline([Universidad del Perú. Decana de América], size: 13pt, bold: true)
    v(12pt)
    centerline([Dirección General de Estudios de Posgrado])
    v(3pt)
    centerline([Facultad de Medicina], size: 16pt)
    v(2pt)
    centerline([Unidad de Posgrado], size: 15pt)
    v(1fr)
    centerline(meta.title, size: 18pt, bold: true, leading: 10pt)
    v(1fr)
    centerline([TESIS], size: 16pt, bold: true)
    v(12pt)
    centerline([Para optar el Grado Académico de #degree en #field], size: 16pt)
    if named and authors.len() > 0 {
      v(1fr)
      centerline([AUTOR], size: 16pt, bold: true)
      v(8pt)
      centerline(authors.join(", "), size: 16pt)
    }
    if named and val("supervisor") != "" {
      v(1fr)
      centerline(val("advisor_label", fallback: "ASESOR"), size: 16pt, bold: true)
      v(8pt)
      centerline(val("supervisor"), size: 15pt)
    }
    v(1fr)
    centerline(val("city", fallback: "Lima, Perú"))
    v(8pt)
    centerline(val("year"))
    v(10pt)
  }
  next()
  set text(font: family, size: 12pt)
  let indent = if master { 36pt } else { 0pt }
  set par(first-line-indent: (amount: indent, all: true), leading: lead, spacing: 16pt, justify: true)
  set page(margin: (top: 25mm, right: 25mm, bottom: 29mm, left: 40mm))
  if named and has("approval") {
    slot("approval")
    next()
  }
  let roman = context align(right, text(font: latin-sans, size: 11pt, counter(page).display("I")))
  set page(numbering: if master { "I" } else { none }, footer: if master { roman } else { none }, footer-descent: 12pt)
  let front(c, centered: true) = block(width: 100%, above: 0pt, below: pitch, sticky: true, {
    set par(first-line-indent: 0pt, justify: false)
    align(if centered { center } else { left }, strong(upper(c)))
  })
  if named and has("dedication") {
    if master { v(1fr) }
    front([Dedicatoria], centered: master)
    slot("dedication")
    if master { v(1fr); next() }
  }
  if named and has("acknowledgements") {
    if master { v(1fr) }
    front([Agradecimientos], centered: master)
    slot("acknowledgements")
    if master { v(1fr) }
    next()
  } else if named and has("dedication") and not master { next() }
  context if query(heading.where(outlined: true)).len() > 0 {
    front(if master { [Índice] } else { [Índice general] })
    set par(justify: false, first-line-indent: 0pt, leading: 3pt, spacing: 7pt)
    if not master { align(right, [Pág.]) }
    outline(title: none, depth: 5, indent: 1em)
    next()
  }
  context {
    if query(figure.where(kind: table, outlined: true)).len() > 0 {
      front(if master { [Índice de tablas] } else { [Lista de cuadros y figuras] }, centered: master)
      set par(justify: false, first-line-indent: 0pt, leading: 4pt, spacing: 6pt)
      outline(title: none, target: figure.where(kind: table, outlined: true))
      if master { next() }
    }
    if query(figure.where(kind: image, outlined: true)).len() > 0 {
      front(if master { [Índice de figuras] } else { [Lista de figuras] }, centered: master)
      set par(justify: false, first-line-indent: 0pt, leading: 4pt, spacing: 6pt)
      outline(title: none, target: figure.where(kind: image, outlined: true))
      next()
    } else if query(figure.where(kind: table, outlined: true)).len() > 0 and not master { next() }
  }
  if has("abstract") {
    front([Resumen], centered: master)
    set par(first-line-indent: 0pt)
    slot("abstract")
    if meta.keywords != "" { parbreak(); [*Palabras clave:* #meta.keywords] }
    next()
  }
  if has("abstract-en") {
    set text(lang: "en", region: "US")
    front(if master { [Summary] } else { [Abstract] }, centered: master)
    set par(first-line-indent: 0pt)
    slot("abstract-en")
    if val("keywords_en") != "" { parbreak(); [*Keywords:* #val("keywords_en")] }
    next()
  }
  let arabic = context align(right, text(font: latin-sans, size: 11pt, counter(page).display("1")))
  set page(numbering: "1", header: if master { none } else { arabic }, header-ascent: 11pt, footer: if master { arabic } else { none }, footer-descent: 12pt)
  if not master { counter(page).update(1) }
  counter(heading).update(0)
  let heading-number(..ns) = {
    let n = ns.pos()
    if n.len() == 1 {
      if master { [CAPÍTULO #n.first():] } else { [CAPÍTULO #n.first().] }
    } else if master { numbering("1.1.", ..n) } else { numbering("1.1", ..n) }
  }
  let num(h) = context if h.numbering != none { numbering(h.numbering, ..counter(heading).at(h.location())) }
  set heading(numbering: heading-number, supplement: [Sección])
  show heading.where(level: 1): set heading(supplement: [])
  show heading.where(level: 1): h => {
    next()
    if master { v(190pt) }
    block(width: 100%, above: 0pt, below: pitch, sticky: true, {
      set text(size: if master { 14pt } else { 12pt })
      set par(justify: false, first-line-indent: 0pt, leading: 5pt)
      strong[#num(h) #upper(h.body)]
    })
  }
  show heading.where(level: 2): h => block(width: 100%, above: lead, below: pitch, sticky: true, {
    set text(size: if master { 13pt } else { 12pt })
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
  set figure(gap: lead, numbering: "1")
  show figure.where(kind: table): set figure(supplement: if master { [Tabla] } else { [Cuadro] })
  show figure.where(kind: image): set figure(supplement: [Figura])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: if master { bottom } else { top })
  show figure.caption: c => context block(width: 100%, sticky: true, {
    set text(size: 11pt)
    set par(justify: false, first-line-indent: 0pt, leading: 4pt)
    let label = if c.numbering != none { strong[#c.supplement #if not master { [N°] }#c.counter.display(c.numbering). ] } else { [] }
    align(left, [#label #if master and c.supplement == [Tabla] { emph(c.body) } else { c.body }])
  })
  show figure: set block(above: pitch, below: pitch)
  set table(align: left + top)
  show table.cell: set text(size: 11pt)
  show table.cell: set par(justify: false, first-line-indent: 0pt, leading: 4pt)
  set math.equation(numbering: "(1)", supplement: [Ecuación])
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 3pt, first-line-indent: 0pt)
  if has("introduction") { let slot-nodes=if slot("introduction").has("children"){slot("introduction").children}else{(slot("introduction"),)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if not slot-has-title{heading(level: 1)[Introducción]};slot("introduction") }
  if has("body") { slot("body") }
  if has("conclusions") { heading(level: 1, numbering: if master { none } else { heading-number })[Conclusiones]; slot("conclusions") }
  if has("recommendations") { heading(level: 1, numbering: none)[Recomendaciones]; slot("recommendations") }
  if has("bibliography") or has("bib_manual") {
    next()
    {
      show heading: h => front(h.body, centered: master)
      heading(level: 1, numbering: none)[Referencias bibliográficas]
    }
    if has("bibliography") { render-bib(slot("bibliography"), size: 12pt, leading: lead, entry-spacing: lead, hanging-indent: 24pt) }
    else { set par(first-line-indent: 0pt); slot("bib_manual") }
  }
  if has("appendix") {
    next()
    {
      show heading: h => if master { v(1fr); centerline([ANEXOS], size: 32pt, bold: true); v(1fr) } else { front(h.body, centered: false) }
      heading(level: 1, numbering: none)[Anexos]
    }
    if master { next() }
    counter(heading).update(0)
    set heading(numbering: "1.1", supplement: [Anexo])
    show heading.where(level: 1): set heading(supplement: [Anexo])
    show heading.where(level: 1): h => {
      next()
      block(width: 100%, above: 0pt, below: pitch, sticky: true, align(if master { center } else { left }, strong[Anexo #num(h). #h.body]))
    }
    let a = slot("appendix")
    let tops = a.fields().at("children", default: (a,)).filter(x => x.func() == heading and x.depth == 1)
    if tops.len() == 0 { heading(level: 1)[Material complementario] }
    a
  }
}
