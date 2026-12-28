#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(continued: ("continua", "continuação", "conclusão"), repeat-caption: true)
  let value(k, default: "") = {
    let v = meta.at(k, default: default)
    if v in (none, "") { default } else { v }
  }
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors.map(a => a.name).sorted() } else { () }
  let degree = value("degree", default: "Mestre")
  let kind = if degree in ("Doutor", "Doutora") { "Tese" } else { "Dissertação" }
  let unit = value("unit")
  let city = value("city", default: "Niterói, RJ")
  let programme = value("programme")
  let year = value("year")
  let lead = 8.7pt
  let kw-separator = if value("keyword_punctuation", default: "current") == "manual" { ". " } else { "; " }
  let print = value("printing", default: "digital") == "duplex"
  let title-gap = 8.7pt
  let next() = pagebreak(weak: true)
  let centered(c, bold: false) = block(width: 100%, {
    set par(first-line-indent: 0pt, justify: false, spacing: lead)
    align(center, text(weight: if bold { "bold" } else { "regular" }, c))
  })
  let page-title(c) = block(width: 100%, sticky: true, above: 0pt, below: title-gap, {
    centered(c, bold: true)
  })
  let full-title() = [#upper(meta.title)#if value("subtitle") != "" { linebreak(); value("subtitle") }]
  let identifying() = [
    #kind apresentada #if programme != "" { [ao Programa de Pós-Graduação em #programme#if unit != "" { [ da #unit] } da] } else { [à] } Universidade Federal Fluminense, como requisito parcial à obtenção do título de #degree#if value("degree_name") != "" { [ em #value("degree_name")] }.#if value("area") != "" { [ Área de concentração: #value("area").] }
  ]
  set document(title: meta.title, author: authors)
  set text(font: if value("family", default: "serif") == "sans" { latin-sans } else { latin-serif }, size: 12pt, lang: "pt", region: "BR", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 1.5cm, all: true), justify: true, leading: lead, spacing: lead)
  show link: set text(fill: black)
  set page(paper: "a4", margin: (left: 3cm, top: 3cm, right: 2cm, bottom: 2cm), header: none, footer: none, numbering: none)
  {
    
    centered([UNIVERSIDADE FEDERAL FLUMINENSE])
    if unit != "" { centered(upper(unit)) }
    if programme != "" { centered(upper([PROGRAMA DE PÓS-GRADUAÇÃO EM #programme])) }
    v(1fr)
    for a in authors { centered(upper(a)) }
    v(1fr)
    centered(full-title())
    if value("volume") != "" { centered([Vol. #value("volume")]) }
    v(3fr)
    centered(upper(city))
    centered(year)
  }
  next()
  if has("errata") {
    page-title([ERRATA])
    slot("errata")
    next()
  }
  counter(page).update(1)
  {
    for a in authors { centered(upper(a)) }
    v(1.1fr)
    centered(full-title(), bold: true)
    if value("volume") != "" { centered([Vol. #value("volume")], bold: true) }
    v(1fr)
    align(right, block(width: 50%, {
      set par(first-line-indent: 0pt, justify: true, leading: 1.8pt, spacing: 1.8pt)
      identifying()
    }))
    v(1fr)
    if named and value("supervisor") != "" { centered([Orientador(a):]); centered(upper(value("supervisor"))) }
    if named and value("cosupervisor") != "" { centered([Coorientador(a):]); centered(upper(value("cosupervisor"))) }
    v(1fr)
    centered(city)
    centered(year)
  }
  next()
  // The library-provided catalogue card belongs on the reverse of the title leaf.
  if named and has("catalogue-card") {
    v(1fr)
    set text(size: 10pt)
    set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt)
    align(center, slot("catalogue-card"))
    next()
  }
  if named and has("approval-document") {
    slot("approval-document")
    next()
  } else if named and authors.len() > 0 {
    for a in authors { centered(upper(a)) }
    v(18pt)
    centered(full-title(), bold: true)
    if value("volume") != "" { centered([Vol. #value("volume")], bold: true) }
    v(20pt)
    align(right, block(width: 50%, {
      set par(first-line-indent: 0pt, justify: true, leading: 1.8pt, spacing: 1.8pt)
      identifying()
    }))
    v(24pt)
    if value("defense_date")!=""{[Aprovada em #value("defense_date").]}else{[Aprovada em #box(line(length:30mm,stroke:.4pt))]}
    v(24pt)
    centered([BANCA EXAMINADORA])
    if value("committee") != "" {
      for member in value("committee").split(";") {
        let parts = member.split("|")
        v(16pt)
        centered([#parts.at(0, default: "")#if parts.at(1, default: "") != "" { [ – #parts.at(1)] }])
      }
    }
    v(1fr)
    centered(city)
    centered(year)
    next()
  }
  if named and has("dedication") {
    v(1fr)
    align(right, block(width: 50%, {
      set par(first-line-indent: 0pt, justify: false)
      slot("dedication")
    }))
    next()
  }
  if named and (has("acknowledgements") or value("funding") != "") {
    page-title([AGRADECIMENTOS])
    if has("acknowledgements") { slot("acknowledgements") }
    if value("funding") != "" { parbreak(); value("funding") }
    next()
  }
  if has("epigraph") {
    v(1fr)
    align(right, block(width: 50%, {
      set par(first-line-indent: 0pt, justify: false)
      slot("epigraph")
    }))
    next()
  }
  if has("abstract") {
    page-title([RESUMO])
    set par(first-line-indent: 0pt, justify: true, leading: 1.8pt, spacing: 1.8pt)
    slot("abstract")
    if meta.keywords != "" { v(12pt); [*Palavras-chave:* #meta.keywords_list.join(kw-separator).] }
    next()
  }
  if has("abstract-en") {
    page-title([ABSTRACT])
    set par(first-line-indent: 0pt, justify: true, leading: 1.8pt, spacing: 1.8pt)
    set text(lang: "en")
    slot("abstract-en")
    if value("keywords_en") != "" { v(12pt); [*Keywords:* #meta.keywords_en_list.join(kw-separator).] }
    next()
  }
  context {
    let target = figure.where(kind: image, outlined: true)
    if query(target).len() > 0 {
      page-title([LISTA DE ILUSTRAÇÕES])
      set par(first-line-indent: 0pt, justify: false)
      outline(title: none, target: target)
      next()
    }
    if query(figure.where(kind: "quadro", outlined: true)).len() > 0 {
      page-title([LISTA DE QUADROS])
      set par(first-line-indent: 0pt, justify: false)
      outline(title: none, target: figure.where(kind: "quadro", outlined: true))
      next()
    }
    if query(figure.where(kind: table, outlined: true)).len() > 0 {
      page-title([LISTA DE TABELAS])
      set par(first-line-indent: 0pt, justify: false)
      outline(title: none, target: figure.where(kind: table, outlined: true))
      next()
    }
  }
  if has("abbreviations") {
    page-title([LISTA DE ABREVIATURAS E SIGLAS])
    show table: set text(size: 10pt)
  set table(align: left + top)
    slot("abbreviations")
    next()
  }
  if has("symbols") {
    page-title([LISTA DE SÍMBOLOS])
    show table: set text(size: 10pt)
  set table(align: left + top)
    slot("symbols")
    next()
  }
  let styl(h, c) = {
    if h.depth == 1 { strong(upper(c)) }
    else if h.depth == 2 { upper(c) }
    else if h.depth == 3 { strong(c) }
    else if h.depth == 4 { c }
    else { emph(c) }
  }
  context if query(heading.where(outlined: true)).len() > 0 {
    page-title([SUMÁRIO])
    set par(first-line-indent: 0pt, justify: false)
    show outline.entry: e => {
      let h = e.element
      let pref = if h.depth == 1 and h.supplement in ([APÊNDICE], [ANEXO]) { [#h.supplement #e.prefix() –] } else { e.prefix() }
      link(h.location(), e.indented(pref, [#styl(h, e.body()) #box(width: 1fr, e.fill) #e.page()]))
    }
    outline(title: none, depth: 5, indent: 0pt)
    next()
  }
  set page(margin: if print { (inside: 3cm, outside: 2cm, top: 3cm, bottom: 2cm) } else { (left: 3cm, right: 2cm, top: 3cm, bottom: 2cm) }, binding: left)
  set page(numbering: "1", header: context align(if print and calc.even(here().page()) { left } else { right }, text(size: 12pt, counter(page).display("1"))), header-ascent: 20pt)
  set par(first-line-indent: (amount: 1.5cm, all: true), spacing: lead)
  counter(heading).update(0)
  set heading(numbering: "1.1", supplement: [Seção])
  show heading: set text(size: 12pt, weight: "regular")
  let number(h) = context if h.numbering != none { numbering(h.numbering, ..counter(heading).at(h.location())) }
  show heading.where(level: 1): h => {
    next()
    block(width: 100%, above: 0pt, below: title-gap, sticky: true, {
      set par(first-line-indent: 0pt, justify: false)
      if h.numbering == none { centered(upper(h.body), bold: true) } else {
        grid(columns: (auto, 1fr), column-gutter: 4pt, align: left + top, strong(number(h)), strong(upper(h.body)))
      }
    })
  }
  let subsection(h) = block(width: 100%, sticky: true, above: title-gap, below: title-gap, {
    set par(first-line-indent: 0pt, justify: false)
    grid(columns: (auto, 1fr), column-gutter: 4pt, align: left + top, styl(h, number(h)), styl(h, h.body))
  })
  show heading.where(level: 2): subsection
  show heading.where(level: 3): subsection
  show heading.where(level: 4): subsection
  show heading.where(level: 5): subsection
  show quote.where(block: true): set block(inset: (left: 4cm))
  show quote.where(block: true): set text(size: 10pt)
  show quote.where(block: true): set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt)
  set footnote.entry(separator: line(length: 5cm, stroke: .4pt))
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 1.5pt, justify: false)
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [Figura])
  show figure.where(kind: table): set figure(supplement: [Tabela])
  show figure.where(kind: "quadro"): set figure(supplement: [Quadro])
  show figure.where(kind: "quadro"): set table(stroke: .4pt)
  show figure.where(kind: "quadro"): set block(breakable: true)
  show figure.caption: set text(size: 10pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 1.5pt, justify: true)
  set figure.caption(separator: [ – ])
  show figure.caption: set align(left)
  show figure.caption: set block(sticky: true)
  show figure.where(kind: image): set figure.caption(position: if value("figure_caption", default: "current") == "manual" { bottom } else { top })
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: "quadro"): set figure.caption(position: top)
  show figure: set block(above: lead, below: lead)
  show table: set text(size: 10pt)
  set table(align: left + top)
  show table.cell: set par(first-line-indent: 0pt, leading: 2pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [Equação])
  if has("introduction") { let slot-nodes=if slot("introduction").has("children"){slot("introduction").children}else{(slot("introduction"),)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if not slot-has-title{heading(level: 1)[Introdução]};slot("introduction") }
  if has("body") { slot("body") }
  if has("conclusions") { {
    let section-content = slot("conclusions")
    let section-nodes = if section-content.has("children") { section-content.children } else { (section-content,) }
    let section-titled = section-nodes.any(it => it.func() == heading and (it.fields().at("level", default: auto) == 1 or (it.fields().at("level", default: auto) == auto and it.fields().at("depth", default: 1) == 1)))
    if not section-titled { heading(level: 1)[Conclusão] }; section-content
  } }
  if has("bibliography") or has("bib_manual") {
    heading(level: 1, numbering: none, if value("bib_heading", default: "references") == "works" { [OBRAS CITADAS] } else { [REFERÊNCIAS] })
    if has("bibliography") {
      set par(justify: false)
      render-bib(slot("bibliography"), size: 12pt, leading: 1.8pt, entry-spacing: 20.7pt, hanging-indent: 0pt)
    } else {
      set par(first-line-indent: 0pt, justify: false, leading: 1.8pt, spacing: 20.7pt)
      slot("bib_manual")
    }
  }
  if has("consulted-works") {
    heading(level: 1, numbering: none)[OBRAS CONSULTADAS]
    set par(first-line-indent: 0pt, justify: false, leading: 1.8pt, spacing: 20.7pt)
    slot("consulted-works")
  }
  let append(k, label-text) = {
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: label-text)
    show heading.where(level: 1): h => {
      next()
      block(width: 100%, sticky: true, above: 0pt, below: lead, {
        set par(first-line-indent: 0pt, justify: false)
        centered([#label-text #number(h) – #upper(h.body)], bold: true)
      })
    }
    let a = slot(k)
    let tops = a.fields().at("children", default: (a,)).filter(x => x.func() == heading and x.depth == 1)
    if tops.len() == 0 { heading(level: 1)[Material complementar] }
    a
  }
  if has("appendix") { append("appendix", [APÊNDICE]) }
  if has("annex") { append("annex", [ANEXO]) }
  if has("glossary") { heading(level: 1, numbering: none)[GLOSSÁRIO]; slot("glossary") }
  if has("index") { heading(level: 1, numbering: none)[ÍNDICE]; slot("index") }
}
