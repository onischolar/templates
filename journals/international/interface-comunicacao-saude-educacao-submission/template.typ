#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset: (left: 4cm))
  show: oni-figures
  let has(v) = v not in (none, "", [], [ ], ())
  let s(k) = slots.at(k, default: none)
  let g(k, d: "") = meta.at(k, default: d)
  let lang = meta.lang_code
  let tr(pt, en, es) = if lang == "en" { en } else if lang == "es" { es } else { pt }
  let mode = g("document_part", d: "main")
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  set document(title: meta.title, author: authors.map(a => a.name), keywords: meta.keywords_list)
  set page(paper: "a4", margin: 2.5cm, numbering: "1", number-align: bottom + center)
  set text(font: ("Arial",) + latin-sans, size: 12pt, lang: lang, region: if lang == "pt" { "BR" } else { none }, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 8.7pt, spacing: 8.7pt, justify: false, first-line-indent: 0pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(width: 100%, above: 15pt, below: 6pt, sticky: true)
  show heading.where(level: 2): set text(weight: "regular", style: "normal")
  show heading.where(level: 3).or(heading.where(level: 4)).or(heading.where(level: 5)): set text(weight: "regular", style: "normal")
  show heading.where(level: 2).or(heading.where(level: 3)).or(heading.where(level: 4)).or(heading.where(level: 5)): h => block(width: 100%, inset: (left: (h.depth - 2) * .65cm), above: 12pt, below: 6pt, sticky: true)[\[#h.body\]]
  set footnote(numbering: "(a)")
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 1.5pt, spacing: 1.5pt)
  show quote.where(block: true): set block(above: 12pt, below: 12pt)
  show quote.where(block: true): set text(size: 10pt)
  show quote.where(block: true): set par(leading: 1.5pt, spacing: 1.5pt)
  set figure(numbering: "1", gap: 5pt)
  set figure.caption(separator: [. ])
  show figure.caption: set text(size: 9pt)
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set par(leading: 1.35pt, spacing: 1.35pt, first-line-indent: 0pt)
  show figure.caption: set align(left)
  show figure.where(kind: image): set figure(supplement: tr([Figura], [Figure], [Figura]))
  show figure.where(kind: table): set figure(supplement: tr([Tabela], [Table], [Tabla]))
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  set table(align: left + top, inset: 4pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  set math.equation(numbering: "(1)")
  let field(label, value) = if has(value) {
    block(width: 100%, above: 6pt, [*#label* #value])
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
  let author-lines() = {
    for (i, a) in authors.enumerate() {
      block(width: 100%, above: 6pt)[*#a.name* #super(numbering("(a)", i + 1))]
      let orgs = a.at("affiliation_list", default: ()).map(x => x.name).filter(has).dedup()
      for org in orgs { block(width: 100%, org) }
      field([E-mail:], a.at("email", default: ""))
      field([ORCID:], a.at("orcid", default: ""))
    }
  }
  let titles(summary: true) = {
    let languages = (("pt", [Resumo], [Palavras-chave:]), ("es", [Resumen], [Palabras clave:]), ("en", [Abstract], [Keywords:]))
    for (lg, label, words) in languages {
      let fallback = lg == lang
      let title = g("title_" + lg, d: "")
      let title = if has(title) { title } else if fallback { meta.title } else { none }
      let abstract = s("abstract-" + lg)
      let content = if fallback and has(s("abstract")) and has(abstract) { s("abstract") + parbreak() + abstract } else if fallback and has(s("abstract")) { s("abstract") } else { abstract }
      let keywords = g("keywords_" + lg)
      let keywords = if has(keywords) { keywords } else if fallback { meta.keywords_list.join(". ") } else { "" }
      if has(title) { block(width: 100%, above: 9pt, below: 6pt, sticky: true, strong(title)) }
      if summary {
        if has(content) { block(width: 100%)[*#label*]; content; parbreak() }
        if has(keywords) { field(words, keywords) }
      }
    }
  }
  let title-sheet() = {
    titles(summary: false)
    field(tr([Seção:], [Section:], [Sección:]), if g("article_type") == "Revisão" { tr("Revisão", "Review", "Revisión") } else if g("article_type") == "Relato de experiência" { tr("Relato de experiência", "Experience report", "Informe de experiencia") } else { tr("Artigo original", "Original article", "Artículo original") })
    if named {
      author-lines()
      field(tr([Correspondência:], [Correspondence:], [Correspondencia:]), g("corresponding_author"))
      field([Preprint:], g("preprint"))
      field(tr([Registro:], [Registration:], [Registro:]), g("trial_registration"))
      private("cover-letter", tr([Carta de apresentação], [Cover letter], [Carta de presentación]))
      private("author-contributions", tr([Contribuições dos autores], [Author contributions], [Contribuciones de autores]))
      private("funding", tr([Financiamento], [Funding], [Financiación]))
      if named and not has(s("funding")) and g("funding_status") == "none" { field(tr([Financiamento:], [Funding:], [Financiación:]), tr([A pesquisa não recebeu financiamento.], [The research received no funding.], [La investigación no recibió financiación.])) }
      private("acknowledgements", tr([Agradecimentos], [Acknowledgments], [Agradecimientos]))
    }
    safe("competing-interests", tr([Conflitos de interesse], [Competing interests], [Conflictos de interés]))
    if not has(if named { s("competing-interests") } else { s("anonymous-competing-interests") }) and g("coi_status") == "none" { field(tr([Conflitos de interesse:], [Competing interests:], [Conflictos de interés:]), tr([Não há conflitos de interesse.], [No competing interests.], [No hay conflictos de interés.])) }
    safe("ethics", tr([Ética], [Ethics], [Ética]))
    safe("data-availability", tr([Disponibilidade de dados], [Data availability], [Disponibilidad de datos]))
  }
  let body-keys = ("introduction", "methods", "body", "results", "discussion", "conclusions", "figures", "tables")
  let references(c) = {
    if c.func() == ref { return (c.target,) }
    if c.has("children") { return c.children.map(references).flatten() }
    if c.has("body") { return references(c.body) }
    if c.has("child") { return references(c.child) }
    ()
  }
  let body-refs = body-keys.filter(k => has(s(k))).map(k => references(s(k))).flatten().dedup()
  let paragraphs(c) = c.at("children", default: (c,)).fold(([],), (acc, e) => {
    if e.func() == parbreak { acc + ([],) }
    else { acc.slice(0, -1) + (acc.last() + e,) }
  }).filter(has)
  let narrative(c, prior) = context {
    if mode != "main" { return c }
    let art = query(<interface-art>).map(m => m.value)
    let placed = prior
    for paragraph in paragraphs(c) {
      paragraph
      parbreak()
      for target in references(paragraph).dedup() {
        let matches = art.filter(item => item.target == target)
        if matches.len() == 1 and target not in placed {
          let item = matches.first()
          block(width: 100%, above: 6pt, below: 6pt)[#tr([Inserir], [Insert], [Insertar]) #item.supplement #numbering(item.numbering, item.n) #tr([aqui.], [here.], [aquí.])]
          placed += (target,)
        }
      }
    }
  }
  let body-content() = {
    let method-done = false
    let prior = ()
    let ethics() = safe("ethics", tr([Ética], [Ethics], [Ética]))
    for (k, label) in (
      ("introduction", tr([Introdução], [Introduction], [Introducción])),
      ("methods", tr([Metodologia], [Methods], [Metodología])),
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
          let next-results = els.position(e => e.func() == heading and e.depth == 1 and lower(repr(e.body)).contains("result"))
          if not method-done and next-results != none {
            let first = els.slice(0, next-results).join()
            narrative(first, prior)
            prior += references(first)
            ethics()
            method-done = true
            narrative(els.slice(next-results).join(), prior)
          } else { narrative(c, prior) }
        } else { narrative(c, prior) }
        prior += references(c)
        if k == "methods" and not method-done { ethics(); method-done = true }
      }
    }
    if not method-done { ethics() }
  }
  let additional(k, label) = if has(s(k)) {
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: label)
    show heading.where(level: 1): h => context {
      block(width: 100%, sticky: true, above: 12pt, below: 6pt)[#label #numbering(h.numbering, ..counter(heading).at(h.location())) — #h.body]
    }
    show heading.where(level: 2).or(heading.where(level: 3)).or(heading.where(level: 4)).or(heading.where(level: 5)): h => h
    let content = s(k)
    if not content.at("children", default: (content,)).any(x => x.func() == heading and x.depth == 1) { heading(label) }
    content
    parbreak()
  }
  let refs-list() = if has(s("bibliography")) or has(s("bib_manual")) {
    heading(tr([Referências], [References], [Referencias]))
    set par(justify: false)
    render-bib(s("bibliography"), leading: 1.8pt, entry-spacing: 15.6pt, hanging-indent: 0pt)
  }
  let record(f) = context {
    let p = oni-parts(f)
    if p == none { return f }
    let n = f.counter.at(f.location()).first()
    pdf.artifact([#metadata((kind: f.kind, n: n, target: f.at("label", default: none), numbering: f.numbering, supplement: f.supplement, body: p.body, title: p.title, translated: p.translated, note: p.note, footnotes: p.footnotes))<interface-art>])
    if mode == "main" {
      let target = f.at("label", default: none)
      if target == none or target not in body-refs {
        block(width: 100%, above: 6pt, below: 6pt)[#tr([Inserir], [Insert], [Insertar]) #f.supplement #numbering(f.numbering, n) #tr([aqui.], [here.], [aquí.])]
      }
    }
  }
  let record-table(t) = {
    pdf.artifact([#metadata(t)<interface-table>])
    if mode == "main" { block(tr([Inserir tabela aqui.], [Insert table here.], [Insertar tabla aquí.])) }
  }
  let output-art(kind) = context {
    for item in query(<interface-art>).map(m => m.value).filter(v => v.kind == kind) {
      let caption = block(width: 100%, above: 5pt, below: 5pt, sticky: kind == table, text(size: 9pt)[*#item.supplement #numbering(item.numbering, item.n).* #if item.title != none {item.title}])
      if kind == table {caption; item.body} else {item.body; caption}
      if item.translated != none { block(text(size: 9pt, item.translated)) }
      if item.note != none { block(text(size: 9pt, item.note)) }
      item.footnotes
      parbreak()
    }
    if kind == table {
      for t in query(<interface-table>) { t.value; parbreak() }
    }
  }
  show footnote.entry: e => context {
    if not query(<interface-suppressed-note>).any(m => m.value == e.note.location()) { e }
  }
  if mode == "title-page" { title-sheet() }
  else if mode in ("artwork", "tables") {
    set footnote.entry(separator: []) if mode == "artwork"
    {
      show selector(text).or(heading, math.equation, raw, ref, list, enum, parbreak): _ => []
      show footnote: f => context { pdf.artifact([#metadata(f.location())<interface-suppressed-note>]) }
      show figure.where(kind: image): record
      show figure.where(kind: table): record
      show table: record-table
      for k in body-keys { if has(s(k)) { s(k) } }
      if has(s("appendix")) { s("appendix") }
      if has(s("annex")) { s("annex") }
    }
    output-art(if mode == "tables" { table } else { image })
  } else {
    titles()
    if named {
      author-lines()
      counter(footnote).update(authors.len())
    }
    {
      show figure.where(kind: image): f => if mode == "main" { record(f) } else { f }
      show figure.where(kind: table): f => if mode == "main" { record(f) } else { f }
      show table: t => if mode == "main" { record-table(t) } else { t }
      body-content()
      additional("appendix", tr([Apêndice], [Appendix], [Apéndice]))
      additional("annex", tr([Anexo], [Annex], [Anexo]))
    }
    safe("data-availability", tr([Disponibilidade de dados], [Data availability], [Disponibilidad de datos]))
    if mode == "complete" {
      private("cover-letter", tr([Carta de apresentação], [Cover letter], [Carta de presentación]))
      private("author-contributions", tr([Contribuições dos autores], [Author contributions], [Contribuciones de autores]))
      private("funding", tr([Financiamento], [Funding], [Financiación]))
      if named and not has(s("funding")) and g("funding_status") == "none" { field(tr([Financiamento:], [Funding:], [Financiación:]), tr([A pesquisa não recebeu financiamento.], [The research received no funding.], [La investigación no recibió financiación.])) }
      private("acknowledgements", tr([Agradecimentos], [Acknowledgments], [Agradecimientos]))
      safe("competing-interests", tr([Conflitos de interesse], [Competing interests], [Conflictos de interés]))
    if not has(if named { s("competing-interests") } else { s("anonymous-competing-interests") }) and g("coi_status") == "none" { field(tr([Conflitos de interesse:], [Competing interests:], [Conflictos de interés:]), tr([Não há conflitos de interesse.], [No competing interests.], [No hay conflictos de interés.])) }
    } else if named and ("cover-letter", "author-contributions", "funding", "acknowledgements", "competing-interests").any(k => has(s(k))) or (named and (g("funding_status") == "none" or g("coi_status") == "none")) {
      block(tr([A carta de apresentação, as contribuições dos autores e as declarações privadas estão na exportação da página de rosto.], [Cover letter, author contributions and private declarations are included in the title-page export.], [La carta de presentación, las contribuciones y las declaraciones privadas están disponibles en la exportación de portada.]))
    }
    refs-list()
  }
}
