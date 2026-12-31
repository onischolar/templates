#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  let marks = if meta.lang_code == "en" { ("(continued)", "(continued)", "(concluded)") }
    else if meta.lang_code == "es" { ("(continúa)", "(continuación)", "(conclusión)") }
    else if meta.lang_code == "fr" { ("(suite)", "(suite)", "(fin)") }
    else { ("(continua)", "(continuação)", "(conclusão)") }
  show: oni-academic-defaults.with(continued: marks, repeat-caption: true)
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
  let tr(pt, en, es, fr) = if lang == "en" { en } else if lang == "es" { es } else if lang == "fr" { fr } else { pt }
  let format-words(v) = if not has(v) { "" } else { v.split(regex("[;,；，]\\s*")).filter(x => x != "").join(", ") }
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let mode = g("document_part", d: "main")
  let sect(k, label) = if has(s(k)) { heading(numbering: none, label); s(k) }
  set document(title: meta.title, author: authors.map(a => a.name), keywords: meta.keywords_list)
  set page(paper: "a4", margin: 2.5cm)
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, lang: lang, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 1.25cm, justify: true, leading: 15.6pt, spacing: 15.6pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(width: 100%, above: 15.6pt, below: 15.6pt, sticky: true)
  show heading: set par(first-line-indent: 0pt, justify: false)
  set figure(gap: 5pt)
  show figure.where(kind: image): set figure(supplement: tr([Figura], [Figure], [Figura], [Figure]))
  show figure.where(kind: table): set figure(supplement: tr([Tabela], [Table], [Tabla], [Tableau]))
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 9pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt)
  show figure.caption: set block(width: 100%, sticky: true)
  set table(align: left + top, inset: 3pt)
  show table.cell: set text(size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 1.35pt, spacing: 1.35pt)
  // The journal disallows bottom-of-page notes; retain all explanatory text in place.
  set footnote.entry(separator: [])
  show footnote.entry: none
  show footnote: f => [ (#emph(tr([Nota:], [Note:], [Nota:], [Note:])) #f.body)]
  let byline() = {
    for a in authors {
      block(width: 100%, align(center)[
        #strong(a.name)
        #if a.affiliation_list.len() > 0 { linebreak(); a.affiliation_list.map(u => u.name).filter(has).join("; ") }
        #if has(a.at("orcid", default: "")) { linebreak(); [ORCID: #a.orcid] }
        #if has(a.at("email", default: "")) { linebreak(); a.email }
      ])
    }
  }
  let translations(code, alabel, klabel) = {
    let title = if code == lang { meta.title } else { g("title_" + code) }
    let abstract = if code == lang { primary-abstract } else { s("abstract-" + code) }
    let words = format-words(if code == lang { meta.keywords_list.join(", ") } else { g("keywords_" + code) })
    if has(title) or has(abstract) or has(words) {
      set text(lang: code)
      set par(first-line-indent: 0pt)
      if has(title) { block(width: 100%, text(weight: "bold", title)) }
      if code == lang and named { byline() }
      if has(abstract) { block(width: 100%)[#strong(alabel) #abstract] }
      if has(words) { block(width: 100%)[#strong(klabel) #words] }
    }
  }
  let languages = if lang == "fr" { ("fr", "pt", "en") } else { (lang,) + ("pt", "en", "es").filter(x => x != lang) }
  let titling() = {
    for code in languages {
      if code == "pt" { translations(code, [Resumo:], [Palavras-chave:]) }
      if code == "en" { translations(code, [Abstract:], [Keywords:]) }
      if code == "es" { translations(code, [Resumen:], [Palabras clave:]) }
      if code == "fr" { translations(code, [Résumé :], [Mots-clés :]) }
    }
  }
  if has(g("article_type")) { align(right, g("article_type")) }
  if mode == "title" {
    block(width: 100%, align(center, text(weight: "bold", meta.title)))
    if named {
      byline()
      sect("funding", tr([Financiamento], [Funding], [Financiación], [Financement]))
    }
    return
  }
  titling()
  s("body")
  sect("ai-use", tr([Uso de inteligência artificial], [Use of artificial intelligence], [Uso de inteligencia artificial], [Utilisation de l'intelligence artificielle]))
  if has(s("figures")) { s("figures") }
  if has(s("tables")) { s("tables") }
  if has(s("appendix")) {
    counter(heading).update(0)
    {
      set heading(numbering: "A.1", supplement: tr([Apêndice], [Appendix], [Apéndice], [Annexe]))
      s("appendix")
    }
  }
  if named {
    sect("funding", tr([Financiamento], [Funding], [Financiación], [Financement]))
    sect("acknowledgements", tr([Agradecimentos], [Acknowledgments], [Agradecimientos], [Remerciements]))
    sect("data-availability", tr([Disponibilidade de dados], [Data availability], [Disponibilidad de datos], [Disponibilité des données]))
  } else { sect("anonymous-data-availability", tr([Disponibilidade de dados], [Data availability], [Disponibilidad de datos], [Disponibilité des données])) }
  if has(s("bibliography")) {
    heading(numbering: none, tr([Referências], [References], [Referencias], [Références]))
    render-bib(s("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 15.6pt)
  }
}
