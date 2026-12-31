#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let value(k, fallback: "") = {
    let x = meta.at(k, default: fallback)
    if x in (none, "") { fallback } else { x }
  }
  let slot(k) = slots.at(k, default: none)
  let present(k) = slot(k) not in (none, [], [ ])
  let degree = value("degree", fallback: "master")
  let b = degree == "bachelor"
  let d = degree == "doctoral"
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let author = if named { names.join(", ") } else { "" }
  let advisor = if named { value("advisor") } else { "" }
  let coadvisor = if named { value("coadvisor") } else { "" }
  let program = value("program", fallback: if b { "Derecho" } else if d { "Estado de Derecho y Gobernanza Global" } else { "Estudios Interdisciplinares de Género" })
  let dept = value("department")
  let area = value("area")
  let year = value("academic_year")
  let date = value("date")
  let mail = if named { value("email") } else { "" }
  let english = value("title_en")
  let pitch = if d { 15.45pt } else { 20.7pt }
  let lead = pitch - 12pt
  let red = rgb("#a11c32")
  let next() = pagebreak(weak: true)
  let ct(body, size: 12pt, weight: "regular") = align(center, text(size: size, weight: weight, body))
  let logo() = {
    if present("university-logo") {
      set figure(numbering: none, outlined: false)
      show figure: f => f.body
      show image: set image(width: 100%, height: 75pt, fit: "contain")
      align(center, block(width: 266pt, slot("university-logo")))
    } else {
      block(width: 100%, height: 75pt, align(center+horizon, text(size: 24pt, weight: "bold", [Universidad de Salamanca])))
    }
  }
  let fields(pairs, gap: 5pt) = {
    let filled = pairs.filter(p => p.at(1)!="")
    if filled.len()>0 {
      grid(columns: (auto, 1fr), align: (left+top, left+top),
        column-gutter: 6pt, row-gutter: gap,
        ..filled.map(p => (strong(p.at(0)), p.at(1))).flatten())
    }
  }
  let abstract-box(body, minimum) = context {
    let content = block(width: 150mm - 12pt, body)
    let extra = calc.max(0pt, minimum - 12pt - measure(content).height)
    block(width: 100%, inset: 6pt, stroke: .5pt, {
      body
      if extra>0pt { v(extra) }
    })
  }
  set document(title: meta.title, author: names)
  set text(font: latin-serif, size: 12pt, lang: "es", region: "ES",
    fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: lead, spacing: lead,
    first-line-indent: if b { 14pt } else if d { 35pt } else { 0pt })
  show link: set text(fill: black)
  set page(paper: "a4", margin: 0pt, numbering: none, footer: none, header: none)
  {
    set par(justify: false, leading: 5pt, spacing: 5pt, first-line-indent: 0pt)
    if b {
      place(top+left, rect(width: 66.5%, height: 67pt, stroke: none, fill: red))
      place(top+left, dx: 70pt, dy: 67pt, line(start: (0pt, 0pt), end: (0pt, 135pt), stroke: .65pt+red))
      pad(x: 90pt, top: 85pt, bottom: 75pt, {
        logo()
        v(35pt)
        ct([TRABAJO DE FIN DE GRADO], size: 18pt, weight: "bold")
        v(13pt)
        ct([GRADO EN #upper(program)], size: 16pt)
        if dept!="" { v(5pt); ct([Departamento de #dept], size: 16pt) }
        if area!="" { v(5pt); ct([Área de #area], size: 14pt) }
        if year!="" { v(7pt); ct([Curso académico #year], size: 14pt) }
        v(27pt)
        ct(meta.title, size: 24pt, weight: "bold")
        v(1fr)
        set text(size: 14pt)
        fields((([Autor/a:],author),([Tutor/a:],advisor),([Cotutor/a:],coadvisor)), gap: 17pt)
        if date!="" { v(20pt); date }
      })
    } else if d {
      pad(x: 84pt, top: 85pt, bottom: 65pt, {
        logo()
        v(12pt)
        ct([Escuela de Doctorado «Studii Salamantini»], size: 15pt)
        ct([Programa de Doctorado en #program], size: 15pt)
        v(1fr)
        ct([TESIS DOCTORAL], size: 20pt)
        v(30pt)
        ct(meta.title, size: 22pt, weight: "bold")
        v(1fr)
        if author!="" { ct(author, size: 17pt) }
        v(1fr)
        if date!="" { ct(date, size: 14pt) }
      })
    } else {
      pad(x: 85pt, top: 85pt, bottom: 110pt, {
        logo()
        v(40pt)
        ct(upper(meta.title), size: 20pt, weight: "bold")
        v(1fr)
        if author!="" { ct(author, size: 13pt) }
        v(1fr)
        if advisor!="" { ct([Director/a: #advisor]) }
        if coadvisor!="" { ct([Codirector/a: #coadvisor]) }
        v(25pt)
        if date!="" { ct(date, size: 13pt) }
        ct([Máster Universitario en #program], size: 13pt, weight: "bold")
      })
    }
  }
  next()
  set page(paper: "a4", margin: if b { (x: 30mm, y: 25mm) } else if d { (left: 35mm, right: 29mm, y: 30mm) } else { 1in },
    numbering: if b { "1" } else { none },
    header: none, footer: if b { context align(center, counter(page).display("1")) } else { none })
  if b {
    counter(page).update(1)
    {
      set par(justify: false, first-line-indent: 0pt, leading: 4pt)
      ct([TRABAJO DE FIN DE GRADO], size: 18pt)
      v(12pt)
      ct([GRADO EN #upper(program)], size: 16pt)
      if dept!="" { ct([Departamento de #dept], size: 14pt) }
      if area!="" { ct([Área de #area], size: 14pt) }
      v(1fr)
      ct([Título en español:], size: 14pt)
      ct(meta.title, size: 22pt, weight: "bold")
      if english!="" {
        v(32pt)
        ct([Título en inglés:], size: 14pt)
        ct(english, size: 22pt, weight: "bold")
      }
      v(1fr)
      fields((([Autor/a:],author),([Correo electrónico:],mail),([Tutor/a:],advisor),([Cotutor/a:],coadvisor)))
      v(30pt)
    }
    next()
  }
  if d {
    {
      set par(justify: false, first-line-indent: 0pt, leading: 5pt)
      logo()
      v(15pt)
      ct([Escuela de Doctorado «Studii Salamantini»], size: 14pt)
      ct([Programa de Doctorado en #program], size: 14pt)
      v(1fr)
      ct([TESIS DOCTORAL], size: 18pt)
      ct(meta.title, size: 20pt, weight: "bold")
      v(1fr)
      if author!="" { ct([Presentada por #author], size: 14pt) }
      if advisor!="" { ct([Dirigida por #advisor], size: 14pt) }
      if coadvisor!="" { ct([#coadvisor], size: 14pt) }
      if named and value("supervisor_role")!="" { ct(value("supervisor_role")) }
      v(1fr)
      if date!="" { ct(date) }
    }
    next()
  }
  set heading(numbering: none)
  let front(title) = {
    show heading: h => block(width: 100%, above: lead, below: lead, sticky: true,
      text(size: 14pt, weight: "bold", h.body))
    heading(level: 1, numbering: none, outlined: false, title)
  }
  if b and (present("abstract") or present("abstract-en")) {
    {
      set par(justify: true, first-line-indent: 0pt, leading: 1.8pt, spacing: 3pt)
      if present("abstract") {
        strong[RESUMEN]
        abstract-box(slot("abstract"), 208pt)
        v(40pt)
        if meta.keywords_list.len()>0 {
          strong[PALABRAS CLAVE:]; h(.3em); meta.keywords_list.join(", ")
        }
      }
      if present("abstract-en") {
        v(32pt)
        strong[ABSTRACT]
        abstract-box({ set text(lang: "en"); slot("abstract-en") }, 215pt)
        v(40pt)
        if value("keywords_en")!="" {
          strong[KEYWORDS:]; h(.3em); value("keywords_en")
        }
      }
    }
    next()
  }
  if named and present("dedication") { align(right, slot("dedication")); next() }
  if named and present("acknowledgements") { front([Agradecimientos]); slot("acknowledgements"); next() }
  if not b and (present("abstract") or present("abstract-en")) {
    if present("abstract") {
      front([Resumen])
      slot("abstract")
      if meta.keywords_list.len()>0 { parbreak(); strong[Palabras clave:]; h(.3em); meta.keywords_list.join(", ") }
    }
    if present("abstract-en") {
      v(lead+12pt)
      front([Abstract])
      { set text(lang: "en"); slot("abstract-en") }
      if value("keywords_en")!="" { parbreak(); strong[Keywords:]; h(.3em); value("keywords_en") }
    }
    next()
  }
  if present("ai-declaration") { front([Declaración sobre el uso de inteligencia artificial]); slot("ai-declaration"); next() }
  context if query(heading.where(outlined: true)).len()>0 {
    front([ÍNDICE])
    outline(title: none, depth: 4, indent: auto)
    next()
  }
  context if query(figure.where(kind: image, outlined: true)).len()>0 {
    front([Índice de figuras])
    outline(title: none, target: figure.where(kind: image, outlined: true))
    next()
  }
  context if query(figure.where(kind: table)).len()>0 {
    front([Índice de tablas])
    outline(title: none, target: figure.where(kind: table))
    next()
  }
  set page(numbering: "1", footer: context {
    align(if b {center} else {right}, text(size: if d {10pt} else {12pt}, counter(page).display("1")))
  })
  if not b { counter(page).update(1) }
  set heading(numbering: "1.1.", supplement: [Sección])
  show heading: h => {
    let sz = if b {12pt} else if h.level==1 {14pt} else {12pt}
    let content = text(size: sz, weight: if h.level<=2 {"bold"} else {"regular"},
      style: if h.level>=3 {"italic"} else {"normal"}, h)
    block(width: 100%, above: lead+4pt, below: lead+4pt, sticky: true,
      if b and h.level==1 { align(center, underline(upper(content))) } else { content })
  }
  show heading: set par(justify: false, first-line-indent: 0pt, leading: lead)
  set table(align: left+top)
  show table.cell: set par(first-line-indent: 0pt)
  set figure(numbering: "1", gap: lead)
  show figure.where(kind: image): set figure(supplement: [Figura])
  show figure.where(kind: table): set figure(supplement: [Tabla])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 10pt)
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(center)
  show figure.caption: set par(justify: false, first-line-indent: 0pt, leading: 3pt)
  show figure: set block(above: lead+4pt, below: lead+4pt)
  set math.equation(numbering: "(1)", supplement: [Ecuación])
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(justify: true, leading: 1.5pt, spacing: 1.5pt, first-line-indent: 0pt)
  set footnote.entry(clearance: pitch)
  if present("introduction") { let slot-nodes=if slot("introduction").has("children"){slot("introduction").children}else{(slot("introduction"),)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if not slot-has-title{heading(level: 1,[Introducción])};slot("introduction") }
  {
    set par(spacing: if not b and not d { lead + pitch / 2 } else { lead }, first-line-indent: (amount: if b { 14pt } else if d { 35pt } else { 0pt }, all: true))
    slot("body")
  }
  if d and present("publications") {
    heading(level: 1,[Publicaciones])
    slot("publications")
  }
  if present("conclusions") { {
    let section-content = slot("conclusions")
    let section-nodes = if section-content.has("children") { section-content.children } else { (section-content,) }
    let section-titled = section-nodes.any(it => it.func() == heading and (it.fields().at("level", default: auto) == 1 or (it.fields().at("level", default: auto) == auto and it.fields().at("depth", default: 1) == 1)))
    if not section-titled { heading(level: 1,[Conclusiones]) }; section-content
  } }
  if present("jurisprudence") { next(); heading(level:1,[Jurisprudencia]); slot("jurisprudence") }
  if present("legislation") { next(); heading(level:1,[Legislación]); slot("legislation") }
  if present("bibliography") or slots.at("bib_entries",default:()).len()>0 {
    next()
    heading(level:1,[Bibliografía])
    render-bib(slot("bibliography"), size: 12pt, leading: lead, entry-spacing: lead, hanging-indent: 18pt)
  }
  if present("appendix") {
    next()
    counter(heading).update(0)
    set heading(numbering: "A.1.", supplement: [Anexo])
    show heading.where(level:1): h => {
      next()
      block(width: 100%, sticky: true, below: lead+4pt,
        text(size: 14pt, weight: "bold", [Anexo #numbering("A", counter(heading).at(h.location()).first()). #h.body]))
    }
    slot("appendix")
  }
  if named and not d and present("publications"){block(width:100%,above:8pt,below:8pt,text(weight:"regular",style:"normal",[La lista independiente de publicaciones no se incluye en este formato. Seleccione Doctorado para exportarla cuando corresponda.]))}
}
