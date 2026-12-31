#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  let marks = if meta.lang_code == "en" { ("(continued)", "(continued)", "(concluded)") }
    else if meta.lang_code == "es" { ("(continúa)", "(continuación)", "(conclusión)") }
    else if meta.lang_code == "fr" { ("(suite)", "(suite)", "(fin)") }
    else { ("(continua)", "(continuação)", "(conclusão)") }
  show: oni-academic-defaults.with(continued: marks, repeat-caption: true, quote-inset: (left: 3cm))
  show: oni-figures
  let has(v) = v not in (none, "", [], [ ], ())
  let s(k) = slots.at(k, default: none)
  let g(k, d: "") = meta.at(k, default: d)
  let lang = meta.lang_code
  let tr(pt, en, es) = if lang == "en" { en } else if lang == "es" { es } else { pt }
  let format-words(v) = {
    if not has(v) { return "" }
    let words = v.split(regex("[;,；，]\\s*")).filter(x => x != "")
    words.map(w => {
      let chars = w.clusters()
      upper(chars.first()) + chars.slice(1).join()
    }).join("; ")
  }
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let mode = g("document_part", d: "main")
  let final = g("paper_stage", d: "submission") == "accepted"
  let units(a) = a.affiliation_list.map(u => u.name).filter(has).dedup()
  let sect(k, label) = if has(s(k)) {
    heading(numbering: none, label)
    s(k)
  }
  set document(title: meta.title, author: authors.map(a => a.name), keywords: meta.keywords_list)
  set page(paper: "a4", margin: 2cm)
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, lang: lang, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 1.25cm, all: true), justify: true, leading: 8.7pt, spacing: 8.7pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(width: 100%, above: 12pt, below: 8.7pt, sticky: true)
  show heading.where(level: 1): h => align(center, h)
  set figure(gap: 5pt)
  set figure.caption(separator: [ – ])
  show figure.caption: set text(size: 10pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 3.8pt)
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.where(kind: image): set figure(supplement: tr([Figura], [Figure], [Figura]))
  show figure.where(kind: table): set figure(supplement: tr([Tabela], [Table], [Tabla]))
  show figure.where(kind: table): set figure.caption(position: top)
  set table(align: left + top, inset: 4pt)
  show table.cell: set text(size: 10pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3.8pt, spacing: 3.8pt)
  show quote.where(block: true): set text(size: 11pt)
  show quote.where(block: true): set block(above: 8pt, below: 8pt)
  show quote.where(block: true): set par(first-line-indent: 0pt, leading: 1.65pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt)
  let keyword(code, label) = {
    let v = format-words(if lang == code { meta.keywords_list.join("; ") } else { g("keywords_" + code) })
    if has(v) {
      block(width: 100%, above: 8.7pt, below: 8.7pt)[
        #set par(first-line-indent: 0pt)
        #strong(label) #text(lang: code, v)
      ]
    }
  }
  let details() = {
    let all-units = authors.map(units).flatten().dedup()
    for a in authors {
      block(width: 100%, align(center)[
        #strong(a.name)#if units(a).len() > 0 { super(units(a).map(u => numbering("I", all-units.position(x => x == u) + 1)).join(",")) }
        #if has(a.at("orcid", default: "")) { linebreak(); text(size: 10pt)[ORCID: #a.orcid] }
        #if has(a.at("email", default: "")) { linebreak(); text(size: 9pt, a.email) }
      ])
    }
    for (i, u) in all-units.enumerate() {
      block(width: 100%, align(center, text(size: 9pt)[#super(numbering("I", i + 1)) #u]))
    }
    if has(g("corresponding_author")) {
      block(width: 100%, align(center, text(size: 9pt)[#strong(tr([Autor correspondente:], [Corresponding author:], [Autor de correspondencia:])) #g("corresponding_author")]))
    }
  }
  let abstract-block() = {
    if has(s("abstract")) {
      heading(numbering: none, upper(tr("Resumo", "Abstract", "Resumen")))
      set par(first-line-indent: 0pt)
      s("abstract")
    }
    keyword("pt", [Descritores:])
    keyword("en", [Descriptors:])
    keyword("es", [Descriptores:])
  }
  if mode == "appendix" {
    align(center, text(size: 16pt, weight: "bold", meta.title))
    heading(numbering: none, tr([Apêndices — arquivo pessoal], [Appendices — personal copy], [Apéndices — archivo personal]))
    {
      counter(heading).update(0)
      set heading(numbering: "A.1", supplement: tr([Apêndice], [Appendix], [Apéndice]))
      s("appendix")
    }
    if has(s("bibliography")) {
      heading(numbering: none, tr([Referências], [References], [Referencias]))
      render-bib(s("bibliography"), size: 12pt, leading: 3pt, entry-spacing: 6pt)
    }
    return
  }
  if has(g("article_type")) { align(right, text(weight: "bold", upper(g("article_type")))) }
  block(width: 100%, below: 12pt, align(center, text(size: 16pt, weight: "bold", meta.title)))
  if named { details() }
  abstract-block()
  if mode == "title" {
    if named {
      sect("funding", tr([Fomento], [Funding], [Financiación]))
      sect("acknowledgements", tr([Agradecimentos], [Acknowledgments], [Agradecimientos]))
    }
    return
  }
  s("body")
  if has(s("figures")) { s("figures") }
  if has(s("tables")) { s("tables") }
  sect("ai-use", tr([Uso de inteligência artificial], [Use of artificial intelligence], [Uso de inteligencia artificial]))
  if named { sect("data-availability", tr([Disponibilidade de dados e material], [Data and material availability], [Disponibilidad de datos y material])) }
  else { sect("anonymous-data-availability", tr([Disponibilidade de dados e material], [Data and material availability], [Disponibilidad de datos y material])) }
  if named and (final or mode == "complete") {
    sect("funding", tr([Fomento], [Funding], [Financiación]))
    sect("acknowledgements", tr([Agradecimentos], [Acknowledgments], [Agradecimientos]))
  } else if named and (has(s("funding")) or has(s("acknowledgements"))) {
    block(width: 100%, text(style: "italic", tr([O fomento e os agradecimentos da submissão constam da página de título.], [Submission funding and acknowledgments are included on the separate title page.], [La financiación y los agradecimientos de la presentación figuran en la página de título.])))
  }
  if has(s("bibliography")) {
    heading(numbering: none, tr([Referências], [References], [Referencias]))
    render-bib(s("bibliography"), size: 12pt, leading: 3pt, entry-spacing: 6pt)
  }
  if has(s("appendix")) {
    if mode == "complete" {
      heading(numbering: none, tr([Apêndices — não aceitos na submissão], [Appendices — not accepted for submission], [Apéndices — no aceptados en la presentación]))
      counter(heading).update(0)
      set heading(numbering: "A.1", supplement: tr([Apêndice], [Appendix], [Apéndice]))
      s("appendix")
    } else {
      block(width: 100%, text(style: "italic", tr([A REBEn não aceita apêndices. Selecione Apêndices para arquivo pessoal para exportar esse conteúdo.], [REBEn does not accept appendices. Select Appendices for a personal copy to export this content.], [REBEn no acepta apéndices. Seleccione Apéndices para archivo personal para exportar este contenido.])))
    }
  }
}
