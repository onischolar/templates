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
  set page(paper: "a4", margin: (left: 25mm, right: 40mm, top: 25mm, bottom: 25mm), numbering: none)
  set text(font: latin-serif, lang: "de", size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: lead, spacing: lead)
  if doctoral {
    set par(justify: false, leading: 4pt, spacing: 5pt)
    v(25mm)
    centered(meta.title, size: 18pt, weight: "bold")
    v(32mm)
    centered([Inauguraldissertation])
    centered([zur Erlangung des akademischen Grades eines Doktors der Wirtschaftswissenschaften])
    centered([durch die Wirtschaftswissenschaftliche Fakultät der Universität Münster])
    v(20mm)
    if named { centered([vorgelegt von]); centered(names) }
    v(1fr)
    if named {
      centered([Münster])
      if g("submission_date") != "" { centered(g("submission_date")) }
    }
    if named and (g("dean") != "" or g("advisor") != "" or g("second_advisor") != "" or g("defense_date") != "") {
      next()
      let rr = (([Dekan/in:],g("dean")),([Erstgutachter/in:],g("advisor")),([Zweitgutachter/in:],g("second_advisor")),([Tag der mündlichen Prüfung:],g("defense_date"))).filter(x => x.last() != "")
      v(1fr)
      grid(columns: (62mm,1fr), align: left + top, row-gutter: 7pt, column-gutter: 3mm, ..rr.flatten())
      v(1fr)
    }
  } else {
    set par(justify: false, leading: 4pt, spacing: 5pt)
    v(13mm)
    centered([Universität Münster])
    centered([Centrum für Interdisziplinäre Wirtschaftsforschung])
    centered([Lehrstuhl für Ökonomische Politikanalyse])
    if g("semester") != "" { centered(g("semester")) }
    v(23mm)
    centered(docname, size: 14pt)
    v(9mm)
    centered(meta.title, size: 16pt, weight: "bold")
    v(16mm)
    if named {
      if g("advisor") != "" { centered([Themensteller/in: #g("advisor")]) }
      if g("second_advisor") != "" { centered([Betreuer/in: #g("second_advisor")]) }
      v(10mm)
      centered([eingereicht von:])
      centered(names)
      if g("address") != "" { centered(g("address")) }
      if g("phone") != "" { centered([Telefon: #g("phone")]) }
      if g("email") != "" { centered([E-Mail: #g("email")]) }
      centered([Studiengang: #g("subject", d: "Volkswirtschaftslehre")])
      if g("study_semester") != "" { centered([Fachsemester: #g("study_semester")]) }
      if g("student_id") != "" { centered([Matrikelnummer: #g("student_id")]) }
      if g("issue_date") != "" { centered([Ausgabetermin: #g("issue_date")]) }
      if g("submission_date") != "" { centered([Abgabetermin: #g("submission_date")]) }
      if degree == "bachelor" and g("word_count") != "" { centered([Wörterzahl: #g("word_count")]) }
    }
  }
  next()
  set page(numbering: "I", number-align: center + bottom)
  set heading(numbering: "1.1", supplement: [Kapitel])
  show heading: set text(weight: "bold", size: 12pt)
  show heading: set block(sticky: true, above: lead, below: lead)
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 2): set text(size: 14pt)
  let plain(t, listed: true) = heading(level: 1, numbering: none, outlined: listed, t)
  let part(t, c, listed: true) = { next(); plain(t, listed: listed); c }
  context if query(heading.where(outlined: true)).len() > 0 {
    part([Inhaltsverzeichnis], outline(title: none, depth: 4), listed: false)
  }
  let listing(t, target) = context if query(target).len() > 0 { part(t, outline(title: none, target: target), listed: true) }
  listing([Abbildungsverzeichnis], figure.where(kind: image, outlined: true))
  listing([Tabellenverzeichnis], figure.where(kind: table, outlined: true))
  if has("symbols") { part([Abkürzungsverzeichnis], s("symbols"), listed: true) }
  if has("abstract") { part([Zusammenfassung], s("abstract")) }
  if has("abstract-en") { part([Abstract], s("abstract-en")) }
  if named and has("acknowledgements") { part([Danksagung], s("acknowledgements")) }
  next()
  set page(numbering: "1", number-align: center + bottom, footer-descent: 40%)
  counter(page).update(1)
  [#metadata("body-start") <muenster-body-start>]
  counter(heading).update(0)
  set figure(numbering: "1", gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [Abbildung])
  show figure.where(kind: table): set figure(supplement: [Tabelle])
  show figure.where(kind: table): set figure.caption(position: bottom)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set figure.caption(separator: [: ])
  show figure.caption: set text(size: 11pt)
  show figure.caption: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
  show figure.caption: c => block(width: 100%, sticky: c.position == top, align(center, c))
  show figure: set block(above: lead, below: lead)
  set math.equation(numbering: "(1)", supplement: [Gleichung])
  set table(align: left + top)
  show table.cell: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
  show table.cell: set text(size: 10pt)
  set footnote.entry(gap: 4pt, clearance: 12pt, separator: line(length: 33%, stroke: .4pt))
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 2pt, spacing: 3pt, first-line-indent: 0pt)
  {
    set par(spacing: lead + 9pt)
    show heading: set block(above: lead + 19pt, below: lead + 6pt, sticky: true)
    s("body")
  }
  next()
  set page(numbering: "I", number-align: center + bottom)
  context counter(page).update(locate(<muenster-body-start>).page())
  if has("bibliography") { part([Literaturverzeichnis], render-bib(s("bibliography"), size: 12pt, leading: lead, hanging-indent: 1.5em)) }
  if has("appendix") {
    set par(spacing: lead + 9pt)
    show heading: set block(above: lead + 19pt, below: lead + 6pt, sticky: true)
    next()
    counter(heading).update(0)
    set heading(numbering: (..ns) => [Anhang #ns.pos().map(str).join(".")], supplement: [Anhang])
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
  if not doctoral and named and (has("publications") or has("contribution") or has("biography")){block(width:100%,above:6pt,below:6pt,[Publikationsverzeichnis, Mitwirkung von Koautoren und Lebenslauf gehören zur Promotionsfassung. Wählen Sie die Dissertation, falls zutreffend.])}
  if named {
    next()
    set page(numbering: none)
    plain([Eidesstattliche Erklärung], listed: false)
    if has("declaration") { s("declaration") } else if doctoral {
      [Ich versichere an Eides statt, dass ich die eingereichte Dissertation „#meta.title“ selbständig verfasst habe. Die Mitwirkung von Koautoren habe ich durch eine Erklärung gemäß § 15 Abs. 5 Satz 3 dokumentiert. Anderer als der von mir angegebenen Quellen und Hilfsmittel habe ich mich nicht bedient. Alle wörtlich oder sinngemäß den Schriften anderer Autoren entnommenen Stellen habe ich kenntlich gemacht.]
    } else {
      [Hiermit versichere ich, dass ich die vorliegende Arbeit über „#meta.title“ selbstständig verfasst habe. Ich habe keine anderen Quellen und Hilfsmittel als die angegebenen benutzt. Diejenigen Stellen der Arbeit, die ich aus Veröffentlichungen – auch elektronischen Medien – dem Wortlaut oder Sinn nach entnommen habe, wurden von mir in jedem Fall unter Angabe der Quelle als Entlehnung kenntlich gemacht.]
    }
    v(20pt)
    grid(columns: (1fr, 1fr), column-gutter: 10mm, align: left + top, g("submission_date"), [],
      line(length: 100%, stroke: .5pt), line(length: 100%, stroke: .5pt), [Datum], [Unterschrift])
    if not doctoral {
      next()
      set page(margin: 25mm)
      set par(leading: 2pt, spacing: 4pt)
      plain([Einverständniserklärung], listed: false)
      centered([zur Prüfung meiner Arbeit mit einer Software zur Erkennung von Plagiaten])
      v(8pt)
      grid(columns: (35mm,1fr), align: left + top, row-gutter: 4pt,
        [Name, Vorname:], names, [Matrikelnummer:],g("student_id"), [Studiengang:],g("subject"), [Adresse:],g("address"), [Titel der Arbeit:],meta.title)
      v(8pt)
      text(weight: "bold")[Was ist ein Plagiat?]
      parbreak()
      [Als ein Plagiat wird eine Übernahme fremden Gedankengutes in die eigene Arbeit angesehen, bei der die Quelle, aus der die Übernahme erfolgt, nicht kenntlich gemacht wird. Es ist dabei unerheblich, ob z. B. fremde Texte wörtlich übernommen werden, nur Strukturen (z. B. argumentative Figuren oder Gliederungen) aus fremden Quellen entlehnt oder Texte aus einer Fremdsprache übersetzt werden.]
      parbreak()
      text(weight: "bold")[Softwarebasierte Überprüfung]
      parbreak()
      [Alle Bachelor- und Masterarbeiten werden vom Prüfungsamt mit Hilfe einer entsprechenden Software auf Plagiate geprüft. Die Arbeit wird zum Zweck der Plagiatsüberprüfung an einen Software-Dienstleister übermittelt und dort auf Übereinstimmung mit anderen Quellen geprüft. Zum Zweck eines zukünftigen Abgleichs mit anderen Arbeiten wird die Arbeit dauerhaft in einer Datenbank gespeichert. Ein Abruf der Arbeit ist ausschließlich durch die Wirtschaftswissenschaftliche Fakultät der Universität Münster möglich. Der Studierende erklärt sich damit einverstanden, dass allein zum beschriebenen Zweck der Plagiatsprüfung die Arbeit dauerhaft gespeichert und vervielfältigt werden darf. Das Ergebnis der elektronischen Plagiatsprüfung wird dem Erstgutachter mitgeteilt.]
      parbreak()
      text(weight: "bold")[Sanktionen]
      parbreak()
      [Liegt ein Plagiat vor, ist dies ein Täuschungsversuch i. S. der Prüfungsordnung, durch den die Prüfungsleistung als „nicht bestanden“ gewertet wird. Es erfolgt eine Mitteilung an das Prüfungsamt und die dortige Dokumentation. In schwerwiegenden Täuschungsfällen kann der Prüfling von der Prüfung insgesamt ausgeschlossen werden. Dies kann unter Umständen die Exmatrikulation bedeuten. Plagiate können auch nach Abschluss des Prüfungsverfahrens und Verleihung des Hochschulgrades zum Entzug des erworbenen Grades führen.]
      parbreak()
      [Hiermit erkläre ich, dass ich die obigen Ausführungen gelesen habe und mit dem Verfahren zur Aufdeckung und Sanktionierung von Plagiaten einverstanden bin.]
      v(18pt)
      line(length: 75mm, stroke: .5pt)
      [Datum und Unterschrift]
    } else {
      if has("publications") { part([Publikationsverzeichnis], s("publications"), listed: false) }
      if has("contribution") { part([Erklärung zur Mitwirkung von Koautoren], s("contribution"), listed: false) }
      if has("biography") or g("birth_details") != "" or g("nationality") != "" {
        next()
        plain([Lebenslauf], listed: false)
        if g("birth_details") != "" { [Geburtsdatum und -ort: #g("birth_details")] }
        if g("nationality") != "" { [Staatsangehörigkeit: #g("nationality")] }
        if has("biography") { s("biography") }
      }
    }
  }
}
