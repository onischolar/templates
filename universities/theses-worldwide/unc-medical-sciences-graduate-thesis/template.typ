#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let field(k, fallback: "") = {
    let x = meta.at(k, default: fallback)
    if x in (none, "") { fallback } else { x }
  }
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let master = field("degree") == "master"
  let lead = if master { 15.6pt } else { 8.7pt }
  let pitch = 12pt + lead
  let next() = pagebreak(weak: true)
  let centre(c, weight: "regular", size: 12pt) = block(width: 100%, above: 0pt, below: 0pt, {
    set text(size: size, weight: weight)
    set par(first-line-indent: 0pt, justify: false, leading: 8pt)
    align(center, c)
  })
  let front(c, outlined: false, italic: false) = {
    show heading: it => it.body
    block(width: 100%, above: 0pt, below: pitch, sticky: true,
      text(weight: "bold", style: if italic { "italic" } else { "normal" }, heading(level: 1, numbering: none, outlined: outlined, c)))
  }
  set document(title: meta.title, author: names)
  set text(font: latin-serif, size: 12pt, lang: "es", region: "AR", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, first-line-indent: (amount: if master { 36pt } else { 42pt }, all: false), leading: lead, spacing: if master { 29.6pt } else { lead })
  show link: set text(fill: black)
  set page(paper: "a4", margin: if master { (left: 37.5mm, right: 35mm, top: 25mm, bottom: 25mm) } else { (left: 35mm, right: 30mm, top: 30mm, bottom: 30mm) }, numbering: none, header: none, footer: if not master and named and field("initials") != "" { align(left, text(size: 10pt, field("initials"))) } else { none })
  {
    set par(first-line-indent: 0pt, leading: 8pt, spacing: 8pt)
    if master and has("cover-logo") {
      set figure(numbering: none, outlined: false)
      show figure: f => f.body
      show image: set image(width: 100%, height: 25mm, fit: "contain")
      align(center, slot("cover-logo"))
    } else {
      centre([UNIVERSIDAD NACIONAL DE CÓRDOBA], size: 11pt, weight: "bold")
      centre([FACULTAD DE CIENCIAS MÉDICAS], size: 11pt, weight: "bold")
    }
    v(1fr)
    centre(if master { [TESIS DE FINALIZACIÓN DE MAESTRÍA EN SALUD PÚBLICA] } else { [Trabajo de Tesis para optar al título de Doctor/a en Medicina] })
    v(1fr)
    centre(upper(meta.title), size: if master { 12pt } else { 16pt }, weight: "bold")
    v(2fr)
    if names.len() > 0 {
      if master { block(width: 100%, above: 0pt, below: 7pt, [Maestrando/a: #names.join(", ")]) } else { centre(names.join(", ")) }
    }
    if named and field("supervisor") != "" {
      if master { block(width: 100%, above: 0pt, below: 7pt, [Director/a: #field("supervisor")]) } else { centre([Director/a:]); centre(field("supervisor")) }
    }
    if named and field("cosupervisor") != "" {
      if master { block(width: 100%, above: 0pt, below: 7pt, [Codirector/a: #field("cosupervisor")]) } else { centre([Codirector/a: #field("cosupervisor")]) }
    }
    if named and field("email") != "" { centre(field("email")) }
    v(1fr)
    if not master and named { align(center, block(width: 60mm, above: 4pt, below: 4pt, { line(length: 100%, stroke: .5pt); centre([Firma del autor/a], size: 10pt) })) }
    if named and field("license") != "" { centre(field("license"), size: 10pt) }
    centre(if master { [CÓRDOBA #field("year")] } else { [Córdoba, #field("year")] })
  }
  next()
  let folio(mode) = context {
    set par(first-line-indent: 0pt, justify: false)
    if not master and named and field("initials") != "" { place(left, text(size: 10pt, field("initials"))) }
    if not master { align(right, counter(page).display(mode)) }
  }
  set page(numbering: if master { none } else { "I" }, footer-descent: 12pt, footer: folio("I"))
  if not master and named and has("commission") {
    front([COMISIÓN DE SEGUIMIENTO], outlined: true, italic: true)
    slot("commission")
    next()
  }
  if named and has("dedication") {
    if master { align(right, emph(slot("dedication"))) } else { front([DEDICATORIA], outlined: true, italic: true); slot("dedication") }
    next()
  }
  if named and has("acknowledgements") {
    front([AGRADECIMIENTOS], outlined: not master, italic: not master)
    slot("acknowledgements")
    next()
  }
  if named and field("declaration") != "" {
    if not master { v(1fr) }
    centre(field("declaration"))
    if not master { v(1fr) }
    next()
  }
  let contents() = context if query(heading.where(outlined: true)).len() > 0 {
    front([ÍNDICE], italic: not master)
    set par(first-line-indent: 0pt, justify: false, leading: if master { 14pt } else { 8pt }, spacing: if master { 16pt } else { 7pt })
    show outline.entry: it => {
      let h = it.element
      let prefix = if h.depth == 1 and h.supplement == [Anexo] { [Anexo #it.prefix(): ] } else if not master and h.depth == 1 and h.numbering != none { [Capítulo #it.prefix(): ] } else { it.prefix() }
      link(h.location(), it.indented(prefix, [#it.body() #box(width: 1fr, if master { [] } else { it.fill }) #it.page()]))
    }
    outline(title: none, depth: 4, indent: auto)
    next()
  }
  if not master { contents() }
  if has("abstract") {
    set par(leading: if master { lead } else { 2pt }, spacing: if master { 29.6pt } else { 2pt }, first-line-indent: if master { 36pt } else { 0pt })
    front([RESUMEN], outlined: not master, italic: not master)
    slot("abstract")
    if meta.keywords != "" { parbreak(); [Palabras clave: #meta.keywords] }
    next()
  }
  if has("abstract-en") {
    set text(lang: "en", region: "US")
    set par(leading: if master { lead } else { 2pt }, spacing: if master { 29.6pt } else { 2pt }, first-line-indent: if master { 36pt } else { 0pt })
    front([ABSTRACT], outlined: not master, italic: not master)
    slot("abstract-en")
    if field("keywords_en") != "" { parbreak(); [Key words: #field("keywords_en")] }
    next()
  }
  if master { contents() }
  if has("abbreviations") { front([ABREVIATURAS], outlined: not master); slot("abbreviations"); next() }
  if not master { counter(page).update(1) }
  set page(numbering: if master { none } else { "1" }, header-ascent: 39pt,
    header: context if not master {
      let heads = query(heading.where(level: 1)).filter(h => h.location().page() <= here().page())
      let h = heads.last(default: none)
      if h != none { align(right, text(style: "italic", h.body)) }
    }, footer: folio("1"))
  counter(heading).update(0)
  set heading(numbering: if master { none } else { "1.1" }, supplement: [Capítulo])
  show ref: it => {
    let e = it.element
    if it.form == "normal" and e != none and e.func() == heading and e.numbering == none { link(it.target, e.body) } else { it }
  }
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 2): set heading(numbering: none)
  show heading.where(level: 3): set heading(numbering: none)
  show heading.where(level: 4): set heading(numbering: none)
  show heading.where(level: 5): set heading(numbering: none)
  show heading.where(level: 6): set heading(numbering: none)
  let hnum(it) = context if it.numbering != none { numbering(it.numbering, ..counter(heading).at(it.location())) }
  show heading: it => {
    if it.level == 1 and not master { next() }
    block(width: 100%, above: if it.level == 1 and not master { 0pt } else { lead }, below: pitch, sticky: true, {
      set text(size: 12pt, weight: if master and it.level == 1 { "regular" } else { "bold" }, style: if master { "normal" } else { "italic" })
      if it.level == 1 and not master and it.numbering != none { [Capítulo #hnum(it): #upper(it.body)] }
      else if it.level == 1 { if master { pad(left: 50pt, upper(it.body)) } else { upper(it.body) } }
      else if master and it.level == 2 { underline(it.body) }
      else { it.body }
    })
  }
  set figure(numbering: "1", gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [Figura])
  show figure.where(kind: table): set figure(supplement: [Tabla])
  show figure.where(kind: image): set figure.caption(position: if master { top } else { bottom })
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [: ])
  show figure.caption: c => block(width: 100%, above: 0pt, below: 0pt, sticky: true, {
    set par(first-line-indent: 0pt, justify: false, leading: 4pt)
    set text(size: 10pt, weight: if master or c.kind == table { "bold" } else { "regular" }, style: if not master and c.kind == table { "italic" } else { "normal" })
    align(if master { center } else { left }, c)
  })
  show figure: set block(above: lead, below: lead)
  set table(align: left + top, stroke: if master { .5pt } else { (x: none, y: .5pt) })
  show table.cell: set par(first-line-indent: 0pt, justify: false, leading: 3pt, spacing: 3pt)
  set math.equation(numbering: "(1)", supplement: [Ecuación])
  show footnote.entry: set text(size: 10pt)
  if has("introduction") { let slot-nodes=if slot("introduction").has("children"){slot("introduction").children}else{(slot("introduction"),)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if not slot-has-title{heading(level: 1)[Introducción]};slot("introduction") }
  if has("body") { slot("body") }
  if has("conclusions") { let section-content=slot("conclusions")
    let section-nodes=if section-content.has("children"){section-content.children}else{(section-content,)}
    let section-titled=section-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if section-titled{ {set heading(offset:if master{0}else{1});section-content} }else{heading(level: if master { 1 } else { 2 })[Conclusiones]; slot("conclusions")} }
  if has("bibliography") or has("bib_manual") {
    heading(level: 1)[Referencias bibliográficas]
    if has("bibliography") { render-bib(slot("bibliography"), size: 12pt, leading: 5pt, entry-spacing: 5pt, hanging-indent: 18pt) } else { slot("bib_manual") }
  }
  if has("appendix") {
    heading(level: 1, numbering: none)[Anexos]
    counter(heading).update(0)
    show heading.where(level: 1): it => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      block(width: 100%, above: lead, below: lead, sticky: true, text(weight: "bold")[Anexo #hnum(it): #it.body])
    }
    set heading(numbering: "A.1", supplement: [Anexo])
    set figure(numbering: n => [#numbering("A", counter(heading).get().first()).#n])
    set math.equation(numbering: n => [(#numbering("A", counter(heading).get().first()).#n)])
    let a = slot("appendix")
    let h = a.fields().at("children", default: (a,)).filter(x => x.func() == heading and x.depth == 1)
    if h.len() == 0 { heading(level: 1)[Anexo] }
    a
  }
}
