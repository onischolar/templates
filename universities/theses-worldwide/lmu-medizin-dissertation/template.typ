#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, default: "") = meta.at(k, default: default)
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [])
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name).join(", ") } else { "" }
  let degree = g("degree", default: "med")
  let natural = degree == "nat"
  let cumulative = g("dissertation_kind", default: "mono") == "cumulative"
  let internal = g("data_collection", default: "internal") == "internal"
  let degree-word = (
    med: "der Medizin",
    dent: "der Zahnmedizin",
    hum: "der Humanbiologie",
    nat: "der Naturwissenschaften",
  ).at(degree, default: "der Medizin")
  let margin = (left: if cumulative { 35mm } else { 25mm }, right: 25mm, top: 25mm, bottom: 25mm)
  let pitch = 16.5pt
  let body-size = 11pt
  let lead = pitch - body-size
  let next() = pagebreak(weak: true)
  let centered(c, size: 12pt, weight: "regular") = block(width: 100%, align(center, text(size: size, weight: weight, c)))
  set document(title: meta.title, author: if named { meta.authors.map(a => a.name) } else { () })
  set page(paper: "a4", margin: (x: 25mm, top: 32mm, bottom: 32mm), numbering: none)
  set text(font: latin-sans, lang: "de", size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: false, leading: 6pt, spacing: 6pt)
  {
    set block(above: 0pt, below: 6pt)
    if named and g("department") != "" { centered([Aus #g("department_prefix", default: "dem")]) }
    if named and g("department") != "" { centered(g("department")) }
    if named and g("institute") != "" { centered(g("institute")) }
    if internal { centered(if natural { [Klinik der Ludwig-Maximilians-Universität München] } else { [Klinikum der Ludwig-Maximilians-Universität München] }) }
    if natural and named and g("director") != "" { centered([Direktor: #g("director")]) }
    if natural { v(.6fr) } else { v(1.65fr) }
    centered(meta.title, size: 14pt, weight: "bold")
    v(if natural { 1fr } else { .3fr })
    if cumulative { centered([Kumulative Dissertation]) } else { centered([Dissertation]) }
    centered([zum Erwerb des Doktorgrades #degree-word])
    centered([an der Medizinischen Fakultät#if natural { " der" }])
    centered(if natural { [Ludwig-Maximilians-Universität München] } else { [der Ludwig-Maximilians-Universität München] })
    v(18pt)
    if names not in (none, "") {
      centered([vorgelegt von])
      centered(names)
    }
    if named and g("birthplace") != "" {
      v(18pt)
      centered([aus])
      centered(g("birthplace"))
    }
    if g("year") != "" {
      v(18pt)
      centered([Jahr])
      centered(g("year"))
    }
  }
  next()
  if named {
    set page(margin: (x: 25mm, top: 25mm, bottom: 35mm))
    line(length: 100%, stroke: .5pt)
    v(24pt)
    centered(if natural { [Mit Genehmigung der Medizinischen Fakultät] } else { [Mit Genehmigung der Medizinischen Fakultät der] })
    centered(if natural { [der Ludwig-Maximilians-Universität München] } else { [Ludwig-Maximilians-Universität München] })
    v(1fr)
    let rows = (
      ([#if natural { "Betreuung" } else { "Erstes Gutachten" }:], g("first_reviewer")),
      ([#if natural { "Zweitgutachten" } else { "Zweites Gutachten" }:], g("second_reviewer")),
      if not natural { ([Drittes Gutachten:], g("third_reviewer")) },
      if not natural { ([weitere Gutachten:], g("other_reviewers")) },
    ).filter(x => x != none)
    grid(columns: (58mm, 1fr), row-gutter: if natural { 24pt } else { 6pt }, align: left + top, ..rows.flatten())
    v(60pt)
    grid(columns: (58mm, 1fr), row-gutter: 18pt, align: left + top,
      [Dekan:], g("dean"), [Tag der mündlichen Prüfung:], g("defense_date"))
    v(24pt)
    next()
  }
  set page(margin: margin, numbering: none)
  set text(size: body-size)
  set par(justify: true, leading: lead, spacing: lead, first-line-indent: 0pt)
  set heading(numbering: "1.1", supplement: [Kapitel])
  show heading: set text(weight: "bold")
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 2): set text(size: 12pt)
  show heading.where(level: 3): set text(size: 11pt)
  show heading.where(level: 4): set text(size: 11pt)
  show heading: set block(above: lead, below: lead, sticky: true)
  let part(title, content, outlined: true) = {
    next()
    heading(level: 1, numbering: none, outlined: outlined, title)
    content
  }
  let optional(title, slot, blind: false) = {
    if has(slot) and (named or not blind) { part(title, s(slot)) }
  }
  let affidavit() = {
    if named {
      part([Affidavit], {
        align(center, text(size: 14pt, weight: "bold", [Eidesstattliche Versicherung]))
        v(18pt)
        names
        line(length: 100%, stroke: .5pt)
        text(size: 10pt, [Name, Vorname])
        v(12pt)
        if has("declaration") { s("declaration") } else {
          [Ich erkläre hiermit an Eides statt, dass ich die vorliegende Dissertation mit dem Titel:]
          v(8pt)
          meta.title
          v(8pt)
          [selbständig verfasst, mich außer der angegebenen keiner weiteren Hilfsmittel bedient und alle Erkenntnisse, die aus dem Schrifttum ganz oder annähernd übernommen sind, als solche kenntlich gemacht und nach ihrer Herkunft unter Bezeichnung der Fundstelle einzeln nachgewiesen habe.]
          parbreak()
          [Ich erkläre des Weiteren, dass die hier vorgelegte Dissertation nicht in gleicher oder in ähnlicher Form bei einer anderen Stelle zur Erlangung eines akademischen Grades eingereicht wurde.]
        }
        v(28pt)
        grid(columns: (1fr, 1fr), column-gutter: 12mm, align: left + top,
          g("sign_date"), [], line(length: 100%, stroke: .5pt), line(length: 100%, stroke: .5pt), [Ort, Datum], [Ihre Unterschrift])
      })
    }
  }
  let contents() = {
    context if query(heading).any(h => h.outlined) {
      part([Inhaltsverzeichnis], outline(title: none, depth: 3), outlined: false)
    }
  }
  // Current 2026 cumulative regulation requires affidavit before the contents.
  set page(numbering: if cumulative { "1" } else { none }, number-align: right + bottom)
  if cumulative { counter(page).update(1) }
  if cumulative and named { affidavit(); next() }
  contents()
  next()
  set page(numbering: "1", number-align: right + bottom, header: context {
    let chapters = query(heading.where(level: 1)).filter(h => h.location().page() <= here().page())
    if chapters.len() > 0 {
      let on-page = chapters.filter(h => h.location().page() == here().page())
      let h = if on-page.len() > 0 { on-page.first() } else { chapters.last() }
      set text(size: 9pt)
      if h.numbering != none { [#numbering(h.numbering, ..counter(heading).at(h.location())) #h.body] } else { h.body }
      line(length: 100%, stroke: .4pt)
    }
  })
  if not cumulative { counter(page).update(1) }
  if not cumulative and named and (has("contribution") or has("main-publications")){block(width:100%,above:6pt,below:6pt,[Eigenanteilserklärung und Hauptpublikationen werden im Format der kumulativen Dissertation ausgegeben. Wählen Sie diese Dissertationsart, falls zutreffend.])}
  if cumulative {
    optional([Abkürzungsverzeichnis], "symbols")
    optional([Publikationsliste], "publications", blind: true)
    optional([Eigenanteilserklärung], "contribution", blind: true)
  } else {
    optional([Zusammenfassung], "abstract")
    optional([Abstract], "abstract-en")
  }
  context if query(figure.where(kind: image)).len() > 0 {
    part([Abbildungsverzeichnis], outline(title: none, target: figure.where(kind: image)))
  }
  context if query(figure.where(kind: table)).len() > 0 {
    part([Tabellenverzeichnis], outline(title: none, target: figure.where(kind: table)))
  }
  if not cumulative { optional([Abkürzungsverzeichnis], "symbols") }
  next()
  set figure(numbering: "1", gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [Abb.])
  show figure.where(kind: table): set figure(supplement: [Tab.])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set figure.caption(separator: [: ])
  show figure.caption: set text(size: 10pt)
  show figure.caption: set par(leading: 4pt, spacing: 4pt, first-line-indent: 0pt)
  show figure: set block(above: lead, below: lead)
  set math.equation(numbering: "(1)", supplement: [Gleichung])
  set footnote.entry(gap: 4pt, clearance: 12pt, separator: line(length: 33%, stroke: .4pt))
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
  show table.cell: set text(size: 10pt)
  show table.cell: set par(leading: 4pt, spacing: 4pt, first-line-indent: 0pt)
  {
    show heading.where(level: 1): h => { next(); h }
    set par(spacing: lead + 6pt)
    show heading: set block(above: lead + 8pt, below: lead, sticky: true)
    s("body")
  }
  if cumulative {
    optional([Zusammenfassung], "abstract")
    optional([Abstract], "abstract-en")
    if named and has("main-publications") {
      next()
      set heading(numbering: none)
      show heading.where(level: 1): h => { next(); h }
      let pubs = s("main-publications")
      let ps = if pubs.has("children") { pubs.children } else { (pubs,) }
      if not ps.any(x => x.func() == heading) { heading(level: 1)[Hauptpublikationen] }
      pubs
    }
  }
  optional([Angabe zur Verwendung von KI], "ai-declaration", blind: true)
  if has("bibliography") {
    part([Literaturverzeichnis], render-bib(s("bibliography"), size: 11pt, leading: lead, hanging-indent: 1.5em))
  }
  if has("appendix") {
    set par(spacing: lead + 6pt)
    show heading: set block(above: lead + 8pt, below: lead, sticky: true)
    next()
    counter(heading).update(0)
    set heading(numbering: (..nums) => [Anhang #numbering("A.1", ..nums.pos())], supplement: [Anhang])
    show heading.where(level: 1): h => { next(); h }
    let a = s("appendix")
    let ns = if a.has("children") { a.children } else { (a,) }
    let top(x) = x.func() == heading and x.fields().at("depth", default: x.fields().at("level", default: 1)) == 1
    if ns.any(top) {
      let first = ns.position(top)
      let prefix = ns.slice(0, first)
      if prefix.len() > 0 and repr(prefix.last().func()) == "context" { prefix.pop() }
      ns.at(first)
      prefix.join()
      ns.slice(first + 1).join()
    } else {
      heading(level: 1)[Anhang]
      a
    }
  }
  optional([Danksagung], "acknowledgements", blind: true)
  if not cumulative { affidavit() }
  optional([Lebenslauf], "biography", blind: true)
  if not cumulative { optional([Publikationsliste], "publications", blind: true) }
}
