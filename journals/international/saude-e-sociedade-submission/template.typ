#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let g(k, d: "") = meta.at(k, default: d)
  let has(v) = v not in (none, "", [], [ ], ())
  let lang = meta.lang_code
  let tr(pt, en, es) = if lang == "en" { en } else if lang == "es" { es } else { pt }
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let mode = g("document_part", d: "main")
  set document(title: meta.title, author: authors.map(a => a.name), keywords: meta.keywords_list)
  set page(paper: "a4", margin: 2.5cm, numbering: "1", number-align: bottom + center)
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, lang: lang, region: if lang == "pt" { "BR" } else { none }, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 8.7pt, spacing: 8.7pt, justify: false, first-line-indent: 0pt)
  set heading(numbering: none)
  show heading: set block(width: 100%, above: 15pt, below: 6pt, sticky: true)
  show heading: set text(size: 12pt, weight: "bold")
  show heading.where(level: 2): set text(weight: "bold", style: "italic")
  show heading.where(level: 3).or(heading.where(level: 4)).or(heading.where(level: 5)): set text(weight: "regular", style: "italic")
  set figure(numbering: "1", gap: 5pt)
  set figure.caption(separator: [. ])
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set align(left)
  show figure.where(kind: table): set figure(supplement: tr([Tabela], [Table], [Tabla]))
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure(supplement: tr([Figura], [Figure], [Figura]))
  show figure.where(kind: image): set figure.caption(position: bottom)
  set table(align: left + top, inset: 4pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  set math.equation(numbering: "(1)")
  let field(label, value) = if has(value) { block(width: 100%, above: 6pt)[*#label* #value] }
  let section(k, label) = if has(s(k)) { heading(label); s(k); parbreak() }
  let private(k, label) = if named { section(k, label) }
  let safe(k, label) = if has(if named { s(k) } else { s("anonymous-" + k) }) {
    heading(label)
    if named { s(k) } else { s("anonymous-" + k) }
    parbreak()
  }
  let title() = {
    if has(meta.title) { block(width: 100%, below: 6pt, sticky: true, strong(meta.title)) }
    if lang != "en" and has(g("title_en")) { block(width: 100%, below: 6pt, sticky: true, strong(g("title_en"))) }
    if lang != "pt" and has(g("title_pt")) { block(width: 100%, below: 6pt, sticky: true, strong(g("title_pt"))) }
  }
  let authors-info() = {
    for a in authors {
      block(width: 100%, above: 6pt, strong(a.name))
      for u in a.at("affiliation_list", default: ()).map(u => u.name).filter(has).dedup() { block(width: 100%, u) }
      field([E-mail:], a.at("email", default: ""))
      field([ORCID:], a.at("orcid", default: ""))
    }
  }
  let private-fields() = {
    if named {
      field(tr([Correspondência:], [Correspondence:], [Correspondencia:]), g("corresponding_author"))
      field([Preprint:], g("preprint"))
      field(tr([Origem:], [Origin:], [Origen:]), g("thesis_origin"))
      private("author-contributions", tr([Contribuições dos autores – CRediT], [Author contributions – CRediT], [Contribuciones de autores – CRediT]))
      private("funding", tr([Financiamento], [Funding], [Financiación]))
      private("acknowledgements", tr([Agradecimentos], [Acknowledgments], [Agradecimientos]))
    }
    safe("competing-interests", tr([Conflitos de interesse], [Competing interests], [Conflictos de interés]))
  }
  let title-sheet() = {
    title()
    let category = g("article_type")
    let label = if category == "essay" { tr("Ensaio", "Essay", "Ensayo") } else if category == "review" { tr("Revisão", "Review", "Revisión") } else if category == "opinion" { tr("Opinião", "Opinion", "Opinión") } else if category == "interview" { tr("Entrevista", "Interview", "Entrevista") } else { tr("Artigo original", "Research article", "Artículo original") }
    field(tr([Tipo de artigo:], [Article type:], [Tipo de artículo:]), label)
    authors-info()
    private-fields()
  }
  let abstracts() = {
    if has(s("abstract")) { heading(tr([Resumo], [Abstract], [Resumen])); s("abstract"); parbreak() }
    let primary-words = if meta.keywords_list.len() > 0 { meta.keywords_list.join("; ") } else if lang == "pt" { g("keywords_pt") } else if lang == "en" { g("keywords_en") } else { "" }
    if has(primary-words) { field(tr([Palavras-chave:], [Keywords:], [Palabras clave:]), primary-words) }
    if has(s("abstract-en")) { heading[Abstract]; s("abstract-en"); parbreak() }
    if has(g("keywords_en")) and (lang != "en" or has(s("abstract-en"))) { field([Keywords:], g("keywords_en")) }
    if has(g("keywords_pt")) and lang != "pt" { field([Palavras-chave:], g("keywords_pt")) }
  }
  let keys = ("introduction", "methods", "body", "results", "discussion", "conclusions", "figures", "tables")
  let body-content() = {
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
        c
        parbreak()
      }
    }
  }
  let refs-list() = if has(s("bibliography")) or has(s("bib_manual")) {
    heading(tr([Referências], [References], [Referencias]))
    set par(justify: false)
    render-bib(s("bibliography"), leading: 8.7pt, entry-spacing: 8.7pt, hanging-indent: 0pt)
  }
  let appendix() = {
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering: "A.1", supplement: tr([Apêndice], [Appendix], [Apéndice]))
      show heading.where(level: 1): h => context {
        block(width: 100%, above: 12pt, below: 6pt, sticky: true)[#tr([Apêndice], [Appendix], [Apéndice]) #numbering(h.numbering, ..counter(heading).at(h.location())) — #h.body]
      }
      let c = s("appendix")
      if not c.at("children", default: (c,)).any(x => x.func() == heading and x.depth == 1) { heading[Informações adicionais] }
      c
      parbreak()
    }
    section("supplementary", tr([Material suplementar], [Supplementary material], [Material suplementario]))
  }
  let note-counter = counter("saude-endnote")
  let capture-note(f) = context {
    note-counter.step()
    context {
      let n = note-counter.get().first()
      [#metadata((number: n, body: f.body))<saude-note>#link(label("saude-note-" + str(n)), super(str(n)))]
    }
  }
  let notes-list() = context {
    let entries = query(<saude-note>).map(e => e.value)
    if entries.len() > 0 or has(s("notes")) {
      heading(tr([Notas], [Endnotes], [Notas]))
      for e in entries {
        block(width: 100%)[#metadata(none)#label("saude-note-" + str(e.number))#super(str(e.number)) #e.body]
      }
      if has(s("notes")) { s("notes") }
    }
  }
  let record(f) = context {
    let p = oni-parts(f)
    if p == none { return f }
    let n = f.counter.at(f.location()).first()
    pdf.artifact([#metadata((kind: f.kind, n: n, numbering: f.numbering, supplement: f.supplement, body: p.body, title: p.title, translated: p.translated, note: p.note, footnotes: p.footnotes))<saude-art>])
    if mode == "main" {
      block(width: 100%, above: 6pt, below: 6pt)[#f.supplement #numbering(f.numbering, n) #tr([— disponível no arquivo separado de], [— included in the separate], [— disponible en el archivo separado de]) #if f.kind == table { tr([tabelas.], [tables export.], [tablas.]) } else { tr([figuras.], [figures export.], [figuras.]) }]
    }
  }
  let record-table(t) = {
    pdf.artifact([#metadata(t)<saude-table>])
    if mode == "main" { block(tr([Tabela disponível no arquivo separado de tabelas.], [Table included in the separate tables export.], [Tabla disponible en el archivo separado de tablas.])) }
  }
  let art-output(kind) = context {
    for item in query(<saude-art>).map(m => m.value).filter(v => v.kind == kind) {
      let caption = block(width: 100%, above: 6pt, below: 5pt, sticky: kind == table)[*#item.supplement #numbering(item.numbering, item.n).* #if item.title != none { item.title }]
      if kind == table { caption; item.body } else { item.body; caption }
      if item.translated != none { block(item.translated) }
      if item.note != none { block(item.note) }
      item.footnotes
      parbreak()
    }
    if kind == table { for t in query(<saude-table>) { t.value; parbreak() } }
  }
  if mode == "title-page" { title-sheet() }
  else if mode in ("artwork", "tables") {
    set footnote.entry(separator: [])
    show footnote.entry: e => context {
      if not query(<saude-hidden-note>).any(m => m.value == e.note.location()) { e }
    }
    {
      show selector(text).or(heading, math.equation, raw, ref, list, enum, parbreak): _ => []
      show footnote: f => context { pdf.artifact([#metadata(f.location())<saude-hidden-note>]) }
      show figure.where(kind: image): record
      show figure.where(kind: table): record
      show table: record-table
      for k in keys + ("appendix", "supplementary") { if has(s(k)) { s(k) } }
    }
    art-output(if mode == "tables" { table } else { image })
  } else if mode == "supplement" { title(); appendix() }
  else {
    set footnote.entry(separator: [], clearance: 0pt, gap: 0pt, indent: 0pt)
    show footnote.entry: _ => []
    show footnote: capture-note
    title()
    if named { authors-info() }
    abstracts()
    {
      show figure.where(kind: image): f => if mode == "main" { record(f) } else { f }
      show figure.where(kind: table): f => if mode == "main" { record(f) } else { f }
      show table: t => if mode == "main" { record-table(t) } else { t }
      body-content()
      appendix()
    }
    safe("ethics", tr([Ética], [Ethics], [Ética]))
    safe("data-availability", tr([Disponibilidade de dados], [Data availability], [Disponibilidad de datos]))
    if mode == "complete" { private-fields() }
    else if named and ("author-contributions", "funding", "acknowledgements", "competing-interests").any(k => has(s(k))) {
      block(tr([As declarações e contribuições estão na exportação da folha de rosto.], [Declarations and author contributions are included in the title-page export.], [Las declaraciones y contribuciones están disponibles en la exportación de portada.]))
    }
    notes-list()
    refs-list()
  }
}
