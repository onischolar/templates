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
  let city = value("city", default: "São Carlos")
  let programme = value("programme")
  let year = value("year")
  let lead = 8.7pt
  let article-mode = value("format", default: "traditional") == "article"
  let wording(c) = if c.func() == text { c.text } else { c.fields().at("children", default: ()).map(wording).join("") }
  let is-article(h) = lower(wording(h.body)).starts-with("artigo ")
  let article-index = counter("ufscar-article-index")
  let title-gap = 29.4pt
  let next() = pagebreak(weak: true)
  let centered(c, bold: false) = block(width: 100%, {
    set par(first-line-indent: 0pt, justify: false, spacing: lead)
    align(center, text(weight: if bold { "bold" } else { "regular" }, c))
  })
  let page-title(c) = block(width: 100%, sticky: true, above: 0pt, below: title-gap, {
    centered(c, bold: true)
  })
  let full-title() = [#meta.title#if value("subtitle") != "" { [: #value("subtitle")] }]
  let identifying() = [
    #kind apresentada #if programme != "" { [ao Programa de Pós-Graduação em #programme] } para obtenção do título de #degree#if value("degree_name") != "" { [ em #value("degree_name")] } da Universidade Federal de São Carlos.#if value("area") != "" { [ Área de concentração: #value("area").] }
  ]
  set document(title: meta.title, author: authors)
  set text(font: if value("family", default: "serif") == "sans" { latin-sans } else { latin-serif }, size: 12pt, lang: "pt", region: "BR", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 1.25cm, all: true), justify: true, leading: lead, spacing: lead)
  show link: set text(fill: black)
  set page(paper: "a4", margin: (left: 3cm, top: 3cm, right: 2cm, bottom: 2cm), header: none, footer: none, numbering: none)
  {
    v(1.25fr)
    if value("institution_header", default: "show") == "show" { centered([Universidade Federal de São Carlos]) }
    v(1fr)
    for a in authors { centered(a) }
    v(1.7fr)
    centered(full-title())
    if value("volume") != "" { centered([v. #value("volume")]) }
    v(3fr)
    centered(city)
    centered(year)
  }
  next()
  counter(page).update(1)
  {
    v(1fr)
    for a in authors { centered(a) }
    v(1fr)
    centered(full-title())
    if value("volume") != "" { centered([v. #value("volume")]) }
    v(1fr)
    align(right, block(width: 50%, {
      set par(first-line-indent: 0pt, justify: true, leading: 1.8pt, spacing: 1.8pt)
      identifying()
      if named and value("supervisor") != "" { v(12pt); [Orientação: #value("supervisor")] }
      if named and value("cosupervisor") != "" { parbreak(); [Coorientação: #value("cosupervisor")] }
      if named and value("funding") != "" { parbreak(); [Financiamento: #value("funding")] }
    }))
    if value("version_note") != "" { v(12pt); centered(value("version_note")) }
    v(3fr)
    centered(city)
    centered(year)
  }
  next()
  // The catalogue reverse is required for deposited work but is not counted.
  if named and has("catalogue-card") {
    v(1fr)
    set text(size: 10pt)
    set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt)
    align(center, slot("catalogue-card"))
    v(1fr)
    next()
    counter(page).update(2)
  }
  if has("errata") {
    page-title([ERRATA])
    slot("errata")
    next()
  }
  if named and has("approval-document") {
    slot("approval-document")
    next()
  } else if named and authors.len() > 0 {
    centered([FOLHA DE APROVAÇÃO], bold: true)
    v(18pt)
    for a in authors { centered(a) }
    v(18pt)
    centered(full-title())
    v(20pt)
    align(right, block(width: 50%, {
      set par(first-line-indent: 0pt, justify: true, leading: 1.8pt, spacing: 1.8pt)
      identifying()
      if value("defense_date") != "" { [ #city, #value("defense_date").] }
    }))
    if value("committee") != "" {
      set par(first-line-indent: 0pt, justify: false, leading: lead)
      for (i, member) in value("committee").split(";").enumerate() {
        let parts = member.split("|")
        v(12pt)
        if i == 0 { [Orientador(a)] } else { [Examinador(a)] }
        if value("approval_signatures", default: "yes") == "yes" { v(18pt); line(length: 50%, stroke: .4pt) }
        parbreak()
        parts.at(0, default: "")
        if parts.at(1, default: "") != "" { linebreak(); parts.at(1) }
        parbreak()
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
    page-title([AGRADECIMENTO])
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
    if named and value("abstract_reference") != "" { block(width: 100%, { set par(first-line-indent: 0pt, justify: false); value("abstract_reference") }); v(lead) }
    set par(first-line-indent: 0pt, justify: true, leading: lead, spacing: lead)
    slot("abstract")
    if meta.keywords != "" { v(12pt); [Palavras-chave: #meta.keywords_list.join("; ").] }
    next()
  }
  if has("abstract-en") {
    page-title([ABSTRACT])
    if named and value("abstract_en_reference") != "" { block(width: 100%, { set par(first-line-indent: 0pt, justify: false); value("abstract_en_reference") }); v(lead) }
    set par(first-line-indent: 0pt, justify: true, leading: lead, spacing: lead)
    set text(lang: "en")
    slot("abstract-en")
    if value("keywords_en") != "" { v(12pt); [Keywords: #meta.keywords_en_list.join("; ").] }
    next()
  }
  context {
    let target = figure.where(kind: image, outlined: true)
    if query(target).len() > 0 {
      page-title([LISTA DE FIGURAS])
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
    let numbered = query(heading.where(outlined: true)).filter(h => h.numbering != none and not (h.depth == 1 and h.supplement in ([APÊNDICE], [ANEXO])))
    let widths = numbered.map(h => measure(styl(h, numbering(h.numbering, ..counter(heading).at(h.location())))).width)
    let prefix-width = if widths.len() > 0 { calc.max(..widths) } else { 0pt }
    show outline.entry: e => {
      let h = e.element
      let article-refs = article-mode and h.depth == 2 and lower(wording(h.body)) == "referências"
      let appendix = h.depth == 1 and h.supplement in ([APÊNDICE], [ANEXO])
      let prefix = if h.numbering != none and not appendix and not article-refs { styl(h, e.prefix()) } else { [] }
      let title = if article-refs { strong(upper(e.body())) } else if appendix { styl(h, [#upper(h.supplement) #e.prefix() – #e.body()]) } else { styl(h, e.body()) }
      link(h.location(), grid(columns: (prefix-width, 1fr), column-gutter: 3pt, align: left + top, prefix, [#title #box(width: 1fr, e.fill) #e.page()]))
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
    block(width: 100%, above: 0pt, below: title-gap, sticky: true, {
      set par(first-line-indent: 0pt, justify: false)
      if h.numbering == none { centered(upper(h.body), bold: true) } else {
        grid(columns: (auto, 1fr), column-gutter: 4pt, align: left + top, strong(number(h)), strong(upper(h.body)))
      }
    })
    if article-mode and is-article(h) {
      article-index.step()
      context {
        let n = str(article-index.get().first())
        let prefix = "article-" + n + "-"
        if has(prefix + "title") { centered(slot(prefix + "title")) }
        if has(prefix + "title-en") { centered(slot(prefix + "title-en")) }
        if has(prefix + "abstract") {
          centered([Resumo])
          block(width: 100%, { set par(first-line-indent: 0pt, leading: 1.8pt); slot(prefix + "abstract") })
        }
        if has(prefix + "abstract-en") {
          centered([Abstract])
          block(width: 100%, { set text(lang: "en"); set par(first-line-indent: 0pt, leading: 1.8pt); slot(prefix + "abstract-en") })
        }
      }
    }
  }
  let subsection(h) = block(width: 100%, sticky: true, above: title-gap, below: title-gap, {
    set par(first-line-indent: 0pt, justify: false)
    grid(columns: (auto, 1fr), column-gutter: 4pt, align: left + top, styl(h, number(h)), styl(h, h.body))
  })
  show heading.where(level: 2): h => if article-mode and lower(wording(h.body)) == "referências" {
    block(width: 100%, sticky: true, above: title-gap, below: title-gap, centered([REFERÊNCIAS], bold: true))
  } else { subsection(h) }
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
  show figure.caption: set text(size: 12pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 1.5pt, justify: true)
  set figure.caption(separator: [ – ])
  show figure.caption: set align(left)
  show figure.caption: set block(sticky: true)
  show figure.where(kind: image): set figure.caption(position: top)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: "quadro"): set figure.caption(position: top)
  show figure: set block(above: lead, below: lead)
  show table: set text(size: 12pt)
  set table(align: left + top)
  show table.cell: set par(first-line-indent: 0pt, leading: 2pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [Equação])
  if has("introduction") { let slot-nodes=if slot("introduction").has("children"){slot("introduction").children}else{(slot("introduction"),)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if not slot-has-title{heading(level: 1)[Introdução]};slot("introduction") }
  if not article-mode and ("publication-status","article-1-title","article-1-title-en","article-1-abstract","article-1-abstract-en","article-2-title","article-2-title-en","article-2-abstract","article-2-abstract-en","article-3-title","article-3-title-en","article-3-abstract","article-3-abstract-en").any(has) {block(width:100%,above:6pt,below:6pt,[Os dados de artigos e a situação editorial são incluídos no formato de artigos. Selecione esse formato e utilize títulos Artigo 1, Artigo 2 e Artigo 3 no corpo.])}
  if article-mode and has("publication-status") {
    heading(level: if has("introduction") { 2 } else { 1 })[Situação editorial e permissões de compartilhamento]
    slot("publication-status")
  }
  if has("body") { slot("body") }
  if article-mode {context{
    let n=query(heading.where(level:1)).filter(is-article).len()
    let missing=range(n + 1,4).any(i=>("title","title-en","abstract","abstract-en").any(k=>has("article-"+str(i)+"-"+k)))
    if missing{block(width:100%,above:6pt,below:6pt,[Há dados de artigo preenchidos sem o título correspondente no corpo. Inclua o título Artigo 1, Artigo 2 ou Artigo 3 na posição apropriada.])}
  }}
  if has("conclusions") { heading(level: 1, if article-mode { [Conclusões gerais] } else { [Conclusões] }); slot("conclusions") }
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
