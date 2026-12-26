#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let field(k, default: "") = {
    let value = meta.at(k, default: default)
    if value in (none, "") { default } else { value }
  }
  let slot(k) = slots.at(k, default: none)
  let filled(k) = slot(k) not in (none, [], [ ])
  let degree = field("degree", default: "bachelor")
  let bachelor = degree == "bachelor"
  let doctoral = degree == "doctoral"
  let named = not meta.is_blind
  let names = if named { meta.authors.map(author => author.name) } else { () }
  let author = names.join(", ")
  let supervisors = if named and not bachelor { field("advisors") } else { "" }
  let mode = field("tfg_mode", default: "experimental")
  let portfolio = bachelor and mode == "portfolio"
  let size = 12pt
  let pitch = 20.7pt
  let leading = pitch - size
  let next() = pagebreak(weak: true)
  set document(title: meta.title, author: names)
  set page(paper: "a4", margin: 25mm, numbering: none, header: none)
  set text(font: latin-serif, size: size, lang: "es", region: "ES", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: leading, spacing: leading, justify: true, first-line-indent: 0pt)
  show link: set text(fill: black)
  let cover-line(c, sz: 14pt, bold: false) = {
    set par(leading: 5pt, spacing: 5pt, justify: false)
    align(center, text(size: sz, weight: if bold { "bold" } else { "regular" }, c))
  }
  if doctoral and filled("cover-logo") {
    set figure(numbering: none, outlined: false)
    show figure: f => f.body
    align(center, block(width: 35mm, slot("cover-logo")))
    v(5mm)
  }
  cover-line([UNIVERSIDAD DE GRANADA], sz: 18pt, bold: true)
  if bachelor {
    cover-line([Facultad de Ciencias])
    v(15mm)
    cover-line([Trabajo Fin de Grado en Biología], sz: 18pt, bold: true)
    cover-line([Tipología: #if mode=="experimental" {"Experimental"} else if mode=="report" {"Informe"} else {"Portafolio"}])
    if field("code") != "" { cover-line([Código: #field("code")]) }
  } else if doctoral {
    if field("doctoral_school") != "" { cover-line(field("doctoral_school")) }
    if field("program") != "" { cover-line([Programa de Doctorado en #field("program")]) }
  } else {
    cover-line([Facultad de Ciencias])
    cover-line([Máster Universitario en Estadística Aplicada])
    v(12mm)
    cover-line([Trabajo Fin de Máster], sz: 18pt, bold: true)
  }
  v(1fr)
  cover-line(if portfolio { [Trabajo Fin de Grado: Portafolio de Competencias Transversales] } else { meta.title }, sz: 20pt, bold: true)
  if portfolio and field("portfolio_url") != "" {
    v(8mm)
    cover-line(link(field("portfolio_url")), sz: 12pt)
  }
  v(1fr)
  if named and author not in ("", none) { cover-line([Autoría: #author]) }
  if supervisors != "" { cover-line([Dirección: #supervisors]) }
  if doctoral { cover-line([TESIS DOCTORAL], sz: 16pt, bold: true) }
  if bachelor and field("year") != "" { cover-line([Curso académico: #field("year")]) }
  if not bachelor and field("date") != "" { cover-line([Granada, #field("date")]) }
  v(1fr)
  next()
  set heading(numbering: none)
  show heading: set text(size: 14pt, weight: "bold")
  show heading: set block(above: leading, below: leading, sticky: true)
  show heading: set par(leading: leading, spacing: leading, first-line-indent: 0pt, justify: false)
  let unnum(c, outlined: false) = heading(numbering: none, outlined: outlined, c)
  let section(k, c, outlined: false) = {
    if filled(k) {
      unnum(c, outlined: outlined)
      slot(k)
      next()
    }
  }
  set page(numbering: if bachelor { none } else { "i" }, number-align: center+bottom, footer-descent: 50%)
  if not bachelor {
    counter(page).update(1)
    if named {
      if doctoral { section("copyright-declaration", [Declaración de autoría]) }
      section("dedication", [Dedicatoria])
      section("acknowledgements", [Agradecimientos], outlined: doctoral)
    }
  }
  let toc() = {
    context if query(heading.where(outlined: true)).len() > 0 {
      unnum([Índice])
      outline(title: none, depth: 4, indent: auto)
      next()
    }
  }
  if bachelor { toc() }
  if filled("abstract") {
    unnum([Resumen], outlined: doctoral)
    slot("abstract")
    if not portfolio and meta.keywords_list.len() > 0 {
      let words = if bachelor { meta.keywords_list.sorted(key: w => lower(w)) } else { meta.keywords_list }
      parbreak()
      [*Palabras clave:* #words.join("; ")]
    }
    next()
  }
  if not bachelor {
    if filled("abstract-en") {
      unnum([Abstract], outlined: doctoral)
      slot("abstract-en")
      if meta.keywords_en_list.len() > 0 {
        parbreak()
        [*Keywords:* #meta.keywords_en_list.join("; ")]
      }
      next()
    }
    toc()
    if doctoral {
      for (target, title) in ((figure.where(kind: image), [Índice de figuras]), (figure.where(kind: table), [Índice de tablas])) {
        context if query(target).any(f => f.outlined) {
          unnum(title)
          outline(title: none, target: target)
          next()
        }
      }
    }
    section("symbols", [Abreviaturas])
  }
  set page(numbering: "1", number-align: center+bottom, footer-descent: 50%)
  counter(page).update(1)
  set heading(numbering: "1.1.")
  show heading.where(level: 2): set text(size: 12pt)
  show heading.where(level: 3): set text(size: 12pt, style: "italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)): set text(size: 12pt, weight: "regular", style: "italic")
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 1.5pt, spacing: 1.5pt)
  set footnote.entry(clearance: pitch)
  set table(align: left+top)
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [Figura])
  show figure.where(kind: table): set figure(supplement: [Tabla])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 10pt)
  show figure.caption: set par(leading: 1.5pt, spacing: 1.5pt, first-line-indent: 0pt, justify: false)
  show figure.caption.where(position: top): set block(sticky: true)
  show figure: set block(above: leading, below: leading)
  set math.equation(numbering: "(1)", supplement: [Ecuación])
  {
    set par(first-line-indent: (amount: 1cm, all: true))
    show table.cell: set par(first-line-indent: 0pt, spacing: leading)
    show footnote.entry: set par(first-line-indent: 0pt)
    show heading: set block(above: leading + pitch / 2, below: leading, sticky: true)
    slot("body")
  }
  if filled("bibliography") or slots.at("bib_entries", default: ()).len() > 0 {
    next()
    unnum([Referencias], outlined: true)
    render-bib(slot("bibliography"), size: 10pt, leading: 1.5pt, entry-spacing: 1.5pt, hanging-indent: 1.5em)
  }
  if filled("appendix") {
    next()
    unnum([Anexos], outlined: true)
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: [Anexo])
    slot("appendix")
  }
}
