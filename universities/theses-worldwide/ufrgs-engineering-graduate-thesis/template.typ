#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(continued: (none, "continuação", "conclusão"), repeat-caption: true)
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
  let city = value("city", default: "Porto Alegre")
  let programme = value("programme")
  let year = value("year")
  let lead = 8.7pt
  let next() = pagebreak(weak: true)
  let centered(c, bold: false) = block(width: 100%, {
    set par(first-line-indent: 0pt, justify: false)
    align(center, text(weight: if bold { "bold" } else { "regular" }, c))
  })
  let page-title(c) = block(width: 100%, sticky: true, above: 0pt, below: lead, {
    centered(c, bold: true)
  })
  let identifying() = [
    #kind submetida #if programme != "" { [ao Programa de Pós-Graduação em #programme da] } else { [à] } Universidade Federal do Rio Grande do Sul, como requisito parcial à obtenção do título de #degree#if value("degree_name") != "" { [ em #value("degree_name")] }#if value("modality") != "" { [, modalidade #value("modality")] }#if value("area") != "" { [, área de concentração #value("area")] }.
  ]
  set document(title: meta.title, author: authors)
  set text(font: if value("family", default: "sans") == "sans" { latin-sans } else { latin-serif }, size: 12pt, lang: "pt", region: "BR", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 1.25cm, all: true), justify: true, leading: lead, spacing: lead)
  show link: set text(fill: black)
  set page(paper: "a4", margin: (left: 3cm, top: 3cm, right: 2cm, bottom: 2cm), header: none, footer: none, numbering: none)
  {
    v(24pt)
    centered([UNIVERSIDADE FEDERAL DO RIO GRANDE DO SUL])
    centered([ESCOLA DE ENGENHARIA])
    if programme != "" { centered([PROGRAMA DE PÓS-GRADUAÇÃO EM #upper(programme)]) }
    v(2fr)
    for a in authors { centered(upper(a)) }
    v(2fr)
    centered([#upper(meta.title)#if value("subtitle") != "" { value("subtitle_separator", default: ":") }])
    if value("subtitle") != "" { centered(value("subtitle")) }
    if value("volume") != "" { centered(value("volume")) }
    v(3fr)
    centered(upper(city))
    centered(year)
  }
  next()
  counter(page).update(1)
  {
    for a in authors { centered(upper(a)) }
    v(1fr)
    centered([#upper(meta.title)#if value("subtitle") != "" { value("subtitle_separator", default: ":") }])
    if value("subtitle") != "" { centered(value("subtitle")) }
    v(1fr)
    if value("volume") != "" { align(left, value("volume")) }
    align(right, block(width: 50%, {
      set align(left)
      set par(first-line-indent: 0pt, justify: true, leading: 1.8pt, spacing: 1.8pt)
      identifying()
    }))
    v(1fr)
    set par(first-line-indent: 0pt, justify: false)
    if named and value("supervisor") != "" { centered([Orientador(a): #value("supervisor")]) }
    if named and value("cosupervisor") != "" { centered([Coorientador(a): #value("cosupervisor")]) }
    v(2fr)
    centered(city)
    centered(year)
  }
  next()
  if named and has("catalogue-card") {
    set par(first-line-indent: 0pt, justify: false, leading: 2pt, spacing: 2pt)
    [UNIVERSIDADE FEDERAL DO RIO GRANDE DO SUL]
    parbreak()
    [ESCOLA DE ENGENHARIA]
    if programme != "" { parbreak(); [PROGRAMA DE PÓS-GRADUAÇÃO EM #upper(programme)] }
    if value("officers") != "" {
      for entry in value("officers").split(";") { parbreak(); entry }
    }
    v(1fr)
    align(center, block(width: 80%, {
      set par(first-line-indent: 0pt, leading: 1.5pt)
      set text(size: 10pt)
      slot("catalogue-card")
    }))
    next()
  }
  if named and authors.len() > 0 {
    centered(upper(authors.join("; ")))
    v(22pt)
    centered([#upper(meta.title)#if value("subtitle") != "" { value("subtitle_separator", default: ":") }])
    if value("subtitle") != "" { centered(value("subtitle")) }
    v(22pt)
    align(right, block(width: 50%, {
      set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt, justify: true)
      [Esta #lower(kind) foi analisada e julgada adequada para a obtenção do título de #degree#if value("degree_name") != "" { [ em #value("degree_name")] } e aprovada em sua forma final pelo Orientador e pela Banca Examinadora designada pelo Programa de Pós-Graduação#if programme != "" { [ em #programme] } da Universidade Federal do Rio Grande do Sul.]
    }))
    v(18pt)
    let signature(n) = block(width: 100%, above: 8pt, below: 8pt, {
      align(center, {
        line(length: 55%, stroke: .4pt)
        linebreak()
        n
      })
    })
    if value("supervisor") != "" { signature([#value("supervisor") – Orientador(a)]) }
    if value("coordinator") != "" { signature([#value("coordinator") – Coordenador(a)]) }
    centered([Aprovado em: #value("defense_date")])
    v(10pt)
    [BANCA EXAMINADORA]
    if value("committee") != "" {
      for member in value("committee").split(";") {
        let fields = member.split("|")
        block(width: 100%, above: 8pt, below: 8pt, {
          set par(first-line-indent: 0pt, justify: false, leading: 1.8pt)
          [#fields.at(0, default: "") #if fields.at(1, default: "") != "" { [– #fields.at(1)] }]
          linebreak()
          line(length: 60%, stroke: .4pt)
        })
      }
    }
    next()
  }
  if named and has("dedication") {
    v(1fr)
    align(right, block(width: 60%, {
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
    align(right, block(width: 55%, {
      set par(first-line-indent: 0pt, justify: false)
      slot("epigraph")
    }))
    next()
  }
  if has("abstract") {
    page-title([RESUMO])
    set par(first-line-indent: 0pt, justify: true, leading: lead, spacing: lead)
    slot("abstract")
    if meta.keywords != "" { v(12pt); [*Palavras-chave:* #meta.keywords_list.join("; ").] }
    next()
  }
  if has("abstract-en") {
    page-title([ABSTRACT])
    set par(first-line-indent: 0pt, justify: true, leading: lead, spacing: lead)
    set text(lang: "en")
    slot("abstract-en")
    if value("keywords_en") != "" { v(12pt); [*Keywords:* #meta.keywords_en_list.join("; ").] }
    next()
  }
  context {
    let target = figure.where(kind: image, outlined: true).or(figure.where(kind: "quadro", outlined: true))
    if query(target).len() > 0 {
      page-title([LISTA DE ILUSTRAÇÕES])
      set par(first-line-indent: 0pt, justify: false)
      outline(title: none, target: target)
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
    page-title([LISTA DE SIGLAS])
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
    else if h.depth == 4 { strong(emph(c)) }
    else if h.depth == 5 { emph(c) }
    else { c }
  }
  context if query(heading.where(outlined: true)).len() > 0 {
    page-title([SUMÁRIO])
    set par(first-line-indent: 0pt, justify: false)
    let numbered = query(heading.where(outlined: true)).filter(h => h.numbering != none and h.depth <= int(value("toc_depth", default: "3")) and not (h.depth == 1 and h.supplement in ([APÊNDICE], [ANEXO])))
    let widths = numbered.map(h => measure(styl(h, numbering(h.numbering, ..counter(heading).at(h.location())))).width)
    let prefix-width = if widths.len() > 0 { calc.max(..widths) } else { 0pt }
    show outline.entry: e => {
      let h = e.element
      let appendix = h.depth == 1 and h.supplement in ([APÊNDICE], [ANEXO])
      let prefix = if h.numbering != none and not appendix { styl(h, e.prefix()) } else { [] }
      let title = if appendix { styl(h, [#upper(h.supplement) #e.prefix() – #e.body()]) } else { styl(h, e.body()) }
      if h.numbering == none or appendix { return link(h.location(), block(width: 100%, [#title #box(width: 1fr, e.fill) #e.page()])) }
      link(h.location(), grid(columns: (prefix-width, 1fr), column-gutter: 3pt, align: left + top, prefix, [#title #box(width: 1fr, e.fill) #e.page()]))
    }
    outline(title: none, depth: int(value("toc_depth", default: "3")), indent: 0pt)
    next()
  }
  set page(numbering: "1", header: context align(right, text(size: 10pt, counter(page).display("1"))), header-ascent: 22pt)
  counter(heading).update(0)
  set heading(numbering: "1.1", supplement: [Seção])
  show heading: set text(size: 12pt, weight: "regular")
  let number(h) = context if h.numbering != none { numbering(h.numbering, ..counter(heading).at(h.location())) }
  show heading.where(level: 1): h => {
    next()
    counter(footnote).update(0)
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
  show quote.where(block: true): set text(size: 11pt)
  show quote.where(block: true): set block(above: 2 * lead, below: 2 * lead)
  show quote.where(block: true): set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 1.5pt, justify: false)
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [Figura])
  show figure.where(kind: table): set figure(supplement: [Tabela])
  show figure.where(kind: "quadro"): set figure(supplement: [Quadro])
  show figure.where(kind: "quadro"): set table(stroke: .4pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 1.8pt, justify: false)
  show figure.caption: c => context block(width: 100%, sticky: true, {
    align(center, [#c.supplement #c.counter.display(c.numbering) – #c.body])
  })
  show figure.where(kind: image): set figure.caption(position: top)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: "quadro"): set figure.caption(position: top)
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
    if not section-titled { heading(level: 1)[Conclusão] }; section-content
  } }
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
  if has("suggested-reading") {
    heading(level: 1, numbering: none)[LEITURAS SUGERIDAS]
    set par(first-line-indent: 0pt, justify: false, leading: 1.8pt, spacing: 13.8pt)
    slot("suggested-reading")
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
