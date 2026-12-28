#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(continued: ("(continua)", "(continuação)", "(conclusão)"), repeat-caption: true)
  let val(k, fallback: "") = {
    let v = meta.at(k, default: fallback)
    if v in (none, "") { fallback } else { v }
  }
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [], [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors.map(a => a.name) } else { () }
  let degree = val("degree", fallback: "Mestre")
  let doctor = degree in ("Doutor", "Doutora")
  let kind = if doctor { "Tese" } else { "Dissertação" }
  let unit = val("unit")
  let field = val("degree_name")
  let area = val("area")
  let city = val("city", fallback: "São Paulo")
  let year = val("year")
  let lead = 8.7pt
  let pitch = 20.7pt
  let section-gap = 1.5cm
  let next() = pagebreak(weak: true)
  let centered(c, bold: false) = block(width: 100%, above: 0pt, below: 0pt, {
    set par(first-line-indent: 0pt, justify: false, leading: lead)
    align(center, text(weight: if bold { "bold" } else { "regular" }, c))
  })
  let front-title(c) = block(width: 100%, above: 0pt, below: lead, sticky: true, {
    set par(first-line-indent: 0pt, justify: false)
    align(center, strong(c))
  })
  let nature() = [
    #kind apresentada #if unit != "" { [à #unit da] } else { [à] } Universidade de São Paulo para obtenção do título de #degree
    #if field != "" { [ em #field] }.
  ]
  let cite-ident(title) = {
    if named and authors.len() > 0 { [#authors.join("; "). ] }
    strong(title)
    [.#if year != "" { [ #year.] } #kind (#if doctor { [Doutorado] } else { [Mestrado] }#if field != "" { [ em #field] }) – #if unit != "" { [#unit, ] }Universidade de São Paulo, #city#if year != "" { [, #year] }.]
  }
  set document(title: meta.title, author: authors)
  set text(font: if val("family", fallback: "serif") == "sans" { latin-sans } else { latin-serif }, size: 12pt, lang: "pt", region: "BR", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, first-line-indent: (amount: 1.25cm, all: true), leading: lead, spacing: lead)
  show link: set text(fill: black)
  set page(paper: "a4", margin: (left: 3cm, top: 3cm, right: 2cm, bottom: 2cm), header: none, footer: none, numbering: none)
  // External cover is not counted in the manuscript pagination.
  {
    centered([UNIVERSIDADE DE SÃO PAULO])
    if unit != "" { centered(upper(unit)) }
    v(1fr)
    if named { for a in authors { centered(a) } }
    v(1fr)
    centered(meta.title, bold: true)
    v(2fr)
    centered(city)
    centered(year)
  }
  next()
  // Inner title leaf is the first counted page.
  counter(page).update(1)
  {
    if named { for a in authors { centered(upper(a)) } }
    v(1fr)
    centered(meta.title, bold: true)
    v(1fr)
    centered(val("version", fallback: "Versão Original"))
    v(1fr)
    align(right, block(width: 50%, {
      set align(left)
      set par(first-line-indent: 0pt, justify: true, leading: 1.8pt, spacing: 1.8pt)
      nature()
      if area != "" { parbreak(); [Área de Concentração: #area] }
      if named and val("supervisor") != "" { parbreak(); [#val("advisor_label", fallback: "Orientador/a"): #val("supervisor")] }
      if named and val("cosupervisor") != "" { parbreak(); [Coorientador/a: #val("cosupervisor")] }
    }))
    v(1fr)
    centered(city)
    centered(year)
  }
  next()
  if named and has("catalogue-card") {
    v(1fr)
    set text(size: 10pt)
    set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt)
    s("catalogue-card")
    next()
  }
  if has("errata") and val("version", fallback: "Versão Original") == "Versão Original" {
    front-title([ERRATA])
    set par(first-line-indent: 0pt, justify: false, leading: 3pt, spacing: 3pt)
    set table(align: left + top)
    s("errata")
    next()
  }
  if named and authors.len() > 0 and (val("committee") != "" or val("committee_count", fallback: "3") != "0") {
    {
      set par(first-line-indent: 0pt, justify: false)
      [Nome: #authors.join("; ")]
      parbreak()
      [Título: #meta.title]
      parbreak()
      nature()
      if area != "" { parbreak(); [Área de Concentração: #area] }
      v(15pt)
      [Aprovado em: #val("defense_date")]
      v(15pt)
      centered([Banca Examinadora], bold: true)
      v(5pt)
      let rows = if val("committee") != "" { val("committee").split(";") } else { range(int(val("committee_count", fallback: "3"))).map(_ => "") }
      for row in rows {
        let x = row.split("|")
        block(width: 100%, above: 8pt, below: 8pt, {
          grid(columns: (auto, 1fr), column-gutter: 6pt, row-gutter: 5pt, align: left + top,
            if x.at(0, default: "") == "" { [Prof. Dr./Profa. Dra.] } else { [] }, [#x.at(0, default: "") #box(width: 1fr, line(length:100%, stroke:.4pt))],
            [Instituição:], [#x.at(1, default: "") #box(width: 1fr, line(length:100%, stroke:.4pt))],
            [Julgamento:], [#x.at(2, default: "") #box(width: 1fr, line(length:100%, stroke:.4pt))])
        })
      }
    }
    next()
  }
  if named and has("dedication") {
    v(1fr)
    align(right, block(width: 60%, {
      set par(first-line-indent: 0pt)
      s("dedication")
    }))
    next()
  }
  if named and has("acknowledgements") {
    front-title([AGRADECIMENTOS])
    s("acknowledgements")
    next()
  }
  if has("epigraph") {
    v(1fr)
    align(right, block(width: 60%, {
      set par(first-line-indent: 0pt)
      s("epigraph")
    }))
    next()
  }
  if has("abstract") {
    front-title([RESUMO])
    set par(first-line-indent: 0pt)
    cite-ident(meta.title)
    parbreak()
    s("abstract")
    if meta.keywords != "" { parbreak(); [*Palavras-chave:* #meta.keywords_list.join(". ").] }
    next()
  }
  if has("abstract-en") {
    front-title([ABSTRACT])
    set text(lang: "en", region: "US")
    set par(first-line-indent: 0pt)
    cite-ident(val("title_en", fallback: meta.title))
    parbreak()
    s("abstract-en")
    if val("keywords_en") != "" { parbreak(); [*Keywords:* #meta.keywords_en_list.join(". ").] }
    next()
  }
  context {
    if query(figure.where(kind: image, outlined: true)).len() > 0 {
      front-title([LISTA DE FIGURAS])
      set par(first-line-indent: 0pt, justify: false, leading: 4pt, spacing: 5pt)
      show outline.entry: e => link(e.element.location(), e.indented(e.prefix(), [– #e.body() #box(width: 1fr, e.fill) #str(e.element.location().page() - 1)]))
      outline(title: none, target: figure.where(kind: image, outlined: true))
      next()
    }
    if query(figure.where(kind: table, outlined: true)).len() > 0 {
      front-title([LISTA DE TABELAS])
      set par(first-line-indent: 0pt, justify: false, leading: 4pt, spacing: 5pt)
      show outline.entry: e => link(e.element.location(), e.indented(e.prefix(), [– #e.body() #box(width: 1fr, e.fill) #str(e.element.location().page() - 1)]))
      outline(title: none, target: figure.where(kind: table, outlined: true))
      next()
    }
  }
  context {
    if query(figure.where(kind: "quadro", outlined: true)).len() > 0 {
      front-title([LISTA DE QUADROS])
      set par(first-line-indent: 0pt, justify: false, leading: 4pt, spacing: 5pt)
      show outline.entry: e => link(e.element.location(), e.indented(e.prefix(), [– #e.body() #box(width: 1fr, e.fill) #str(e.element.location().page() - 1)]))
      outline(title: none, target: figure.where(kind: "quadro", outlined: true))
      next()
    } else if has("list-quadros") {
      front-title([LISTA DE QUADROS])
      s("list-quadros")
      next()
    }
  }
  if has("abbreviations") { front-title([LISTA DE ABREVIATURAS E SIGLAS]); set table(align: left + top); s("abbreviations"); next() }
  if has("symbols") { front-title([LISTA DE SÍMBOLOS]); set table(align: left + top); s("symbols"); next() }
  context if query(heading.where(outlined: true)).len() > 0 {
    front-title([SUMÁRIO])
    set par(first-line-indent: 0pt, justify: false, leading: 5pt, spacing: 5pt)
    let styl(h, c) = if h.depth == 1 { strong(if h.numbering == none { c } else { upper(c) }) } else if h.depth == 2 { strong(c) } else if h.depth == 3 { emph(c) } else { c }
    let numbered = query(heading.where(outlined: true)).filter(h => h.numbering != none and not (h.depth == 1 and h.supplement in ([APÊNDICE], [ANEXO])))
    let widths = numbered.map(h => measure(styl(h, numbering(h.numbering, ..counter(heading).at(h.location())))).width)
    let prefix-width = if widths.len() > 0 { calc.max(..widths) } else { 0pt }
    show outline.entry: e => {
      let h = e.element
      let appendix = h.depth == 1 and h.supplement in ([APÊNDICE], [ANEXO])
      let prefix = if h.numbering != none and not appendix { styl(h, e.prefix()) } else { [] }
      let title = if appendix { styl(h, [#upper(h.supplement) #e.prefix() – #e.body()]) } else { styl(h, e.body()) }
      link(h.location(), grid(columns: (prefix-width, 1fr), column-gutter: 3pt, align: left + top, prefix, [#title #box(width: 1fr, e.fill) #str(h.location().page() - 1)]))
    }
    outline(title: none, depth: 5, indent: 0pt)
    next()
  }
  // Digital format is continuous, starting with actual counted title page.
  set page(numbering: "1", header: context align(right, text(size: 10pt, str(here().page() - 1))), header-ascent: 10pt)
  counter(heading).update(0)
  set heading(numbering: "1.1", supplement: [Seção])
  show heading: set text(size: 12pt, weight: "regular")
  let num(h) = context if h.numbering != none { numbering(h.numbering, ..counter(heading).at(h.location())) }
  show heading.where(level: 1): h => {
    next()
    block(width: 100%, above: 0pt, below: section-gap, sticky: true, {
      set par(first-line-indent: 0pt, justify: false)
      if h.numbering == none { align(center, strong(upper(h.body))) } else { strong[#num(h) #upper(h.body)] }
    })
  }
  show heading.where(level: 2): h => block(width: 100%, above: section-gap, below: section-gap, sticky: true, {
    set par(first-line-indent: 0pt, justify: false)
    strong[#num(h) #h.body]
  })
  show heading.where(level: 3): h => block(width: 100%, above: section-gap, below: section-gap, sticky: true, {
    set par(first-line-indent: 0pt, justify: false)
    emph[#num(h) #h.body]
  })
  show heading.where(level: 4): h => block(width: 100%, above: section-gap, below: section-gap, sticky: true, {
    set par(first-line-indent: 0pt, justify: false)
    [#num(h) #h.body]
  })
  show heading.where(level: 5): h => block(width: 100%, above: section-gap, below: section-gap, sticky: true, {
    set par(first-line-indent: 0pt, justify: false)
    [#num(h) #emph(h.body)]
  })
  show quote.where(block: true): set block(inset: (left: 4cm))
  show quote.where(block: true): set text(size: 10pt)
  show quote.where(block: true): set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt)
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: table): set figure(supplement: [Tabela])
  show figure.where(kind: image): set figure(supplement: [Figura])
  show figure.where(kind: "quadro"): set figure(supplement: [Quadro])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: top)
  show figure.where(kind: "quadro"): set figure.caption(position: top)
  show figure.caption: c => context block(width: 100%, sticky: true, {
    set text(size: 11pt)
    set par(justify: false, first-line-indent: 0pt, leading: 2pt)
    align(center, [#c.supplement #c.counter.display(c.numbering) – #c.body])
  })
  show figure: set block(above: lead, below: lead)
  set table(align: left + top)
  show table.cell: set text(size: 11pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [Equação])
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 1.5pt, justify: false)
  if has("introduction") { let slot-nodes=if s("introduction").has("children"){s("introduction").children}else{(s("introduction"),)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if not slot-has-title{heading(level: 1)[Introdução]};s("introduction") }
  if has("body") { s("body") }
  if has("conclusions") { {
    let section-content = s("conclusions")
    let section-nodes = if section-content.has("children") { section-content.children } else { (section-content,) }
    let section-titled = section-nodes.any(it => it.func() == heading and (it.fields().at("level", default: auto) == 1 or (it.fields().at("level", default: auto) == auto and it.fields().at("depth", default: 1) == 1)))
    if not section-titled { heading(level: 1)[Conclusão] }; section-content
  } }
  if has("recommendations") { heading(level: 1)[Recomendações]; s("recommendations") }
  if has("bibliography") or has("bib_manual") {
    heading(level: 1, numbering: none)[REFERÊNCIAS]
    if has("bibliography") {
      set par(justify: false)
      render-bib(s("bibliography"), size: 12pt, leading: 1.8pt, entry-spacing: 13.8pt, hanging-indent: 0pt)
    }
    else { set par(first-line-indent: 0pt, justify: false, leading: 1.8pt, spacing: 13.8pt); s("bib_manual") }
  }
  if has("glossary") {
    heading(level: 1, numbering: none)[GLOSSÁRIO]
    set par(first-line-indent: 0pt)
    s("glossary")
  }
  let appendix-part(k, label-text) = {
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: label-text)
    show heading.where(level: 1): h => {
      next()
      block(width: 100%, above: 0pt, below: section-gap, sticky: true, {
        set par(first-line-indent: 0pt, justify: false)
        align(center, strong[#label-text #num(h) – #upper(h.body)])
      })
    }
    let a = s(k)
    let tops = a.fields().at("children", default: (a,)).filter(x => x.func() == heading and x.depth == 1)
    if tops.len() == 0 { heading(level: 1)[Material complementar] }
    a
  }
  if has("appendix") { appendix-part("appendix", [APÊNDICE]) }
  if has("annex") { appendix-part("annex", [ANEXO]) }
}
