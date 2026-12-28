#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let has(v) = v not in (none, "", [], [ ], ())
  let s(k) = slots.at(k, default: none)
  let lang = meta.lang_code
  let tr(pt, en, es) = if lang == "en" { en } else if lang == "es" { es } else { pt }
  let mode = meta.at("document_part", default: "main")
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let tlabel = tr([Tabela], [Table], [Tabla])
  let flabel = tr([Figura], [Figure], [Figura])
  // CSP's published author instructions in all three languages specify a physical 1.5 cm line spacing.
  let lead = 1.5cm - 12pt
  set document(title: meta.title, author: authors.map(a => a.name), keywords: meta.keywords_list)
  set page(paper: "a4", margin: 2cm)
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, lang: lang, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, justify: true, leading: lead, spacing: lead)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(width: 100%, above: lead, below: lead, sticky: true)
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 2): set text(style: "italic")
  set figure(gap: 6pt)
  show figure.where(kind: table): set figure(supplement: tlabel)
  show figure.where(kind: image): set figure(supplement: flabel)
  show figure.where(kind: table): set figure.caption(position: top)
  set table(align: left + top, inset: 4pt)
  show table.cell: set text(size: 9pt)
  show table.cell: set par(leading: 1.35pt, spacing: 1.35pt, first-line-indent: 0pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 2pt, first-line-indent: 0pt)
  set footnote.entry(separator: []) if mode != "complete"
  show footnote.entry: e => if mode == "complete" { e }
  let section(label, key) = if has(s(key)) { heading(numbering: none, label); s(key) }
  let private-fields = (
    (tr([Financiamento], [Funding], [Financiación]), "funding"),
    (tr([Agradecimentos], [Acknowledgments], [Agradecimientos]), "acknowledgements"),
    (tr([Contribuição dos autores], [Author contributions], [Contribución de los autores]), "author-contributions"),
    (tr([Disponibilidade de dados], [Data availability], [Disponibilidad de datos]), "data-availability"),
    (tr([Conflitos de interesse], [Competing interests], [Conflictos de intereses]), "competing-interests"),
    ([Preprint], "preprint"),
    (tr([Comentários ao editor], [Comments for the editor], [Comentarios al editor]), "cover-letter"),
  )
  let public-fields = (
    (tr([Uso de inteligência artificial], [Use of artificial intelligence], [Uso de inteligencia artificial]), "ai-use"),
    (tr([Questões éticas e legais], [Ethical and legal considerations], [Consideraciones éticas y legales]), "ethics"),
  )
  let anon-fields = (
    (tr([Disponibilidade de dados], [Data availability], [Disponibilidad de datos]), "anonymous-data-availability"),
    (tr([Conflitos de interesse], [Competing interests], [Conflictos de intereses]), "anonymous-competing-interests"),
  )
  let metadata-part() = {
    set par(leading: 1.8pt, spacing: 6pt)
    show heading: set block(above: 12pt, below: 6pt)
    block(width: 100%, below: 12pt, align(center, strong(meta.title)))
    if named {
      for a in authors {
        block(width: 100%, align(center)[
          #strong(a.name)
          #if a.affiliation_list.len() > 0 { linebreak(); a.affiliation_list.map(u => u.name).filter(has).join("; ") }
          #if has(a.at("email", default: "")) { linebreak(); a.email }
          #if has(a.at("orcid", default: "")) { linebreak(); [ORCID: #a.orcid] }
        ])
      }
    }
    section(tr([Resumo], [Abstract], [Resumen]), "abstract")
    if meta.keywords_list.len() > 0 {
      block(width: 100%)[#strong(tr([Palavras-chave:], [Keywords:], [Palabras clave:])) #meta.keywords_list.join("; ")]
    }
    for (label, key) in public-fields { section(label, key) }
    for (label, key) in if named { private-fields } else { anon-fields } { section(label, key) }
  }
  let refs() = if has(s("bibliography")) {
    heading(numbering: none, tr([Referências], [References], [Referencias]))
    render-bib(s("bibliography"), size: 12pt, leading: lead, entry-spacing: lead)
  }
  let appendix() = {
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering: "A.1", supplement: tr([Apêndice], [Appendix], [Apéndice]))
      s("appendix")
    }
  }
  let supplementary() = {
    heading(numbering: none, tr([Material suplementar], [Supplementary material], [Material suplementario]))
    s("supplementary")
    appendix()
  }
  let note-prompt(f) = {
    text(style: "italic", tr([A CSP não aceita notas de rodapé ou de fim. Conteúdo da nota:], [CSP does not accept footnotes or endnotes. Note content:], [CSP no acepta notas al pie ni al final. Contenido de la nota:]))
    [ #f.body]
  }
  let record-art(f, prompt: false) = context {
    let p = oni-parts(f)
    let n = counter(figure.where(kind: f.kind)).at(f.location()).first()
    let item = (kind: f.kind, body: if p == none { f.body } else { p.body }, title: if p == none { if f.caption == none { none } else { f.caption.body } } else { p.title }, translated: if p == none { none } else { p.translated }, note: if p == none { none } else { p.note }, footnotes: if p == none { none } else { p.footnotes }, n: n, numbering: f.numbering, supplement: f.supplement)
    pdf.artifact([#metadata(item)<csp-art>])
    if prompt {
      block(width: 100%, text(style: "italic")[
        #item.supplement #numbering(item.numbering, item.n) — #if item.kind == table {
          tr([conteúdo na exportação Tabelas, em arquivo separado.], [content in the separate Tables export.], [contenido en la exportación Tablas, en archivo separado.])
        } else {
          tr([imagem na exportação Figuras e texto na exportação Legendas; envie a imagem original.], [image in Figures proof and caption in Figure legends; submit the original image.], [imagen en Figuras y texto en Leyendas; envíe la imagen original.])
        }
      ])
    }
  }
  let collect-art(prompt) = {
    show selector(figure.where(kind: table)).or(figure.where(kind: image)): f => record-art(f, prompt: prompt)
    show table: t => {
      pdf.artifact([#metadata((kind: table, body: t, title: none, translated: none, note: none, footnotes: none, n: none, numbering: none, supplement: tlabel))<csp-art>])
    }
    if prompt {
      show footnote: f => [ (#note-prompt(f))]
      s("body")
    } else {
      place(top + left, {
        show selector(text).or(heading, math.equation, raw, link): _ => []
        show footnote: _ => []
        s("body")
      })
    }
    if has(s("tables")) or has(s("figures")) {
      if prompt { s("tables"); s("figures") }
      else {
        place(top + left, {
          show selector(text).or(heading, math.equation, raw, link): _ => []
          show footnote: _ => []
          s("tables"); s("figures")
        })
      }
    }
  }
  let print-art(kind, include-image: true) = context {
    let items = query(<csp-art>).map(m => m.value).filter(x => x.kind == kind)
    for item in items {
      set par(leading: 1.8pt, spacing: 6pt)
      show footnote: f => [ (#f.body)]
      let cap = if item.n != none {
        block(width: 100%, above: 6pt, below: 6pt, sticky: kind == table)[
          #strong[#item.supplement #numbering(item.numbering, item.n).] #if item.title != none { item.title }
        ]
      }
      if kind == table { cap; item.body }
      else {
        if include-image { align(center, item.body) }
        cap
      }
      if item.translated != none { block(item.translated) }
      if item.note != none { block(item.note) }
      item.footnotes
      v(10pt)
    }
  }
  if mode == "metadata" {
    show footnote: f => [ (#f.body)]
    metadata-part()
    return
  }
  if mode in ("tables", "figures", "legends") {
    collect-art(false)
    if mode == "tables" { print-art(table) }
    else { print-art(image, include-image: mode == "figures") }
    if mode == "legends" { s("figure-legends") }
    return
  }
  if mode == "supplement" {
    show footnote: f => [ (#f.body)]
    supplementary()
    refs()
    return
  }
  if mode == "complete" {
    metadata-part()
    if has(s("body")) { pagebreak(weak: true); s("body") }
    s("tables")
    s("figures")
    if has(s("figure-legends")) { section(tr([Legendas das figuras], [Figure legends], [Leyendas de figuras]), "figure-legends") }
    if has(s("appendix")) or has(s("supplementary")) { supplementary() }
    refs()
    return
  }
  if has(s("abstract")) or meta.keywords_list.len() > 0 or authors.len() > 0 or public-fields.any(((label, key)) => has(s(key))) or (if named { private-fields } else { anon-fields }).any(((label, key)) => has(s(key))) {
    block(width: 100%, text(style: "italic", tr([Título, resumo, palavras-chave e informações aos editores constam da exportação Dados da submissão, para preenchimento no OJS.], [Title, abstract, keywords and information for editors are in the Submission metadata export for entry in OJS.], [Título, resumen, palabras clave e información para los editores están en la exportación Datos del envío, para su registro en OJS.])))
  } else if not has(s("body")) and not has(s("bibliography")) {
    block(width: 100%, align(center, strong(meta.title)))
  }
  collect-art(true)
  context {
    if query(<csp-art>).any(m => m.value.kind == table and m.value.n == none) {
      block(width: 100%, text(style: "italic", tr([As tabelas sem título constam da exportação Tabelas, em arquivo separado.], [Uncaptioned tables are in the separate Tables export.], [Las tablas sin título están en la exportación Tablas, en archivo separado.])))
    }
  }
  if has(s("figure-legends")) { block(width: 100%, text(style: "italic", tr([Legendas adicionais constam da exportação Legendas.], [Additional captions are in the Figure legends export.], [Las leyendas adicionales están en la exportación Leyendas.]))) }
  if has(s("appendix")) or has(s("supplementary")) {
    block(width: 100%, text(style: "italic", tr([A CSP não aceita apêndices no texto. O conteúdo está na exportação Material suplementar, para envio separado.], [CSP does not accept appendices in the main text. Content is in the Supplementary material export for separate submission.], [CSP no acepta apéndices en el texto principal. El contenido está en la exportación Material suplementario, para envío separado.])))
  }
  refs()
}
