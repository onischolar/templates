#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let val(k, default: "") = {
    let v = meta.at(k, default: default)
    if v in ("", none) { default } else { v }
  }
  let slot(k) = slots.at(k, default: none)
  let exists(k) = slot(k) not in (none, [], [ ])
  let authors = if meta.is_blind { () } else { meta.authors.map(a => a.name) }
  let named = not meta.is_blind
  let degree = val("degree", default: "Mestre")
  let kind = if degree in ("Doutor", "Doutora") { "Tese" } else { "Dissertação" }
  let size = int(val("body_size", default: "12")) * 1pt
  let leading = size * 0.725
  let abs-leading = if val("abstract_spacing", default: "1.5") == "1" { size * .15 } else { leading }
  let unit = val("unit")
  let program = val("programme")
  let city = val("city", default: "Campinas")
  let year = val("year")
  let next() = pagebreak(weak: true)
  let centered(body, bold: false) = block(width: 100%, {
    set par(first-line-indent: 0pt, justify: false)
    align(center, text(weight: if bold { "bold" } else { "regular" }, body))
  })
  let front-title(body) = block(width: 100%, sticky: true, above: 0pt, below: leading, {
    centered(body, bold: true)
  })
  let nature() = [
    #kind apresentada #if unit != "" { [à #unit da] } else { [à] } Universidade Estadual de Campinas (UNICAMP) como parte dos requisitos exigidos para a obtenção do título de #degree#if val("degree_name") != "" { [ em #val("degree_name")] }#if val("area") != "" { [ na área de #val("area")] }.
  ]
  set document(title: meta.title, author: authors)
  set text(font: if val("family", default: "serif") == "sans" { ("Arial",)+latin-sans } else { latin-serif }, size: size, lang: "pt", region: "BR", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2cm, all: true), leading: leading, spacing: leading, justify: true)
  show link: set text(fill: black)
  set page(paper: "a4", margin: (left: 3cm, top: 3cm, right: 2cm, bottom: 2cm), header: none, footer: none, numbering: none)
  // First sheet counts as page 1 but has no printed number.
  {
    v(33pt)
    centered([UNIVERSIDADE ESTADUAL DE CAMPINAS (UNICAMP)])
    if unit != "" { centered(upper(unit)) }
    if program != "" { centered([PROGRAMA DE PÓS-GRADUAÇÃO EM #upper(program)]) }
    v(1fr)
    for a in authors { centered(upper(a)) }
    v(1fr)
    centered(upper(meta.title))
    if val("title_en") != "" { v(leading); centered(val("title_en")) }
    v(3fr)
    centered(upper(city))
    centered(year)
  }
  next()
  {
    for a in authors { centered(upper(a)) }
    centered(upper(meta.title))
    v(1fr)
    align(right, block(width: 53%, {
      set align(left)
      set par(first-line-indent: 0pt, leading: leading, justify: true)
      nature()
      if val("cotutelle") != "" {
        parbreak()
        [No âmbito do Acordo de Cotutela firmado entre a Universidade Estadual de Campinas (UNICAMP) e a #val("cotutelle").]
      }
      if val("nature_en") != "" { parbreak(); val("nature_en") }
    }))
    v(2fr)
    set par(first-line-indent: 0pt, justify: false)
    if named and val("supervisor") != "" { [Orientador(a): #val("supervisor")]; parbreak() }
    if named and val("cosupervisor") != "" { [Coorientador(a): #val("cosupervisor")]; parbreak() }
    v(1fr)
    [ESTE TRABALHO CORRESPONDE À VERSÃO FINAL DA #upper(kind) DEFENDIDA.]
    v(25pt)
  }
  next()
  if named and exists("catalogue-card") {
    front-title([FICHA CATALOGRÁFICA])
    slot("catalogue-card")
    next()
  }
  if named and authors.len() > 0 {
    front-title([FOLHA DE APROVAÇÃO])
    centered(upper(authors.join("; ")))
    v(35pt)
    set par(first-line-indent: 0pt, justify: true)
    [#kind apresentada ao Programa de Pós-Graduação#if program != "" { [ em #program] }#if val("defense_date") != "" { [, defendida na data de #val("defense_date")] }.]
    parbreak()
    [Composição da Comissão Examinadora:]
    if val("committee") != "" {
      for member in val("committee").split(";") {
        let fields = member.split("|")
        v(leading)
        [#fields.at(0, default: "")]
        if fields.at(1, default: "") != "" { linebreak(); fields.at(1) }
        parbreak()
      }
    }
    next()
  }
  if named and exists("dedication") {
    align(left, strong[DEDICATÓRIA])
    slot("dedication")
    next()
  }
  if named and exists("acknowledgements") {
    front-title([AGRADECIMENTOS])
    slot("acknowledgements")
    next()
  }
  if exists("epigraph") {
    front-title([EPÍGRAFE])
    slot("epigraph")
    next()
  }
  if exists("abstract") {
    front-title([RESUMO])
    set par(first-line-indent: 0pt, leading: abs-leading, spacing: abs-leading)
    slot("abstract")
    if meta.keywords != "" { parbreak(); [Palavras-chave: #meta.keywords_list.join("; ").] }
    next()
  }
  if exists("abstract-en") {
    front-title([ABSTRACT])
    set text(lang: "en")
    set par(first-line-indent: 0pt, leading: abs-leading, spacing: abs-leading)
    slot("abstract-en")
    if val("keywords_en") != "" { parbreak(); [Keywords: #meta.keywords_en_list.join("; ").] }
    next()
  }
  if exists("abstract-third") {
    front-title(val("third_abstract_title", default: "RESUMO EM UM TERCEIRO IDIOMA"))
    set par(first-line-indent: 0pt, leading: abs-leading)
    slot("abstract-third")
    next()
  }
  context {
    if query(figure.where(kind: image, outlined: true)).len() > 0 {
      front-title([LISTA DE ILUSTRAÇÕES])
      set par(first-line-indent: 0pt, justify: false)
      outline(title: none, target: figure.where(kind: image, outlined: true))
      next()
    }
    if query(figure.where(kind: table, outlined: true)).len() > 0 {
      front-title([LISTA DE TABELAS])
      set par(first-line-indent: 0pt, justify: false)
      outline(title: none, target: figure.where(kind: table, outlined: true))
      next()
    }
  }
  if exists("abbreviations") {
    front-title([LISTA DE ABREVIATURAS E SIGLAS])
    set table(align: left + top)
    slot("abbreviations")
    next()
  }
  if exists("symbols") {
    front-title([LISTA DE SÍMBOLOS])
    set table(align: left + top)
    slot("symbols")
    next()
  }
  context if query(heading.where(outlined: true)).len() > 0 {
    front-title([SUMÁRIO])
    set par(first-line-indent: 0pt, justify: false)
    outline(title: none, depth: 5, indent: 1em)
    next()
  }
  set page(numbering: "1", header: context align(right, counter(page).display("1")), header-ascent: 10pt)
  counter(heading).update(0)
  set heading(numbering: "1.1", supplement: [Seção])
  show heading: set text(size: size)
  let num(h) = context if h.numbering != none { numbering(h.numbering, ..counter(heading).at(h.location())) }
  let heading-block(h, weight: "regular", italic: false) = block(width: 100%, sticky: true, above: leading, below: leading, {
    set par(first-line-indent: 0pt, justify: false)
    text(weight: weight, style: if italic { "italic" } else { "normal" })[#num(h) #h.body]
  })
  show heading.where(level: 1): h => {
    next()
    block(width: 100%, sticky: true, above: 0pt, below: leading, {
      set par(first-line-indent: 0pt, justify: false)
      set text(size: if val("chapter_size") == "14" { 14pt } else { size }, weight: "bold")
      if h.numbering == none { align(center, upper(h.body)) } else { [#num(h) #upper(h.body)] }
    })
  }
  show heading.where(level: 2): h => heading-block(h, weight: "bold")
  show heading.where(level: 3): h => heading-block(h, italic: true)
  show heading.where(level: 4): h => heading-block(h)
  show heading.where(level: 5): h => heading-block(h, italic: true)
  show quote.where(block: true): set block(inset: (left: 4cm))
  show quote.where(block: true): set par(first-line-indent: 0pt, leading: size * .15)
  show footnote.entry: set par(first-line-indent: 0pt, leading: size * .15, justify: false)
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [Figura])
  show figure.where(kind: "quadro"): set figure(supplement: [Quadro])
  show figure.where(kind: "quadro"): set figure.caption(position: top)
  show figure.where(kind: table): set figure(supplement: [Tabela])
  show figure.where(kind: image): set figure.caption(position: top)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: c => context block(width: 100%, sticky: true, {
    set par(first-line-indent: 0pt, justify: false)
    align(center, [#c.supplement #c.counter.display(c.numbering) – #c.body])
  })
  show figure: set block(above: leading, below: leading)
  set table(align: left + top)
  show table.cell: set par(first-line-indent: 0pt, justify: false, leading: 3pt)
  set math.equation(numbering: "(1)", supplement: [Equação])
  if exists("introduction") { let slot-nodes=if slot("introduction").has("children"){slot("introduction").children}else{(slot("introduction"),)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if not slot-has-title{heading(level: 1)[Introdução]};slot("introduction") }
  if exists("body") { slot("body") }
  if exists("discussion") { heading(level: 1, numbering: none)[DISCUSSÃO GERAL]; slot("discussion") }
  if exists("conclusions") { heading(level: 1, numbering: none)[CONCLUSÃO GERAL]; slot("conclusions") }
  if exists("bibliography") or exists("bib_manual") {
    heading(level: 1, numbering: none)[REFERÊNCIAS GERAIS]
    if exists("bibliography") {
      set par(justify: false)
      render-bib(slot("bibliography"), size: size, leading: leading, entry-spacing: leading, hanging-indent: 0pt)
    } else {
      set par(first-line-indent: 0pt, justify: false)
      slot("bib_manual")
    }
  }
  let appendix-part(k, title) = {
    heading(level: 1, numbering: none)[#title]
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: title)
    show heading.where(level: 1): h => heading-block(h, weight: "bold")
    slot(k)
  }
  if exists("appendix") { appendix-part("appendix", [APÊNDICES]) }
  if exists("annex") { appendix-part("annex", [ANEXOS]) }
}
