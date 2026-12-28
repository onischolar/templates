#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(continued: ("(continua)", "(continuação)", "(conclusão)"), repeat-caption: true, table-align: left)
  let val(k, default: "") = {
    let x = meta.at(k, default: default)
    if x in (none, "") { default } else { x }
  }
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [], [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors.map(a => a.name).slice(0, calc.min(1, meta.authors.len())) } else { () }
  let author = authors.at(0, default: "")
  let degree = val("degree", default: "Mestre")
  let kind = if degree in ("Doutor", "Doutora") { "Tese" } else { "Dissertação" }
  let programme = val("programme")
  let unit = val("unit")
  let city = val("city", default: "Itajaí")
  let lead = 8.7pt
  let single = 1.8pt
  let first-indent = 1.25cm
  let digital = val("print_mode", default: "digital") == "digital"
  let duplex = val("print_mode") == "anverso-verso"
  let next() = pagebreak(weak: true)
  let recto() = if duplex { pagebreak(weak: true, to: "odd") } else { next() }
  let centered(c, size: 12pt, weight: "regular") = block(width: 100%, {
    set par(first-line-indent: 0pt, justify: false, leading: lead, spacing: single)
    align(center, text(size: size, weight: weight, c))
  })
  let page-title(c) = block(width: 100%, sticky: true, below: lead, centered(c, weight: "bold"))
  let full-title() = {
    centered([#upper(meta.title)#if val("subtitle") != "" { [:] }], weight: "bold")
    if val("subtitle") != "" { centered(val("subtitle")) }
  }
  let nature = [#kind apresentada #if programme != "" { [ao Programa de Pós-Graduação em #programme da] } else { [à] } Universidade do Vale do Itajaí (UNIVALI)#if unit != "" { [, #unit] }, para obtenção do título de #degree#if val("degree_field") != "" { [ em #val("degree_field")] }#if val("concentration") != "" { [. Área de concentração: #val("concentration")] }.]
  set document(title: meta.title, author: authors)
  set text(font: if val("family", default: "Times New Roman") == "Arial" { ("Arial",) + latin-sans } else { ("Times New Roman",) + latin-serif }, size: 12pt, lang: "pt", region: "BR", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: first-indent, all: true), justify: true, leading: lead, spacing: lead)
  show link: set text(fill: black)
  set page(paper: "a4", margin: (left: 3cm, top: 3cm, right: 2cm, bottom: 2cm), numbering: none)
  centered([UNIVERSIDADE DO VALE DO ITAJAÍ])
  if unit != "" { centered(upper(unit)) }
  if programme != "" { centered(upper([Programa de Pós-Graduação em #programme]), weight: "bold") }
  v(.37fr)
  centered(upper(author), weight: "bold")
  v(1fr)
  full-title()
  if val("volume") != "" { centered(val("volume")) }
  v(2.5fr)
  centered(city)
  centered(val("year"))
  next()
  counter(page).update(1)
  centered(upper(author))
  v(1.5fr)
  full-title()
  if val("volume") != "" { centered(val("volume")) }
  v(.8fr)
  align(right, block(width: 50%, {
    set align(left)
    set text(hyphenate: false)
    set par(first-line-indent: 0pt, leading: single, spacing: single, justify: true)
    nature
    parbreak()
    set par(justify: false)
    if named and val("advisor") != "" { parbreak(); v(13.8pt); [Orientador(a): #val("advisor")] }
    if named and val("coadvisor") != "" { parbreak(); v(8pt); [Coorientador(a): #val("coadvisor")] }
  }))
  v(1fr)
  centered(city)
  centered(val("year"))
  next()
  if named and has("catalogue-card") {
    v(1fr)
    align(center, block(width: 12.5cm, {
      set text(size: 10pt)
      set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt)
      s("catalogue-card")
    }))
    next()
    if not digital { counter(page).update(n => n - 1) }
  }
  if duplex { recto() }
  if has("errata") {
    page-title([ERRATA])
    s("errata")
    recto()
  }
  if named and has("approval") {
    show figure: it => it.body
    s("approval")
    recto()
  } else if named and author != "" {
    centered(upper(author))
    v(42pt)
    full-title()
    v(30pt)
    align(right, block(width: 50%, {
      set align(left)
      set text(hyphenate: false)
      set par(first-line-indent: 0pt, leading: single, spacing: single, justify: true)
      [Esta #lower(kind) foi julgada adequada para a obtenção do título de #degree#if val("degree_field") != "" { [ em #val("degree_field")] } e aprovada #if programme != "" { [pelo Programa de Pós-Graduação em #programme da] } else { [pela] } Universidade do Vale do Itajaí (UNIVALI)#if unit != "" { [, #unit] }.]
      if val("concentration") != "" { parbreak(); [Área de concentração: #val("concentration").] }
      if val("defense_date") != "" { v(12pt); [#city, #val("defense_date").] }
      let chair = val("chair", default: val("advisor"))
      let chair-org = val("chair_institution", default: val("advisor_institution"))
      if chair != "" {
        v(24pt)
        centered(chair)
        if chair-org != "" { centered(chair-org) }
        centered(if chair == val("advisor") { [Orientador(a)] } else { [Presidente da banca] })
      }
      if val("advisor") != "" and val("advisor") != chair {
        v(24pt)
        centered(val("advisor"))
        if val("advisor_institution") != "" { centered(val("advisor_institution")) }
        centered([Orientador(a)])
      }
      if val("committee") != "" {
        for member in val("committee").split(regex(";\\s*")) {
          let parts = member.split("|")
          let n = parts.at(0, default: "")
          if n != chair and n != val("advisor") {
            v(24pt)
            centered(n)
            if parts.at(1, default: "") != "" { centered(parts.at(1)) }
            centered([Membro])
          }
        }
      }
    }))
    recto()
  }
  if named and has("dedication") {
    v(1fr)
    align(right, block(width: 50%, {
      set par(first-line-indent: 0pt)
      s("dedication")
    }))
    recto()
  }
  if named and (has("acknowledgements") or has("funding")) {
    page-title([AGRADECIMENTOS])
    if has("acknowledgements") { s("acknowledgements") }
    if has("funding") { parbreak(); s("funding") }
    recto()
  }
  if has("epigraph") {
    v(1fr)
    align(right, block(width: 50%, {
      set par(first-line-indent: 0pt, justify: false)
      s("epigraph")
    }))
    recto()
  }
  if has("abstract") or meta.keywords != "" {
    page-title([RESUMO])
    {
      set par(first-line-indent: (amount: first-indent, all: true), justify: true, leading: lead, spacing: lead)

      if has("abstract") { s("abstract") }
      if meta.keywords != "" {
        v(12pt)
        [*Palavras-chave:* #meta.keywords_list.join("; ").]
      }
    }
    recto()
  }
  if has("abstract-en") or val("keywords_en") != "" {
    page-title([ABSTRACT])
    {
      set text(lang: "en")
      set par(first-line-indent: (amount: first-indent, all: true), justify: true, leading: lead, spacing: lead)
      if has("abstract-en") { s("abstract-en") }
      if val("keywords_en") != "" {
        v(12pt)
        [*Keywords:* #meta.keywords_en_list.join("; ").]
      }
    }
    recto()
  }
  if has("abstract-es") or val("keywords_es") != "" {
    page-title([RESUMEN])
    set text(lang: "es")
    set par(first-line-indent: 0pt, leading: lead, spacing: lead)
    if has("abstract-es") { s("abstract-es") }
    if val("keywords_es") != "" {
      v(12pt)
      [*Palabras clave:* #val("keywords_es").trim(".").]
    }
    recto()
  }
  if has("abstract-fr") or val("keywords_fr") != "" {
    page-title([RÉSUMÉ])
    set text(lang: "fr")
    set par(first-line-indent: 0pt, leading: lead, spacing: lead)
    if has("abstract-fr") { s("abstract-fr") }
    if val("keywords_fr") != "" {
      v(12pt)
      [*Mots-clés :* #val("keywords_fr").trim(".").]
    }
    recto()
  }
  context {
    for (target, title) in ((figure.where(kind: image, outlined: true), [LISTA DE FIGURAS]), (figure.where(kind: table, outlined: true), [LISTA DE TABELAS]), (figure.where(kind: "quadro", outlined: true), [LISTA DE QUADROS])) {
      if query(target).len() > 0 {
        page-title(title)
        set par(first-line-indent: 0pt, justify: false)
        outline(title: none, target: target)
        recto()
      }
    }
  }
  for (key, name) in (("abbreviations", [LISTA DE ABREVIATURAS]), ("acronyms", [LISTA DE SIGLAS]), ("symbols", [LISTA DE SÍMBOLOS])) {
    if has(key) {
      page-title(name)
      set par(first-line-indent: 0pt, justify: false)
      s(key)
      recto()
    }
  }
  let style(h, c) = {
    if h.depth == 1 { strong(upper(c)) }
    else if h.depth == 2 { strong(c) }
    else if h.depth == 4 { emph(c) }
    else { c }
  }
  context if query(heading.where(outlined: true)).len() > 0 {
    page-title([SUMÁRIO])
    set par(first-line-indent: 0pt, justify: false, leading: lead, spacing: lead)
    let numbered = query(heading.where(outlined: true)).filter(h => h.numbering != none and not (h.depth == 1 and h.supplement in ([Apêndice], [Anexo])))
    let widths = numbered.map(h => measure(style(h, numbering(h.numbering, ..counter(heading).at(h.location())))).width)
    let prefix-width = if widths.len() > 0 { calc.max(..widths) } else { 0pt }
    show outline.entry: e => {
      let h = e.element
      let appendix = h.depth == 1 and h.supplement in ([Apêndice], [Anexo])
      let prefix = if h.numbering != none and not appendix { style(h, e.prefix()) } else { [] }
      let title = if appendix { style(h, [#upper(h.supplement) #e.prefix() – #e.body()]) } else { style(h, e.body()) }
      link(h.location(), grid(columns: (prefix-width, 1fr), column-gutter: 3pt, align: left + top, prefix, [#title #box(width: 1fr, e.fill) #e.page()]))
    }
    outline(title: none, depth: 5, indent: 0pt)
    recto()
  }
  set page(margin: if duplex { (inside: 3cm, outside: 2cm, top: 3cm, bottom: 2cm) } else { (left: 3cm, right: 2cm, top: 3cm, bottom: 2cm) }, numbering: none, header-ascent: 1cm, header: context {
    let n = counter(page).get().first()
    align(right, text(size: 10pt, str(n)))
  })
  counter(heading).update(0)
  set heading(numbering: "1.1", supplement: [Seção])
  let number(h) = context if h.numbering != none { numbering(h.numbering, ..counter(heading).at(h.location())) }
  show heading: set text(size: 12pt, weight: "regular")
  show heading.where(level: 1): h => {
    recto()
    block(width: 100%, above: 0pt, below: 29.4pt, sticky: true, {
      set par(first-line-indent: 0pt, justify: false)
      if h.numbering == none { centered(upper(h.body), weight: "bold") }
      else { grid(columns: (auto, 1fr), column-gutter: 3pt, align: left + top, strong(number(h)), strong(upper(h.body))) }
    })
  }
  let subsection(h) = block(width: 100%, above: 29.4pt, below: 29.4pt, sticky: true, {
    set par(first-line-indent: 0pt, justify: false)
    grid(columns: (auto, 1fr), column-gutter: 3pt, align: left + top, style(h, number(h)), style(h, h.body))
  })
  show heading: h => if h.depth > 1 { subsection(h) } else { h }
  show quote.where(block: true): set text(size: 10pt)
  show quote.where(block: true): set block(inset: (left: 4cm))
  show quote.where(block: true): set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 1.5pt, justify: false)
  set footnote.entry(separator: line(length: 5cm, stroke: .5pt))
  set figure(numbering: "1", gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [Figura])
  show figure.where(kind: table): set figure(supplement: [Tabela])
  show figure.where(kind: "quadro"): set figure(supplement: [Quadro])
  show figure.where(kind: "quadro"): set table(stroke: .5pt)
  show figure: set figure.caption(position: top, separator: [ – ])
  show figure.caption: set text(size: 12pt)
  show figure: set align(left)
  show figure.caption: set align(left)
  show figure.caption: set par(first-line-indent: 0pt, leading: 1.5pt, justify: false)
  show figure: set block(above: lead, below: lead)
  set table(align: left + top)
  show table.cell: set par(first-line-indent: 0pt, leading: 2pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [Equação])
  let top-title(x) = x.fields().at("children", default: (x,)).any(h => h.func() == heading and h.depth == 1)
  if has("introduction") {
    if not top-title(s("introduction")) { heading(level: 1)[Introdução] }
    s("introduction")
  }
  if has("body") { s("body") }
  if has("conclusions") {
    if not top-title(s("conclusions")) { heading(level: 1)[Conclusão] }
    s("conclusions")
  }
  if has("bibliography") or has("bib_manual") {
    heading(level: 1, numbering: none)[REFERÊNCIAS]
    if has("bibliography") {
      set par(justify: false)
      render-bib(s("bibliography"), size: 12pt, leading: single, entry-spacing: 13.8pt, hanging-indent: 0pt)
    } else {
      set par(first-line-indent: 0pt, justify: false, leading: single, spacing: 13.8pt)
      s("bib_manual")
    }
  }
  if has("glossary") {
    heading(level: 1, numbering: none)[GLOSSÁRIO]
    s("glossary")
  }
  let add-part(k, title, group) = {
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: title)
    
    show heading.where(level: 1): h => {
      recto()
      page-title([#upper(title) #number(h) – #upper(h.body)])
    }
    let x = s(k)
    if not top-title(x) { heading(level: 1)[Material complementar] }
    x
  }
  if has("appendix") { add-part("appendix", [Apêndice], [APÊNDICES]) }
  if has("annex") { add-part("annex", [Anexo], [ANEXOS]) }
  if has("index") {
    heading(level: 1, numbering: none)[ÍNDICE]
    s("index")
  }
}
