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
  let master = field("degree") == "master"
  let kind = if master { [Trabajo de investigación] } else { [Tesis doctoral] }
  let degree = field("degree_name", fallback: if master { "Magíster en Ingeniería" } else { "Doctor/a en Ingeniería" })
  let programme = field("programme", fallback: if master { "Maestría en Ingeniería" } else { "Doctorado en Ingeniería" })
  let lead = 8.7pt
  let pitch = 20.7pt
  let green = rgb("647646")
  let next() = pagebreak(weak: true)
  let centre(c, bold: false, size: 12pt) = block(width: 100%, above: 0pt, below: 0pt, {
    set text(size: size, weight: if bold { "bold" } else { "regular" })
    set par(first-line-indent: 0pt, justify: false, leading: 4pt, spacing: 4pt)
    align(center, c)
  })
  let front(c, outlined: false) = {
    show heading: h => h.body
    block(width: 100%, above: 0pt, below: pitch, sticky: true, align(center, heading(level: 1, numbering: none, outlined: outlined, c)))
  }
  set document(title: meta.title, author: authors)
  set text(font: latin-serif, size: 12pt, lang: "es", region: "CO", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 34pt, all: true), justify: true, leading: lead, spacing: pitch)
  show link: set text(fill: black)
  set page(paper: "us-letter", margin: 25mm, numbering: none, header: none, footer: none)
  {
    if has("university-logo") {
      set figure(numbering: none, outlined: false)
      show figure: f => f.body
      show image: set image(width: 60mm, height: 25mm, fit: "contain")
      align(center, slot("university-logo"))
    } else { centre([Universidad de Antioquia], bold: true, size: 15pt) }
    v(1fr)
    centre(meta.title, bold: true)
    v(1fr)
    for a in authors { centre(a) }
    v(1fr)
    centre([#kind #if master { [presentado] } else { [presentada] } para optar al título de #degree])
    v(2fr)
    if named {
      if field("supervisor") != "" { centre([Director/a]); centre(field("supervisor")) }
      if field("cosupervisor") != "" { v(6pt); centre([Codirector/a]); centre(field("cosupervisor")) }
    }
    v(1fr)
    centre([Universidad de Antioquia])
    centre([Facultad de Ingeniería])
    centre(programme)
    centre([#field("city", fallback: "Medellín, Antioquia"), Colombia])
    centre(field("year"))
    v(1fr)
  }
  next()
  {
    set text(size: 10pt)
    set par(first-line-indent: 0pt, justify: false, leading: 4pt, spacing: 5pt)
    let self-name = field("citation_name", fallback: authors.join(", "))
    let cite = if named and self-name != "" { [#self-name [1]] } else { [] }
    let ref = if named and authors.len() > 0 {
      if field("self_reference") != "" { field("self_reference") }
      else {
        let ref-items=(authors.join(", "),[“#meta.title”],if master {[Tesis de maestría]}else{[Tesis doctoral]},programme,[Universidad de Antioquia],field("city"),[Colombia],field("year")).filter(x=>x not in (none,"",[],[ ]))
        [#ref-items.join([, ]).]
      }
    } else { [] }
    if named and authors.len() > 0 {
      table(columns: (32mm, 1fr), inset: (x: 5pt, y: 5pt), align: (center + top, left + top),
        stroke: (_, y) => (top: if y == 0 { .7pt + green } else { none }, bottom: if y == 0 { .5pt + green } else { .7pt + green }),
        strong[Cita], cite,
        [*Referencia* \ Estilo IEEE (2020)], grid(columns: (18pt, 1fr), align: left + top, [[1]], ref))
    }
    if named and field("license") != "" { v(6pt); field("license") }
    v(35pt)
    [#programme#if field("cohort") != "" { [, Cohorte #field("cohort")] }.]
    if field("group") != "" { parbreak(); [Grupo de Investigación #field("group").] }
    v(20pt)
    if has("library-logo") {
      set figure(numbering: none, outlined: false)
      show figure: f => f.body
      show image: set image(width: 60mm, height: 25mm, fit: "contain")
      slot("library-logo")
    }
    if field("library") != "" { parbreak(); field("library") }
    parbreak()
    [Repositorio Institucional: #link("https://bibliotecadigital.udea.edu.co")]
    parbreak()
    [Universidad de Antioquia - #link("https://www.udea.edu.co")]
    v(36pt)
    set par(justify: true, leading: 4pt)
    [El contenido de esta obra corresponde al derecho de expresión de los autores y no compromete el pensamiento institucional de la Universidad de Antioquia ni desata su responsabilidad frente a terceros. Los autores asumen la responsabilidad por los derechos de autor y conexos.]
  }
  next()
  set page(numbering: "1", header-ascent: 13pt, header: context {
    set text(size: 10pt)
    set par(first-line-indent: 0pt, justify: false, leading: 2pt, spacing: 2pt)
    let title = upper(field("running_title", fallback: meta.title))
    let available = 612pt - 50mm - 35pt
    let words = title.split(" ")
    let clipped = false
    while words.len() > 1 and measure(words.join(" ") + if clipped { "…" } else { "" }).width > available {
      let _ = words.pop()
      clipped = true
    }
    let short = words.join(" ") + if clipped { "…" } else { "" }
    grid(columns: (1fr, auto), column-gutter: 9pt, align: (left, right), short, counter(page).display("1"))
    line(length: 100%, stroke: .5pt + green)
  })
  if named and has("dedication") {
    front([Dedicatoria])
    align(center, slot("dedication"))
    next()
  }
  if named and has("acknowledgements") {
    front([Agradecimientos])
    align(center, slot("acknowledgements"))
    next()
  }
  context if query(heading.where(outlined: true)).len() > 0 {
    front([Tabla de contenido])
    set par(first-line-indent: 0pt, justify: false, leading: 4pt, spacing: 5pt)
    outline(title: none, depth: 4, indent: auto)
    next()
  }
  context {
    if query(figure.where(kind: table, outlined: true)).len() > 0 {
      front([LISTA DE TABLAS])
      set par(first-line-indent: 0pt, leading: 4pt, spacing: 5pt)
      outline(title: none, target: figure.where(kind: table, outlined: true))
      next()
    }
    if query(figure.where(kind: image, outlined: true)).len() > 0 {
      front([LISTA DE FIGURAS])
      set par(first-line-indent: 0pt, leading: 4pt, spacing: 5pt)
      outline(title: none, target: figure.where(kind: image, outlined: true))
      next()
    }
  }
  if has("abbreviations") { front([SIGLAS, ACRÓNIMOS Y ABREVIATURAS]); slot("abbreviations"); next() }
  if has("abstract") {
    front([RESUMEN], outlined: true)
    slot("abstract")
    if meta.keywords != "" { parbreak(); [#emph(strong[Palabras clave —]) #meta.keywords] }
    next()
  }
  if has("abstract-en") {
    set text(lang: "en", region: "US")
    front([ABSTRACT], outlined: true)
    slot("abstract-en")
    if field("keywords_en") != "" { parbreak(); [#emph(strong[Keywords —]) #field("keywords_en")] }
    next()
  }
  counter(heading).update(0)
  let nfmt(..ns) = {
    let nums = ns.pos()
    let n = nums.last()
    if nums.len() == 1 { numbering("I.", n) }
    else if nums.len() == 2 { numbering("A.", n) }
    else if nums.len() == 3 { numbering("1)", n) }
    else if nums.len() == 4 { numbering("a)", n) }
    else { numbering("1.", n) }
  }
  let local(h) = context if h.numbering != none { numbering(h.numbering, ..counter(heading).at(h.location())) }
  set heading(numbering: nfmt, supplement: [Sección])
  show heading.where(level: 1): h => {
    next()
    block(width: 100%, above: 0pt, below: pitch, sticky: true, {
      set par(first-line-indent: 0pt, justify: false)
      align(center, [#local(h) #upper(h.body)])
    })
  }
  show heading.where(level: 2): h => block(width: 100%, above: pitch, below: pitch, sticky: true, {
    set par(first-line-indent: 0pt, justify: false)
    emph[#local(h) #h.body]
  })
  show heading.where(level: 3): h => emph[#local(h) #h.body:] + [ ]
  show heading.where(level: 4): h => emph[#local(h) #h.body:] + [ ]
  show heading.where(level: 5): h => block(width: 100%, above: lead, below: lead, sticky: true, strong(h.body))
  set figure(gap: 6pt, numbering: "1")
  show figure.where(kind: image): set figure(supplement: [Fig.], numbering: "1")
  show figure.where(kind: table): set figure(supplement: [Tabla], numbering: "I")
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: c => context block(width: 100%, above: 0pt, below: 0pt, sticky: true, {
    set text(size: 10pt)
    set par(first-line-indent: 0pt, justify: false, leading: 3pt, spacing: 3pt)
    let num = if c.numbering == none { [] } else { c.counter.display(c.numbering) }
    if c.kind == table {
      align(center, [#if c.numbering != none { [TABLA #num] + linebreak() }#upper(c.body)])
    } else {
      align(center, [#if c.numbering != none { [Fig. #num. ] }#c.body])
    }
  })
  show figure: set block(above: pitch, below: pitch)
  set table(align: left + top)
  show table.cell: set text(size: 10pt)
  show table.cell: set par(first-line-indent: 0pt, justify: false, leading: 3pt, spacing: 3pt)
  set math.equation(numbering: "(1)", supplement: [Ecuación])
  show footnote.entry: set text(size: 10pt)
  if has("introduction") { let intro-content=slot("introduction")
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and it.depth==1)
    if not intro-titled{heading(level:1)[Introducción]};oni-run-in-headings(intro-content,levels:(3,4)) }
  if has("body") { oni-run-in-headings(slot("body"), levels: (3, 4)) }
  if has("conclusions") { {
    let section-content = slot("conclusions")
    let section-nodes = if section-content.has("children") { section-content.children } else { (section-content,) }
    let section-titled = section-nodes.any(it => it.func() == heading and (it.fields().at("level", default: auto) == 1 or (it.fields().at("level", default: auto) == auto and it.fields().at("depth", default: 1) == 1)))
    if not section-titled { heading(level: 1)[Conclusiones] }; section-content
  } }
  if has("bibliography") or has("bib_manual") {
    heading(level: 1, numbering: none)[Referencias]
    if has("bibliography") { render-bib(slot("bibliography"), size: 12pt, leading: lead, entry-spacing: lead, hanging-indent: 24pt) } else { slot("bib_manual") }
  }
  if has("appendix") {
    heading(level: 1, numbering: none)[Anexos]
    counter(heading).update(0)
    set heading(numbering: "1.1", supplement: [Anexo], outlined: false)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: table)).update(0)
      counter(figure.where(kind: image)).update(0)
      counter(math.equation).update(0)
      block(width: 100%, above: pitch, below: pitch, sticky: true, [*Anexo #local(h).* #h.body])
    }
    show figure.where(kind: table): set figure(numbering: n => [#counter(heading).get().first().#n])
    show figure.where(kind: image): set figure(numbering: n => [#counter(heading).get().first().#n])
    set math.equation(numbering: n => [(#counter(heading).get().first().#n)])
    let a = slot("appendix")
    let tops = a.fields().at("children", default: (a,)).filter(x => x.func() == heading and x.depth == 1)
    if tops.len() == 0 { heading(level: 1)[Anexo] }
    oni-run-in-headings(a, levels: (3, 4))
  }
}
