#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(continued: ("(continua)", "(continuação)", "(conclusão)"), repeat-caption: true)
  let val(k, default: "") = {
    let a = meta.at(k, default: default)
    if a in (none, "") { default } else { a }
  }
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors.map(a => a.name) } else { () }
  let degree = val("degree", default: "Mestre")
  let doctor = degree in ("Doutor", "Doutora")
  let kind = if doctor { "Tese de Doutorado" } else { "Dissertação de Mestrado" }
  let article = val("format", default: "classical") == "articles"
  let title-side = if article { left } else { right }
  let lead = 8.7pt
  let labels = state("ufg-page-name", [])
  let next() = pagebreak(weak: true)
  let centered(c) = align(center, block(width: 100%, {
    set par(first-line-indent: 0pt, justify: false)
    c
  }))
  let double-rule(thick: 2.25pt, thin: .75pt) = {
    stack(dir: ttb, spacing: 1pt, line(length:100%,stroke:thick), line(length:100%,stroke:thin))
  }
  let band(c) = block(width: 100%, {
    double-rule(thick: 3pt)
    v(10pt)
    centered(strong(c))
    v(10pt)
    stack(dir:ttb, spacing:1pt, line(length:100%,stroke:.75pt), line(length:100%,stroke:3pt))
  })
  let front-head(c, label: [], bold: true) = {
    labels.update(label)
    block(width: 100%, above: 0pt, below: 15pt, sticky: true, {
      set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
      align(title-side, text(size: 14pt, weight: if bold { "bold" } else { "regular" }, c))
      double-rule()
    })
  }
  let footer(style, ruled: true) = context {
    set text(size: 8pt)
    set par(first-line-indent: 0pt, leading: 1pt, justify: false)
    if ruled { line(length: 96%, stroke: .5pt) }
    align(right, [#labels.at(here()) #h(9pt) #strong(counter(page).display(style))])
  }
  let first-rule = align(left, line(length: 96%, stroke: .5pt))
  let identification() = [
    #kind apresentada ao Programa de Pós-Graduação em Ciências da Saúde da Universidade Federal de Goiás para obtenção do título de #degree em Ciências da Saúde.
  ]
  set document(title: meta.title, author: authors)
  set text(font: latin-sans, lang: "pt", region: "BR", size: 12pt, top-edge: 1em, bottom-edge: 0pt, fill: black)
  set par(leading: lead, spacing: lead, first-line-indent: (amount: 1.25cm, all: true), justify: true)
  show link: set text(fill: black)
  set page(paper: "a4", margin: (left: 3.5cm, right: 3cm, top: 2.5cm, bottom: 2.5cm), numbering: none, header: none, footer: first-rule)
  {
    set text(size: 14pt)
    set par(first-line-indent: 0pt, justify: false, leading: 2.1pt, spacing: 2.1pt)
    if has("cover-logo") {
      align(center, {
        show figure: set figure(numbering: none, outlined: false)
        show figure: f => f.body
        show image: set image(width: 50.2pt, height: 86.3pt, fit: "contain", alt: "Universidade Federal de Goiás")
        block(width: 50.2pt, height: 86.3pt, slot("cover-logo"))
      })
    } else { v(86.3pt) }
    v(8pt)
    centered(strong([UNIVERSIDADE FEDERAL DE GOIÁS]))
    centered(strong([PROGRAMA DE PÓS-GRADUAÇÃO EM CIÊNCIAS DA SAÚDE]))
    v(if article { 1.1fr } else { .8fr })
    for a in authors { centered(strong(upper(a))) }
    v(1.7fr)
    band(meta.title)
    v(if article { 3.3fr } else { 3fr })
    centered(strong([Goiânia]))
    centered(strong(val("year")))
    v(1fr)
  }
  next()
  // Final submission requires the actual separately issued TECA, never fabricated here.
  if named and has("authorization") {
    if not article { set page(footer: none) }
    slot("authorization")
    next()
  }
  counter(page).update(if article and named and has("authorization") { 2 } else { 1 })
  set page(numbering: if article { "i" } else { none }, footer: if article { footer("i", ruled: false) } else { first-rule })
  {
    set text(size: 14pt)
    set par(leading: 2.1pt, spacing: 2.1pt, first-line-indent: 0pt, justify: false)
    for a in authors { centered(strong(upper(a))) }
    v(if article { 2.2fr } else { 1.5fr })
    band(meta.title)
    v(1.3fr)
    align(right, block(width: 43%, {
      set text(size: 11pt)
      set align(left)
      set par(leading: 1.8pt, spacing: 1.8pt, justify: true)
      identification()
      v(12pt)
      if named and val("supervisor") != "" { [Orientador(a): #val("supervisor")]; parbreak() }
      if named and val("cosupervisor") != "" { [Co-orientador(a): #val("cosupervisor")] }
    }))
    v(2fr)
    centered(strong([Goiânia]))
    centered(strong(val("year")))
    v(.5fr)
  }
  next()
  set page(numbering: "i", footer: footer("i", ruled: false))
  if named and has("catalogue-card") {
    v(1fr)
    centered(slot("catalogue-card"))
    v(1fr)
    next()
  }
  if named and has("approval-document") {
    slot("approval-document")
    next()
  } else if named and authors.len() > 0 {
    set par(first-line-indent: 0pt, justify: false)
    if article { v(24pt) }
    centered(strong([Programa de Pós-Graduação em Ciências da Saúde]))
    centered([da Universidade Federal de Goiás])
    v(20pt)
    block(width: 100%, fill: rgb("#b2b2b2"), inset: 12pt, centered(text(size: 14pt, weight: "bold")[BANCA EXAMINADORA DA #upper(kind)]))
    v(20pt)
    grid(columns: (auto, 1fr), column-gutter: 5pt, row-gutter: 12pt, align: left + top,
      strong([Aluno(a):]), authors.join("; "),
      strong([Orientador(a):]), val("supervisor"),
      strong([Co-orientador(a):]), val("cosupervisor"),
    )
    v(24pt)
    block(width: 100%, fill: rgb("#b2b2b2"), inset: 5pt, strong([Membros:]))
    if val("committee") != "" {
      for (i,m) in val("committee").split(";").enumerate() {
        let parts = m.split("|")
        block(width: 100%, fill: rgb("#b2b2b2"), inset: 5pt, grid(columns: (auto, 1fr), column-gutter: 7pt, align: left + top, [#(i+1).], [#parts.at(0, default:"")#if parts.at(1, default:"")!="" { [ — #parts.at(1)] }]))
      }
    }
    v(24pt)
    [#strong([Data:]) #val("defense_date")]
    next()
  }
  if named and has("dedication") {
    v(1fr)
    align(right, block(width: 55%, {
      set par(first-line-indent: 0pt, justify: false)
      emph(strong(slot("dedication")))
    }))
    v(.7fr)
    next()
  }
  if named and has("acknowledgements") {
    front-head([AGRADECIMENTOS])
    slot("acknowledgements")
    next()
  }
  if named and has("epigraph") { slot("epigraph"); next() }
  set page(footer: footer("i"))
  set heading(numbering: "1.1", supplement: [Seção])
  context if query(heading.where(outlined: true)).len() > 0 {
    front-head([SUMÁRIO], label: [Sumário])
    set par(first-line-indent: 0pt, justify: false)
    show outline.entry: e => {
      let h = e.element
      let prefix = if h.supplement in ([Apêndice], [Anexo]) and h.depth==1 { [#h.supplement #e.prefix() –] } else { e.prefix() }
      let title = if h.depth == 1 { upper(e.body()) } else if h.depth == 2 { strong(upper(e.body())) } else if h.depth == 3 { strong(e.body()) } else if h.depth == 4 { emph(e.body()) } else { e.body() }
      link(h.location(), pad(left:(h.depth - 1)*12pt, grid(columns:(auto,1fr,auto), column-gutter:5pt, align:left+top, prefix, [#title #box(width:1fr,e.fill)],e.page())))
    }
    outline(title: none, depth: 5)
    next()
  }
  context {
    let f = figure.where(kind: image, outlined: true)
    let t = figure.where(kind: table, outlined: true)
    let q = figure.where(kind: "quadro", outlined: true)
    let a = heading.where(level: 1, supplement: [Anexo], outlined: true)
    if query(f).len()+query(t).len()+query(q).len()+query(a).len() > 0 or has("annex-list") {
      front-head([TABELAS, FIGURAS E ANEXOS], label: [Tabelas, figuras e anexos])
      set par(first-line-indent: 0pt, justify: false)
      if query(f).len()>0 { outline(title: none, target: f) }
      if query(t).len()>0 { outline(title: none, target: t) }
      if query(q).len()>0 { outline(title: none, target: q) }
      if query(a).len()>0 {
        show outline.entry: e => link(e.element.location(), e.indented([Anexo #e.prefix() –], [#e.body() #box(width:1fr,e.fill) #e.page()]))
        outline(title: none, target: a)
      }
      if has("annex-list") { slot("annex-list") }
      next()
    }
  }
  if has("abbreviations") or has("symbols") {
    front-head([SÍMBOLOS, SIGLAS E ABREVIATURAS], label: [Símbolos, siglas e abreviaturas])
    set par(first-line-indent: 0pt, justify: false)
    set table(align: left + top)
    if has("abbreviations") { slot("abbreviations") }
    if has("abbreviations") and has("symbols"){parbreak()}
    if has("symbols") { slot("symbols") }
    next()
  }
  if has("nomenclature") {
    front-head([NOMENCLATURA DAS ESPÉCIES BIOLÓGICAS], label: [Nomenclatura])
    slot("nomenclature")
    next()
  }
  if has("abstract") {
    front-head([RESUMO], label: [Resumo], bold: article)
    slot("abstract")
    if meta.keywords != "" { parbreak(); [#strong([Palavras-chave:]) #meta.keywords_list.join("; ").] }
    next()
  }
  if has("abstract-en") {
    front-head([ABSTRACT], label: [Abstract], bold: article)
    set text(lang: "en")
    slot("abstract-en")
    if val("keywords_en") != "" { parbreak(); [#strong([Keywords:]) #meta.keywords_en_list.join("; ").] }
    next()
  }
  set page(numbering: "1", footer: footer("1"))
  counter(page).update(1)
  counter(heading).update(0)
  show heading: set text(size:12pt,weight:"regular")
  let number(h) = context if h.numbering != none { numbering(h.numbering, ..counter(heading).at(h.location())) }
  show heading.where(level: 1): h => {
    next()
    labels.update(h.body)
    block(width: 100%, above: 0pt, below: 15pt, sticky: true, {
      set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
      stack(dir:ttb, spacing:4pt, align(title-side, text(size:14pt,weight:"regular")[#number(h) #upper(h.body)]), double-rule())
    })
  }
  show heading.where(level: 2): h => block(width: 100%, above: lead, below: lead, sticky: true, {
    set par(first-line-indent: 0pt, justify: false)
    strong([#number(h) #upper(h.body)])
  })
  show heading.where(level: 3): h => block(width: 100%, above: lead, below: lead, sticky: true, {
    set par(first-line-indent: 0pt, justify: false)
    strong([#number(h) #h.body])
  })
  show heading.where(level: 4): h => block(width: 100%, above: lead, below: lead, sticky: true, {
    set par(first-line-indent: 0pt, justify: false)
    emph([#number(h) #h.body])
  })
  show heading.where(level: 5): h => block(width: 100%, above: lead, below: lead, sticky: true, {
    set par(first-line-indent: 0pt, justify: false)
    [#number(h) #h.body]
  })
  show quote.where(block: true): set block(inset: (left: 4cm))
  show quote.where(block: true): set text(size: 10pt)
  show quote.where(block: true): set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 1.5pt)
  set figure(numbering: "1", gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [Figura])
  show figure.where(kind: table): set figure(supplement: [Tabela])
  show figure.where(kind: "quadro"): set figure(supplement: [Quadro])
  show figure.where(kind: "quadro"): set table(stroke: .4pt)
  show figure.caption: set text(size: 11pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 1.8pt, justify: false)
  show figure.caption: set align(left)
  show figure.caption: set block(sticky: true)
  set figure.caption(separator: [: ])
  show figure.where(kind: image): set figure.caption(position: top)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: "quadro"): set figure.caption(position: top)
  show figure: set block(above: lead, below: lead)
  set table(align: left + top)
  show table: set text(size: 11pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [Equação])
  if has("introduction") { let slot-nodes=if slot("introduction").has("children"){slot("introduction").children}else{(slot("introduction"),)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if not slot-has-title{heading(level: 1)[Introdução]};slot("introduction") }
  if has("body") { slot("body") }
  if named and has("publications") and not article {block(width:100%,above:6pt,below:6pt,[A seção de publicações é incluída no formato de tese por artigos. Selecione essa modalidade, se aplicável.])}
  if has("publications") and article { heading(level: 1)[Publicações]; slot("publications") }
  if has("conclusions") { heading(level: 1, if article { [Considerações finais] } else { [Conclusões] }); slot("conclusions") }
  if has("bibliography") or has("bib_manual") {
    heading(level: 1, numbering: none)[Referências]
    if has("bibliography") {
      set par(justify: false)
      render-bib(slot("bibliography"), size: 12pt, leading: 1.8pt, entry-spacing: 13.8pt, hanging-indent: 0pt)
    } else {
      set par(first-line-indent: 0pt, justify: false, leading: 1.8pt, spacing: 13.8pt)
      slot("bib_manual")
    }
  }
  let supplements(k, term) = {
    counter(heading).update(0)
    set heading(numbering: "1.1", supplement: term)
    show heading.where(level:1): h => {
      next()
      labels.update([#term])
      block(width: 100%, below: 15pt, sticky: true, {
        align(title-side, text(size: 14pt)[#term #number(h) – #h.body])
        double-rule()
      })
    }
    let s = slot(k)
    if s.fields().at("children", default: (s,)).filter(x => x.func()==heading and x.depth==1).len()==0 { heading(level:1)[Material complementar] }
    s
  }
  if has("appendix") { supplements("appendix", [Apêndice]) }
  if has("annex") { supplements("annex", [Anexo]) }
}
