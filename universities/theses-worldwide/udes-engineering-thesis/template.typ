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
  let lead = 1.8pt
  let next() = pagebreak(weak: true)
  let centered(c, size: 12pt, weight: "regular") = block(width: 100%, align(center, text(size: size, weight: weight, c)))
  set document(title: meta.title, author: if named { meta.authors.map(a => a.name) } else { () })
  set page(paper: "a4", margin: (left: 35mm, right: 25mm, top: 15mm, bottom: 20mm), numbering: none)
  set text(font: if doctoral { latin-serif } else { ("Arial",)+latin-sans }, lang: "de", size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: lead, spacing: 9pt)
  if doctoral {
    set par(justify: false, leading: 4pt, spacing: 5pt)
    let approved = g("publication_stage") == "approved"
    v(12mm)
    centered(meta.title, size: 18pt, weight: "bold")
    v(22mm)
    centered([Von der Fakultät für Ingenieurwissenschaften,])
    centered([Abteilung #g("department", d: "Elektrotechnik und Informationstechnik")])
    centered([der Universität Duisburg-Essen])
    v(10pt)
    centered([zur Erlangung des akademischen Grades])
    v(10pt)
    let dr = g("doctor_degree", d: "ing")
    centered(if dr == "nat" { [Doktor der Naturwissenschaften (Dr. rer. nat.)] } else if dr == "pol" { [Doktor der Wirtschafts- und Sozialwissenschaften (Dr. rer. pol.)] } else if dr == "phil" { [Doktor der Philosophie (Dr. phil.)] } else if dr == "paed" { [Doktor der Pädagogik (Dr. paed.)] } else { [Doktor der Ingenieurwissenschaften (Dr.-Ing.)] })
    v(14pt)
    centered(if approved { [genehmigte Dissertation] } else { [Dissertation] })
    v(23mm)
    if named {
      centered([von])
      centered(names)
      if g("birthplace") != "" { centered([aus]); centered(g("birthplace")) }
    }
    v(1fr)
    if named {
      if g("advisor") != "" { centered([Gutachter/in: #g("advisor")]) }
      if g("second_advisor") != "" { centered([Gutachter/in: #g("second_advisor")]) }
      v(10pt)
      if approved and g("defense_date") != "" { centered([Tag der mündlichen Prüfung: #g("defense_date")]) }
    }
  } else {
    set par(justify: false, leading: 4pt, spacing: 5pt)
    v(24mm)
    centered([Thema: #meta.title], size: 18pt)
    v(17mm)
    centered(docname, size: 15pt, weight: "bold")
    v(12mm)
    centered([vorgelegt von])
    if named {
      centered(names)
      if g("student_id") != "" { centered([Matrikelnummer: #g("student_id")]) }
    }
    v(25mm)
    centered([Universität Duisburg-Essen])
    centered([Fakultät für Ingenieurwissenschaften])
    centered([Abteilung Elektro- und Informationstechnik])
    centered([Fachgebiet Systeme der Medizintechnik])
    v(10mm)
    if named {
      if g("advisor") != "" { centered([Erstprüfer/in: #g("advisor")]) }
      if g("second_advisor") != "" { centered([Zweitprüfer/in: #g("second_advisor")]) }
      if g("supervisor") != "" { centered([Betreuer/in: #g("supervisor")]) }
      v(10pt)
      if g("submission_date") != "" { centered([vorgelegt am]); centered(g("submission_date")) }
    }
  }
  next()
  set page(numbering: "I", number-align: right + bottom)
  set heading(numbering: "1.1", supplement: [Kapitel])
  show heading: set text(weight: "bold", size: 12pt)
  show heading: set block(sticky: true, above: 14pt, below: 12pt)
  show heading.where(level: 1): set text(size: 18pt)
  show heading.where(level: 1): set block(above: 18pt, below: 14pt)
  show heading.where(level: 2): set text(size: 16pt)
  show heading.where(level: 2): set block(above: 16pt, below: 12pt)
  show heading.where(level: 3): set text(size: 14pt)
  show heading.where(level: 4): set heading(numbering: none, outlined: false)
  show heading.where(level: 4): set block(above: 12pt, below: lead)
  let plain(t, listed: true) = heading(level: 1, numbering: none, outlined: listed, t)
  let part(t, c, listed: true) = { next(); plain(t, listed: listed); c }
  if not doctoral and named and has("assignment") { part([Aufgabenstellung],s("assignment")) }
  if has("abstract") { part([Zusammenfassung], s("abstract")) }
  if has("abstract-en") { part([Abstract], s("abstract-en")) }
  if not doctoral and named {
    next()
    plain([Versicherung an Eides Statt])
    if has("declaration") { s("declaration") } else {
      [Ich versichere an Eides Statt durch meine Unterschrift, dass ich die vorstehende Arbeit selbstständig und ohne fremde Hilfe angefertigt und alle Stellen, die ich wörtlich oder annähernd wörtlich aus Veröffentlichungen entnommen habe, als solche kenntlich gemacht habe, mich auch keiner anderen als der angegebenen Literatur oder sonstiger Hilfsmittel bedient habe.]
      parbreak()
      [Ich versichere an Eides Statt, dass ich die vorgenannten Angaben nach bestem Wissen und Gewissen gemacht habe und dass die Angaben der Wahrheit entsprechen und ich nichts verschwiegen habe.]
      parbreak()
      [Die Strafbarkeit einer falschen eidesstattlichen Versicherung ist mir bekannt, namentlich die Strafandrohung gemäß § 156 StGB bis zu drei Jahren Freiheitsstrafe oder Geldstrafe bei vorsätzlicher Begehung der Tat bzw. gemäß § 161 StGB bis zu einem Jahr Freiheitsstrafe oder Geldstrafe bei fahrlässiger Begehung.]
    }
    v(15pt)
    grid(columns: (1fr,1fr), align: left + top, column-gutter: 10mm, g("submission_date"), [],
      line(length: 100%),line(length: 100%),[Datum],[Unterschrift])
  }
  if named and has("acknowledgements") { part([Danksagung], s("acknowledgements")) }
  context if query(heading.where(outlined: true)).len() > 0 {
    part([Inhaltsverzeichnis], outline(title: none, depth: 3), listed: false)
  }
  let listing(t, target) = context if query(target).len() > 0 { part(t, outline(title: none, target: target), listed: true) }
  listing([Abbildungsverzeichnis], figure.where(kind: image, outlined: true))
  listing([Tabellenverzeichnis], figure.where(kind: table, outlined: true))
  if has("symbols") { part([Abkürzungsverzeichnis], s("symbols"), listed: true)
  if has("formula-symbols") { part([Formelverzeichnis],s("formula-symbols")) } }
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
  if not doctoral {
    if has("ai-documentation") { part([Erklärung zur Verwendung von KI-Tools], s("ai-documentation")) }
    else if g("ai_use") == "none" { part([Erklärung zur Verwendung von KI-Tools], [Bei der Anfertigung der vorliegenden Arbeit wurden keine KI-Tools verwendet.]) }
  }
  if not doctoral and named and (has("publications") or has("contribution") or has("biography")){block(width:100%,above:6pt,below:6pt,[Publikationsverzeichnis, Eigenanteilserklärung und Lebenslauf gehören zur Promotionsfassung. Wählen Sie die Dissertation, falls zutreffend.])}
  if doctoral and named {
    if has("ai-documentation") { part([Dokumentation verwendeter KI-Hilfsmittel],s("ai-documentation")) }
    if has("publications") { part([Publikationsverzeichnis], s("publications")) }
    if has("contribution") { part([Erklärung zum Eigenanteil], s("contribution")) }
    if has("biography") { part([Lebenslauf], s("biography")) }
    next()
    plain([Erklärung zur selbstständigen Verfassung])
    if has("declaration") { s("declaration") } else {
      [Hiermit erkläre ich, dass ich die eingereichte Dissertation selbstständig verfasst habe und alle benutzten Quellen und Hilfsmittel angegeben sind.]
    }
    v(15pt)
    grid(columns: (1fr,1fr), align: left + top, column-gutter: 10mm, g("submission_date"), [],
      line(length: 100%),line(length: 100%),[Datum],[Unterschrift])
  }
}
