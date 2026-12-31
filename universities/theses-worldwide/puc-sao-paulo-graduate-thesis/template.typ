#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults.with(quote-inset: (left: 4cm), continued: ("(continua)", "(continuação)", "(conclusão)"), repeat-caption: true)
  let val(k, default: "") = {
    let x = meta.at(k, default: default)
    if x in (none, "") { default } else { x }
  }
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [], [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors.map(a => a.name).slice(0, calc.min(1, meta.authors.len())) } else { () }
  let author = authors.at(0, default: "")
  let degree = val("degree", default: "Mestrado")
  let doctoral = degree == "Doutorado"
  let professional = degree == "Mestrado Profissional"
  let kind = if doctoral { "Tese" } else if professional { "Trabalho Final" } else { "Dissertação" }
  let qualification = if doctoral { "Doutor" } else if professional { "MESTRE PROFISSIONAL" } else { "MESTRE" }
  let programme = val("programme")
  let lead = 8.7pt
  let single = 1.8pt
  let first-indent = 1.27cm
  let duplex = val("print_mode") == "anverso-verso"
  let next() = pagebreak(weak: true)
  let recto() = if duplex { pagebreak(weak: true, to: "odd") } else { next() }
  let centered(c, size: 12pt, weight: "regular") = block(width: 100%, {
    set par(first-line-indent: 0pt, justify: false, leading: lead, spacing: single)
    align(center, text(size: size, weight: weight, c))
  })
  let page-title(c) = block(width: 100%, sticky: true, below: lead, centered(c, weight: "bold"))
  let full-title() = centered([#meta.title#if val("subtitle") != "" { [: #linebreak() #val("subtitle")] }])
  let course() = if programme != "" { centered([#degree em #programme]) } else { centered(degree) }
  let nature = [#kind #if professional { [apresentado] } else { [apresentada] } à Banca Examinadora da Pontifícia Universidade Católica de São Paulo, como exigência parcial para obtenção do título de #qualification#if programme != "" { [ em #programme] }#if val("concentration") != "" { [ (#val("concentration"))] }#if named and val("advisor") != "" { [, sob a orientação de #val("advisor")] }.]
  set document(title: meta.title, author: authors)
  set text(font: if val("family", default: "Times New Roman") == "Arial" { ("Arial",) + latin-sans } else { ("Times New Roman",) + latin-serif }, size: 12pt, lang: "pt", region: "BR", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: first-indent, all: true), justify: true, leading: lead, spacing: lead)
  show link: set text(fill: black)
  set page(paper: "a4", margin: (left: 3cm, top: 3cm, right: 2cm, bottom: 2cm), numbering: none)
  centered([Pontifícia Universidade Católica de São Paulo])
  centered([PUC-SP])
  v(1fr)
  centered(author)
  v(1fr)
  full-title()
  if val("volume") != "" { centered(val("volume")) }
  v(1fr)
  course()
  v(1fr)
  centered([São Paulo])
  centered(val("year"))
  next()
  counter(page).update(1)
  centered(author)
  v(1fr)
  full-title()
  if val("volume") != "" { centered(val("volume")) }
  v(.6fr)
  course()
  v(.6fr)
  align(right, block(width: 50%, {
    set align(left)
    set text(hyphenate: false)
    set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
    nature
    if named and val("coadvisor") != "" { parbreak(); [Coorientador(a): #val("coadvisor")] }
  }))
  v(1fr)
  centered([São Paulo])
  centered(val("year"))
  next()
  if named and has("catalogue-card") {
    v(1fr)
    block(width: 100%, {
      set text(size: 10pt)
      set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt, justify: false)
      s("catalogue-card")
    })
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
    v(1.5fr)
    align(right, block(width: 45%, {
      set par(first-line-indent: 0pt, justify: false, leading: single, spacing: single)
      [Banca Examinadora]
      for _ in range(if doctoral { 5 } else { 3 }) {
        v(24pt)
        line(length: 100%, stroke: .5pt)
      }
    }))
    v(.5fr)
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
  if named and (has("funding") or meta.at("capes", default: false) or meta.at("fundasp", default: false)) {
    v(1fr)
    block(width: 100%, {
      set par(first-line-indent: 0pt, justify: true)
      if meta.at("capes", default: false) {
        [O presente trabalho foi realizado com apoio da Coordenação de Aperfeiçoamento de Pessoal de Nível Superior - Brasil (CAPES) - Código de Financiamento 001.]
        parbreak()
      }
      if meta.at("fundasp", default: false) {
        [O presente trabalho contou com o apoio da Fundação São Paulo (FUNDASP).]
        parbreak()
      }
      if has("funding") { s("funding") }
    })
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

      if author != "" or meta.title != "" {
        [#if author != "" { [#author. ] }#if meta.title != "" { [#emph(meta.title)#if val("subtitle") != "" { [: #val("subtitle")] }.] }]
        parbreak()
      }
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
      let en-title = meta.at("title_en", default: "")
      if author != "" or en-title != "" or meta.title != "" {
        [#if author != "" { [#author. ] }#if en-title != "" { [#emph(en-title).] } else if meta.title != "" { [#emph(meta.title).] }]
        parbreak()
      }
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
    else if h.depth == 3 { c }
    else if h.depth == 4 { emph(c) }
    else { underline(c) }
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
      link(h.location(), grid(columns: (prefix-width, 1fr), column-gutter: 3pt, align: left + top, prefix, [#title #box(width: 1fr, e.fill) #e.page()]))
    }
    outline(title: none, depth: 5, indent: 0pt)
    recto()
  }
  set page(margin: if duplex { (inside: 3cm, outside: 2cm, top: 3cm, bottom: 2cm) } else { (left: 3cm, right: 2cm, top: 3cm, bottom: 2cm) }, numbering: none, header-ascent: 20pt, header: context {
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
  let add-part(k, title, group, extra: none) = {
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: title)
    
    show heading.where(level: 1): h => {
      recto()
      page-title([#upper(title) #number(h) – #upper(h.body)])
    }
    if has(k) {
      let x = s(k)
      if not top-title(x) { heading(level: 1)[Material complementar] }
      x
    }
    if extra != none {
      heading(level: 1)[Declaração de uso de inteligência artificial]
      extra
    }
  }
  if has("appendix") or has("ai-declaration") {
    add-part("appendix", [Apêndice], [APÊNDICES], extra: s("ai-declaration"))
  }
  if has("annex") { add-part("annex", [Anexo], [ANEXOS]) }
  if has("index") {
    heading(level: 1, numbering: none)[ÍNDICE]
    s("index")
  }
}
