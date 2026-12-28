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
  set page(paper: "a4", margin: (left: 30mm, right: 25mm, top: 25mm, bottom: 25mm), numbering: none)
  set text(font: latin-serif, lang: "de", size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: lead, spacing: lead + 6pt)
  if doctoral {
    set text(font: latin-sans, size: 12pt)
    set par(leading: 4pt, spacing: 4pt, justify: false)
    let approved = g("publication_stage") == "approved"
    v(11mm)
    centered(meta.title, size: 16pt)
    v(24mm)
    if named {
      centered([vorgelegt von])
      v(5pt)
      centered(names + if g("previous_degree") != "" { ", " + g("previous_degree") } else { "" })
      if g("orcid") != "" { centered([ORCID: #g("orcid")]) }
    }
    v(20mm)
    centered([an der Fakultät IV – Elektrotechnik und Informatik])
    centered([der Technischen Universität Berlin])
    centered([zur Erlangung des akademischen Grades])
    v(4pt)
    let dr = g("doctor_degree", d: "ing")
    centered(if dr == "nat" { [Doktor*in der Naturwissenschaften] } else { [Doktor*in der Ingenieurwissenschaften] })
    centered(if dr == "nat" { "- Dr. rer. nat. -" } else { "- Dr.-Ing. -" })
    v(6pt)
    centered(if approved { [genehmigte Dissertation] } else { [Dissertation] })
    v(24mm)
    if named {
      if approved or g("chair") != "" or g("advisor") != "" {
        [Promotionsausschuss:]
        v(4pt)
        let rr = (([Vorsitz:], g("chair")), ([Gutachter/in:], g("advisor")), ([Gutachter/in:], g("second_advisor")), ([Gutachter/in:], g("third_advisor"))).filter(x => x.last() != "")
        if rr.len() > 0 { grid(columns: (32mm, 1fr), align: left + top, row-gutter: 3pt, ..rr.flatten()) }
      }
      if approved and g("defense_date") != "" {
        v(5pt)
        [Tag der wissenschaftlichen Aussprache: #g("defense_date")]
      }
      v(12pt)
      centered([Berlin #g("submission_year")])
    }
  } else {
    set par(justify: false, leading: 4pt, spacing: 5pt)
    centered([Technische Universität Berlin], size: 16pt, weight: "bold")
    centered([Fakultät IV – Elektrotechnik und Informatik])
    centered([Fachgebiet #g("research_group", d: "Skalierbare Softwaresysteme")])
    v(1fr)
    centered(meta.title, size: 20pt, weight: "bold")
    v(10pt)
    centered(docname, size: 15pt)
    v(3pt)
    centered([im Studiengang #g("subject", d: "Informatik")])
    v(1fr)
    if named {
      let rows = (([Name:], names), ([Matrikelnummer:], g("student_id")), ([E-Mail:],g("email")), ([Erstprüfer/in:],g("advisor")), ([Zweitprüfer/in:],g("second_advisor")), ([Abgabedatum:],g("submission_date"))).filter(x => x.last() != "")
      if rows.len() > 0 { grid(columns: (39mm,1fr), align: left + top, row-gutter: 6pt, column-gutter: 4mm, ..rows.flatten()) }
    }
  }
  next()
  if named and not doctoral {
    set text(size: 12pt)
    block(text(weight: "bold", size: 15pt)[Eigenständigkeitserklärung])
    v(10pt)
    if has("declaration") { s("declaration") } else {
      [Hiermit versichere ich, dass ich die vorliegende Arbeit eigenständig ohne Hilfe Dritter und ausschließlich unter Verwendung der aufgeführten Quellen und Hilfsmittel angefertigt habe. Alle Stellen die den benutzten Quellen und Hilfsmitteln unverändert oder sinngemäß entnommen sind, habe ich als solche kenntlich gemacht.]
      parbreak()
      [Sofern generative KI-Tools verwendet wurden, habe ich Produktnamen, Hersteller, die jeweils verwendete Softwareversion und die jeweiligen Einsatzzwecke (z. B. sprachliche Überprüfung und Verbesserung der Texte, systematische Recherche) benannt. Ich verantworte die Auswahl, die Übernahme und sämtliche Ergebnisse des von mir verwendeten KI-generierten Outputs vollumfänglich selbst.]
      parbreak()
      [Die Satzung zur Sicherung guter wissenschaftlicher Praxis an der TU Berlin vom 8. März 2017 habe ich zur Kenntnis genommen.]
      parbreak()
      [Ich erkläre weiterhin, dass ich die Arbeit in gleicher oder ähnlicher Form noch keiner anderen Prüfungsbehörde vorgelegt habe.]
    }
    v(15pt)
    [Berlin, den #g("submission_date")]
    v(15pt)
    line(length: 70mm)
    [Unterschrift]
    if names != "" { block(names) }
    next()
  }
  set heading(numbering: "1.1", supplement: [Kapitel])
  show heading: set text(weight: "bold", size: 12pt)
  show heading: set block(sticky: true, above: lead + 8pt, below: lead)
  show heading.where(level: 1): set text(size: 16pt)
  show heading.where(level: 2): set text(size: 14pt)
  let plain(t, listed: true) = heading(level: 1, numbering: none, outlined: listed, t)
  let part(t, c, listed: true) = { next(); plain(t, listed: listed); c }
  if has("abstract") { part([Zusammenfassung], s("abstract"), listed: false) }
  if has("abstract-en") { part([Abstract], s("abstract-en"), listed: false) }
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
  s("body")
  if has("bibliography") { part([Literaturverzeichnis], render-bib(s("bibliography"), size: 12pt, leading: lead, hanging-indent: 1.5em)) }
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
  if has("ai-documentation") { part([Dokumentation verwendeter KI-Hilfsmittel], s("ai-documentation")) }
  if not doctoral and named and (has("publications") or has("contribution") or has("biography") or has("prior-attempt")){block(width:100%,above:6pt,below:6pt,[Publikationsverzeichnis, Eigenanteil, Lebenslauf und Erklärung zu früheren Promotionsverfahren gehören zur Promotionsfassung. Wählen Sie die Dissertation, falls zutreffend.])}
  if doctoral and named {
    if has("publications") { part([Publikationsverzeichnis], s("publications")) }
    if has("contribution") { part([Darstellung des Eigenanteils], s("contribution")) }
    if has("biography") { part([Tabellarischer Lebenslauf], s("biography")) }
    if has("prior-attempt") { part([Erklärung über frühere Promotionsverfahren],s("prior-attempt")) }
    if g("publication_stage") != "approved" or has("declaration") {
      next()
      plain([Eidesstattliche Versicherung])
      if has("declaration") { s("declaration") } else {
        [Ich versichere an Eides statt, dass ich die Dissertation selbständig verfasst, die benutzten Hilfsmittel und Quellen aufgeführt habe und dass bei Beiträgen in Co-Autor*innenschaft die Darstellung meines Eigenanteils zutreffend ist.]
      }
      v(15pt)
      grid(columns: (1fr,1fr), align: left + top, column-gutter: 10mm, g("submission_date"), [],
        line(length: 100%), line(length: 100%), [Datum], [Unterschrift])
    }
  }
}
