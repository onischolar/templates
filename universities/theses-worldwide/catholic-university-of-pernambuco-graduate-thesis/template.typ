#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(continued: ("Continua...", "Continuando...", "Continuando..."))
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
  let city = val("city", default: "Recife")
  let lead = 8.7pt
  let single = 1.8pt
  let first-indent = 1.25cm
  let next() = pagebreak(weak: true)
  let recto() = next()
  let centered(c, size: 12pt, weight: "regular") = block(width: 100%, {
    set par(first-line-indent: 0pt, justify: false, leading: lead, spacing: single)
    align(center, text(size: size, weight: weight, c))
  })
  let page-title(c) = block(width: 100%, sticky: true, below: lead, centered(c, weight: "bold"))
  let full-title() = {
    centered([#upper(meta.title)#if val("subtitle") != "" { [:] }], weight: "bold")
    if val("subtitle") != "" { centered(val("subtitle"), weight: "bold") }
  }
  let course = if kind == "Tese" { [DOUTORADO] } else { [MESTRADO] }
  let nature = [#kind apresentada #if programme != "" { [ao Programa de Pós-Graduação em #programme da] } else { [à] } Universidade Católica de Pernambuco (UNICAP), como requisito para a obtenção do título de #degree#if val("degree_field") != "" { [ em #val("degree_field")] }#if val("concentration") != "" { [. Área de concentração: #val("concentration")] }#if val("research_line") != "" { [. Linha de pesquisa: #val("research_line")] }.]
  set document(title: meta.title, author: authors)
  set text(font: if val("family", default: "Times New Roman") == "Arial" { ("Arial",) + latin-sans } else { ("Times New Roman",) + latin-serif }, size: 12pt, lang: "pt", region: "BR", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: first-indent, all: true), justify: true, leading: lead, spacing: lead)
  show link: set text(fill: black)
  set page(paper: "a4", margin: 2.5cm, numbering: none)
  align(center, image("logo.png", width: 6.24cm, height: 2.84cm, fit: "contain", alt: "Universidade Católica de Pernambuco"))
  v(6pt)
  if val("prorectorate") != "" { centered(upper(val("prorectorate"))) }
  centered([#course#if programme != "" { [ EM #upper(programme)] }])
  v(.85fr)
  centered(author)
  v(1fr)
  full-title()
  if val("volume") != "" { centered(val("volume")) }
  v(1.25fr)
  centered(city)
  centered(val("year"))
  next()
  counter(page).update(1)
  centered(author)
  v(1.5fr)
  full-title()
  if val("volume") != "" { centered(val("volume")) }
  v(.8fr)
  align(right, block(width: 50%, {
    set align(left)
    set text(hyphenate: false, size: 10pt)
    set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt, justify: true)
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
    counter(page).update(n => n - 1)
  }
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
    v(70pt)
    [Pesquisa intitulada #meta.title#if val("subtitle") != "" { [: #val("subtitle")] }, de autoria de #author, como requisito parcial obrigatório para obtenção do título de #degree#if val("degree_field") != "" { [ em #val("degree_field")] }#if programme != "" { [, no Curso de #programme] }, da Universidade Católica de Pernambuco – UNICAP, aprovada pela banca examinadora constituída pelos docentes:]
    v(20pt)
    centered([MEMBROS:])
    let chair = val("chair", default: val("advisor"))
    let chair-org = val("chair_institution", default: val("advisor_institution"))
    let member-line(n, org, role) = {
      v(22pt)
      align(center, line(length: 92%, stroke: .5pt))
      centered([#n#if org != "" { [ – #org] }])
      if role != "" { centered(role) }
    }
    if val("committee") != "" {
      for member in val("committee").split(regex(";\\s*")) {
        let parts = member.split("|")
        let n = parts.at(0, default: "")
        if n != chair and n != val("advisor") { member-line(n, parts.at(1, default: ""), parts.at(2, default: "Membro")) }
      }
    }
    if val("advisor") != "" and val("advisor") != chair { member-line(val("advisor"), val("advisor_institution"), [Orientador(a)]) }
    if chair != "" { member-line(chair, chair-org, [Presidente da Banca Examinadora]) }
    if val("defense_date") != "" { v(1fr); centered([Data da aprovação: #city, #val("defense_date").]) }
    recto()
  }
  if named and has("dedication") {
    v(1fr)
    align(right, block(width: 62%, {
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
    align(right, block(width: 62%, {
      set par(first-line-indent: 0pt, justify: false)
      s("epigraph")
    }))
    recto()
  }
  if has("abstract") or meta.keywords != "" {
    page-title([RESUMO])
    {
      set par(first-line-indent: 0pt, justify: true, leading: lead, spacing: lead)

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
      set par(first-line-indent: 0pt, justify: true, leading: lead, spacing: lead)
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
      if query(target).len() > 10 {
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
    else if h.depth == 2 { upper(c) }
    else if h.depth == 3 { strong(c) }
    else if h.depth == 4 { emph(c) }
    else { c }
  }
  context if query(heading.where(outlined: true)).len() > 0 {
    page-title([SUMÁRIO])
    v(20pt)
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
  set page(margin: 2.5cm, numbering: none, header-ascent: 1.25cm, header: context {
    let n = counter(page).get().first()
    align(right, text(size: 12pt, str(n)))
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
  show figure.where(kind: image): set figure(supplement: [FIGURA])
  show figure.where(kind: table): set figure(supplement: [TABELA])
  show figure.where(kind: "quadro"): set figure(supplement: [QUADRO])
  show figure.where(kind: "quadro"): set table(stroke: .5pt)
  show figure: set figure.caption(position: top, separator: [ – ])
  show figure.caption: set text(size: 12pt, weight: "bold")
  show figure.caption: set align(center)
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
