#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let has(v) = v not in (none, "", [], [ ], ())
  let s(k) = slots.at(k, default: none)
  let g(k, d: "") = meta.at(k, default: d)
  let lang = meta.lang_code
  let tr(pt, en, es) = if lang == "en" { en } else if lang == "es" { es } else { pt }
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let mode = g("document_part", d: "main")
  let sect(k, label) = if has(s(k)) { heading(numbering: none, label); s(k) }
  set document(title: meta.title, author: authors.map(a => a.name), keywords: meta.keywords_list)
  set page(paper: "a4", margin: 2.54cm)
  set text(font: if g("font_family") == "arial" { ("Arial",) + latin-sans } else { ("Times New Roman",) + latin-serif }, lang: lang, size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  let lead = if g("line_spacing") == "double" { 15.6pt } else { 8.7pt }
  set par(first-line-indent: 0pt, justify: true, leading: lead, spacing: lead)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(width: 100%, above: 13.8pt, below: lead, sticky: true)
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 2): set text(style: "italic")
  let flabel = tr([Figura], [Figure], [Figura])
  let tlabel = tr([Tabela], [Table], [Tabla])
  show figure.where(kind: image): set figure(supplement: flabel)
  show figure.where(kind: table): set figure(supplement: tlabel)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure(gap: 5pt)
  set table(align: left + top, inset: 4pt)
  show table.cell: set text(size: 10pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2.5pt)
  let details() = if named {
    for a in authors {
      block(width: 100%, align(center)[
        #strong(a.name)
        #if a.affiliation_list.len() > 0 { linebreak(); a.affiliation_list.map(u => u.name).filter(has).join("; ") }
        #if has(a.at("email", default: "")) { linebreak(); a.email }
        #if has(a.at("orcid", default: "")) { linebreak(); [ORCID: #a.orcid] }
      ])
    }
    if has(g("corresponding_author")) {
      block(width: 100%)[#strong(tr([Autor para correspondência:], [Corresponding author:], [Autor de correspondencia:])) #g("corresponding_author")]
    }
  }
  let keyword-label = tr([Descritores:], [Descriptors:], [Descriptores:])
  let refs() = if has(s("bibliography")) {
    heading(numbering: none, tr([Referências], [References], [Referencias]))
    render-bib(s("bibliography"), size: 12pt, leading: lead, entry-spacing: lead)
  }
  let appendix() = {
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: tr([Apêndice], [Appendix], [Apéndice]))
    s("appendix")
  }
  let methods-h(h) = h.body in ([Métodos], [Metodologia], [Methods], [Methodology], [Metodología], [Materials and methods], [Materiais e métodos], [Materiales y métodos])
  let methods-ai() = if has(s("ai-use")) {
    set text(style: "normal", weight: "regular")
    block(width: 100%)[#strong(tr([Uso de inteligência artificial:], [Use of artificial intelligence:], [Uso de inteligencia artificial:])) #s("ai-use")]
  }
  let collect-art(body) = {
    show figure: f => context {
      let p = oni-parts(f)
      if f.kind not in (image, table) { f }
      else {
        let n = counter(figure.where(kind: f.kind)).at(f.location()).first()
        pdf.artifact([#metadata((kind: f.kind, body: if p == none { f.body } else { p.body }, title: if p == none { if f.caption == none { none } else { f.caption.body } } else { p.title }, translated: if p == none { none } else { p.translated }, note: if p == none { none } else { p.note }, n: n, numbering: f.numbering, supplement: f.supplement))<deferred-art>])
      }
    }
    show table: t => pdf.artifact([#metadata((kind: table, body: t, title: none, translated: none, note: none, n: none, numbering: none, supplement: tlabel))<deferred-art>])
    body
  }
  let print-art() = context {
    let items = query(<deferred-art>).map(m => m.value)
    for kind in (table, image) {
      for item in items.filter(x => x.kind == kind) {
        
        let caption = if item.n != none {
          block(width: 100%, above: 8pt, below: 5pt, sticky: item.kind == table)[
            #set par(first-line-indent: 0pt, leading: 1.8pt)
            #strong[#item.supplement #numbering(item.numbering, item.n).] #if item.title != none { item.title }
          ]
        }
        if item.kind == table { caption; item.body }
        else { align(center, item.body); caption }
        if item.translated != none { block(width: 100%, item.translated) }
        if item.note != none { block(width: 100%, item.note) }
      }
    }
  }
  let disclosures() = {
    if named {
      sect("funding", tr([Financiamento], [Funding], [Financiación]))
      sect("author-contributions", tr([Contribuição dos autores], [Author contributions], [Contribución de los autores]))
      sect("acknowledgements", tr([Agradecimentos], [Acknowledgments], [Agradecimientos]))
      sect("competing-interests", tr([Conflitos de interesse], [Competing interests], [Conflictos de intereses]))
      sect("data-availability", tr([Disponibilidade de dados], [Data availability], [Disponibilidad de datos]))
    } else {
      sect("anonymous-competing-interests", tr([Conflitos de interesse], [Competing interests], [Conflictos de intereses]))
      sect("anonymous-data-availability", tr([Disponibilidade de dados], [Data availability], [Disponibilidad de datos]))
    }
  }
  if mode == "cover" {
    heading(numbering: none, tr([Carta de apresentação], [Cover letter], [Carta de presentación]))
    block(width: 100%, text(weight: "bold", meta.title))
    details()
    if named { s("cover-letter"); disclosures() }
    return
  }
  if mode == "appendix" {
    heading(numbering: none, tr([Material para repositório], [Repository materials], [Material para repositorio]))
    appendix()
    refs()
    return
  }
  block(width: 100%, align(center, strong(meta.title)))
  if has(g("short_title")) {
    block(width: 100%)[#strong(tr([Título resumido:], [Short title:], [Título abreviado:])) #g("short_title")]
  }
  details()
  if has(s("abstract")) {
    heading(numbering: none, tr([Resumo], [Abstract], [Resumen]))
    s("abstract")
    methods-ai()
  }
  if has(meta.keywords_list) {
    block(width: 100%)[#strong(keyword-label) #meta.keywords_list.join("; ")]
  }
  collect-art({
    {
      show heading: h => {
        h
        if methods-h(h) { methods-ai() }
      }
      s("body")
    }
    context {
      if not query(heading).any(methods-h) { methods-ai() }
    }
    if has(s("appendix")) {
      if mode == "complete" { appendix() }
      else if has(g("repository_url")) {
        block(width: 100%, tr([Material suplementar disponível em repositório.], [Supplementary material is available in the repository.], [Material suplementario disponible en el repositorio.]) + footnote(link(g("repository_url"))))
      } else {
        block(width: 100%, text(style: "italic", tr([A RSP não publica apêndices. Exporte Material para repositório, disponibilize-o em repositório aberto e informe o DOI ou link.], [RSP does not publish appendices. Export Repository materials, deposit them in an open repository, and enter its DOI or link.], [RSP no publica apéndices. Exporte Material para repositorio, deposite el contenido en un repositorio abierto e indique su DOI o enlace.])))
      }
    }
    s("tables")
    s("figures")
  })
  disclosures()
  if mode == "complete" and named { sect("cover-letter",tr([Carta de apresentação],[Cover letter],[Carta de presentación])) }
  else if named and has(s("cover-letter")) {
    block(width: 100%, text(style: "italic", tr([A carta de apresentação está na exportação separada.], [The cover letter is in its separate export.], [La carta de presentación está en la exportación separada.])))
  }
  refs()
  print-art()
}
