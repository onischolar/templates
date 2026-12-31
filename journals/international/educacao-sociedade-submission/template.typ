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
  let tr(pt, en, es, fr) = if lang == "en" { en } else if lang == "es" { es } else if lang == "fr" { fr } else { pt }
  let format-words(v) = if not has(v) { "" } else { v.split(regex("[;,；，]\\s*")).filter(x => x != "").join(". ") }
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let section(k, label) = if has(s(k)) { heading(numbering: none, label); s(k) }
  set document(title: meta.title, author: authors.map(a => a.name), keywords: meta.keywords_list)
  set page(paper: "a4", margin: 3cm)
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, lang: lang, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, justify: true, leading: 3.87pt, spacing: 12pt)
  set heading(numbering: none)
  show heading: set text(size: 14pt, weight: "bold")
  show heading: set block(width: 100%, above: 15pt, below: 12pt, sticky: true)
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: h => align(center, h)
  set figure(gap: 5pt)
  show figure.where(kind: image): set figure(supplement: tr([Figura], [Figure], [Figura], [Figure]))
  show figure.where(kind: table): set figure(supplement: tr([Tabela], [Table], [Tabla], [Tableau]))
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 12pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 3.87pt)
  show figure.caption: set block(width: 100%, sticky: true)
  set table(align: left + top, inset: 4pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3.87pt, spacing: 4pt)
  show quote.where(block: true): set text(size: 10pt, style: "normal")
  show quote.where(block: true): set block(inset: (left: 4cm), above: 12pt, below: 12pt)
  show quote.where(block: true): set par(first-line-indent: 0pt, leading: 2pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt)
  let languages = if lang == "fr" { ("fr", "pt", "en") } else { (lang,) + ("pt", "en", "es").filter(x => x != lang) }
  let translated-title(code) = {
    let title = if code == lang { meta.title } else { g("title_" + code) }
    if has(title) {
      block(width: 100%, below: 10pt, align(center, par(justify: false, first-line-indent: 0pt, text(lang: code, size: 16pt, weight: "bold", style: if code == lang { "normal" } else { "italic" }, title))))
    }
  }
  let abstract-block(code, alabel, klabel) = {
    let abstract = if code == lang { primary-abstract } else { s("abstract-" + code) }
    let words = format-words(if code == lang { meta.keywords_list.join(". ") } else { g("keywords_" + code) })
    if has(abstract) or has(words) {
      set text(lang: code, size: 12pt)
      set par(first-line-indent: 0pt, spacing: 6pt)
      if has(abstract) { block(width: 100%)[#strong(alabel) #abstract] }
      if has(words) { block(width: 100%)[#strong(klabel) #words] }
    }
  }
  for code in languages { translated-title(code) }
  if authors.len() > 0 {
    block(width: 100%, align(center, authors.map(a => a.name).join("; ")))
  }
  for code in languages {
    if code == "pt" { abstract-block(code, [Resumo:], [Palavras-chave:]) }
    if code == "en" { abstract-block(code, [Abstract:], [Keywords:]) }
    if code == "es" { abstract-block(code, [Resumen:], [Palabras clave:]) }
    if code == "fr" { abstract-block(code, [Résumé :], [Mots-clés :]) }
  }
  s("body")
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
    section("funding", tr([Financiamento], [Funding], [Financiación], [Financement]))
    if not has(s("funding")) and g("funding_status") == "unfunded" {
      heading(numbering: none, tr([Financiamento], [Funding], [Financiación], [Financement]))
      tr([Esta pesquisa não recebeu bolsa específica de qualquer agência de financiamento nos setores público, comercial ou sem fins lucrativos.], [This research received no specific grant from any funding agency in the public, commercial or not-for-profit sectors.], [Esta investigación no recibió ninguna subvención específica de organismos de financiación públicos, comerciales o sin fines de lucro.], [Cette recherche n'a reçu aucune subvention spécifique d'un organisme de financement public, commercial ou sans but lucratif.])
    }
    section("acknowledgements", tr([Agradecimentos], [Acknowledgments], [Agradecimientos], [Remerciements]))
    section("author-contributions", tr([Contribuição dos autores], [Author contributions], [Contribución de los autores], [Contributions des auteurs]))
    section("data-availability", tr([Disponibilização dos dados], [Data availability], [Disponibilidad de datos], [Disponibilité des données]))
  } else { section("anonymous-data-availability", tr([Disponibilização dos dados], [Data availability], [Disponibilidad de datos], [Disponibilité des données])) }
  section("ai-use", tr([Uso de inteligência artificial], [Use of artificial intelligence], [Uso de inteligencia artificial], [Utilisation de l'intelligence artificielle]))
  if has(s("bibliography")) {
    heading(numbering: none, tr([Referências], [References], [Referencias], [Références]))
    render-bib(s("bibliography"), size: 12pt, leading: 3.87pt, entry-spacing: 6pt)
  }
}
