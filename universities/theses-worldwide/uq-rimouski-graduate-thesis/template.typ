#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, d: "") = meta.at(k, default: d)
  let at(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let name = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  set document(title: meta.title, author: if has(name) { (name,) } else { () })
  let print = get("edition") == "print"
  let doctoral = get("document_kind") == "dissertation"
  let kind = if doctoral { [Thèse] } else { [Mémoire] }
  let work = ("body", "abstract", "abstract-en", "appendix", "bibliography", "bib_manual", "dedication", "acknowledgements", "preface", "abbreviations", "symbols", "avertissement", "introduction", "conclusion", "index").any(k => has(at(k)))
  set page(paper: "us-letter", margin: (inside: 35mm, outside: 25mm, top: 35mm, bottom: 30mm), binding: left)
  set text(font: ("Times New Roman",) + latin-serif, lang: "fr", size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 6pt, spacing: 10pt, first-line-indent: 0pt, justify: true)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt)
  show heading: set block(width: 100%, above: 22pt, below: 10pt, sticky: true)
  show heading.where(level: 1): set align(center)
  set figure(numbering: "1", gap: 6pt)
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set text(size: 12pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  show figure.caption: set align(center)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure(supplement: [Tableau])
  show figure.where(kind: image): set figure(supplement: [Figure])
  set table(align: left + top)
  show table: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  if work and print {
    v(1pt, weak: false)
    pagebreak()
    v(1pt, weak: false)
    pagebreak()
  }
  counter(page).update(1)
  {
    align(center, block(width: 100%, {
      smallcaps([Université du Québec à Rimouski])
      v(1fr)
      text(weight: "bold", size: 14pt, upper(meta.title))
      if has(get("subtitle")) { parbreak(); upper(get("subtitle")) }
      v(1fr)
      [#kind #if doctoral { [présentée] } else { [présenté] }]
      parbreak()
      [dans le cadre du programme de #if doctoral { [doctorat] } else { [maîtrise] }#if has(get("department")) { [ en #get("department")] }]
      if has(get("degree")) { parbreak(); [en vue de l’obtention du grade de #get("degree")] }
      if has(name) { v(1fr); [PAR © #upper(name)] }
      if has(get("date")) { v(1fr); get("date") }
    }))
  }
  if work {
    let odd-start() = {
      metadata("uqar-gap")
      pagebreak(to: "odd", weak: true)
      metadata("uqar-start")
    }
    let hidden() = query(metadata.where(value: "uqar-start")).any(m => m.location().page() == here().page()) or query(metadata.where(value: "uqar-gap")).any(m => m.location().page() + 1 == here().page() and query(metadata.where(value: "uqar-start")).any(n => n.location().page() == here().page() + 1))
    set page(numbering: "i", footer: context { if not hidden() and here().page() != (if print { 4 } else { 2 }) { align(center, counter(page).display("i")) } }, footer-descent: 50%)
    set heading(numbering: none, outlined: true)
    let front(t, b, listed: true) = {
      odd-start()
      heading(level: 1, numbering: none, outlined: listed, t)
      b
    }
    if has(get("committee")) or has(get("advisor")) or has(get("initial_date")) {
      odd-start()
      [Composition du jury :]
      v(24pt)
      if has(get("advisor")) { [#get("advisor"), direction de recherche]; parbreak() }
      for m in get("committee").split(";").filter(s => s != "") { m; parbreak() }
      v(1fr)
      if has(get("initial_date")) { [Dépôt initial le #get("initial_date")]; parbreak() }
      if has(get("date")) { [Dépôt final le #get("date")] }
    }
    odd-start()
    align(center, block(width: 100%, {
      [UNIVERSITÉ DU QUÉBEC À RIMOUSKI]
      parbreak()
      [Service de la bibliothèque]
      v(24pt)
      [Avertissement]
    }))
    v(12pt)
    if has(at("avertissement")) { at("avertissement") } else {
      [Les droits moraux et de propriété intellectuelle de l’auteur sont réservés. Les modalités de diffusion sont celles prévues par l’autorisation de reproduction et de diffusion de l’Université.]
    }
    if has(at("dedication")) { odd-start(); align(right, at("dedication")) }
    for (t,k) in (([REMERCIEMENTS],"acknowledgements"),([AVANT-PROPOS],"preface")) {
      if has(at(k)) { front(t, at(k)) }
    }
    if has(at("abstract")) { front([RÉSUMÉ], { set par(leading: 0pt); at("abstract"); if meta.keywords.len() > 0 { parbreak(); [Mots clés : #meta.keywords] } }) }
    if has(at("abstract-en")) { front([ABSTRACT], { set text(lang: "en"); set par(leading: 0pt); at("abstract-en"); if has(get("keywords_en")) { parbreak(); [Keywords: #get("keywords_en")] } }) }
    front([TABLE DES MATIÈRES], { set par(leading: 3pt, spacing: 6pt); outline(title: none, depth: 3) })
    context {
      for (t,k) in (([LISTE DES TABLEAUX],table),([LISTE DES FIGURES],image)) {
        if query(figure.where(kind:k)).len() > 0 { front(t, outline(title: none, target: figure.where(kind:k))) }
      }
    }
    for (t,k) in (([LISTE DES ABRÉVIATIONS, DES SIGLES ET DES ACRONYMES],"abbreviations"),([LISTE DES SYMBOLES],"symbols")) {
      if has(at(k)) { front(t, at(k)) }
    }
    odd-start()
    counter(page).update(1)
    set page(numbering: "1", footer: context { if not hidden() { align(center, counter(page).display("1")) } })
    set par(first-line-indent: (amount: 10mm, all: true))
    if has(at("introduction")) { heading(level: 1, numbering: none, [INTRODUCTION GÉNÉRALE]); at("introduction") }
    set heading(numbering: "1.1.1", outlined: true)
    show heading.where(level: 1): set heading(numbering: n => [CHAPITRE #n], supplement: [Chapitre])
    show heading.where(level: 1): h => {
      odd-start()
      if h.numbering == none { align(center, block(width: 100%, upper(h.body))) }
      else {
        align(center, block(width: 100%, {
          context [CHAPITRE #counter(heading).display("1")]
          linebreak()
          upper(h.body)
        }))
      }
    }
    show heading.where(level: 2): h => [#context { if h.numbering != none { counter(heading).display(h.numbering) } } #smallcaps(h.body)]
    at("body")
    if has(at("conclusion")) { heading(level: 1, numbering: none, [CONCLUSION GÉNÉRALE]); at("conclusion") }
    if has(at("appendix")) {
      counter(heading).update(0)
      set heading(numbering: "A.1")
      show heading.where(level: 1): set heading(numbering: n => [ANNEXE #numbering("A", n)], supplement: [Annexe])
      show heading.where(level: 1): h => {
        odd-start()
        align(center, block(width: 100%, [ANNEXE #context counter(heading).display("A") : #upper(h.body)]))
      }
      at("appendix")
    }
    if has(at("bibliography")) or has(at("bib_manual")) {
      odd-start()
      heading(level: 1, numbering: none, [RÉFÉRENCES BIBLIOGRAPHIQUES])
      if has(at("bibliography")) { render-bib(at("bibliography"), hanging-indent: 10mm, leading: 0pt, entry-spacing: 10pt) } else { at("bib_manual") }
    }
    if has(at("index")) { front([INDEX], at("index")) }
    if print {
      set page(footer: none, numbering: none)
      pagebreak(weak: true)
      v(1pt, weak: false)
      pagebreak()
      v(1pt, weak: false)
    }
  }
}
