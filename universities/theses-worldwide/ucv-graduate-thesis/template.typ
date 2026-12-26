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
  let author-codes = val("author_orcids").split(regex("; *"))
  let author-data = if named {
    meta.authors.enumerate().map(pair => {
      let a = pair.at(1)
      let id = a.at("orcid", default: "")
      (name: a.name, orcid: if id in (none, "") { author-codes.at(pair.at(0), default: "") } else { id })
    }).sorted(key: a => a.name)
  } else { () }
  let authors = author-data.map(a => a.name)
  let degree = val("degree", fallback: "Maestro")
  let doctor = degree in ("Doctor", "Doctora")
  let field = val("degree_name")
  let lead = 8.7pt
  let pitch = 20.7pt
  let next() = pagebreak(weak: true)
  let orcid(id) = {
    if id not in (none, "") {
      let digits = str(id).replace(regex("^https?://(www[.])?orcid[.]org/"), "")
      [ (#link("https://orcid.org/" + digits, "orcid.org/" + digits))]
    }
  }
  let centered(c, size: 12pt, bold: false) = block(width: 100%, above: 0pt, below: 0pt, {
    set text(size: size, weight: if bold { "bold" } else { "regular" }, hyphenate: false)
    set par(first-line-indent: 0pt, justify: false, leading: 6pt, spacing: 6pt)
    align(center, c)
  })
  let front(c, outlined: true, centered: true) = {
    show heading: h => h.body
    block(width: 100%, above: 0pt, below: lead, sticky: true, {
      set par(first-line-indent: 0pt, justify: false)
      align(if centered { center } else { left }, strong(heading(level: 1, numbering: none, outlined: outlined, c)))
    })
  }
  set document(title: meta.title, author: authors)
  set text(font: latin-sans, size: 12pt, lang: "es", region: "PE", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, first-line-indent: (amount: if doctor { 36pt } else { 0pt }, all: true), leading: lead, spacing: lead)
  show link: set text(fill: black)
  set page(paper: "a4", margin: 1in, header: none, footer: none, numbering: none)
  {
    show heading: h => []
    heading(level: 1, numbering: none)[Carátula]
    if has("university-logo") {
      set figure(numbering: none, outlined: false)
      show figure: f => f.body
      show image: set image(width: 88mm, height: 25mm, fit: "contain")
      align(center, slot("university-logo"))
    } else {
      centered([Universidad César Vallejo], size: 16pt, bold: true)
    }
    v(1fr)
    centered([ESCUELA DE POSGRADO], size: 18pt)
    v(8pt)
    centered([PROGRAMA ACADÉMICO DE #if doctor { [DOCTORADO] } else { [MAESTRÍA] } #if field != "" { [EN #upper(field)] }], size: 16pt)
    v(1fr)
    centered(meta.title, size: 14pt, bold: true)
    v(1fr)
    if doctor {
      centered([Tesis para obtener el grado académico de:], bold: true)
      centered([#degree #if field != "" { [en #field] }])
    } else {
      centered([Trabajo de investigación para obtener el grado de #lower(degree) #if field != "" { [en #field] }])
    }
    if named and authors.len() > 0 {
      v(1fr)
      centered(if authors.len() > 1 { [Autores:] } else { [Autor(a):] }, bold: true)
      v(4pt)
      for a in author-data { centered([#a.name#orcid(a.at("orcid", default: ""))]) }
    }
    if named and val("supervisor") != "" {
      v(1fr)
      centered(if val("cosupervisor") != "" { [Asesores:] } else { [Asesor(a):] }, bold: true)
      v(4pt)
      centered([#val("supervisor")#orcid(val("supervisor_orcid"))])
      if val("cosupervisor") != "" { centered([#val("cosupervisor")#orcid(val("cosupervisor_orcid"))]) }
    }
    if val("research_line") != "" {
      v(1fr)
      centered([Línea de investigación:], bold: true)
      centered(val("research_line"))
    }
    if val("social_line") != "" {
      v(1fr)
      centered([Línea de responsabilidad social universitaria:], bold: true)
      centered(val("social_line"))
    }
    v(1fr)
    if val("city") != "" { centered([#upper(val("city")) — PERÚ]) }
    if val("year") != "" { centered(val("year")) }
    v(15pt)
  }
  next()
  let folio(fmt) = context align(right, text(size: 11pt, counter(page).display(fmt)))
  set page(numbering: "i", footer: folio("i"), footer-descent: 12pt)
  if named and has("advisor-declaration") { front([Declaratoria de autenticidad del asesor]); slot("advisor-declaration"); next() }
  if named and has("author-declaration") { front([Declaratoria de originalidad del autor]); slot("author-declaration"); next() }
  if named and has("dedication") {
    v(1fr)
    block(width: 100%, inset: (left: 75mm), {
      set par(first-line-indent: 0pt, justify: true)
      front([Dedicatoria], centered: false)
      slot("dedication")
    })
    v(18pt)
    next()
  }
  if named and has("acknowledgements") {
    v(1fr)
    block(width: 100%, inset: (left: 75mm), {
      set par(first-line-indent: 0pt, justify: true)
      front([Agradecimiento], centered: false)
      slot("acknowledgements")
    })
    v(18pt)
    next()
  }
  context if query(heading.where(outlined: true)).any(h => h.body not in ([Carátula], [Índice de contenidos])) {
    front([Índice de contenidos])
    set par(first-line-indent: 0pt, justify: false, leading: 5pt, spacing: 8pt)
    show outline.entry: it => {
      let h = it.element
      if h.body == [Anexos] { link(h.location(), it.body()) }
      else if h.body == [Carátula] { link(h.location(), it.indented(it.prefix(), [#it.body() #box(width: 1fr, it.fill) i])) }
      else { link(h.location(), it.indented(it.prefix(), [#it.body() #box(width: 1fr, it.fill) #it.page()])) }
    }
    outline(title: none, depth: 5, indent: 1em)
    next()
  }
  context {
    if query(figure.where(kind: table, outlined: true)).len() > 0 {
      front([Índice de tablas])
      set par(first-line-indent: 0pt, justify: false, leading: 4pt, spacing: 6pt)
      outline(title: none, target: figure.where(kind: table, outlined: true))
      next()
    }
    if query(figure.where(kind: image, outlined: true)).len() > 0 {
      front([Índice de figuras])
      set par(first-line-indent: 0pt, justify: false, leading: 4pt, spacing: 6pt)
      outline(title: none, target: figure.where(kind: image, outlined: true))
      next()
    }
  }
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
  set page(numbering: "1", footer: folio("1"))
  counter(page).update(1)
  counter(heading).update(0)
  let heading-number(..ns) = {
    let n = ns.pos()
    if n.len() == 1 { numbering("I.", n.first()) } else { numbering("1.1.", ..n) }
  }
  let num(h) = context if h.numbering != none { numbering(h.numbering, ..counter(heading).at(h.location())) }
  set heading(numbering: heading-number, supplement: [Sección])
  show heading.where(level: 1): h => {
    next()
    block(width: 100%, above: 0pt, below: lead, sticky: true, {
      set par(first-line-indent: 0pt, justify: false)
      strong[#num(h) #h.body]
    })
  }
  show heading.where(level: 2): h => block(width: 100%, above: lead, below: pitch, sticky: true, strong[#num(h) #h.body])
  show heading.where(level: 3): h => block(width: 100%, above: lead, below: pitch, sticky: true, strong[#num(h) #h.body])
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
    set par(first-line-indent: 0pt, justify: false, leading: lead)
    align(left, [
      #if c.numbering != none { strong[#c.supplement #c.counter.display(c.numbering)]; linebreak() }
      #emph(c.body)
    ])
  })
  show figure: set block(above: pitch, below: pitch)
  set table(align: left + top)
  show table.cell: set text(size: 11pt)
  show table.cell: set par(first-line-indent: 0pt, justify: false, leading: 4pt)
  set math.equation(numbering: "(1)", supplement: [Ecuación])
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, justify: false, leading: 3pt)
  set par(first-line-indent: (amount: if doctor { 36pt } else { 18pt }, all: true))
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
  if has("recommendations") { heading(level: 1)[Recomendaciones]; slot("recommendations") }
  if has("bibliography") or has("bib_manual") {
    heading(level: 1, numbering: none)[Referencias]
    if has("bibliography") { render-bib(slot("bibliography"), size: 12pt, leading: lead, entry-spacing: lead, hanging-indent: 36pt) }
    else { set par(first-line-indent: 0pt); slot("bib_manual") }
  }
  if has("appendix") {
    next()
    set page(numbering: none, footer: none)
    {
      show heading: h => []
      heading(level: 1, numbering: none)[Anexos]
    }
    counter(heading).update(0)
    set heading(numbering: "1.1", supplement: [Anexo], outlined: false)
    show heading.where(level: 1): h => {
      next()
      block(width: 100%, above: 0pt, below: pitch, sticky: true, strong[Anexo #num(h). #h.body])
    }
    show figure.where(kind: table): set figure(outlined: false)
    show figure.where(kind: image): set figure(outlined: false)
    let a = slot("appendix")
    let tops = a.fields().at("children", default: (a,)).filter(x => x.func() == heading and x.depth == 1)
    if tops.len() == 0 { heading(level: 1)[Material complementario] }
    a
  }
}
