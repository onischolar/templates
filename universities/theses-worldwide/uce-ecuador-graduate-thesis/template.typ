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
  let doctor = val("degree", fallback: "Magíster") == "Doctor"
  let faculty = val("faculty", fallback: if doctor { "Facultad de Ciencias Agrícolas" } else { "Facultad de Filosofía, Letras y Ciencias de la Educación" })
  let prog = val("programme", fallback: if doctor { "Doctorado en Gestión Sustentable de Agua y Riego" } else { "Maestría en Educación" })
  let next() = pagebreak(weak: true)
  let paper = val("paper", fallback: "a4")
  let front-title(c) = block(width: 100%, above: 0pt, below: 8.25pt, sticky: true, strong(c))
  set document(title: meta.title, author: authors)
  set text(font: latin-serif, size: 12pt, lang: "es", region: "EC", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, first-line-indent: 0pt, leading: 8.25pt, spacing: 8.25pt)
  show link: set text(fill: black)
  set page(paper: paper, margin: (x: 3cm, y: 2.5cm), header: none, footer: none, numbering: none)
  {
    set par(justify: false)
    if has("university-logo") {
      set figure(numbering: none, outlined: false)
      show figure: f => block(width: 100%, align(left, f.body))
      show image: set image(width: 2.5cm, height: 2.5cm, fit: "contain")
      block(width: 100%, align(left, s("university-logo")))
    }
    align(left, [Universidad Central del Ecuador])
    align(left, faculty)
    align(left, prog)
    v(1fr)
    align(center, strong(meta.title))
    line(length: 100%, stroke: .5pt)
    align(center, [
      #if doctor { [Tesis doctoral presentada para obtener el grado académico de Doctor] } else { [Trabajo de titulación – Opción: Proyecto de investigación presentado para obtener el grado académico de Magíster] }
      #if val("degree_name") != "" { [ en #val("degree_name")] }.
    ])
    v(1fr)
    if named {
      if authors.len() > 0 {
        for a in authors {
          align(right, [#val("author_label", fallback: "Autor/a"): #if val("prior_degree") != "" { [#val("prior_degree") ] }#a])
        }
      }
      if val("supervisor") != "" { align(right, [#val("advisor_label", fallback: "Tutor/a"): #val("supervisor")]) }
      if val("cosupervisor") != "" { align(right, [Cotutor/a: #val("cosupervisor")]) }
    }
    v(1fr)
    align(right, [#val("city", fallback: "Quito")#if val("year") != "" { [, #val("year")] }])
    if val("license") != "" { align(right, text(size: 9pt, val("license"))) }
  }
  next()
  if named and has("rights") {
    front-title([Derechos de autor.])
    s("rights")
    next()
  }
  if named and has("embargo") {
    front-title([Embargo. Autorización para la publicación de Trabajo de investigación a texto completo o parcial.])
    s("embargo")
    next()
  }
  if named and has("dedication") {
    front-title([Dedicatoria.])
    s("dedication")
    next()
  }
  if named and has("acknowledgements") {
    front-title([Agradecimiento.])
    s("acknowledgements")
    next()
  }
  if has("abstract") {
    front-title([Resumen.])
    s("abstract")
    if meta.keywords != "" { parbreak(); [Palabras clave: #meta.keywords] }
    next()
  }
  if has("abstract-en") {
    front-title([Abstract.])
    set text(lang: "en", region: "US")
    s("abstract-en")
    if val("keywords_en") != "" { parbreak(); [Keywords: #val("keywords_en")] }
    next()
  }
  let pitch = 27.6pt
  let lead = 15.6pt
  set page(paper: paper, margin: 1in, header: context {
    let start = query(<uce-body-start>)
    if start.len() > 0 {
      let n = here().page() - start.first().location().page() + 1
      if n > 0 { align(right, text(size: 11pt, font: latin-sans, str(n))) }
    }
  }, header-ascent: 12pt, footer: none, numbering: "1")
  counter(page).update(1)
  [#metadata(none) <uce-body-start>]
  set par(justify: false, first-line-indent: (amount: 0.5in, all: true), leading: lead, spacing: lead)
  let centered-title(c) = block(width: 100%, above: 0pt, below: lead, sticky: true, {
    set par(first-line-indent: 0pt, justify: false)
    align(center, strong(c))
  })
  if has("body") {
    context if query(heading.where(outlined: true)).len() > 0 {
      centered-title([TABLA DE CONTENIDOS])
      set par(first-line-indent: 0pt)
      outline(title: none, depth: 5, indent: 1em)
      next()
    }
  }
  context {
    if query(figure.where(kind: table, outlined: true)).len() > 0 {
      centered-title([LISTA DE TABLAS])
      set par(first-line-indent: 0pt)
      outline(title: none, target: figure.where(kind: table, outlined: true))
      next()
    }
    if query(figure.where(kind: image, outlined: true)).len() > 0 {
      centered-title([LISTA DE FIGURAS])
      set par(first-line-indent: 0pt)
      outline(title: none, target: figure.where(kind: image, outlined: true))
      next()
    }
  }
  let hnum(..ns) = {
    let n = ns.pos()
    if n.len() == 1 { [CAPÍTULO #numbering("I", n.first())] } else if n.len() == 2 { numbering("1.1", ..n) } else { numbering("1.1", ..n) }
  }
  let num(h) = context if h.numbering != none { numbering(h.numbering, ..counter(heading).at(h.location())) }
  counter(heading).update(0)
  set heading(numbering: hnum, supplement: [Sección])
  show heading.where(level: 1): h => {
    next()
    block(width: 100%, above: 0pt, below: lead, sticky: true, {
      set par(first-line-indent: 0pt, justify: false, leading: lead)
      align(center, {
        if h.numbering != none { strong(num(h)); linebreak() }
        strong(if h.numbering == none { h.body } else { upper(h.body) })
      })
    })
  }
  show heading.where(level: 2): h => block(width: 100%, above: lead, below: lead, sticky: true, {
    set par(first-line-indent: 0pt, justify: false)
    strong[#num(h) #h.body]
  })
  show heading.where(level: 3): h => block(width: 100%, above: lead, below: lead, sticky: true, {
    set par(first-line-indent: 0pt, justify: false)
    strong(emph(h.body))
  })
  show heading.where(level: 4): h => strong[#h.body.]
  show heading.where(level: 5): h => strong(emph[#h.body.])
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: table): set figure(supplement: [Tabla])
  show figure.where(kind: image): set figure(supplement: [Figura])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: top)
  show figure.caption: c => context block(width: 100%, sticky: true, {
    set text(size: 12pt)
    set par(justify: false, first-line-indent: 0pt, leading: lead)
    align(left, {
      if c.numbering != none { strong[#c.supplement #c.counter.display(c.numbering)]; linebreak() }
      emph(c.body)
    })
  })
  show figure: set block(above: lead, below: lead)
  set table(align: left + top)
  show table.cell: set text(size: 11pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [Ecuación])
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  if has("introduction") {
    let intro-content=s("introduction")
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and it.depth==1)
    if intro-titled{
      set heading(numbering:if doctor{hnum}else{none})
      oni-run-in-headings(intro-content)
    }else{heading(level:1,numbering:if doctor{hnum}else{none})[Introducción];oni-run-in-headings(intro-content)}
  }
  if not doctor { counter(heading).update(0) }
  if has("body") { oni-run-in-headings(s("body")) }
  if has("conclusions") { {
    let section-content = s("conclusions")
    let section-nodes = if section-content.has("children") { section-content.children } else { (section-content,) }
    let section-titled = section-nodes.any(it => it.func() == heading and (it.fields().at("level", default: auto) == 1 or (it.fields().at("level", default: auto) == auto and it.fields().at("depth", default: 1) == 1)))
    if not section-titled { heading(level: 1)[Conclusiones] }; section-content
  } }
  if has("recommendations") { heading(level: 1)[Recomendaciones]; s("recommendations") }
  if has("bibliography") or has("bib_manual") {
    heading(level: 1, numbering: none)[#if doctor { [Bibliografía] } else { [REFERENCIAS] }]
    if has("bibliography") {
      render-bib(s("bibliography"), size: 12pt, leading: lead, entry-spacing: lead, hanging-indent: 0.5in)
    } else {
      set par(first-line-indent: 0pt)
      s("bib_manual")
    }
  }
  if has("appendix") {
    counter(heading).update(0)
    set heading(numbering: "1.1", supplement: [Anexo])
    show heading.where(level: 1): h => {
      next()
      block(width: 100%, above: 0pt, below: lead, sticky: true, {
        set par(first-line-indent: 0pt)
        align(center, strong[Anexo #num(h). #h.body])
      })
    }
    let a = s("appendix")
    let tops = a.fields().at("children", default: (a,)).filter(x => x.func() == heading and x.depth == 1)
    if tops.len() == 0 { heading(level: 1)[Material complementario] }
    oni-run-in-headings(a)
  }
}
