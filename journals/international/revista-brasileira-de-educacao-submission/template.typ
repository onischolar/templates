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
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let section(k, label) = if has(s(k)) {
    heading(numbering: none, label)
    s(k)
  }
  let format-words(v) = if not has(v) { "" } else { v.split(regex("[;,；，]\\s*")).filter(x => x != "").join("; ") }
  set document(title: meta.title, author: authors.map(a => a.name), keywords: meta.keywords_list)
  set page(paper: "a4", margin: 2.5cm)
  set text(font: ("Times New Roman",) + latin-serif, lang: lang, size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 1.25cm, all: true), justify: true, leading: 1.8pt, spacing: 1.8pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(width: 100%, above: 13.8pt, below: 13.8pt, sticky: true)
  show heading: set par(justify: false, first-line-indent: 0pt)
  set figure(gap: 5pt)
  show figure.where(kind: image): set figure(supplement: tr([Figura], [Figure], [Figura], [Figure]))
  show figure.where(kind: table): set figure(supplement: tr([Tabela], [Table], [Tabla], [Tableau]))
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 12pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 1.8pt)
  show figure.caption: set block(width: 100%, sticky: true)
  set table(align: left + top, inset: 4pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt)
  show quote.where(block: true): set text(size: 11pt)
  show quote.where(block: true): set block(inset: (left: 2.5cm), above: 13.8pt, below: 13.8pt)
  show quote.where(block: true): set par(first-line-indent: 0pt, leading: 1.65pt)
  show footnote.entry: set text(size: 11pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 1.65pt)
  let languages = if lang == "fr" { ("fr", "pt", "en", "es") } else { (lang,) + ("pt", "en", "es").filter(x => x != lang) }
  let terminal-abstract(code, alabel, klabel) = {
    let title = if code == lang { meta.title } else { g("title_" + code) }
    let abstract = if code == lang { primary-abstract } else { s("abstract-" + code) }
    let words = format-words(if code == lang { meta.keywords_list.join("; ") } else { g("keywords_" + code) })
    if (code != lang and has(title)) or has(abstract) or has(words) {
      set text(lang: code, size: 12pt)
      set par(first-line-indent: 0pt)
      if has(title) { block(width: 100%, above: 13.8pt, below: 6pt, text(weight: "bold", upper(title))) }
      if has(abstract) { block(width: 100%, below: 6pt)[#strong(alabel) #abstract] }
      if has(words) { block(width: 100%, above: 4pt, below: 8pt)[#strong(klabel) #words] }
    }
  }
  block(width: 100%, below: 13.8pt, text(weight: "bold", upper(meta.title)))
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
    section("acknowledgements", tr([Agradecimentos], [Acknowledgments], [Agradecimientos], [Remerciements]))
    section("author-contributions", tr([Contribuição dos autores], [Author contributions], [Contribución de los autores], [Contributions des auteurs]))
    section("data-availability", tr([Disponibilidade de dados], [Data availability], [Disponibilidad de datos], [Disponibilité des données]))
    section("competing-interests", tr([Conflitos de interesse], [Competing interests], [Conflictos de intereses], [Conflits d’intérêts]))
  } else {
    section("anonymous-data-availability", tr([Disponibilidade de dados], [Data availability], [Disponibilidad de datos], [Disponibilité des données]))
    section("anonymous-competing-interests", tr([Conflitos de interesse], [Competing interests], [Conflictos de intereses], [Conflits d’intérêts]))
  }
  section("ai-use", tr([Uso de inteligência artificial], [Use of artificial intelligence], [Uso de inteligencia artificial], [Utilisation de l'intelligence artificielle]))
  if has(s("bibliography")) {
    heading(numbering: none, tr([Referências], [References], [Referencias], [Références]))
    render-bib(s("bibliography"), size: 12pt, leading: 1.8pt, entry-spacing: 5pt)
  }
  for code in languages {
    if code == "pt" { terminal-abstract(code, [Resumo:], [Palavras-chave:]) }
    if code == "en" { terminal-abstract(code, [Abstract:], [Keywords:]) }
    if code == "es" { terminal-abstract(code, [Resumen:], [Palabras clave:]) }
    if code == "fr" { terminal-abstract(code, [Résumé :], [Mots-clés :]) }
  }
  if named and (authors.len() > 0 or has(g("author_details"))) {
    heading(numbering: none, tr([Sobre os autores], [About the authors], [Sobre los autores], [À propos des auteurs]))
    for a in authors {
      block(width: 100%)[
        #set par(first-line-indent: 0pt)
        #strong(a.name)
        #if a.affiliation_list.len() > 0 { linebreak(); a.affiliation_list.map(u => u.name).filter(has).join("; ") }
        #if has(a.at("orcid", default: "")) { linebreak(); [ORCID: #a.orcid] }
        #if has(a.at("email", default: "")) { linebreak(); a.email }
      ]
    }
    if has(g("author_details")) { g("author_details") }
  }
}
