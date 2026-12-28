#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, d: "") = meta.at(k, default: d)
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [])
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name).filter(n => n != "").join(", ") } else { "" }
  let has-name = names not in ("", none, [])
  let degree = g("degree", d: "master")
  let doctoral = degree == "doctor"
  let female = g("gender", d: "male") == "female"
  let degree-label = if degree == "bachelor" { [Bachelorarbeit] } else { [Masterarbeit] }
  let degree-title = if degree == "bachelor" { [Bachelor of Science] } else { [Master of Science] }
  let lead = 6pt
  let next() = pagebreak(weak: true)
  set document(title: meta.title, author: if named { meta.authors.map(a => a.name) } else { () })
  set text(font: latin-serif, lang: "de", size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: lead, spacing: 12pt)
  set page(paper: "a4", margin: (left: 25mm, right: 25mm, top: 25mm, bottom: 22mm), numbering: none)
  let centerline(c, size: 12pt, weight: "regular") = block(width: 100%, align(center, text(size: size, weight: weight, c)))
  if doctoral {
    {
      set par(justify: false, leading: 5pt, spacing: 5pt)
      centerline([FernUniversität in Hagen], size: 15pt)
      v(36mm)
      centerline(meta.title, size: 18pt, weight: "bold")
      v(25mm)
      centerline([Dissertation], size: 15pt)
      centerline([zur Erlangung des akademischen Grades])
      centerline(if female { [einer Doktorin der Wirtschaftswissenschaft (Dr. rer. pol.)] } else { [eines Doktors der Wirtschaftswissenschaft (Dr. rer. pol.)] })
      centerline([der Fakultät für Wirtschaftswissenschaft])
      centerline([der FernUniversität in Hagen])
      v(1fr)
      if has-name { centerline([Vorgelegt von: #names]) }
      if named and g("submission_date") != "" { centerline([Eingereicht am: #g("submission_date")]) }
    }
    if named {
      let rows = (
        if g("advisor") != "" { ([Erstgutachter/in:], g("advisor")) },
        if g("second_advisor") != "" { ([Zweitgutachter/in:], g("second_advisor")) },
        if g("defense_date") != "" { ([Tag der Disputation:], g("defense_date")) },
      ).filter(x => x != none)
      if rows.len() > 0 {
        next()
        set page(numbering: "i", number-align: center + bottom)
        v(1fr)
        grid(columns: (47mm, 1fr), align: left + top, row-gutter: 7pt, ..rows.flatten())
      }
    }
  } else {
    set text(font: latin-sans, size: 12pt)
    set par(justify: false, leading: 4pt, spacing: 4pt)
    block(text(size: 24pt, weight: "bold")[FernUniversität in Hagen])
    v(12pt)
    block(text(size: 18pt, weight: "bold")[Fakultät für Wirtschaftswissenschaft])
    v(40pt)
    degree-label
    v(7pt)
    [zur Erlangung]
    v(7pt)
    [des Grades #if female { [einer] } else { [eines] }]
    linebreak()
    degree-title
    v(7pt)
    [über das Thema]
    v(36pt)
    centerline(meta.title, size: 18pt, weight: "bold")
    v(1fr)
    let rows = if named {(
      if g("submitted_to") != "" { ([Eingereicht bei:], g("submitted_to")) },
      if g("advisor") != "" { ([Betreuer/in:], g("advisor")) },
      if has-name { ([Von cand.rer.oec.:], names) },
      if g("student_id") != "" { ([Matrikelnummer:], g("student_id")) },
      if g("address") != "" { ([Anschrift:], g("address")) },
      if g("phone") != "" { ([Telefon:], g("phone")) },
      if g("email") != "" { ([E-Mail:], g("email")) },
      if g("submission_date") != "" { ([Abgabedatum:], g("submission_date")) },
    ).filter(x => x != none) } else { () }
    if rows.len() > 0 {
      grid(columns: (46mm, 1fr), align: left + top, row-gutter: 10pt, column-gutter: 5mm, ..rows.flatten())
    }
  }
  next()
  set page(margin: (left: 36.3mm, right: 36.3mm, top: 45mm, bottom: 48mm), numbering: if doctoral { "i" } else { none }, number-align: center + bottom, footer-descent: 42%)
  set text(font: latin-serif, size: 12pt)
  set par(justify: true, leading: lead, spacing: 12pt)
  set heading(numbering: "1.1", supplement: [Kapitel])
  show heading: set text(weight: "bold", size: 12pt)
  show heading: set block(sticky: true, above: lead, below: lead)
  show heading.where(level: 1): set text(size: 17pt)
  show heading.where(level: 2): set text(size: 14pt)
  let plain(t, listed: true) = heading(level: 1, numbering: none, outlined: listed, t)
  let part(t, c, listed: true) = { next(); plain(t, listed: listed); c }
  if has("abstract") { part([Abstract], s("abstract"), listed: doctoral) }
  if has("abstract-en") { part([Abstract (Englisch)], s("abstract-en"), listed: doctoral) }
  if named and has("acknowledgements") { part([Danksagung], s("acknowledgements"), listed: doctoral) }
  next()
  set page(numbering: if doctoral { "i" } else { "I" }, number-align: center + bottom)
  if not doctoral { counter(page).update(1) }
  context if query(heading.where(outlined: true)).len() > 0 {
    part([Inhaltsverzeichnis], outline(title: none, depth: 4), listed: false)
  }
  let listings(title, target) = context if query(target).len() > 0 {
    part(title, outline(title: none, target: target))
  }
  listings([Tabellenverzeichnis], figure.where(kind: table, outlined: true))
  listings([Abbildungsverzeichnis], figure.where(kind: image, outlined: true))
  if has("symbols") { part([Abkürzungs- und Symbolverzeichnis], s("symbols")) }
  next()
  set page(numbering: "1", number-align: center + bottom)
  counter(page).update(1)
  counter(heading).update(0)
  set figure(numbering: "1", gap: 7pt)
  show figure.where(kind: image): set figure(supplement: [Abbildung])
  show figure.where(kind: table): set figure(supplement: [Tabelle])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set figure.caption(separator: [: ])
  show figure.caption: set text(size: 11pt)
  show figure.caption: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
  show figure.caption: c => block(width: 100%, sticky: c.position == top, align(left, c))
  show figure: set block(above: lead, below: lead)
  set math.equation(numbering: "(1)", supplement: [Gleichung])
  set table(align: left + top)
  show table.cell: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
  show table.cell: set text(size: 10pt)
  set footnote.entry(gap: 4pt, clearance: 12pt, separator: line(length: 33%, stroke: .4pt))
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
  s("body")
  if has("bibliography") { part([Literaturverzeichnis], render-bib(s("bibliography"), size: 12pt, leading: lead, hanging-indent: 1.5em)) }
  if has("ai-documentation") {
    part([Hilfsmittelverzeichnis], s("ai-documentation"))
  }
  if has("appendix") {
    next()
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: [Anhang])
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
    } else { heading(level: 1)[Anhang]; a }
  }
  if not doctoral and named and (has("publications") or has("biography") or has("declaration")){block(width:100%,above:6pt,below:6pt,[Publikationsverzeichnis, Lebenslauf und diese eidesstattliche Erklärung gehören zur Dissertation. Wählen Sie bei Bedarf die Promotionsfassung; für Bachelor- und Masterarbeiten gelten die jeweiligen Abgabeerklärungen.])}
  if doctoral and named and has("publications") { part([Publikationsverzeichnis], s("publications")) }
  if doctoral and named and has("biography") { part([Lebenslauf], s("biography")) }
  if doctoral and named {
    next()
    plain([Eidesstattliche Erklärung])
    if has("declaration") { s("declaration") } else {
      [Hiermit versichere ich an Eides statt, dass ich die Dissertation selbstständig und ohne Inanspruchnahme fremder Hilfe angefertigt habe. Ich habe dabei nur die angegebenen Quellen und Hilfsmittel verwendet und die aus diesen wörtlich oder inhaltlich entnommenen Stellen als solche kenntlich gemacht. Die Hilfe einer Promotionsberaterin/eines Promotionsberaters habe ich nicht in Anspruch genommen. Die Arbeit hat in gleicher oder ähnlicher Form noch keiner anderen Prüfungsbehörde vorgelegen. Ich erkläre mich damit einverstanden, dass die Arbeit mit Hilfe eines Plagiatserkennungsdienstes auf enthaltene Plagiate überprüft wird.]
    }
    v(18pt)
    grid(columns: (1fr, 1fr), column-gutter: 10mm, align: left + top,
      g("submission_date"), [],
      line(length: 100%, stroke: .5pt), line(length: 100%, stroke: .5pt),
      [Datum], [Unterschrift])
  }
  if not doctoral and (g("word_count") != "" or named and not has("ai-documentation") and g("ai_no_use", d: "no") == "yes") {
    next()
    if named and not has("ai-documentation") and g("ai_no_use", d: "no") == "yes" {
      v(20pt)
      plain([Erklärung zur Verwendung von künstlicher Intelligenz])
      [Ich erkläre, dass ich für das Schreiben der Arbeit und für die Literaturrecherche keine KI (künstliche Intelligenz) verwendet habe.]
      v(18pt)
      line(length: 60%, stroke: .5pt)
      [Name / Unterschrift]
      if has-name { linebreak(); names }
      v(16pt)
    }
    if g("word_count") != "" { [Gesamtwortzahl: #g("word_count")] }
  }
}
