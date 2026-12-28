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
  let city = val("city", default: "Belém")
  let lead = 8.7pt
  let single = 1.8pt
  let first-indent = 1.25cm
  let duplex = val("print_mode") == "anverso-verso"
  let next() = pagebreak(weak: true)
  let recto() = if duplex { pagebreak(weak: true, to: "odd") } else { next() }
  let centered(c, size: 12pt, weight: "regular") = block(width: 100%, {
    set par(first-line-indent: 0pt, justify: false, leading: single, spacing: single)
    align(center, text(size: size, weight: weight, c))
  })
  let page-title(c) = block(width: 100%, sticky: true, below: lead, centered(c, weight: "bold"))
  let full-title(cover: false) = block(width: 100%, {
    set par(first-line-indent: 0pt, justify: false, leading: lead, spacing: lead)
    align(center, strong([#upper(meta.title)#if val("subtitle") != "" { [: #upper(val("subtitle"))] }]))
  })
  let nature = [#kind apresentada #if programme != "" { [ao Programa de Pós-Graduação em #programme da] } else { [à] } Universidade Federal Rural da Amazônia, para obtenção do título de #degree#if val("degree_field") != "" { [ em #val("degree_field")] }#if val("concentration") != "" { [. Área de concentração: #val("concentration")] }.]
  set document(title: meta.title, author: authors)
  set text(font: if val("family") == "Arial" { ("Arial",) + latin-sans } else { ("Times New Roman",) + latin-serif }, size: 12pt, lang: "pt", region: "BR", fill: black, hyphenate: false, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: first-indent, all: true), justify: true, leading: lead, spacing: lead)
  show link: set text(fill: black)
  set page(paper: "a4", margin: (left: 3cm, top: 3cm, right: 2cm, bottom: 2cm), numbering: none)
  align(center, image("logo.png", height: 27mm, alt: "Brasão da Universidade Federal Rural da Amazônia"))
  centered([MINISTÉRIO DA EDUCAÇÃO], weight: "bold")
  centered([UNIVERSIDADE FEDERAL RURAL DA AMAZÔNIA], weight: "bold")
  if val("unit") != "" { centered(upper(val("unit"))) }
  if val("department") != "" { centered(upper(val("department"))) }
  if programme != "" { centered(upper([Programa de Pós-Graduação em #programme]), weight: "bold") }
  v(1fr)
  centered(upper(author), weight: "bold")
  v(1fr)
  full-title(cover: true)
  if val("volume") != "" { centered(val("volume"), weight: "bold") }
  v(1fr)
  centered(upper(city), weight: "bold")
  centered(val("year"), weight: "bold")
  next()
  set page(margin: (left: 3cm, right: 2cm, top: 3cm, bottom: 2cm), background: none)
  counter(page).update(1)
  centered(upper(author), weight: "bold")
  v(.8fr)
  full-title()
  if val("volume") != "" { centered(val("volume"), weight: "bold") }
  v(.3fr)
  align(right, block(width: 8cm, {
    set align(left)
    set text(size: 10pt)
    set par(first-line-indent: 0pt, leading: single, spacing: single, justify: true)
    nature
    if named and val("advisor") != "" { parbreak(); v(single); [Orientador(a): #val("advisor")] }
    if named and val("coadvisor") != "" { parbreak(); [Coorientador(a): #val("coadvisor")] }
    if val("research_line") != "" { parbreak(); [Linha de pesquisa: #val("research_line")] }
  }))
  v(1fr)
  centered(upper(city), weight: "bold")
  centered(val("year"), weight: "bold")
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
    centered(upper(author), weight: "bold")
    v(.3fr)
    full-title()
    v(.25fr)
    align(right, block(width: 8cm, {
      set align(left)
      set text(size: 10pt)
      set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt, justify: true)
      nature
      if val("advisor") != "" { parbreak(); [Orientador(a): #val("advisor")] }
      if val("research_line") != "" { parbreak(); [Linha de pesquisa: #val("research_line")] }
    }))
    v(.35fr)
    if val("defense_date") != "" { centered([Aprovado(a) em: #val("defense_date")]) }
    v(15pt)
    centered([BANCA EXAMINADORA])
    let chair = val("chair", default: val("advisor"))
    let chair-org = val("chair_institution", default: val("advisor_institution"))
    let examiner(n, org, role: "") = block(width: 100%, below: 3pt, {
      set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
      v(16pt)
      align(center, line(length: 70%, stroke: .5pt))
      align(center, n)
      if org != "" { parbreak(); align(center, org) }
      if role != "" { parbreak(); align(center, role) }
    })
    if chair != "" { examiner(chair, chair-org, role: "Presidente") }
    if val("advisor") != "" and val("advisor") != chair { examiner(val("advisor"), val("advisor_institution"), role: "Orientador(a)") }
    if val("committee") != "" {
      for member in val("committee").split(regex(";\\s*")) {
        let parts = member.split("|")
        if parts.first() != chair and parts.first() != val("advisor") { examiner(parts.first(), parts.at(1, default: ""), role: parts.at(2, default: "")) }
      }
    }
    v(.2fr)
    centered(upper(city))
    centered(val("year"))
    recto()
  }
  if named and has("dedication") {
    v(1fr)
    align(left, block(width: 50%, {
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
      s("dedication")
    }))
    recto()
  }
  if named and (has("acknowledgements") or has("funding")) {
    page-title([AGRADECIMENTOS])
    set par(first-line-indent: (amount: first-indent, all: true), justify: true, leading: lead, spacing: lead)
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
    v(7pt)
    {
      set text(size: 12pt)
      set par(first-line-indent: 0pt, justify: true, leading: lead, spacing: lead)
      if has("abstract") { s("abstract") }
      if meta.keywords != "" {
        v(13.8pt)
        [Palavras-chave: #meta.keywords_list.join("; ").]
      }
    }
    recto()
  }
  if has("abstract-en") or val("keywords_en") != "" {
    page-title([ABSTRACT])
    v(7pt)
    {
      set text(lang: "en")
      set text(size: 12pt)
      set par(first-line-indent: 0pt, justify: true, leading: lead, spacing: lead)
      if has("abstract-en") { s("abstract-en") }
      if val("keywords_en") != "" {
        v(13.8pt)
        [Key words: #meta.keywords_en_list.join("; ").]
      }
    }
    recto()
  }
  if has("abstract-es") or val("keywords_es") != "" {
    page-title([RESUMEN])
    set text(lang: "es")
    set text(size: 12pt)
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
    set text(size: 12pt)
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
    let groups = ((figure.where(kind: image, outlined: true), [LISTA DE FIGURAS]), (figure.where(kind: "quadro", outlined: true), [LISTA DE QUADROS]))
    let targets = if query(illustrations).len() > 5 { groups } else if query(illustrations).len() == 5 { ((illustrations, [LISTA DE ILUSTRAÇÕES]),) } else { () }
    for (target, title) in targets + ((figure.where(kind: table, outlined: true), [LISTA DE TABELAS]),) {
      if query(target).len() > 0 and (target != figure.where(kind: table, outlined: true) or query(target).len() >= 5) {
        page-title(title)
        set par(first-line-indent: 0pt, justify: false)
        show outline.entry: e => block(width: 100%, link(e.element.location(), [#e.prefix() – #e.body() #box(width: 1fr, e.fill) #e.page()]))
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
    else { c }
  }
  context if query(heading.where(outlined: true)).len() > 0 {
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
      block(width: 100%, above: if h.depth == 1 and h.location() != numbered.at(0, default: h).location() { 29.4pt } else { lead }, link(h.location(), grid(columns: (prefix-width, 1fr), column-gutter: 3pt, align: left + top, prefix, [#title #box(width: 1fr, e.fill) #e.page()])))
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
    counter(footnote).update(0)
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
      counter(footnote).update(0)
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
