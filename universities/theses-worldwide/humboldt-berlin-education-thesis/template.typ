#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, d: "") = meta.at(k, default: d)
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [])
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name).filter(n => n != "").join(", ") } else { "" }
  let degree = g("degree", d: "master")
  let doctoral = degree == "doctor"
  let docname = if doctoral { [Dissertation] } else if degree == "bachelor" { [Bachelorarbeit] } else { [Masterarbeit] }
  let lead = 6pt
  let next() = pagebreak(weak: true)
  let centered(c, size: 12pt, weight: "regular") = block(width: 100%, align(center, text(size: size, weight: weight, c)))
  set document(title: meta.title, author: if named { meta.authors.map(a => a.name) } else { () })
  set page(paper: "a4", margin: (left: 25mm, right: 25mm, top: 25mm, bottom: 20mm), numbering: none)
  set text(font: latin-serif, lang: "de", size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: lead, spacing: lead)
  if doctoral {
    set par(justify: false, leading: 4pt, spacing: 5pt)
    v(12mm)
    centered(meta.title, size: 18pt, weight: "bold")
    v(23mm)
    centered([Dissertation], size: 15pt)
    centered([zur Erlangung des akademischen Grades])
    let dr = g("doctor_degree", d: "dr")
    centered(if dr == "phd" { [Doctor of Philosophy (Ph.D.)] } else if dr == "eu" { [Dr. phil. (Doctor Europaeus)] } else { [doctor philosophiae (Dr. phil.)] })
    if g("subject") != "" { centered([im Fach #g("subject")]) }
    v(12pt)
    if named and g("submission_date") != "" { centered([eingereicht am #g("submission_date")]) }
    centered([an der Kultur-, Sozial- und Bildungswissenschaftlichen Fakultät der Humboldt-Universität zu Berlin])
    v(12pt)
    if names not in (none, "") { centered([von #names]) }
    if named and g("birth_details") != "" { centered([geboren am #g("birth_details")]) }
    v(1fr)
    if named {
      grid(columns: (1fr, 1fr), align: left + top, row-gutter: 4pt, column-gutter: 12mm,
        g("president"), g("dean"),
        [Präsidentin/Präsident der Humboldt-Universität zu Berlin],
        [Dekanin/Dekan der Kultur-, Sozial- und Bildungswissenschaftlichen Fakultät])
      let reviewers = (g("advisor"), g("second_advisor"), g("third_advisor")).filter(x => x != "")
      if reviewers.len() > 0 {
        v(12pt)
        [Gutachterin/Gutachter:]
        for (i, reviewer) in reviewers.enumerate() { block([#(i + 1). #reviewer]) }
      }
    }
  } else {
    set par(justify: false, leading: 4pt, spacing: 5pt)
    centered([Humboldt-Universität zu Berlin], size: 16pt, weight: "bold")
    centered([Kultur-, Sozial- und Bildungswissenschaftliche Fakultät])
    centered([Institut für Erziehungswissenschaften])
    centered([Arbeitsbereich Hochschulforschung])
    v(1fr)
    centered(docname, size: 16pt)
    v(12pt)
    centered(meta.title, size: 18pt, weight: "bold")
    v(1fr)
    let rows = if named {(
      if names not in (none, "") { ([Name:], names) },
      if g("student_id") != "" { ([Matrikelnummer:], g("student_id")) },
      if g("email") != "" { ([E-Mail:], g("email")) },
      if g("subject") != "" { ([Studienfach:], g("subject")) },
      if g("advisor") != "" { ([Erstprüfer/in:], g("advisor")) },
      if g("second_advisor") != "" { ([Zweitprüfer/in:], g("second_advisor")) },
      if g("submission_date") != "" { ([Abgabedatum:], g("submission_date")) },
    ).filter(x => x != none) } else { () }
    if rows.len() > 0 {
      grid(columns: (39mm, 1fr), column-gutter: 6mm, row-gutter: 7pt, align: left + top, ..rows.flatten())
    }
  }
  next()
  set heading(numbering: "1.1", supplement: [Kapitel])
  show heading: set text(weight: "bold", size: 12pt)
  show heading: set block(sticky: true, above: lead, below: lead)
  show heading.where(level: 1): set text(size: 16pt)
  show heading.where(level: 2): set text(size: 14pt)
  let plain(t, listed: true) = heading(level: 1, numbering: none, outlined: listed, t)
  let part(t, c, listed: true) = { next(); plain(t, listed: listed); c }
  if not doctoral and has("abstract") { part([Zusammenfassung], s("abstract"), listed: false) }
  if not doctoral and has("abstract-en") { part([Abstract], s("abstract-en"), listed: false) }
  if named and has("acknowledgements") { part([Danksagung], s("acknowledgements"), listed: false) }
  context if query(heading.where(outlined: true, numbering: "1.1")).len() > 0 {
    part([Inhaltsverzeichnis], outline(title: none, depth: 4), listed: false)
  }
  let listing(t, target) = context if query(target).len() > 0 { part(t, outline(title: none, target: target), listed: false) }
  listing([Abbildungsverzeichnis], figure.where(kind: image, outlined: true))
  listing([Tabellenverzeichnis], figure.where(kind: table, outlined: true))
  if has("symbols") { part([Abkürzungsverzeichnis], s("symbols"), listed: false) }
  next()
  set page(numbering: "1", number-align: right + bottom, footer-descent: 40%)
  counter(page).update(1)
  counter(heading).update(0)
  set figure(numbering: "1", gap: 6pt)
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
  show footnote.entry: set par(leading: 2pt, spacing: 3pt, first-line-indent: 0pt)
  {
    set par(spacing: lead + 6pt)
    show heading: set block(above: lead + 8pt, below: lead, sticky: true)
    s("body")
  }
  if has("bibliography") { part([Literaturverzeichnis], render-bib(s("bibliography"), size: 12pt, leading: lead, hanging-indent: 1.5em)) }
  if has("appendix") {
    set par(spacing: lead + 6pt)
    show heading: set block(above: lead + 8pt, below: lead, sticky: true)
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
  if has("ai-documentation") { part([Dokumentation verwendeter KI-Hilfsmittel], s("ai-documentation")) }
  if not doctoral and named and (has("publications") or has("contribution") or has("biography")){block(width:100%,above:6pt,below:6pt,[Publikationsverzeichnis, Eigenanteilserklärung und wissenschaftlicher Bildungsgang gehören zur Promotionsfassung. Wählen Sie die Dissertation, wenn diese zutrifft.])}
  if doctoral {
    if has("abstract") { part([Zusammenfassung], s("abstract")) }
    if has("abstract-en") { part([Abstract], s("abstract-en")) }
    if named and has("publications") { part([Publikationsverzeichnis], s("publications")) }
    if named and has("contribution") { part([Erklärung über den Eigenanteil], s("contribution")) }
    if named and has("biography") { part([Wissenschaftlicher Bildungsgang], s("biography")) }
  }
  if named {
    next()
    plain([Eigenständigkeitserklärung])
    if has("declaration") { s("declaration") } else if doctoral {
      [Hiermit versichere ich, dass ich alle in der Dissertation benutzten Hilfsmittel und Hilfen angegeben und die Dissertation auf dieser Grundlage selbstständig verfasst habe.]
    } else {
      [Humboldt-Universität zu Berlin]
      linebreak()
      [Kultur-, Sozial- und Bildungswissenschaftliche Fakultät]
      v(8pt)
      grid(columns: (2fr, 1fr), column-gutter: 6mm, align: left + top,
        [Name: #names], [Matrikelnummer: #g("student_id")])
      [Eigenständigkeitserklärung zur #docname]
      [mit dem Titel #meta.title]
      [Ich erkläre ausdrücklich, dass es sich bei der von mir eingereichten schriftlichen Arbeit um eine von mir erstmalig, selbstständig und ohne fremde Hilfe verfasste Arbeit handelt.]
      [Ich erkläre ausdrücklich, dass ich sämtliche in der oben genannten Arbeit verwendeten fremden Quellen, auch aus dem Internet (einschließlich Tabellen, Grafiken u. Ä.) sowie KI-generierte Hilfsmittel als solche kenntlich gemacht habe. Insbesondere bestätige ich, dass ich ausnahmslos sowohl bei wörtlich übernommenen Aussagen bzw. unverändert übernommenen Tabellen, Grafiken u. Ä. (Zitaten) als auch bei in eigenen Worten wiedergegebenen Aussagen bzw. von mir abgewandelten Tabellen, Grafiken u. Ä. anderer Autorinnen und Autoren (Paraphrasen) die Quelle angegeben habe.]
      [Mir ist bewusst, dass Verstöße gegen die Grundsätze der Selbstständigkeit als Täuschung betrachtet und entsprechend der fachspezifischen Prüfungsordnung und/oder der Allgemeinen Satzung für Studien- und Prüfungsangelegenheiten der HU (ASSP) bzw. der Fächerübergreifenden Satzung zur Regelung von Zulassung, Studium und Prüfung der Humboldt-Universität (ZSP-HU) geahndet werden.]
    }
    v(20pt)
    grid(columns: (1fr, 1fr), column-gutter: 10mm, align: left + top, g("submission_date"), [],
      line(length: 100%, stroke: .5pt), line(length: 100%, stroke: .5pt), [Datum], [Unterschrift])
    if not doctoral {
      v(16pt)
      plain([Einverständniserklärung], listed: false)
      [Ich bin damit einverstanden, dass bei Empfehlung durch den Betreuer/die Betreuerin meiner Abschlussarbeit diese in die entsprechende Zweigbibliothek der Kultur-, Sozial- und Bildungswissenschaftlichen Fakultät der HU aufgenommen wird und als Publikation der Bibliothek zur Verfügung gestellt wird.]
      let agree = g("publication_consent", d: "unset")
      let square(checked) = box(width: 9pt, height: 9pt, baseline: 1pt, stroke: .6pt, if checked { align(center + horizon, text(size: 8pt)[×]) })
      [#square(agree == "yes") ich bin einverstanden]
      linebreak()
      [#square(agree == "no") ich bin nicht einverstanden]
      v(18pt)
      grid(columns: (1fr, 1fr), column-gutter: 10mm, align: left + top, [], [],
        line(length: 100%, stroke: .5pt), line(length: 100%, stroke: .5pt), [Berlin, Datum], [Unterschrift])
    }
  }
}
