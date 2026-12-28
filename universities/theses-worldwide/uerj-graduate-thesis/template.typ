#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(continued: ("(continua)", "(continuação)", "(conclusão)"), repeat-caption: true)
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
  let city = value("city", default: "Rio de Janeiro")
  let programme = value("programme")
  let year = value("year")
  let lead = 8.7pt
  let title-gap = 50.1pt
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
    #kind apresentada #if programme != "" { [ao Programa de Pós-Graduação em #programme#if value("department") != "" { [ da #value("department")] } da] } else { [à] } Universidade do Estado do Rio de Janeiro, como requisito parcial para obtenção do título de #degree#if value("degree_name") != "" { [ em #value("degree_name")] }.#if value("area") != "" { [ Área de concentração: #value("area").] }
  ]
  set document(title: meta.title, author: authors)
  set text(font: if value("family", default: "serif") == "sans" { ("Arial",)+latin-sans } else { latin-serif }, size: 12pt, lang: "pt", region: "BR", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 1.25cm, all: true), justify: true, leading: lead, spacing: lead)
  show link: set text(fill: black)
  set page(paper: "a4", margin: (left: 3cm, top: 3cm, right: 2cm, bottom: 2cm), header: none, footer: none, numbering: none)
  {
    set text(size: 14pt)
    grid(columns: (2.8cm, 1fr), column-gutter: 5pt, align: left + top,
      if has("cover-logo") {
        show figure: set figure(numbering: none, outlined: false)
        show figure: f => f.body
        show image: set image(alt: "Logomarca da Universidade do Estado do Rio de Janeiro")
        slot("cover-logo")
      } else { [] },
      {
        centered([Universidade do Estado do Rio de Janeiro], bold: true)
        if unit != "" { centered(unit) }
        if value("department") != "" { centered(value("department")) }
      }
    )
    v(1fr)
    for a in authors { centered(a) }
    v(1.5fr)
    centered(full-title(), bold: true)
    if value("volume") != "" { centered([v. #value("volume")]) }
    v(3fr)
    centered(city)
    centered(year)
  }
  next()
  counter(page).update(1)
  {
    if has("title-watermark") {
      place(center + horizon, block(width: 72%, {
        show figure: set figure(numbering: none, outlined: false)
        show figure: f => f.body
        show image: set image(alt: "Marca d’água da Universidade do Estado do Rio de Janeiro")
        slot("title-watermark")
      }))
    }
    for a in authors { centered(a) }
    v(1.5fr)
    centered(full-title(), bold: true)
    if value("volume") != "" { centered([v. #value("volume")]) }
    v(1fr)
    align(right, block(width: 50%, {
      set par(first-line-indent: 0pt, justify: true, leading: 1.8pt, spacing: 1.8pt)
      identifying()
    }))
    v(1fr)
    if named and value("supervisor") != "" { centered([Orientador(a): #value("supervisor")]) }
    if named and value("cosupervisor") != "" { centered([Coorientador(a): #value("cosupervisor")]) }
    v(2fr)
    centered(city)
    centered(year)
  }
  next()
  // The reverse with catalogue and authorization is never counted.
  if named and (has("catalogue-card") or has("reproduction-authorization")) {
    v(1fr)
    if has("catalogue-card") {
      set text(size: 10pt)
      set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt)
      align(center, slot("catalogue-card"))
    }
    if has("reproduction-authorization") { v(2cm); slot("reproduction-authorization") }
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
    for a in authors { centered(a) }
    v(18pt)
    centered(full-title(), bold: true)
    v(20pt)
    align(right, block(width: 50%, {
      set par(first-line-indent: 0pt, justify: true, leading: 1.8pt, spacing: 1.8pt)
      identifying()
    }))
    v(24pt)
    if value("defense_date")!=""{[Aprovada em #value("defense_date").]}else{[Aprovada em #box(line(length:30mm,stroke:.4pt))]}
    v(12pt)
    if value("advisor_on_committee", default: "yes") == "no" {
      if value("supervisor") != "" { [Orientador(a): #value("supervisor")]; parbreak() }
      if value("cosupervisor") != "" { [Coorientador(a): #value("cosupervisor")]; parbreak() }
    }
    [Banca Examinadora:]
    if value("committee") != "" {
      align(right, block(width: 70%, {
        set align(left)
        set par(first-line-indent: 0pt, justify: false, leading: 1.8pt, spacing: 1.8pt)
        for member in value("committee").split(";") {
          let parts = member.split("|")
          v(16pt)
          line(length: 100%, stroke: .4pt)
          parts.at(0, default: "")
          if parts.at(1, default: "") != "" { linebreak(); parts.at(1) }
          parbreak()
        }
      }))
    }
    v(1fr)
    centered(city)
    centered(year)
    next()
  }
  if named and has("dedication") {
    page-title([DEDICATÓRIA])
    v(1fr)
    slot("dedication")
    next()
  }
  if named and (has("acknowledgements") or value("funding") != "") {
    page-title([AGRADECIMENTOS])
    if has("acknowledgements") { slot("acknowledgements") }
    if value("funding") != "" { parbreak(); value("funding") }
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
  let abstract-ref(title) = context if named and authors.len() > 0 {
    let a = authors.first().split(" ")
    let author-ref = if value("citation_author") != "" { value("citation_author") } else { [#upper(a.last())#if a.len()>1{[, #a.slice(0,-1).join(" ")]}] }
    let n = counter(page).final().first()
    set par(first-line-indent: 0pt, leading: 1.8pt, justify: false, spacing: 1.8pt)
    [#author-ref. #emph(title). #if year!=""{[#year. ]}#n f. #kind (#if degree in ("Doutor", "Doutora") { [Doutorado] } else { [Mestrado] }#if programme != "" { [ em #programme] }) – #if value("department") != "" { [#value("department"), ] }Universidade do Estado do Rio de Janeiro, #city#if year!=""{[, #year]}.]
  }
  if has("abstract") {
    page-title([RESUMO])
    abstract-ref(full-title())
    v(12pt)
    set par(first-line-indent: 1.25cm, justify: true, leading: 1.8pt, spacing: 1.8pt)
    slot("abstract")
    if meta.keywords != "" { v(lead); block(width: 100%, { set par(first-line-indent: 0pt, leading: lead); [Palavras-chave: #meta.keywords_list.join("; ").] }) }
    next()
  }
  if has("abstract-en") {
    page-title([ABSTRACT])
    abstract-ref(value("title_en", default: meta.title))
    v(12pt)
    set par(first-line-indent: 1.25cm, justify: true, leading: 1.8pt, spacing: 1.8pt)
    set text(lang: "en")
    slot("abstract-en")
    if value("keywords_en") != "" { v(lead); block(width: 100%, { set par(first-line-indent: 0pt, leading: lead); [Keywords: #meta.keywords_en_list.join("; ").] }) }
    next()
  }
  context {
    let target = figure.where(kind: image, outlined: true)
    if query(target).len() > 0 {
      page-title([LISTA DE ILUSTRAÇÕES])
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
    else if h.depth == 2 { strong(c) }
    else if h.depth == 3 { underline(c) }
    else if h.depth == 4 { c }
    else { c }
  }
  context if query(heading.where(outlined: true)).len() > 0 {
    page-title([SUMÁRIO])
    set par(first-line-indent: 0pt, justify: false)
    show outline.entry: e => {
      let h = e.element
      let special = h.depth == 1 and h.supplement in ([APÊNDICE], [ANEXO])
      let label = if special { [#strong(h.supplement)#if e.prefix() != [] { [ #strong(e.prefix())] } – #e.body()] } else { styl(h, e.body()) }
      let index = if special or h.numbering == none { [] } else { e.prefix() }
      link(h.location(), grid(columns: (55pt, 1fr), column-gutter: 4pt, align: left + top,
        index,
        [#label #box(width: 1fr, e.fill) #e.page()]
      ))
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
      if h.numbering == none { if h.supplement in ([APÊNDICE], [ANEXO]) { align(left, strong(h.body)) } else { align(left, strong(upper(h.body))) } } else {
        grid(columns: (auto, 1fr), column-gutter: 4pt, align: left + top, number(h), strong(upper(h.body)))
      }
    })
  }
  let subsection(h) = block(width: 100%, sticky: true, above: title-gap, below: title-gap, {
    set par(first-line-indent: 0pt, justify: false)
    grid(columns: (auto, 1fr), column-gutter: 4pt, align: left + top, number(h), styl(h, h.body))
  })
  show heading.where(level: 2): subsection
  show heading.where(level: 3): subsection
  show heading.where(level: 4): subsection
  show heading.where(level: 5): subsection
  show quote.where(block: true): set block(inset: (left: 4cm))
  show quote.where(block: true): set text(size: 10pt)
  show quote.where(block: true): set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt)
  set footnote.entry(separator: line(length: 10cm, stroke: .4pt))
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 1.5pt, justify: false)
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [Figura])
  show figure.where(kind: table): set figure(supplement: [Tabela])
  show figure.where(kind: "quadro"): set figure(supplement: [Quadro])
  show figure.where(kind: "quadro"): set table(stroke: .4pt)
  show figure.where(kind: "quadro"): set block(breakable: true)
  show figure.caption: set text(size: 10pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 1.5pt, justify: true)
  set figure.caption(separator: [ – ])
  show figure.caption: set align(left)
  show figure.caption: set block(sticky: true)
  show figure.where(kind: image): set figure.caption(position: top)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: "quadro"): set figure.caption(position: top)
  show figure: set block(above: lead, below: lead)
  show table: set text(size: 10pt)
  set table(align: left + top)
  show table.cell: set par(first-line-indent: 0pt, leading: 2pt, justify: false)
  set math.equation(numbering: n => context if query(math.equation.where(block: true)).len() > 1 { [(#n)] }, supplement: [Equação])
  show math.equation.where(block: true): set align(left)
  if has("introduction") { let slot-nodes=if slot("introduction").has("children"){slot("introduction").children}else{(slot("introduction"),)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if slot-has-title{
      for it in slot-nodes{
        if it.func()==heading and it.depth==1{{set heading(numbering:none);it}}else{it}
      }
    }else{heading(level: 1, numbering: none)[Introdução];slot("introduction")} }
  if has("body") { slot("body") }
  if has("conclusions") { heading(level: 1, numbering: none)[Conclusão]; slot("conclusions") }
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
    let a = slot(k)
    let tops = a.fields().at("children", default: (a,)).filter(x => x.func() == heading and x.depth == 1)
    let multiple = tops.len() > 1
    set heading(numbering: if multiple { "A.1" } else { (..n) => if n.pos().len() > 1 { numbering("1.1", ..n.pos().slice(1)) } }, supplement: label-text)
    show heading.where(level: 1): h => {
      next()
      block(width: 100%, sticky: true, above: 0pt, below: lead, {
        set par(first-line-indent: 0pt, justify: false)
        align(left, [#strong(label-text)#if multiple { [ #strong(number(h))] } – #h.body])
      })
    }
    if tops.len() == 0 { heading(level: 1)[Material complementar] }
    a
  }
  if has("appendix") { append("appendix", [APÊNDICE]) }
  if has("annex") { append("annex", [ANEXO]) }
  if has("index") { heading(level: 1, numbering: none)[ÍNDICE]; slot("index") }
}
