#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let s(k) = slots.at(k, default: none)
  let g(k, d: "") = meta.at(k, default: d)
  let has(v) = v not in (none, "", [], [ ], ())
  let lang = meta.lang_code
  let tr(pt, en, es) = if lang == "en" { en } else if lang == "es" { es } else { pt }
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let mode = g("document_part", d: "main")
  let family = if g("font_family") == "Arial" { ("Arial",) + latin-sans } else { ("Times New Roman",) + latin-serif }
  show: oni-academic-defaults
  show: oni-figures.with(layout: p => {
    if p.above { p.words; p.captions; p.body } else { p.body; p.captions }
    if p.note != none { block(above: 3pt, align(left, text(size: 10pt, p.note))) }
    p.footnotes
  })
  set document(title: meta.title, author: authors.map(a => a.name), keywords: meta.keywords_list)
  set page(paper: "a4", margin: 2cm, numbering: none, header-ascent: 17.3%, footer-descent: 15.2%,
    header: context align(center, text(font: latin-sans, size: 11pt)[#tr([Página], [Page], [Página]) #text(size: 12pt, weight: "bold", str(counter(page).get().first())) #tr([de], [of], [de]) #text(size: 12pt, weight: "bold", str(counter(page).final().first()))]),
    footer: align(left, text(font: latin-sans, size: 10pt)[_Physis: Revista de Saúde Coletiva_, Rio de Janeiro,]))
  set text(font: family, size: 12pt, lang: lang, region: if lang == "pt" { "BR" } else { none }, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 1.8pt, spacing: 7.8pt, justify: true, first-line-indent: 0pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(width: 100%, above: 12pt, below: 7.8pt, sticky: true)
  show heading.where(level: 2): set text(weight: "bold", style: "italic")
  show heading.where(level: 3).or(heading.where(level: 4)).or(heading.where(level: 5)): set text(weight: "regular", style: "italic")
  set figure(numbering: "1", gap: 5pt)
  set figure.caption(separator: [. ])
  show figure.caption: set text(size: 10pt)
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set align(left)
  show figure.where(kind: image): set figure(supplement: tr([Figura], [Figure], [Figura]))
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure(supplement: tr([Tabela], [Table], [Tabla]))
  show figure.where(kind: table): set figure.caption(position: top)
  set table(align: left + top, inset: 4pt)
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
    let primary = if lang == "en" and has(g("title_pt")) { g("title_pt") } else { meta.title }
    let english = if lang == "en" { meta.title } else { g("title_en") }
    if has(primary) { block(width: 100%, inset: (top: 31.75pt), below: 8.1pt, sticky: true, align(center, text(size: 14pt, weight: "bold", primary))) }
    if has(english) and english != primary { block(width: 100%, above: 8.1pt, below: if named { 12pt } else { 47.8pt }, sticky: true, align(center, text(size: 14pt, weight: "bold", english))) }
  }
  let authors-info() = {
    for a in authors {
      block(width: 100%, above: 6pt, strong(a.name))
      for unit in a.at("affiliation_list", default: ()).map(x => x.name).filter(has).dedup() { block(width: 100%, unit) }
      field([E-mail:], a.at("email", default: ""))
      field([ORCID:], a.at("orcid", default: ""))
    }
  }
  let title-sheet() = {
    title()
    authors-info()
    if named {
      field(tr([Correspondência:], [Correspondence:], [Correspondencia:]), g("corresponding_author"))
      field([Preprint:], g("preprint"))
      field(tr([Origem:], [Origin:], [Origen:]), g("thesis_origin"))
      private("author-contributions", tr([Contribuições dos autores], [Author contributions], [Contribuciones de autores]))
      private("responsibility", tr([Declaração de responsabilidade], [Responsibility declaration], [Declaración de responsabilidad]))
    }
    safe("competing-interests", tr([Conflitos de interesse], [Conflicts of interest], [Conflictos de interés]))
  }
  let abstract-start() = {
    if lang != "en" and has(s("abstract")) { heading(tr([Resumo], [Abstract], [Resumen])); s("abstract"); parbreak() }
    if lang != "en" and meta.keywords_list.len() > 0 { block(below: if lang == "pt" and not has(s("abstract-pt")) { 47.4pt } else { 6pt }, field(tr([Palavras-chave:], [Keywords:], [Palabras clave:]), meta.keywords_list.join("; "))) }
    if has(s("abstract-pt")) { heading[Resumo]; s("abstract-pt"); parbreak() }
    if has(g("keywords_pt")) and (lang != "pt" or meta.keywords_list.len() == 0) { block(below: 47.4pt, field([Palavras-chave:], g("keywords_pt"))) }
  }
  let abstract-end() = {
    let content = if lang == "en" and has(s("abstract")) { s("abstract") } else { s("abstract-en") }
    if has(content) or has(g("keywords_en")) or (lang == "en" and meta.keywords_list.len() > 0) {
      heading[Abstract]
      if has(g("title_en")) { block(sticky: true, strong(g("title_en"))) }
      else if lang == "en" and has(meta.title) { block(sticky: true, strong(meta.title)) }
      if has(content) { content; parbreak() }
      if lang == "en" and has(s("abstract")) and has(s("abstract-en")) { s("abstract-en"); parbreak() }
      let keywords = if has(g("keywords_en")) { g("keywords_en") } else if lang == "en" { meta.keywords_list.join("; ") } else { "" }
      if has(keywords) { field([Keywords:], keywords) }
    }
  }
  let references(c) = {
    if c.func() == ref { return (c.target,) }
    if c.has("children") { return c.children.map(references).flatten() }
    if c.has("body") { return references(c.body) }
    if c.has("child") { return references(c.child) }
    ()
  }
  let groups(c, artwork: false) = if not has(c) { () } else {
    c.at("children", default: (c,)).fold(([],), (acc, e) => {
      if e.func() == parbreak { acc + ([],) }
      else if artwork and (e.func() in (figure, table) or (e.has("child") and e.child.func() == (context none).func())) { acc + (e, []) }
      else { acc.slice(0, -1) + (acc.last() + e,) }
    }).filter(has)
  }
  let body-content() = context {
    let arts = groups(s("figures"), artwork: true)
    let found = query(<physis-image-position>).map(m => m.value)
    let used = ()
    let put(i) = {
      show figure: f => context {
        pdf.artifact([#metadata((index: i, target: f.at("label", default: none), image: f.kind == image))<physis-image-position>])
        f
      }
      arts.at(i)
      parbreak()
    }
    for (k, label) in (
      ("introduction", tr([Introdução], [Introduction], [Introducción])),
      ("methods", tr([Métodos], [Methods], [Métodos])),
      ("body", none),
      ("results", tr([Resultados], [Results], [Resultados])),
      ("discussion", tr([Discussão], [Discussion], [Discusión])),
      ("conclusions", tr([Conclusão], [Conclusion], [Conclusión])),
      ("tables", none),
    ) {
      if has(s(k)) {
        let c = s(k)
        if label != none and not c.at("children", default: (c,)).any(x => x.func() == heading and x.depth == 1) { heading(label) }
        for paragraph in groups(c) {
          paragraph
          parbreak()
          let targets = references(paragraph)
          for i in range(arts.len()).filter(i => i not in used) {
            if found.any(m => m.index == i and m.image and m.target != none and m.target in targets and found.filter(x => x.target == m.target).len() == 1) { put(i); used += (i,) }
          }
        }
      }
    }
    for i in range(arts.len()).filter(i => i not in used) { put(i) }
  }
  let refs-list() = if has(s("bibliography")) or has(s("bib_manual")) {
    heading(tr([Referências], [References], [Referencias]))
    set par(justify: false)
    render-bib(s("bibliography"), leading: 1.8pt, entry-spacing: 7.8pt, hanging-indent: 0pt)
  }
  let appendix() = {
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering: "A.1", supplement: tr([Apêndice], [Appendix], [Apéndice]))
      show heading.where(level: 1): h => context {
        block(width: 100%, above: 12pt, below: 6pt, sticky: true)[#tr([Apêndice], [Appendix], [Apéndice]) #numbering(h.numbering, ..counter(heading).at(h.location())) — #h.body]
      }
      let c = s("appendix")
      if not c.at("children", default: (c,)).any(x => x.func() == heading and x.depth == 1) { heading(tr([Material adicional], [Additional material], [Material adicional])) }
      c
      parbreak()
    }
    section("supplementary", tr([Material suplementar], [Supplementary material], [Material suplementario]))
  }
  let note-counter = counter("physis-endnote")
  let capture-note(f) = context {
    note-counter.step()
    context {
      let n = note-counter.get().first()
      [#metadata((number: n, body: f.body, location: f.location()))<physis-note>#link(label("physis-note-" + str(n)), super(str(n)))]
    }
  }
  let notes-list() = context {
    let notes = query(<physis-note>).map(e => e.value)
    if notes.len() > 0 or has(s("notes")) {
      heading(tr([Notas], [Endnotes], [Notas]))
      set text(size: 10pt)
      set par(leading: 1.5pt, spacing: 6pt)
      for e in notes {
        block(width: 100%)[#metadata(none)#label("physis-note-" + str(e.number))#super(str(e.number)) #e.body]
      }
      if has(s("notes")) { s("notes") }
    }
  }
  let record(f) = context {
    let p = oni-parts(f)
    if p == none { return f }
    let n = f.counter.at(f.location()).first()
    pdf.artifact([#metadata((kind: f.kind, n: n, numbering: f.numbering, supplement: f.supplement, body: p.body, title: p.title, translated: p.translated, note: p.note, footnotes: p.footnotes))<physis-art>])
    if mode == "main" {
      block(width: 100%, above: 6pt, below: 6pt)[#tr([Inserir], [Insert], [Insertar]) #f.supplement #numbering(f.numbering, n) #tr([aqui; tabela ao final.], [here; table on separate pages below.], [aquí; tabla al final.])]
    }
  }
  let record-table(t) = {
    pdf.artifact([#metadata(t)<physis-table>])
    if mode == "main" { block(tr([Tabela em lauda separada, ao final.], [Table follows on a separate page.], [Tabla en página separada, al final.])) }
  }
  let art-output(kind, new-page: false) = context {
    for item in query(<physis-art>).map(m => m.value).filter(v => v.kind == kind) {
      if new-page { pagebreak(weak: true) }
      let caption = block(width: 100%, above: 6pt, below: 5pt, sticky: kind == table, text(size: 10pt)[*#item.supplement #numbering(item.numbering, item.n).* #if item.title != none { item.title }])
      if kind == table { caption; item.body } else { item.body; caption }
      if item.translated != none { block(text(size: 10pt, item.translated)) }
      if item.note != none { block(text(size: 10pt, item.note)) }
      item.footnotes
      parbreak()
    }
    if kind == table {
      for t in query(<physis-table>) {
        if new-page { pagebreak(weak: true) }
        t.value
        parbreak()
      }
    }
  }
  set footnote.entry(separator: [], clearance: 0pt, gap: 0pt, indent: 0pt)
  show footnote.entry: e => context { if not query(<physis-note>).any(m => m.value.location == e.note.location()) { e } }
  if mode == "title-page" { title-sheet() }
  else if mode in ("artwork", "tables") {
    set footnote.entry(separator: [])
    show footnote.entry: e => context {
      if not query(<physis-hidden-note>).any(m => m.value == e.note.location()) { e }
    }
    {
      show selector(text).or(heading, math.equation, raw, ref, list, enum, parbreak): _ => []
      show footnote: f => context { pdf.artifact([#metadata(f.location())<physis-hidden-note>]) }
      show figure.where(kind: image): record
      show figure.where(kind: table): record
      show table: record-table
      body-content()
      for k in ("appendix", "supplementary") { if has(s(k)) { s(k) } }
    }
    art-output(if mode == "tables" { table } else { image }, new-page: mode == "tables")
  } else if mode == "supplement" { title(); appendix() }
  else {
    title()
    if named { authors-info() }
    abstract-start()
    {
      show footnote: capture-note
      show figure.where(kind: table): f => if mode == "main" { record(f) } else { f }
      show table: t => if mode == "main" { record-table(t) } else { t }
      body-content()
      safe("ethics", tr([Ética], [Ethics], [Ética]))
      safe("data-availability", tr([Disponibilidade de dados], [Data availability], [Disponibilidad de datos]))
      private("funding", tr([Financiamento], [Funding], [Financiación]))
      private("acknowledgements", tr([Agradecimentos], [Acknowledgments], [Agradecimientos]))
      if mode == "complete" {
        private("author-contributions", tr([Contribuições dos autores], [Author contributions], [Contribuciones de autores]))
        private("responsibility", tr([Declaração de responsabilidade], [Responsibility declaration], [Declaración de responsabilidad]))
        safe("competing-interests", tr([Conflitos de interesse], [Conflicts of interest], [Conflictos de interés]))
      } else if named and ("author-contributions", "responsibility", "competing-interests").any(k => has(s(k))) {
        block(tr([A declaração de responsabilidade e os conflitos estão no arquivo separado da folha de rosto.], [The responsibility and conflict declarations are included in the separate title-page export.], [La declaración de responsabilidad y los conflictos están en el archivo separado de portada.]))
      }
      appendix()
      refs-list()
      notes-list()
      abstract-end()
    }
    if mode == "main" { art-output(table, new-page: true) }
  }
}
