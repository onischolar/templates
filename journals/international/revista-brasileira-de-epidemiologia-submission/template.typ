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
  let primary-abstract = {
    let primary = s("abstract")
    let explicit = s("abstract-" + lang)
    if has(primary) and has(explicit) and primary != explicit { primary; parbreak(); explicit }
    else if has(primary) { primary }
    else { explicit }
  }
  let tr(pt, en, es) = if lang == "en" { en } else if lang == "es" { es } else { pt }
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let mode = g("document_part", d: "main")
  let sect(k, label) = if has(s(k)) { heading(numbering: none, label); s(k) }
  set document(title: meta.title, author: authors.map(a => a.name), keywords: meta.keywords_list)
  set page(paper: "a4", margin: 2.54cm)
  set text(font: ("Times New Roman",) + latin-serif, lang: lang, size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  let lead = 8.7pt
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
  show table.cell: set text(size: 12pt)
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
    render-bib(s("bibliography"), size: 12pt, leading: 1.8pt, entry-spacing: 1.8pt)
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
  let methods-declarations() = {
    set text(style: "normal", weight: "regular")
    let data = if named { s("data-availability") } else { s("anonymous-data-availability") }
    if has(data) { block(width: 100%)[#strong(tr([Disponibilidade de dados:], [Data availability:], [Disponibilidad de datos:])) #data] }
    methods-ai()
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
        pagebreak(weak: true)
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
  let title-sheet() = {
    set par(leading: 1.8pt, spacing: 1.8pt)
    block(width: 100%, align(center, strong(meta.title)))
    let second = if lang == "en" { "pt" } else { "en" }
    if has(g("title_" + second)) { block(width: 100%, align(center, strong(g("title_" + second)))) }
    if has(g("short_title")) { block(width: 100%)[#strong(tr([Título resumido:], [Short title:], [Título abreviado:])) #g("short_title")] }
    if has(g("short_title_" + second)) { block(width: 100%)[#strong(if second == "en" { [Short title:] } else { [Título resumido:] }) #g("short_title_" + second)] }
    details()
    if named {
      sect("acknowledgements", tr([Agradecimentos], [Acknowledgments], [Agradecimientos]))
      heading(numbering: none, tr([Financiamento], [Funding], [Financiación]))
      if has(s("funding")) { s("funding") }
      else { tr([Não foi informado financiamento específico.], [No specific funding was stated.], [No se indicó financiación específica.]) }
      sect("preprint", [Preprint])
      sect("author-contributions", tr([Contribuições dos autores (CRediT)], [Author contributions (CRediT)], [Contribuciones de autores (CRediT)]))
      sect("competing-interests", tr([Conflitos de interesse], [Competing interests], [Conflictos de intereses]))
    } else { sect("anonymous-competing-interests", tr([Conflitos de interesse], [Competing interests], [Conflictos de intereses])) }
    sect("ethics", tr([Aprovação ética], [Ethics approval], [Aprobación ética]))
  }
  let abs(code, value, keys) = {
    set text(lang: code)
    set par(leading: 1.8pt, spacing: 1.8pt)
    let al = if code == "en" { [Abstract] } else if code == "es" { [Resumen] } else { [Resumo] }
    let kl = if code == "en" { [Keywords:] } else if code == "es" { [Palabras clave:] } else { [Palavras-chave:] }
    if has(value) { heading(numbering: none, al); value }
    if has(keys) { block(width: 100%)[#strong(kl) #keys] }
  }
  if mode == "supplement" {
    heading(numbering: none, tr([Material suplementar], [Supplemental material], [Material suplementario]))
    appendix()
    refs()
    return
  }
  title-sheet()
  let second = if lang == "en" { "pt" } else { "en" }
  if has(primary-abstract) or has(meta.keywords_list) or has(s("abstract-" + second)) or has(g("keywords_" + second)) {
    pagebreak(weak: true)
    abs(lang, primary-abstract, meta.keywords_list.join("; "))
    abs(second, s("abstract-" + second), g("keywords_" + second))
  }
  collect-art({
    if has(s("body")) {
      pagebreak(weak: true)
      {
        show heading: h => {
          if methods-h(h) or h.body in ([Introdução], [Introduction], [Introducción], [Resultados], [Results], [Discussão], [Discussion], [Discusión]) {
            pagebreak(weak: true)
          }
          h
          if methods-h(h) { methods-declarations() }
        }
        s("body")
      }
    }
    context {
      if not query(heading).any(methods-h) { methods-declarations() }
    }
    if has(s("appendix")) {
      if mode == "complete" { pagebreak(weak: true); appendix() }
      else {
        block(width: 100%, text(style: "italic", tr([Os apêndices estão na exportação Material suplementar, para envio em arquivo separado.], [Appendices are in the Supplemental file export, for submission as a separate file.], [Los apéndices están en la exportación Material suplementario, para su envío como archivo separado.])))
      }
    }
    s("tables")
    s("figures")
  })
  if has(s("bibliography")) {
    pagebreak(weak: true)
    {
      set par(leading: 1.8pt, spacing: 1.8pt)
      refs()
    }
  }
  print-art()
}
