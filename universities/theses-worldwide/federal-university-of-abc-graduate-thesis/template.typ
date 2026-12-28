#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(continued: ("(continua)", "(continuação)", "(conclusão)"), repeat-caption: true)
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
  let city = val("city", default: "Santo André")
  let unit = val("unit")
  let fulltitle = [#meta.title#if val("subtitle") != "" { [: #val("subtitle")] }]
  let lead = 8.7pt
  let single = 1.8pt
  let first-indent = 1.25cm
  let next() = pagebreak(weak: true)
  let duplex = val("print_mode") == "anverso-verso"
  let recto() = if duplex { pagebreak(weak: true, to: "even") } else { next() }
  let body-recto() = if duplex { pagebreak(weak: true, to: "even") } else { next() }
  let centered(c, size: 12pt, weight: "regular") = block(width: 100%, {
    set par(first-line-indent: 0pt, justify: false, leading: single, spacing: single)
    align(center, text(size: size, weight: weight, c))
  })
  let page-title(c) = block(width: 100%, sticky: true, below: lead, centered(c, weight: "bold"))
  let full-title(size: 16pt) = centered([#strong(upper(meta.title))#if val("subtitle") != "" { [: #text(size: 14pt, weight: "regular", val("subtitle"))] }], size: size)
  let nature = [#kind apresentada #if programme != "" { [ao Programa de Pós-Graduação em #programme da] } else { [à] } Universidade Federal do ABC#if unit != "" { [ (#unit)] }, como requisito parcial para a obtenção do título de #degree#if val("degree_field") != "" { [ em #val("degree_field")] }#if val("concentration") != "" { [. Área de concentração: #val("concentration")] }.]
  set document(title: meta.title, author: authors)
  set text(font: if val("family", default: "Times New Roman") == "Arial" { ("Arial",) + latin-sans } else { ("Times New Roman",) + latin-serif }, size: 12pt, lang: "pt", region: "BR", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: first-indent, all: true), justify: true, leading: lead, spacing: lead)
  show link: set text(fill: black)
  set page(paper: "a4", margin: (left: 3cm, top: 3cm, right: 2cm, bottom: 2cm), numbering: none)
  centered([UNIVERSIDADE FEDERAL DO ABC], size: 14pt, weight: "bold")
  
  if programme != "" { centered(upper([Programa de Pós-Graduação em #programme]), size: 14pt, weight: "bold") }
  v(1fr)
  centered(author, size: 14pt)
  v(1fr)
  full-title()
  if val("volume") != "" { centered(val("volume")) }
  v(1.8fr)
  centered(city, size: 14pt)
  centered(val("year"), size: 14pt)
  next()
  counter(page).update(1)
  centered(author, size: 14pt)
  v(1fr)
  full-title()
  if val("volume") != "" { centered(val("volume")) }
  v(.7fr)
  align(right, block(width: 50%, {
    set align(left)
    set text(hyphenate: false)
    set par(first-line-indent: 0pt, leading: single, spacing: single)
    nature
    if named and val("advisor") != "" { parbreak(); [Orientador(a): #val("advisor")] }
    if named and val("coadvisor") != "" { parbreak(); [Coorientador(a): #val("coadvisor")] }
  }))
  v(1fr)
  centered(city, size: 14pt)
  centered(val("year"), size: 14pt)
  next()
  if named and has("catalogue-card") {
    v(1fr)
    block(width: 100%, {
      set text(size: 10pt)
      set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt, justify: false)
      s("catalogue-card")
    })
    next()
  }
  if duplex { recto() }
  if has("errata") {
    page-title([ERRATA])
    s("errata")
    recto()
  }
  if named and meta.at("after_defense", default: false) {
    v(2cm)
    block(width: 100%, inset: 10pt, stroke: .5pt, {
      set par(first-line-indent: 0pt, justify: true)
      [Este exemplar foi revisado e alterado em relação à versão original, de acordo com as observações levantadas pela banca examinadora no dia da defesa, sob responsabilidade única do(a) autor(a) e com a anuência do(a) (co)orientador(a).]
    })
    v(1fr)
    recto()
  }
  if named and has("approval") {
    show figure: it => it.body
    s("approval")
    recto()
  } else if named and author != "" and (val("defense_date") != "" or val("committee") != "") {
    centered(author, size: 14pt)
    v(20pt)
    full-title()
    v(18pt)
    align(right, block(width: 50%, {
      set align(left)
      set text(hyphenate: false)
      set par(first-line-indent: 0pt, leading: single, spacing: single)
      nature
      if val("advisor") != "" { parbreak(); [Orientador(a): #val("advisor")] }
      if val("coadvisor") != "" { parbreak(); [Coorientador(a): #val("coadvisor")] }
    }))
    v(1fr)
    centered([MINUTA – ATA DE DEFESA E FOLHA DE ASSINATURAS], weight: "bold")
    for (key, inst, label) in (("advisor", "advisor_institution", "Orientador(a)"), ("coadvisor", "coadvisor_institution", "Coorientador(a)")) {
      if val(key) != "" {
        v(12pt)
        centered([#label: #val(key)])
        if val(inst) != "" { centered(val(inst)) }
      }
    }
    if val("committee") != "" {
      v(12pt)
      centered([Membros:])
      for member in val("committee").split(";") {
        let parts = member.split("|")
        v(12pt)
        centered(parts.at(0, default: ""))
        if parts.at(1, default: "") != "" { centered(parts.at(1)) }
      }
    }
    v(1fr)
    if val("defense_date") != "" { centered([#city, #val("defense_date")]) }
    recto()
  }
  v(1fr)
  block(width: 100%, {
    set par(first-line-indent: 0pt, justify: false)
    align(center, if meta.lang == "en" or meta.lang == "en-US" or meta.lang == "en-GB" {
      [This study was financed in part by the Coordenação de Aperfeiçoamento de Pessoal de Nível Superior – Brasil (CAPES) – Finance Code 001]
    } else {
      [O presente trabalho foi realizado com apoio da Coordenação de Aperfeiçoamento de Pessoal de Nível Superior – Brasil (CAPES) – Código de Financiamento 001]
    })
  })
  v(1fr)
  recto()
  if named and has("dedication") {
    v(1fr)
    align(right, block(width: 62%, {
      set par(first-line-indent: 0pt)
      s("dedication")
    }))
    recto()
  }
  if named and has("acknowledgements") {
    page-title([AGRADECIMENTOS])
    s("acknowledgements")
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
      if query(target).len() > 0 {
        page-title(title)
        set par(first-line-indent: 0pt, justify: false)
        outline(title: none, target: target)
        recto()
      }
    }
  }
  for (key, name) in (("abbreviations", [LISTA DE ABREVIATURAS E SIGLAS]), ("symbols", [LISTA DE SÍMBOLOS])) {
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
    set par(first-line-indent: 0pt, justify: false)
    let numbered = query(heading.where(outlined: true)).filter(h => h.numbering != none and not (h.depth == 1 and h.supplement in ([Apêndice], [Anexo])))
    let widths = numbered.map(h => measure(style(h, numbering(h.numbering, ..counter(heading).at(h.location())))).width)
    let prefix-width = if widths.len() > 0 { calc.max(..widths) } else { 0pt }
    show outline.entry: e => {
      let h = e.element
      let appendix = h.depth == 1 and h.supplement in ([Apêndice], [Anexo])
      let prefix = if h.numbering != none and not appendix { style(h, e.prefix()) } else { [] }
      let title = if appendix { style(h, [#upper(h.supplement) #e.prefix() – #e.body()]) } else { style(h, e.body()) }
      if h.numbering == none or appendix { return link(h.location(), block(width: 100%, [#title #box(width: 1fr, e.fill) #e.page()])) }
      link(h.location(), grid(columns: (prefix-width, 1fr), column-gutter: 3pt, align: left + top, prefix, [#title #box(width: 1fr, e.fill) #e.page()]))
    }
    outline(title: none, depth: 5, indent: 0pt)
    recto()
  }
  set page(margin: if duplex { (inside: 2cm, outside: 3cm, top: 3cm, bottom: 2cm) } else { (left: 3cm, right: 2cm, top: 3cm, bottom: 2cm) }, header-ascent: 20pt, header: context align(if duplex and calc.even(counter(page).get().first()) { left } else { right }, text(size: 10pt, str(counter(page).get().first()))))
  counter(heading).update(0)
  set heading(numbering: "1.1", supplement: [Seção])
  let number(h) = context if h.numbering != none { numbering(h.numbering, ..counter(heading).at(h.location())) }
  show heading: set text(size: 12pt, weight: "regular")
  show heading.where(level: 1): h => {
    body-recto()
    
    block(width: 100%, above: 0pt, below: 20.7pt, sticky: true, {
      set par(first-line-indent: 0pt, justify: false)
      if h.numbering == none { centered(upper(h.body), weight: "bold") }
      else { grid(columns: (auto, 1fr), column-gutter: 3pt, align: left + top, strong(number(h)), strong(upper(h.body))) }
    })
  }
  let subsection(h) = block(width: 100%, above: 20.7pt, below: 20.7pt, sticky: true, {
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
  show figure.caption: set text(size: 10pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 1.5pt, justify: false)
  show figure.caption: set align(center)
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
    if not top-title(s("conclusions")) { heading(level: 1)[Considerações finais] }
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
      body-recto()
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
