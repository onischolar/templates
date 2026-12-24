#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, default: "") = meta.at(k, default: default)
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [])
  let named = not meta.is_blind
  let author = if named {meta.authors.map(a => a.name).filter(x => x != "" and x != none).join(", ")} else {""}
  let degree = g("degree", default: "master")
  let doctor = degree.starts-with("doctor")
  let published = g("publication_stage", default: "approved") == "approved"
  let typ = if doctor {[Dissertation]} else if degree == "bachelor" {[Bachelorarbeit]} else {[Masterarbeit]}
  let next() = pagebreak(weak: true)
  let c(t) = block(width: 100%, align(center, t))
  let h0(t, listed: true) = heading(level: 1, numbering: none, outlined: listed, t)
  let foot() = context {
    line(length: 100%, stroke: .4pt)
    c(text(size: 9pt, [Page #counter(page).display("1")]))
  }
  set document(title: meta.title, author: if named {meta.authors.map(a => a.name)} else {()})
  set page(paper: "a4", margin: (left: 25mm, right: 21mm, top: 25.4mm, bottom: 35.4mm), numbering: none)
  set text(font: latin-serif, lang: "de", region: "DE", size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: 3pt, spacing: 4pt)
  {
    set text(font: latin-sans, size: 14pt)
    set par(justify: false, leading: 4pt, spacing: 5pt)
    if doctor {
      line(length: 100%, stroke: 3pt + rgb("#9b1b27"))
      v(20mm)
      c(text(size: 19pt, weight: "bold", meta.title))
      v(15mm)
      c([vom Fachbereich Informatik])
      c([der Technischen Universität Darmstadt])
      c([zur Erlangung des Grades])
      c(if degree == "doctor-nat" {[Doctor rerum naturalium (Dr. rer. nat.)]} else {[Doktor-Ingenieur (Dr.-Ing.)]})
      v(12mm)
      c(typ)
      if named {c([von #author])}
      v(14mm)
      if named {
        let r = ()
        if g("advisor") != "" {r += ([Erstgutachter/in:], g("advisor"))}
        if g("second_advisor") != "" {r += ([Zweitgutachter/in:], g("second_advisor"))}
        if r.len() > 0 {
          for i in range(0, r.len(), step: 2) {c([#r.at(i) #r.at(i + 1)])}
        }
      }
      v(10mm)
      c([Darmstadt #g("submission_year")])
    } else {
      line(length: 100%, stroke: 3pt + rgb("#9b1b27"))
      v(8mm)
      text(size: 22pt, meta.title)
      v(16mm)
      line(length: 100%, stroke: .4pt)
      block(width: 100%, text(weight: "bold", style: "italic", typ))
      if named {
        if author != "" {block(width: 100%, author)}
        if g("advisor") != "" {block(width: 100%, [Betreuer: #g("advisor")])}
        if g("supervisor") != "" {block(width: 100%, [Verantwortliche Betreuung: #g("supervisor")])}
        if g("submission_date") != "" {block(width: 100%, [Darmstadt, #g("submission_date")])}
      }
      v(10mm)
      block(width: 100%, height: 1fr, fill: rgb("#9b1b27"), inset: (top: 15mm), [#align(right, block(width: 65%, fill: white, inset: 5mm, [
        *Technische Universität Darmstadt* \
        Fachbereich Informatik \
        #g("institute", default: "Fachgebiet Telekooperation")
      ]))])
    }
  }
  next()
  if doctor and published and named {
    v(1fr)
    author
    parbreak()
    meta.title
    parbreak()
    [Darmstadt, Technische Universität Darmstadt]
    if g("publication_year") != "" {block(width: 100%, [Jahr der Veröffentlichung der Dissertation auf TUprints: #g("publication_year")])}
    if g("urn") != "" {block(width: 100%, [URN: #g("urn")])}
    if g("doi") != "" {block(width: 100%, [DOI: #g("doi")])}
    if g("defense_date") != "" {block(width: 100%, [Tag der mündlichen Prüfung: #g("defense_date")])}
    if g("license") != "" {block(width: 100%, g("license"))}
    next()
  }
  set page(numbering: "1", footer: foot(), footer-descent: 12%)
  set heading(numbering: "1.1", supplement: [Abschnitt])
  show heading: set text(font: latin-sans, weight: "bold", size: 12pt)
  show heading: set block(sticky: true, above: 13pt, below: 10pt)
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 1): set block(above: 15pt, below: 13pt)
  show heading.where(level: 2): set text(size: 13pt)
  show heading.where(level: 4): set heading(numbering: none, outlined: false)
  show heading.where(level: 5): set heading(numbering: none, outlined: false)
  let front(t, body, listed: false) = {
    h0(t, listed: listed)
    body
    next()
  }
  if named and not doctor {
    h0([Ehrenwörtliche Erklärung], listed: false)
    if has("declaration") {s("declaration")} else {
      [Hiermit erkläre ich, #author, dass ich die vorliegende Arbeit gemäß § 22 Abs. 7 APB TU Darmstadt selbstständig, ohne Hilfe Dritter und nur mit den angegebenen Quellen und Hilfsmitteln angefertigt habe. Ich habe mit Ausnahme der zitierten Literatur und anderer in der Arbeit genannter Quellen keine fremden Hilfsmittel benutzt.]
      parbreak()
      [Die von mir bei der Anfertigung dieser wissenschaftlichen Arbeit wörtlich oder inhaltlich benutzte Literatur und alle anderen Quellen habe ich im Text deutlich gekennzeichnet und gesondert aufgeführt. Dies gilt auch für Quellen oder Hilfsmittel aus dem Internet.]
      parbreak()
      [Diese Arbeit hat in gleicher oder ähnlicher Form noch keiner Prüfungsbehörde vorgelegen. Mir ist bekannt, dass im Falle eines Plagiats (§ 38 Abs. 2 APB) ein Täuschungsversuch vorliegt, der dazu führt, dass die Arbeit mit 5,0 bewertet und damit ein Prüfungsversuch verbraucht wird. Abschlussarbeiten dürfen nur einmal wiederholt werden.]
    }
    v(25mm)
    line(length: 70%)
    [Ort, Datum, Unterschrift]
    next()
  }
  if has("abstract") {front([Zusammenfassung], s("abstract"))}
  if has("abstract-en") {front([Abstract], s("abstract-en"))}
  if named and has("dedication") {front([Widmung], s("dedication"))}
  if named and has("acknowledgements") {front([Danksagung], s("acknowledgements"))}
  context if query(heading.where(outlined: true)).len() > 0 {
    front([Inhaltsverzeichnis], outline(title: none, depth: 3))
  }
  if has("symbols") {front([Abkürzungsverzeichnis], s("symbols"))}
  counter(heading).update(0)
  show figure.where(kind: image): set figure(supplement: [Abbildung], numbering: "1")
  show figure.where(kind: table): set figure(supplement: [Tabelle], numbering: "1")
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: bottom)
  show figure.caption: set text(size: 10pt)
  show figure.caption: cap => block(width: 100%, align(center, cap))
  show figure: set block(above: 9pt, below: 9pt)
  set table(align: left + top, stroke: .4pt)
  show table.cell: set align(left + top)
  show table.cell: set par(justify: false, first-line-indent: 0pt)
  set math.equation(numbering: "(1)", supplement: [Gleichung])
  show footnote.entry: set text(size: 10pt)
  {
    show heading.where(level: 1): h => context {
      if counter(heading).get().first() > 1 {next()}
      h
    }
    s("body")
  }
  if has("bibliography") or has("bib_manual") {
    next()
    h0([Literaturverzeichnis])
    render-bib(s("bibliography"), size: 12pt, leading: 3pt, hanging-indent: 14pt)
  }
  context if query(figure.where(kind: image, outlined: true)).len() > 0 {
    next()
    h0([Abbildungsverzeichnis])
    outline(title: none, target: figure.where(kind: image, outlined: true))
  }
  context if query(figure.where(kind: table, outlined: true)).len() > 0 {
    next()
    h0([Tabellenverzeichnis])
    outline(title: none, target: figure.where(kind: table, outlined: true))
  }
  if has("appendix") {
    next()
    h0([Anhang])
    counter(heading).update(0)
    {
      set heading(numbering: "A.1", supplement: [Anhang])
      s("appendix")
    }
  }
  if doctor and named {
    if has("contribution") {next(); h0([Eigenanteil]); s("contribution")}
    if has("publications") {next(); h0([Publikationsverzeichnis]); s("publications")}
    if has("biography") {next(); h0([Lebenslauf]); s("biography")}
    if not published {
      next()
      h0([Selbstständigkeitserklärung], listed: false)
      if has("declaration") {s("declaration")} else {
        [Ich erkläre, dass ich die Dissertation selbstständig verfasst und alle verwendeten Quellen und Hilfsmittel angegeben habe.]
      }
      v(25mm)
      line(length: 70%)
      [Ort, Datum, Unterschrift]
    }
  }
}
