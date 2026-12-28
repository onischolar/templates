#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(continued: ("(continua)", "(continuação)", "(conclusão)"))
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
  let city = value("city", default: "Recife")
  let programme = value("programme")
  let year = value("year")
  let lead = 8.7pt
  let article-mode = value("format", default: "traditional") == "article"
  let article-group = state("ufpe-article-group", none)
  let main-part = state("ufpe-main-part", true)
  let wording(c) = {
    if c.func() == text { c.text }
    else { c.fields().at("children", default: ()).map(wording).join("") }
  }
  let is-article(h) = lower(wording(h.body)).starts-with("artigo")
  let reset-illustrations() = {
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(figure.where(kind: "quadro")).update(0)
    counter(figure.where(kind: "grafico")).update(0)
    counter(figure.where(kind: "fluxograma")).update(0)
  }
  let next() = pagebreak(weak: true)
  let centered(c, bold: false) = block(width: 100%, {
    set par(first-line-indent: 0pt, justify: false, spacing: lead)
    align(center, text(weight: if bold { "bold" } else { "regular" }, c))
  })
  let page-title(c) = block(width: 100%, sticky: true, above: 0pt, below: lead, {
    centered(c, bold: true)
  })
  let full-title() = [#upper(meta.title)#if value("subtitle") != "" { [: #value("subtitle")] }]
  let identifying() = [
    #kind apresentada #if programme != "" { [ao Programa de Pós-Graduação em #programme da] } else { [à] } Universidade Federal de Pernambuco, como requisito parcial para obtenção do título de #degree#if value("degree_name") != "" { [ em #value("degree_name")] }.#if value("area") != "" { [ Área de concentração: #value("area").] }
  ]
  set document(title: meta.title, author: authors)
  set text(font: if value("family", default: "sans") == "sans" { ("Arial",)+latin-sans } else { latin-serif }, size: 12pt, lang: "pt", region: "BR", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 1.25cm, all: true), justify: true, leading: lead, spacing: lead)
  show link: set text(fill: black)
  set page(paper: "a4", margin: (left: 3cm, top: 3cm, right: 2cm, bottom: 2cm), header: none, footer: none, numbering: none)
  {
    if has("cover-logo") {
      align(center, {
        show image: set image(alt: "Brasão da Universidade Federal de Pernambuco")
        slot("cover-logo")
      })
    }
    if value("institution_header", default: "show") == "show" {
      centered([UNIVERSIDADE FEDERAL DE PERNAMBUCO], bold: true)
      if unit != "" { centered(upper(unit), bold: true) }
      if programme != "" { centered(upper([PROGRAMA DE PÓS-GRADUAÇÃO EM #programme]), bold: true) }
    }
    v(1.2fr)
    for a in authors { centered(upper(a), bold: true) }
    v(2fr)
    centered(full-title(), bold: true)
    v(3fr)
    centered(city)
    centered(year)
  }
  next()
  counter(page).update(1)
  {
    for a in authors { centered(upper(a), bold: true) }
    v(2fr)
    centered(full-title(), bold: true)
    v(.5fr)
    align(right, block(width: 50%, {
      set par(first-line-indent: 0pt, justify: true, leading: 1.8pt, spacing: 1.8pt)
      identifying()
    }))
    v(16pt)
    centered(if named and value("supervisor") != "" { [Orientador(a): #value("supervisor")] } else { [] })
    if named and value("cosupervisor") != "" { centered([Coorientador(a): #value("cosupervisor")]) }
    v(2fr)
    centered(city)
    centered(year)
  }
  next()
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
    for a in authors { centered(upper(a), bold: true) }
    v(16pt)
    centered(full-title(), bold: true)
    v(20pt)
    align(right, block(width: 50%, {
      set par(first-line-indent: 0pt, justify: true, leading: 1.8pt, spacing: 1.8pt)
      identifying()
    }))
    v(20pt)
    [Aprovada em #value("defense_date")]
    v(20pt)
    centered([BANCA EXAMINADORA], bold: true)
    if value("committee") != "" {
      for member in value("committee").split(";") {
        let parts = member.split("|")
        v(16pt)
        centered(parts.at(0, default: ""))
        if parts.at(1, default: "") != "" { centered(parts.at(1)) }
      }
    }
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
  if named and has("acknowledgements") {
    page-title([AGRADECIMENTOS])
    slot("acknowledgements")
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
    set par(first-line-indent: 0pt, justify: true, leading: lead, spacing: lead)
    if named and value("abstract_reference") != "" { value("abstract_reference"); parbreak() }
    slot("abstract")
    if meta.keywords != "" { v(12pt); [*Palavras-chave:* #meta.keywords_list.join("; ").] }
    next()
  }
  if has("abstract-en") {
    page-title([ABSTRACT])
    set par(first-line-indent: 0pt, justify: true, leading: lead, spacing: lead)
    set text(lang: "en")
    if named and value("abstract_en_reference") != "" { value("abstract_en_reference"); parbreak() }
    slot("abstract-en")
    if value("keywords_en") != "" { v(12pt); [*Keywords:* #meta.keywords_en_list.join("; ").] }
    next()
  }
  let illustration-list(target, title) = context {
    let fs = query(target).filter(f => main-part.at(f.location()))
    if fs.len() > 0 {
      page-title(title)
      set par(first-line-indent: 0pt, justify: false, leading: lead)
      let prior = ""
      for f in fs {
        let group = article-group.at(f.location())
        let label-text = if group == none { if kind == "Tese" { [TESE] } else { [DISSERTAÇÃO] } } else { group }
        if article-mode and label-text != prior {
          block(above: lead, below: lead, sticky: true, strong(label-text))
        }
        prior = label-text
        let num = numbering(f.numbering, ..counter(figure.where(kind: f.kind)).at(f.location()))
        let caption-title = f.caption.body
        link(f.location(), block(width: 100%, {
          grid(columns: (auto, 1fr, auto), column-gutter: 6pt, align: (left + top, left + top, right + top),
            [#f.supplement #num –], caption-title, str(counter(page).at(f.location()).first()))
        }))
      }
      next()
    }
  }
  illustration-list(figure.where(kind: image, outlined: true).or(figure.where(kind: "quadro", outlined: true)).or(figure.where(kind: "grafico", outlined: true)).or(figure.where(kind: "fluxograma", outlined: true)), [LISTA DE ILUSTRAÇÕES])
  illustration-list(figure.where(kind: table, outlined: true), [LISTA DE TABELAS])
  if has("abbreviations") {
    page-title([LISTA DE ABREVIATURAS E SIGLAS])
    set table(align: left + top)
    slot("abbreviations")
    next()
  }
  if has("symbols") {
    page-title([LISTA DE SÍMBOLOS])
    set table(align: left + top)
    slot("symbols")
    next()
  }
  let styl(h, c) = {
    if h.depth == 1 { strong(upper(c)) }
    else if h.depth == 2 { upper(c) }
    else if h.depth == 3 { strong(c) }
    else if h.depth == 4 { emph(c) }
    else { c }
  }
  context if query(heading.where(outlined: true)).len() > 0 {
    page-title([SUMÁRIO])
    set par(first-line-indent: 0pt, justify: false)
    let special(h) = h.depth == 1 and h.supplement in ([APÊNDICE], [ANEXO])
    let visible(h) = not (article-mode and h.depth > 1 and article-group.at(h.location()) != none)
    let numbered = query(heading.where(outlined: true)).filter(h => h.numbering != none and not special(h) and visible(h))
    let widths = numbered.map(h => measure(numbering(h.numbering, ..counter(heading).at(h.location()))).width)
    let prefix-width = if widths.len() > 0 { calc.max(..widths) } else { 0pt }
    show outline.entry: e => {
      let h = e.element
      if not visible(h) { return [] }
      let prefix = if h.numbering != none and not special(h) { e.prefix() } else { [] }
      let title = if special(h) { [#h.supplement #e.prefix() – #e.body()] } else { e.body() }
      link(h.location(), grid(columns: (prefix-width, 1fr), column-gutter: 3pt, align: left + top, prefix, [#styl(h,title) #box(width: 1fr) #e.page()]))
    }
    outline(title: none, depth: 5, indent: 0pt)
    next()
  }
  set page(numbering: "1", header: context align(right, text(size: 10pt, counter(page).display("1"))), header-ascent: 22pt)
  set par(first-line-indent: (amount: 1.25cm, all: true), spacing: lead)
  counter(heading).update(0)
  set heading(numbering: "1.1", supplement: [Seção])
  show heading: set text(size: 12pt, weight: "regular")
  let number(h) = context if h.numbering != none { numbering(h.numbering, ..counter(heading).at(h.location())) }
  show heading.where(level: 1): h => {
    next()
    if article-mode and h.numbering != none {
      if is-article(h) {
        article-group.update(upper(h.body))
        reset-illustrations()
      } else { article-group.update(none) }
    }
    block(width: 100%, above: 0pt, below: lead, sticky: true, {
      set par(first-line-indent: 0pt, justify: false)
      if h.numbering == none { centered(upper(h.body), bold: true) } else { strong[#number(h) #upper(h.body)] }
    })
  }
  let subsection(h) = block(width: 100%, sticky: true, above: lead, below: lead, {
    set par(first-line-indent: 0pt, justify: false)
    styl(h, [#number(h) #h.body])
  })
  show heading.where(level: 2): subsection
  show heading.where(level: 3): subsection
  show heading.where(level: 4): subsection
  show heading.where(level: 5): subsection
  show quote.where(block: true): set block(inset: (left: 4cm))
  show quote.where(block: true): set text(size: 10pt)
  show quote.where(block: true): set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 1.5pt, justify: false)
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [Figura])
  show figure.where(kind: table): set figure(supplement: [Tabela])
  show figure.where(kind: "quadro"): set figure(supplement: [Quadro])
  show figure.where(kind: "quadro"): set table(stroke: .4pt)
  show figure.where(kind: "quadro"): set block(breakable: true)
  show figure.where(kind: "grafico"): set figure(supplement: [Gráfico])
  show figure.where(kind: "fluxograma"): set figure(supplement: [Fluxograma])
  show figure.caption: set text(size: 10pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 1.5pt, justify: false)
  show figure.caption: c => context block(width: 100%, sticky: true, {
    align(center, [#c.supplement #c.counter.display(c.numbering) – #c.body])
  })
  show figure.where(kind: image): set figure.caption(position: top)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: "quadro"): set figure.caption(position: top)
  show figure.where(kind: "grafico"): set figure.caption(position: top)
  show figure.where(kind: "fluxograma"): set figure.caption(position: top)
  show figure: set block(above: lead, below: lead)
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
    if not section-titled { heading(level: 1)[Considerações finais] }; section-content
  } }
  main-part.update(if value("appendix_lists", default: "auto") == "include" { true } else if value("appendix_lists", default: "auto") == "exclude" { false } else { not article-mode })
  if has("bibliography") or has("bib_manual") {
    heading(level: 1, numbering: none)[REFERÊNCIAS]
    if has("bibliography") {
      set par(justify: false)
      render-bib(slot("bibliography"), size: 12pt, leading: 1.8pt, entry-spacing: 13.8pt, hanging-indent: 0pt)
    } else {
      set par(first-line-indent: 0pt, justify: false, leading: 1.8pt, spacing: 13.8pt)
      slot("bib_manual")
    }
  }
  if has("glossary") {
    heading(level: 1, numbering: none)[GLOSSÁRIO]
    slot("glossary")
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
  if has("index") { heading(level: 1, numbering: none)[ÍNDICE]; slot("index") }
}
