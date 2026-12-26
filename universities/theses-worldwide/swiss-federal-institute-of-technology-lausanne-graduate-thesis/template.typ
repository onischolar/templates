#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  // Same-language abstract aliases share one section; keep both distinct texts.
  let same-abstract-key = if meta.at("lang_code", default: "en") == "fr" { "abstract-fr" } else { "abstract-en" }
  // Keep original-language keywords with the merged abstract, even when they came from the alias.
  let main-abstract-keywords = meta.keywords_list
  if slots.at(same-abstract-key, default: none) not in (none, [], [ ], "") {
    let alias-keywords = if same-abstract-key == "abstract-en" {
      meta.keywords_en_list
    } else {
      str(meta.at("keywords_fr", default: "")).split(regex("\\s*,\\s*")).filter(k => k != "")
    }
    main-abstract-keywords = (main-abstract-keywords + alias-keywords).fold((), (acc, k) => if k in acc { acc } else { acc + (k,) })
  }
  if same-abstract-key != none {
    let primary-abstract = slots.at("abstract", default: none)
    let language-abstract = slots.at(same-abstract-key, default: none)
    if language-abstract not in (none, [], [ ], "") {
      slots.insert("abstract", if primary-abstract in (none, [], [ ], "") or primary-abstract == language-abstract {
        language-abstract
      } else {
        [#primary-abstract #parbreak() #language-abstract]
      })
      slots.insert(same-abstract-key, none)
    }
  }

  let val(k, default: "") = {
    let x = meta.at(k, default: default)
    if x == none { default } else { x }
  }
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [], [ ])
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name).filter(x => x != "") } else { () }
  let fr = meta.at("lang_code", default: "en") == "fr"
  let tr(f, e) = if fr { f } else { e }
  let print = val("paper", default: "a4") == "print"
  let scale = if print { .92 } else { 1 }
  let body-size = 10pt * scale
  let lead = 4.23pt * scale
  let meaningful = ("body","abstract","abstract-en","abstract-fr","acknowledgements","preface","appendix","bibliography","glossary","index","photo-credits","vita","dedication","symbols").any(has)
  show: oni-academic-defaults
  show: oni-figures
  set document(title: if meta.title in (none,"",[]) { [EPFL Doctoral Thesis] } else { meta.title }, author: names)
  set text(font: latin-serif, size: body-size, lang: tr("fr", "en"), top-edge: 1em, bottom-edge: 0pt)
  set page(width: if print { 195mm } else { 210mm }, height: if print { 275mm } else { 297mm }, margin: (inside: 37mm * scale, outside: 26mm * scale, top: 35mm * scale, bottom: 30mm * scale), binding: left, numbering: none)
  set par(justify: true, first-line-indent: 0pt, leading: lead, spacing: 9.6pt * scale)
  show link: set text(fill: black)
  if val("export_mode", default: "draft") == "draft" or not meaningful {
    {
      set par(justify: false, leading: 5pt * scale)
      set text(font: latin-sans)
      text(size: 14pt * scale, weight: "bold", [École polytechnique fédérale de Lausanne])
      v(1fr)
      align(center, block({
        set par(leading: 7pt * scale)
        text(size: 22pt * scale, weight: "bold", meta.title)
      }))
      v(12mm * scale)
      align(center, text(size: 13pt * scale, tr([Thèse de doctorat], [Doctoral thesis])))
      if names.len() > 0 { align(center, text(size: 13pt * scale, names.join(", "))) }
      v(1fr)
      if val("programme") != "" { block(val("programme")) }
      if val("laboratory") != "" { block(val("laboratory")) }
      if named and val("supervisor") != "" { block([#tr([Direction de thèse :], [Thesis director:]) #val("supervisor")]) }
      if val("year") != "" { block(val("year")) }
    }
    if meaningful { pagebreak(weak: true) }
  }
  if meaningful {
    if has("dedication") and named {
      v(1fr)
      align(right, s("dedication"))
      v(2fr)
      pagebreak(weak: true)
    }
    let numeral = state("epfl-folio", "i")
    set page(numbering: "i", footer: context {
      align(if calc.odd(here().page()) { right } else { left }, counter(page).display(numeral.get()))
    }, header: context {
      let n = here().page()
      let hs = query(heading.where(level: 1)).filter(h => h.location().page() <= n)
      if hs.len() > 0 {
        let h = hs.last()
        if h.location().page() < n {
          set text(size: body-size, weight: "bold")
          align(if calc.odd(n) { right } else { left }, h.body)
          line(length: 100%, stroke: .35pt)
        }
      }
    })
    counter(page).update(1)
    set heading(numbering: "1.1")
    show heading: set text(weight: "bold")
    show heading.where(level: 1): set text(size: 19pt * scale)
    show heading.where(level: 1): set block(above: 0pt, below: 14pt * scale)
    show heading.where(level: 1): h => {
      pagebreak(weak: true)
      if h.numbering != none {
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
      }
      v(36mm * scale)
      h
    }
    show heading.where(level: 2): set text(size: 13.2pt * scale)
    show heading.where(level: 2): set block(above: 14pt * scale, below: 13.8pt * scale)
    show heading.where(level: 3): set text(size: 11pt * scale)
    show heading.where(level: 3): set block(above: 14pt * scale, below: 13.8pt * scale)
    let sec(k, t) = if has(k) {
      heading(level: 1, numbering: none, t)
      s(k)
    }
    if named { sec("acknowledgements", tr([Remerciements], [Acknowledgements])) }
    sec("preface", tr([Préface], [Preface]))
    if has("abstract") {
      heading(level: 1, numbering: none, tr([Résumé], [Abstract]))
      s("abstract")
      if main-abstract-keywords.len() > 0 { block([*#tr([Mots-clés :], [Keywords:])* #main-abstract-keywords.join(", ")]) }
    }
    if has("abstract-en") {
      heading(level: 1, numbering: none, [Abstract])
      s("abstract-en")
      let keys = meta.keywords_en_list
      if keys.len() > 0 { block([*Keywords:* #keys.join(", ")]) }
    }
    if has("abstract-fr") {
      heading(level: 1, numbering: none, [Résumé])
      s("abstract-fr")
      if val("keywords_fr") != "" { block([*Mots-clés :* #val("keywords_fr")]) }
    }
    context if query(heading.where(outlined: true)).len() > 0 {
      heading(level: 1, numbering: none, outlined: false, bookmarked: true, tr([Table des matières], [Contents]))
      show outline.entry.where(level: 1): set text(weight: "bold")
      outline(title: none, depth: 4)
    }
    context if query(figure.where(kind: image)).len() > 0 {
      heading(level: 1, numbering: none, tr([Table des figures], [List of Figures]))
      outline(title: none, target: figure.where(kind: image))
    }
    context if query(figure.where(kind: table)).len() > 0 {
      heading(level: 1, numbering: none, tr([Liste des tableaux], [List of Tables]))
      outline(title: none, target: figure.where(kind: table))
    }
    sec("symbols", tr([Liste des symboles], [List of Symbols]))
    pagebreak(weak: true)
    set page(numbering: "1")
    numeral.update("1")
    counter(page).update(1)
    if has("body") or has("appendix") {
      set figure(numbering: n => [#counter(heading).get().first().#n], gap: 5pt * scale)
      show figure.where(kind: image): set figure(supplement: tr([Figure], [Figure]))
      show figure.where(kind: table): set figure(supplement: tr([Tableau], [Table]))
      show figure.where(kind: image): set figure.caption(position: bottom)
      show figure.where(kind: table): set figure.caption(position: top)
      show figure.caption: set text(size: 9pt * scale)
      show figure.caption: set par(justify: false, first-line-indent: 0pt, leading: 3pt * scale)
      show figure: set block(above: 10pt * scale, below: 10pt * scale)
      show raw.where(block: true): set block(above: 10pt * scale, below: 10pt * scale)
      set table(inset: 4pt * scale, align: left + top)
      set math.equation(numbering: n => [(#counter(heading).get().first().#n)], number-align: right)
      if has("body") { s("body") }
      if has("appendix") {
        counter(heading).update(0)
        set heading(numbering: "A.1", supplement: tr([Annexe], [Appendix]))
        set figure(numbering: n => [#numbering("A", counter(heading).get().first()).#n])
        set math.equation(numbering: n => [(#numbering("A", counter(heading).get().first()).#n)])
        s("appendix")
      }
    }
    if has("bibliography") {
      heading(level: 1, numbering: none, tr([Bibliographie], [Bibliography]))
      render-bib(s("bibliography"), size: body-size, leading: lead, entry-spacing: 5pt * scale, hanging-indent: 5mm * scale)
    }
    sec("glossary", tr([Glossaire], [Glossary]))
    sec("index", [Index])
    sec("photo-credits", tr([Crédits photographiques], [Photographic credits]))
    if named { sec("vita", [Curriculum Vitae]) }
  }
}
