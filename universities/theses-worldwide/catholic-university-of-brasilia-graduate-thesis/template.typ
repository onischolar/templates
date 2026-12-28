#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(continued: ("(continua)", "(continuação)", "(conclusão)"), repeat-caption: true, table-align: center)
  show: oni-figures.with(layout: part => {
    if part.kind != image { oni-figure-layout(part) }
    else {
      layout(size => context {
        let w = calc.min(size.width, measure(part.body, width: size.width).width)
        if part.above { align(center, block(width: w, sticky: true, part.captions)); align(center, part.body) }
        else { align(center, part.body); align(center, block(width: w, part.captions)) }
        if part.note != none { align(center, block(width: w, above: 4pt, {
          set par(leading: 1.5pt, spacing: 1.5pt, justify: false, first-line-indent: 0pt)
          align(left, text(size: 10pt, part.note))
        })) }
        part.footnotes
      })
    }
  })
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
  let city = val("city", default: "Brasília")
  let lead = 8.7pt
  let single = 1.8pt
  let first-indent = 1.25cm
  let duplex = val("print_mode") == "anverso-verso"
  let next() = pagebreak(weak: true)
  let recto() = if duplex { pagebreak(weak: true, to: "odd") } else { next() }
  let centered(c, size: 12pt, weight: "regular") = block(width: 100%, {
    set par(first-line-indent: 0pt, justify: false, leading: lead, spacing: single)
    align(center, text(size: size, weight: weight, c))
  })
  let page-title(c) = block(width: 100%, sticky: true, below: lead, centered(c, weight: "bold"))
  let full-title() = centered(upper([#meta.title#if val("subtitle") != "" { [: #val("subtitle")] }]), weight: "bold")
  let nature = [#kind apresentada #if programme != "" { [ao Programa de Pós-Graduação Stricto Sensu em #programme da] } else { [à] } Universidade Católica de Brasília (UCB), como requisito parcial para obtenção do título de #degree#if val("degree_field") != "" { [ em #val("degree_field")] }.]
  set document(title: meta.title, author: authors)
  set text(font: if val("family", default: "Arial") == "Arial" { ("Arial",) + latin-sans } else { ("Times New Roman",) + latin-serif }, size: 12pt, lang: "pt", region: "BR", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: first-indent, all: true), justify: true, leading: lead, spacing: lead)
  show link: set text(fill: black)
  set page(paper: "a4", margin: 0pt, numbering: none, background: image("cover-frame.svg", width: 100%, height: 100%, alt: "Moldura geométrica azul da capa"))
  let cover-text(c, color: rgb("#000080"), align-at: center) = block(width: 100%, {
    set text(size: 18pt, weight: "bold", fill: color)
    set par(first-line-indent: 0pt, leading: 2.7pt, spacing: 2.7pt, justify: false)
    align(align-at, c)
  })
  place(top+center, dy: 9.5mm, image("cover-logo.png", width: 58mm, alt: "Universidade Católica de Brasília"))
  place(top+center, dy: 50mm, block(width: 132mm, cover-text([
    Pró-Reitoria Acadêmica#if programme != "" { linebreak(); [Programa de Pós-Graduação Stricto Sensu em #programme] }
  ])))
  let cover-title = block(width: 164mm, cover-text([
    #upper(meta.title)#if val("subtitle") != "" { [: #val("subtitle")] }
    #if val("volume") != "" { linebreak(); val("volume") }
  ]))
  context {
    let title-height = measure(cover-title, width: 164mm).height
    place(top+center, dy: calc.max(85mm, 135mm - title-height / 2), cover-title)
  }
  if named and (author != "" or val("advisor") != "") {
    let cover-authors = block(width: 174mm, cover-text([
      #if author != "" { [Autor: #author] }
      #if author != "" and val("advisor") != "" { linebreak() }
      #if val("advisor") != "" { [Orientador(a): #val("advisor")] }
    ], align-at: right))
    context {
      let names-height = measure(cover-authors, width: 174mm).height
      place(top+right, dx: -16mm, dy: calc.min(181mm, 204mm - names-height), cover-authors)
    }
  }
  place(bottom+center, dy: -5mm, block(width: 160mm, cover-text([
    #city#if city == "Brasília" { [ – DF] }#if val("year") != "" { linebreak(); val("year") }
  ], color: white)))
  block(height: 1pt)
  next()
  set page(background: none, margin: (left: 3cm, top: 3cm, right: 2cm, bottom: 2cm))
  counter(page).update(1)
  v(41.4pt)
  centered(upper(author), weight: "bold")
  v(165.6pt)
  full-title()
  if val("volume") != "" { centered(val("volume")) }
  v(82.8pt)
  align(right, block(width: 8cm, {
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
    counter(page).update(n => n - 1)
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
    align(center, image("approval-logo.png", width: 105mm, alt: "Universidade Católica de Brasília"))
    v(24pt)
    block(width: 100%, {
      set par(first-line-indent: 1.25cm, leading: lead, spacing: lead, justify: true)
      [#kind de autoria de #author, intitulada “#upper(meta.title)#if val("subtitle") != "" { [: #val("subtitle")] }”, apresentada como requisito parcial para obtenção do grau de #degree#if val("degree_field") != "" { [ em #val("degree_field")] } da Universidade Católica de Brasília#if val("defense_date") != "" { [, em #val("defense_date")] }, defendida e aprovada pela banca examinadora abaixo assinada:]
    })
    let chair = val("chair", default: val("advisor"))
    let chair-org = val("chair_institution", default: val("advisor_institution", default: "Universidade Católica de Brasília – UCB"))
    let signature(n, org, role: "") = {
      v(19pt)
      align(center, line(length: 74%, stroke: .5pt))
      block(width: 100%, {
        set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
        centered(n)
        if role != "" { centered(role) }
        if org != "" { centered(org) }
      })
    }
    if val("advisor") != "" { signature(val("advisor"), val("advisor_institution", default: "Universidade Católica de Brasília – UCB"), role: "Orientador(a)") }
    if chair != "" and chair != val("advisor") { signature(chair, chair-org) }
    if val("committee") != "" {
      for member in val("committee").split(regex(";\\s*")) {
        let parts = member.split("|")
        let n = parts.at(0, default: "")
        if n != chair and n != val("advisor") { signature(n, parts.at(1, default: "")) }
      }
    }
    v(1fr)
    centered(city)
    centered(val("year"))
    recto()
  }
  if named and has("dedication") {
    v(1fr)
    align(right, block(width: 50%, {
      set par(first-line-indent: 0pt, leading: single, spacing: single, justify: true)
      s("dedication")
    }))
    recto()
  }
  if named and (has("acknowledgements") or has("funding")) {
    page-title([AGRADECIMENTOS])
    set par(first-line-indent: 0pt, justify: true, leading: lead, spacing: 29.4pt)
    if has("acknowledgements") { s("acknowledgements") }
    if has("funding") { parbreak(); s("funding") }
    recto()
  }
  if has("epigraph") {
    v(1fr)
    align(right, block(width: 50%, {
      set par(first-line-indent: 0pt, justify: false, leading: single, spacing: single)
      s("epigraph")
    }))
    recto()
  }
  if has("abstract") or meta.keywords != "" {
    page-title([RESUMO])
    v(32pt)
    {
      set par(first-line-indent: 0pt, justify: true, leading: single, spacing: single)
      if named and val("abstract_reference") != "" { [Referência: #val("abstract_reference")]; v(42pt) }
      if has("abstract") { s("abstract") }
      if meta.keywords != "" {
        v(42pt)
        [Palavras-chave: #meta.keywords_list.join("; ").]
      }
    }
    recto()
  }
  if has("abstract-en") or val("keywords_en") != "" {
    page-title([ABSTRACT])
    v(32pt)
    {
      set text(lang: "en")
      set par(first-line-indent: 0pt, justify: true, leading: single, spacing: single)
      if named and val("abstract_reference_en") != "" { [Reference: #val("abstract_reference_en")]; v(42pt) }
      if has("abstract-en") { s("abstract-en") }
      if val("keywords_en") != "" {
        v(42pt)
        [Keywords: #meta.keywords_en_list.join("; ").]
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
    let illustrations = figure.where(kind: image, outlined: true).or(figure.where(kind: "quadro", outlined: true))
    for (target, title) in ((illustrations, [LISTA DE ILUSTRAÇÕES]), (figure.where(kind: table, outlined: true), [LISTA DE TABELAS])) {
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
    else if h.depth == 2 { upper(c) }
    else if h.depth == 3 { strong(c) }
    else if h.depth == 5 { emph(c) }
    else { c }
  }
  context if query(heading.where(outlined: true)).len() > 0 {
    v(3cm)
    page-title([SUMÁRIO])
    v(14pt)
    set par(first-line-indent: 0pt, justify: false, leading: lead, spacing: lead)
    let numbered = query(heading.where(outlined: true)).filter(h => h.numbering != none and not (h.depth == 1 and h.supplement in ([Apêndice], [Anexo])))
    let widths = numbered.map(h => measure(style(h, numbering(h.numbering, ..counter(heading).at(h.location())))).width)
    let prefix-width = if widths.len() > 0 { calc.max(..widths) } else { 0pt }
    show outline.entry: e => {
      let h = e.element
      let appendix = h.depth == 1 and h.supplement in ([Apêndice], [Anexo])
      let prefix = if h.numbering != none and not appendix { style(h, e.prefix()) } else { [] }
      let title = if appendix { style(h, [#upper(h.supplement) #e.prefix() – #e.body()]) } else { style(h, e.body()) }
      block(width: 100%, above: if h.depth == 1 and h.location() != numbered.at(0, default: h).location() { 29.4pt } else { 8.7pt }, link(h.location(), grid(columns: (prefix-width, 1fr), column-gutter: 3pt, align: left + top, prefix, [#title #box(width: 1fr, e.fill) #e.page()])))
    }
    outline(title: none, depth: 5, indent: 0pt)
    recto()
  }
  set page(margin: if duplex { (inside: 3cm, outside: 2cm, top: 3cm, bottom: 2cm) } else { (left: 3cm, right: 2cm, top: 3cm, bottom: 2cm) }, numbering: none, header-ascent: 1cm, header: context {
    let n = counter(page).get().first()
    let right-page = not duplex or calc.rem(n, 2) == 1
    align(if right-page { right } else { left }, text(size: 10pt, str(n)))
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
  show figure.caption: set text(size: 10pt)
  show figure: set align(center)
  show figure.caption: set align(left)
  show figure.caption: set par(first-line-indent: 0pt, leading: 1.5pt, justify: true)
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
  let add-part(k, title) = {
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
  if has("appendix") { add-part("appendix", [Apêndice]) }
  if has("annex") { add-part("annex", [Anexo]) }
  if has("index") {
    heading(level: 1, numbering: none)[ÍNDICE]
    s("index")
  }
}
