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
  let doctor = degree == "doctoral"
  let bachelor = degree == "bachelor"
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let author = if named and names.len()>0 { names.join(", ") } else { "" }
  let advisor = if named { value("advisor") } else { "" }
  let coadvisor = if named { value("coadvisor") } else { "" }
  let program = value("program", fallback: "Ingeniería Mecánica")
  let date = value("date")
  let year = value("academic_year")
  let size = if doctor { 12pt } else { 11pt }
  let pitch = if doctor { 18pt } else { 15.4pt }
  let lead = pitch - size
  let blue = rgb("#365d8a")
  let next() = pagebreak(weak: true)
  let art(k, width, height: auto) = {
    if present(k) {
      set figure(numbering: none, outlined: false)
      show figure: f => f.body
      show image: set image(width: 100%, height: height, fit: "contain")
      block(width: width, slot(k))
    }
  }
  let ctext(body, sz: 12pt, weight: "regular") = {
    align(center, text(font: latin-sans, size: sz, weight: weight, body))
  }
  let field(label, val) = {
    if val != "" {
      grid(columns: (auto, 1fr), column-gutter: 5pt,
        align: (left+top, left+top), [#strong(label)], val)
    }
  }
  set document(title: meta.title, author: names)
  set text(font: if doctor { latin-serif } else { latin-sans },
    size: size, lang: "es", region: "ES", fill: black,
    top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: lead, spacing: lead+6pt, first-line-indent: 0pt)
  show link: set text(fill: black)
  set page(paper: "a4", margin: 0pt, numbering: none, header: none, footer: none)
  {
    set text(font: latin-sans, size: 10pt)
    set par(justify: false, leading: 2pt, spacing: 3pt, first-line-indent: 0pt)
    if doctor {
      pad(x: 70pt, top: 48pt, bottom: 50pt, {
        if present("university-logo") {
          align(center, art("university-logo", 98mm, height: 65pt))
        } else {
          ctext([Universidad del País Vasco], sz: 16pt, weight: "bold")
          ctext([Euskal Herriko Unibertsitatea], sz: 14pt)
        }
        v(1fr)
        ctext([TESIS DOCTORAL], sz: 20pt, weight: "bold")
        v(24pt)
        ctext(meta.title, sz: 21pt, weight: "bold")
        v(1fr)
        if author != "" { ctext([Presentado por]); v(7pt); ctext(author, sz: 17pt) }
        v(.7fr)
        if value("department") != "" {
          ctext([Departamento de #value("department")], sz: 13pt)
        }
        ctext([Universidad del País Vasco / Euskal Herriko Unibertsitatea], sz: 13pt)
        ctext([Doctorado en #program], sz: 13pt)
        if advisor != "" {
          v(16pt)
          ctext([Dirigido por])
          ctext(advisor, sz: 14pt)
          if coadvisor != "" { ctext(coadvisor, sz: 14pt) }
        }
        v(1fr)
        if date != "" { ctext(date, sz: 13pt) }
      })
    } else {
      // Official TFG/TFM cover has a full bleed blue band and optional artwork from the student.
      block(width: 100%, height: 80pt, align(center+horizon, {
        if present("university-logo") {
          art("university-logo", 83mm, height: 61pt)
        } else {
          ctext([EHU | Bilboko Ingeniaritza Eskola], sz: 14pt, weight: "bold")
          ctext([Escuela de Ingeniería de Bilbao], sz: 12pt)
        }
      }))
      block(width: 100%, height: 137pt, fill: blue, inset: (x: 65pt, y: 24pt), align(left+horizon, {
        set text(fill: white, font: latin-sans)
        text(size: 17pt, upper(if bachelor { "Grado en " + program } else { "Máster universitario en " + program }))
        v(8pt)
        text(size: 33pt, weight: "bold", if bachelor { [TRABAJO FIN DE GRADO] } else { [TRABAJO FIN DE MÁSTER] })
      }))
      pad(x: 70pt, top: 24pt, bottom: 28pt, {
        align(center, text(size: 21pt, weight: "bold", style: "italic", meta.title))
        v(.5fr)
        if present("cover-photo") {
          align(center, art("cover-photo", 100mm, height: 100mm))
        }
        v(.5fr)
        if present("sdg-icons") {
          align(center, art("sdg-icons", 100mm, height: 20mm))
        }
        v(.5fr)
        if author != "" {
          field([Estudiante:], author)
          line(length: 100%, stroke: .5pt)
          v(8pt)
        }
        if advisor != "" { field([Director/Directora:], advisor) }
        if coadvisor != "" { field([Codirector/Codirectora:], coadvisor) }
        if year!="" or date!="" {
          v(13pt)
          grid(columns: (1fr, 1fr), column-gutter: 25pt, align: (left, right),
            if year!="" { line(length: 100%, stroke: .5pt) } else { [] },
            if date!="" { line(length: 100%, stroke: .5pt) } else { [] },
            if year!="" { [#strong[Curso:] #year] } else { [] },
            if date!="" { [#strong[Fecha:] #date] } else { [] })
        }
      })
    }
  }
  next()
  set page(paper: "a4", margin: if doctor { (left: 30mm,right: 25mm,top: 25mm,bottom: 25mm) } else { (x: 25mm,top: 25mm,bottom: 23mm) },
    numbering: "1", header: if doctor { none } else {
      set text(font: latin-sans, size: 8pt)
      grid(columns: (1fr, 1fr), align: (left, right),
        [BILBOKO INGENIARITZA ESKOLA \ ESCUELA DE INGENIERÍA DE BILBAO], if named { author } else { [] })
    },
    footer: context {
      if doctor { align(center, text(size: 10pt, counter(page).display("1"))) }
      else {
        set text(font: latin-sans, size: 9pt)
        line(length: 100%, stroke: .45pt)
        grid(columns: (1fr, auto), align: (left,right),
          value("current_title"), [pág. #counter(page).display("1")])
      }
    })
  counter(page).update(1)
  set heading(numbering: none)
  let front(title, outlined: false, sz: 15pt) = {
    show heading: h => block(width: 100%, above: lead, below: lead, sticky: true,
      text(font: latin-sans, size: sz, weight: "bold", h.body))
    heading(level: 1, numbering: none, outlined: outlined, title)
  }
  if named and present("dedication") { align(right, slot("dedication")); next() }
  if named and present("acknowledgements") { front([Agradecimientos]); slot("acknowledgements"); next() }
  if present("abstract") or present("abstract-eu") or present("abstract-en") {
    if not doctor { front([Resumen trilingüe]) }
    if present("abstract") {
      front([Resumen], sz: if doctor {15pt} else {12pt})
      slot("abstract")
      if meta.keywords_list.len()>0 { parbreak(); strong[Palabras clave:]; h(.3em); meta.keywords_list.join("; ") }
    }
    if present("abstract-eu") {
      v(lead+6pt)
      front([Laburpena], sz: if doctor {15pt} else {12pt})
      { set text(lang: "eu"); slot("abstract-eu") }
      if value("keywords_eu")!="" { parbreak(); strong[Gako-hitzak:]; h(.3em); value("keywords_eu") }
    }
    if present("abstract-en") {
      v(lead+6pt)
      front([Abstract], sz: if doctor {15pt} else {12pt})
      { set text(lang: "en"); slot("abstract-en") }
      if value("keywords_en")!="" { parbreak(); strong[Keywords:]; h(.3em); value("keywords_en") }
    }
    next()
  }
  context if query(figure.where(kind: table)).len()>0 {
    front([Índice de tablas])
    outline(title: none, target: figure.where(kind: table))
    next()
  }
  context if query(figure.where(kind: image, outlined: true)).len()>0 {
    front(if doctor { [Índice de figuras] } else { [Índice de ilustraciones] })
    outline(title: none, target: figure.where(kind: image, outlined: true))
    next()
  }
  if present("graphs-list") { front([Índice de gráficas]); slot("graphs-list"); next() }
  if present("symbols") { front([Listado de acrónimos]); slot("symbols"); next() }
  if present("ai-declaration") {
    front([Empleo de Inteligencia Artificial (IA)])
    slot("ai-declaration")
    next()
  }
  context if query(heading.where(outlined: true)).len()>0 {
    front(if doctor { [Índice] } else { [Índice de la memoria] })
    outline(title: none, depth: 4, indent: auto)
    next()
  }
  set heading(numbering: "1.1.", supplement: [Sección])
  show heading: h => {
    let sz = if h.level==1 { 16pt } else if h.level==2 { 13pt } else { size }
    block(width: 100%, above: pitch, below: lead+4pt, sticky: true,
      text(font: latin-sans, size: sz, weight: "bold", h))
  }
  show heading: set par(justify: false, first-line-indent: 0pt, leading: lead)
  set table(align: left+top)
  show table.cell: set par(first-line-indent: 0pt)
  set figure(numbering: "1", gap: lead+3pt)
  show figure.where(kind: image): set figure(supplement: if doctor { [Figura] } else { [Ilustración] })
  show figure.where(kind: table): set figure(supplement: [Tabla])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 10pt)
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(center)
  show figure.caption: set par(justify: false, first-line-indent: 0pt, leading: lead)
  show figure: set block(above: lead+5pt, below: lead+5pt)
  set math.equation(numbering: "(1)", supplement: [Ecuación])
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(leading: 2pt, spacing: 2pt, first-line-indent: 0pt)
  set footnote.entry(clearance: pitch)
  for (k, title) in (
    ("introduction", [Introducción]), ("context", [Contexto]),
    ("objectives", [Objetivos y alcance del trabajo]),
    ("sustainability", [Beneficios, principios democráticos y Objetivos de Desarrollo Sostenible])
  ) {
    if present(k) { let intro-content=slot(k)
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if not intro-titled{heading(level:1,title)};intro-content }
  }
  slot("body")
  for (k, title) in (
    ("schedule", [Diagrama de Gantt]), ("budget", [Presupuesto y gastos]), ("conclusions", [Conclusiones])
  ) {
    if present(k) {if k=="conclusions"{let section-content=slot(k)
    let section-nodes=if section-content.has("children"){section-content.children}else{(section-content,)}
    let section-titled=section-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if not section-titled{heading(level: 1, title)};section-content}else{heading(level: 1, title);slot(k)}}
  }
  if present("bibliography") or slots.at("bib_entries",default:()).len()>0 {
    next()
    heading(level: 1, [Bibliografía])
    render-bib(slot("bibliography"), size: size, leading: lead, entry-spacing: lead+3pt, hanging-indent: 18pt)
  }
  if present("appendix") {
    next()
    counter(heading).update(0)
    set heading(numbering: "A.1.", supplement: [Anexo])
    show heading.where(level:1): h => {
      next()
      text(font: latin-sans, size: 16pt, weight: "bold",
        [Anexo #numbering("A", counter(heading).at(h.location()).first()). #h.body])
    }
    slot("appendix")
  }
}
