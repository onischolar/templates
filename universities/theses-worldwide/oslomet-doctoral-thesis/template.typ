#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, d: "") = meta.at(k, default: d)
  let at(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let named = not meta.is_blind
  let name = if named and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  set document(title: meta.title, author: if has(name) { (name,) } else { () })

  let lang = get("language", d: "en")
  let loc(en, nb, nn) = if lang == "nn" { nn } else if lang == "nb" { nb } else { en }
  let work = ("dedication", "preface", "acknowledgements", "abstract", "abstract-en", "abstract-no", "abbreviations", "body", "bibliography", "appendix").any(k => has(at(k)))
  set page(paper: "a4", margin: 25.4mm)
  set text(font: ("Arial",) + latin-sans, size: 12pt, lang: lang, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 3pt, spacing: 12pt, first-line-indent: 0pt, justify: false)
  {
    set align(center)
    text(size: 16pt, weight: "bold", [OsloMet])
    parbreak()
    text(size: 12pt, loc([Oslo Metropolitan University], [OsloMet – storbyuniversitetet], [OsloMet – storbyuniversitetet]))
    v(40pt)
    text(size: 24pt, weight: "bold", meta.title)
    if has(get("subtitle")) {
      v(16pt)
      text(size: 20pt, weight: "bold", get("subtitle"))
    }
    if has(name) {
      v(16pt)
      text(size: 20pt, weight: "bold", name)
    }
    v(1fr)
    loc([Doctoral dissertation], [Doktoravhandling], [Doktoravhandling])
    if has(get("department")) { parbreak(); get("department") }
    if has(get("date")) { parbreak(); get("date") }
    v(24pt)
  }
  if work {
    pagebreak(weak: true)
    metadata("oslo-colophon")
    v(1pt, weak: false)
    if named and has(get("colophon")) { align(left + bottom, get("colophon")) }
    // The unprinted even colophon leaf is reserved for the university library.
    pagebreak(weak: false)
    let expect-blank() = {
      let pg = here().page()
      query(metadata.where(value: "oslo-gap")).any(m => m.location().page() + 1 == pg) and query(metadata.where(value: "oslo-start")).any(m => m.location().page() == pg + 1)
    }
    let front-start = state("oslo-front-start", false)
    let odd-start() = {
      metadata("oslo-gap")
      pagebreak(to: "odd", weak: true)
      metadata("oslo-start")
    }
    set page(numbering: "i", footer: context {
      if here().page() > 2 and not expect-blank() { align(center, counter(page).display("i")) }
    }, footer-descent: 50%)
    set heading(numbering: none, outlined: true)
    show heading: set text(size: 12pt, weight: "bold")
    show heading: set par(first-line-indent: 0pt)
    show heading: set block(width: 100%, above: 18pt, below: 12pt, sticky: true)
    show heading.where(level: 1): set text(size: 24pt)
    show heading.where(level: 2): set text(size: 20pt)
    show heading.where(level: 3): set text(size: 17pt)
    show heading.where(level: 4): set text(size: 14pt)
    show heading.where(level: 5): set text(size: 12pt)
    show heading.where(level: 6): set text(size: 12pt, style: "italic", weight: "regular")

  set figure(gap: 8pt, numbering: n => [#counter(heading).get().first().#n])
  show figure: set block(above: 12pt, below: 12pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: top)
  show figure.caption: c => context {
    if c.kind in (table, image) {
      block(width: 100%, sticky: true, {
        set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
        align(left, [#strong[#c.supplement#if c.numbering != none { [ #c.counter.display(c.numbering)] }]#linebreak()#emph(c.body)])
      })
    } else { c }
  }
  show figure.where(kind: image): set figure(supplement: loc([Figure], [Figur], [Figur]))
  show figure.where(kind: table): set figure(supplement: loc([Table], [Tabell], [Tabell]))
  show table: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  set table(align: left + top)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)

    let front(t, b, listed: true) = {
      odd-start()
      context { if not front-start.get() { counter(page).update(1); front-start.update(true) } }
      heading(level: 1, numbering: none, outlined: listed, t)
      b
    }
    if named and has(at("dedication")) { odd-start(); counter(page).update(1); front-start.update(true); at("dedication") }
    if named and (has(at("preface")) or has(at("acknowledgements"))) {
      front(loc([Preface], [Forord], [Føreord]), {
        if has(at("preface")) { at("preface") }
        if has(at("acknowledgements")) { parbreak(); at("acknowledgements") }
      })
    }
    if has(at("abstract-en")) or (lang == "en" and has(at("abstract"))) {
      front([Abstract], {
        set text(lang: "en")
        if lang == "en" and has(at("abstract")) { at("abstract") }
        if has(at("abstract-en")) and at("abstract-en") != at("abstract") { parbreak(); at("abstract-en") }
      })
    }
    if has(at("abstract-no")) or (lang != "en" and has(at("abstract"))) {
      front(loc([Sammendrag], [Sammendrag], [Samandrag]), {
        set text(lang: if lang == "nn" { "nn" } else { "nb" })
        if lang != "en" and has(at("abstract")) { at("abstract") }
        if has(at("abstract-no")) and at("abstract-no") != at("abstract") { parbreak(); at("abstract-no") }
      })
    }
    odd-start()
    counter(page).update(1)
    set page(numbering: "1", footer: context {
      if not expect-blank() { align(center, counter(page).display("1")) }
    })
    context {
      if query(heading.where(outlined: true)).len() > 0 {
        heading(level: 1, numbering: none, outlined: false, loc([Contents], [Innhold], [Innhald]))
        {
          set text(size: 14pt)
          set par(leading: 3.5pt, spacing: 3.5pt)
          outline(title: none, depth: 4, indent: 16pt)
        }
      }
      for (t, k) in ((loc([List of Tables], [Tabelliste], [Tabelliste]), table), (loc([List of Figures], [Figurliste], [Figurliste]), image)) {
        if query(figure.where(kind: k)).len() > 0 {
          heading(level: 2, numbering: none, outlined: false, t)
          outline(title: none, target: figure.where(kind: k))
        }
      }
    }
    if has(at("abbreviations")) {
      front(loc([Definitions/abbreviations], [Definisjoner/forkortelser], [Definisjonar/forkortingar]), at("abbreviations"))
    }
    odd-start()
    set heading(numbering: "1.1", outlined: true)
    show heading.where(level: 1): set heading(numbering: "1", supplement: loc([Chapter], [Kapittel], [Kapittel]))
    show heading.where(level: 4): set heading(numbering: none)
    show heading.where(level: 5): set heading(numbering: none)
    show heading.where(level: 6): set heading(numbering: none)
    show heading.where(level: 1): h => {
      pagebreak(weak: true)
      if h.numbering != none {
        counter(figure.where(kind: table)).update(0)
        counter(figure.where(kind: image)).update(0)
      }
      h
    }
    at("body")
    if has(at("bibliography")) or has(at("bib_manual")) {
      heading(level: 1, numbering: none, loc([References], [Referanser], [Referansar]))

  if has(at("bibliography")) {
    render-bib(at("bibliography"), hanging-indent: .5in, leading: 4pt, entry-spacing: 12pt)
  } else if has(at("bib_manual")) {
    at("bib_manual")
  }

    }
    if has(at("appendix")) {
      odd-start()
      heading(level: 1, numbering: none, loc([Appendices], [Vedlegg], [Vedlegg]))
      pagebreak(weak: true)
      set page(numbering: none, footer: none)
      counter(heading).update(0)
      set figure(numbering: n => [A#counter(heading).get().first().#n])
      show heading.where(level: 1): set heading(numbering: n => [#loc([Appendix], [Vedlegg], [Vedlegg]) #n], supplement: loc([Appendix], [Vedlegg], [Vedlegg]))
      show heading.where(level: 2): set heading(numbering: "1.1", supplement: loc([Appendix], [Vedlegg], [Vedlegg]))
      show heading.where(level: 3): set heading(numbering: "1.1.1", supplement: loc([Appendix], [Vedlegg], [Vedlegg]))
      at("appendix")
    }
  }
}
