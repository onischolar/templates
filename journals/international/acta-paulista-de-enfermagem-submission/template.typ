#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-figures.with(layout: p => {
    if p.above { p.words; p.captions; p.body }
    else { p.body; text(weight: "bold", p.captions) }
    if p.note != none { block(above: 4pt, align(left, text(size: 10pt, weight: "regular", p.note))) }
    p.footnotes
  })
  let has(v) = v not in (none, "", [], [ ], ())
  let s(k) = slots.at(k, default: none)
  let g(k, d: "") = meta.at(k, default: d)
  let lang = meta.lang_code
  let tr(pt, en, es) = if lang == "en" { en } else if lang == "es" { es } else { pt }
  let mode = g("document_part", d: "main")
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).map(x => x.name).filter(has).dedup()
  set document(title: meta.title, author: authors.map(a => a.name), keywords: meta.keywords_list)
  set page(paper: "a4", margin: 2.5cm, numbering: "1", number-align: bottom + center)
  set text(font: latin-serif, size: 12pt, lang: lang, region: if lang == "pt" { "BR" } else { none }, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 8.7pt, spacing: 8.7pt, first-line-indent: (amount: 1.25cm, all: true), justify: false)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt)
  show heading: set block(width: 100%, above: 15pt, below: 6pt, sticky: true)
  show heading.where(level: 2): set block(inset: (left: 1.25cm))
  show heading.where(level: 3).or(heading.where(level: 4)).or(heading.where(level: 5)): set block(inset: (left: 2.5cm))
  show heading.where(level: 3).or(heading.where(level: 4)).or(heading.where(level: 5)): set text(weight: "regular", style: "normal")
  set list(marker: [–])
  set figure(numbering: "1", gap: 5pt)
  set figure.caption(separator: [. ])
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set align(left)
  show figure.caption: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
  show figure.where(kind: image): set figure(supplement: tr([Figura], [Figure], [Figura]))
  show figure.where(kind: table): set figure(supplement: tr([Tabela], [Table], [Tabla]))
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  set table(align: left + top, inset: 4pt, stroke: (_, y) => if y == 0 { (bottom: .5pt) })
  show table: set align(center)
  show table.cell: cell => if cell.y == 0 {
    show strong: emph => emph.body
    cell
  } else { cell }
  show raw: set text(font: mono-stack, size: .9em)
  show raw.where(block: true): oni-raw-block
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  set math.equation(numbering: "(1)")
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt)
  let field(label, value) = if has(value) {
    block(width: 100%, above: 6pt, { set par(first-line-indent: 0pt); [*#label* #value] })
  }
  let section(k, label) = if has(s(k)) {
    heading(label)
    s(k)
    parbreak()
  }
  let private(k, label) = if named { section(k, label) }
  let safe(k, label) = if has(if named { s(k) } else { s("anonymous-" + k) }) {
    heading(label)
    if named { s(k) } else { s("anonymous-" + k) }
    parbreak()
  }
  let title() = if has(meta.title) {
    block(width: 100%, below: 12pt, sticky: true, strong(meta.title))
  }
  let author-lines() = {
    for a in authors {
      block(width: 100%, above: 6pt, strong(a.name))
      for unit in units(a) { block(width: 100%, unit) }
      field([E-mail:], a.at("email", default: ""))
      field([ORCID:], a.at("orcid", default: ""))
    }
  }
  let title-sheet() = {
    title()
    field(tr([Tipo de artigo:], [Article type:], [Tipo de artículo:]), if g("article_type") == "Revisão" { tr("Revisão", "Review", "Revisión") } else if g("article_type") == "Relato de experiência" { tr("Relato de experiência", "Experience report", "Informe de experiencia") } else { tr("Artigo original", "Original article", "Artículo original") })
    if named {
      author-lines()
      field(tr([Correspondência:], [Correspondence:], [Correspondencia:]), g("corresponding_author"))
      field([Preprint:], g("preprint"))
      field(tr([Registro:], [Registration:], [Registro:]), g("trial_registration"))
      private("author-contributions", tr([Contribuições dos autores], [Author contributions], [Contribuciones de autores]))
      private("acknowledgements", tr([Agradecimentos], [Acknowledgments], [Agradecimientos]))
      private("funding", tr([Financiamento], [Funding], [Financiación]))
      if named and not has(s("funding")) and g("funding_status") == "none" { field(tr([Financiamento:], [Funding:], [Financiación:]), tr([A pesquisa não recebeu financiamento.], [The research received no funding.], [La investigación no recibió financiación.])) }
    }
    safe("competing-interests", tr([Conflitos de interesse], [Conflicts of interest], [Conflictos de interés]))
    if not has(if named { s("competing-interests") } else { s("anonymous-competing-interests") }) and g("coi_status") == "none" { field(tr([Conflitos de interesse:], [Conflicts of interest:], [Conflictos de interés:]), tr([Não há conflitos de interesse.], [No conflicts of interest.], [No hay conflictos de interés.])) }
  }
  let ab = ("abstract", "abstract-objective", "abstract-methods", "abstract-results", "abstract-conclusions")
  let abstract-block() = {
    if ab.any(k => has(s(k))) {
      heading(tr([Resumo], [Abstract], [Resumen]))
      if has(s("abstract")) { s("abstract"); parbreak() }
      for (k, label) in (
        ("abstract-objective", tr([Objetivo], [Objective], [Objetivo])),
        ("abstract-methods", tr([Métodos], [Methods], [Métodos])),
        ("abstract-results", tr([Resultados], [Results], [Resultados])),
        ("abstract-conclusions", tr([Conclusão], [Conclusion], [Conclusión])),
      ) { if has(s(k)) { field(label, s(k)); parbreak() } }
    }
    if meta.keywords_list.len() > 0 { field(tr([Descritores:], [Descriptors:], [Descriptores:]), meta.keywords_list.join("; ")) }
  }
  let method-notes() = {
    safe("ethics", tr([Ética], [Ethics], [Ética]))
    section("ai-use", tr([Uso de inteligência artificial], [Use of artificial intelligence], [Uso de inteligencia artificial]))
  }
  let body-content() = {
    let method-done = false
    let discussion-done = false
    for (k, label) in (
      ("introduction", tr([Introdução], [Introduction], [Introducción])),
      ("methods", tr([Métodos], [Methods], [Métodos])),
      ("body", none),
      ("results", tr([Resultados], [Results], [Resultados])),
      ("discussion", tr([Discussão], [Discussion], [Discusión])),
      ("conclusions", tr([Conclusão], [Conclusion], [Conclusión])),
      ("figures", none), ("tables", none),
    ) {
      if has(s(k)) {
        let c = s(k)
        if label != none and not c.at("children", default: (c,)).any(x => x.func() == heading and x.depth == 1) { heading(label) }
        if k == "body" {
          let els = c.at("children", default: (c,))
          for (i, e) in els.enumerate() {
            e
            if not method-done and (
              i == els.len() - 1 or (i + 1 < els.len() and els.at(i + 1).func() == heading and els.at(i + 1).depth == 1 and lower(repr(els.at(i + 1).body)).contains("result"))
            ) {
              method-notes()
              method-done = true
            }
            if not discussion-done and (
              i == els.len() - 1 or (i + 1 < els.len() and els.at(i + 1).func() == heading and els.at(i + 1).depth == 1 and lower(repr(els.at(i + 1).body)).contains("conclu"))
            ) {
              section("ai-limitations", tr([Limitações da inteligência artificial], [AI limitations], [Limitaciones de inteligencia artificial]))
              discussion-done = true
            }
          }
        } else { c }
        if k == "methods" and not method-done { method-notes(); method-done = true }
        if k == "discussion" and not discussion-done {
          section("ai-limitations", tr([Limitações da inteligência artificial], [AI limitations], [Limitaciones de inteligencia artificial]))
          discussion-done = true
        }
      }
    }
    if not method-done { method-notes() }
    if not discussion-done { section("ai-limitations", tr([Limitações da inteligência artificial], [AI limitations], [Limitaciones de inteligencia artificial])) }
  }
  let references() = if has(s("bibliography")) or has(s("bib_manual")) {
    heading(tr([Referências], [References], [Referencias]))
    set par(justify: false, first-line-indent: 0pt)
    render-bib(s("bibliography"), leading: 1.8pt, entry-spacing: 1.8pt, hanging-indent: 0pt)
  }
  let supplement() = {
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering: "A.1", supplement: tr([Apêndice], [Appendix], [Apéndice]))
      show heading.where(level: 1): h => context [#tr([Apêndice], [Appendix], [Apéndice]) #numbering(h.numbering, ..counter(heading).at(h.location())) — #h.body]
      let a = s("appendix")
      if not a.at("children", default: (a,)).any(x => x.func() == heading and x.depth == 1) { heading(tr([Material adicional], [Additional material], [Material adicional])) }
      a
    }
    section("supplementary", tr([Material suplementar], [Supplementary material], [Material suplementario]))
  }
  if mode == "title-page" { title-sheet() }
  else if mode == "supplement" { title(); supplement() }
  else {
    title()
    if named { author-lines() }
    abstract-block()
    body-content()
    safe("data-availability", tr([Disponibilidade de dados], [Data availability], [Disponibilidad de datos]))
    if mode == "complete" {
      private("author-contributions", tr([Contribuições dos autores], [Author contributions], [Contribuciones de autores]))
      private("funding", tr([Financiamento], [Funding], [Financiación]))
      if named and not has(s("funding")) and g("funding_status") == "none" { field(tr([Financiamento:], [Funding:], [Financiación:]), tr([A pesquisa não recebeu financiamento.], [The research received no funding.], [La investigación no recibió financiación.])) }
      private("acknowledgements", tr([Agradecimentos], [Acknowledgments], [Agradecimientos]))
      safe("competing-interests", tr([Conflitos de interesse], [Conflicts of interest], [Conflictos de interés]))
    if not has(if named { s("competing-interests") } else { s("anonymous-competing-interests") }) and g("coi_status") == "none" { field(tr([Conflitos de interesse:], [Conflicts of interest:], [Conflictos de interés:]), tr([Não há conflitos de interesse.], [No conflicts of interest.], [No hay conflictos de interés.])) }
    } else if named and ("author-contributions", "funding", "acknowledgements", "competing-interests").any(k => has(s(k))) or (named and (g("funding_status") == "none" or g("coi_status") == "none")) {
      block(tr([As contribuições, o financiamento, os agradecimentos e os conflitos constam da exportação da página de título.], [Author contributions, funding, acknowledgments and conflicts are in the title-page export.], [Las contribuciones, la financiación, los agradecimientos y los conflictos están en la exportación de la portada.]))
    }
    references()
    if has(s("appendix")) or has(s("supplementary")) {
      if mode == "complete" { supplement() }
      else { block(tr([O conteúdo adicional está disponível na exportação de material adicional; envie somente se solicitado pela revista.], [Additional content is available in the additional material export; submit it only if requested by the journal.], [El contenido adicional está disponible en la exportación de material adicional; envíelo solo si lo solicita la revista.])) }
    }
  }
}
