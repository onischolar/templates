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
  set par(justify: true, leading: lead, spacing: lead + 6pt)
  if doctoral {
    set par(justify: false, leading: 4pt, spacing: 5pt)
    v(10mm)
    centered(meta.title)
    v(28mm)
    centered([Inaugural-Dissertation])
    v(5pt)
    centered([zur])
    v(5pt)
    centered([Erlangung des Grades eines Doktors der Philosophie])
    v(5pt)
    centered([in der])
    v(5pt)
    centered([Fakultät für Philologie])
    v(5pt)
    centered([der])
    v(5pt)
    centered([RUHR-UNIVERSITÄT BOCHUM])
    v(31mm)
    centered([vorgelegt])
    v(5pt)
    centered([von])
    if named { v(12pt); centered(names) }
    if named and g("publication_stage") == "approved" {
      next()
      v(1fr)
      [Gedruckt mit der Genehmigung der Fakultät für Philologie der Ruhr-Universität Bochum]
      v(15pt)
      grid(columns: (62mm,1fr), align: left + top, row-gutter: 8pt, column-gutter: 4mm,
        [Referent:],g("advisor"), [Korreferent:],g("second_advisor"),[Tag der mündlichen Prüfung:],g("defense_date"))
    }
  } else {
    let cover() = {
      set par(justify: false, leading: 4pt, spacing: 5pt)
      v(7mm)
      centered(meta.title, size: 18pt, weight: "bold")
      v(26mm)
      centered([Schriftliche Hausarbeit])
      centered(if degree == "bachelor" { [für die Bachelorprüfung der Fakultät für Philologie] } else { [für die Masterprüfung der Fakultät für Philologie] })
      centered([an der Ruhr-Universität Bochum])
      let regulation = g("exam_regulation", d: if degree == "bachelor" {
        "Gemeinsame Prüfungsordnung für das Bachelor/Master-Studium im Rahmen des 2-Fach-Modells an der RUB vom 03. November 2016"
      } else {
        "Gemeinsame Prüfungsordnung für den 1-Fach-Master-Studiengang vom 21.10.2016, in der Fassung vom 17.11.2025"
      })
      if regulation != "" { centered([(#regulation)]) }
      v(21mm)
      centered([vorgelegt von])
      v(11mm)
      if named { centered(names) }
      v(22mm)
      if named and g("submission_date") != "" { centered(g("submission_date")) }
      v(15mm)
      if named and g("advisor") != "" { centered(g("advisor")) }
      if named and g("second_advisor") != "" { centered(g("second_advisor")) }
      v(8mm)
    }
    if degree == "bachelor" {
      block(width: 100%, stroke: .5pt, inset: 9mm, cover())
    } else {
      cover()
    }
  }
  next()
  set page(numbering: "1", number-align: top + right, header-ascent: 45%)
  let hn(..ns) = if ns.pos().len() == 1 { numbering("1.", ..ns.pos()) } else { numbering("1.1", ..ns.pos()) }
  set heading(numbering: hn, supplement: [Kapitel])
  show heading: set text(weight: "bold", size: 12pt)
  show heading: set block(sticky: true, above: 12pt, below: 6pt)
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 2): set text(size: 14pt, weight: "regular")
  let plain(t, listed: true) = heading(level: 1, numbering: none, outlined: listed, t)
  let part(t, c, listed: true) = { next(); plain(t, listed: listed); c }
  if has("abstract") { part([Zusammenfassung], s("abstract"), listed: false) }
  if has("abstract-en") { part([Abstract], s("abstract-en"), listed: false) }
  if named and has("acknowledgements") { part([Danksagung], s("acknowledgements"), listed: false) }
  context if query(heading.where(outlined: true)).len() > 0 {
    part([Inhaltsverzeichnis], outline(title: none, depth: 4), listed: false)
  }
  let listing(t, target) = context if query(target).len() > 0 { part(t, outline(title: none, target: target), listed: false) }
  listing([Abbildungsverzeichnis], figure.where(kind: image, outlined: true))
  listing([Tabellenverzeichnis], figure.where(kind: table, outlined: true))
  if has("symbols") { part([Abkürzungsverzeichnis], s("symbols"), listed: false) }
  next()
  counter(heading).update(0)
  set figure(numbering: "1", gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [Abbildung])
  show figure.where(kind: table): set figure(supplement: [Tabelle])
  show figure.where(kind: table): set figure.caption(position: bottom)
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
  if has("bibliography") { part([Literaturverzeichnis], render-bib(s("bibliography"), size: 12pt, leading: 2pt, hanging-indent: 1.5em)) }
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
  if has("ai-documentation") { part([Dokumentation der Nutzung von Tools generativer Künstlicher Intelligenz in einer Abschlussarbeit], s("ai-documentation")) }
  if named and has("ai-agreement") { part([Vereinbarung zur Nutzung von Tools generativer Künstlicher Intelligenz], s("ai-agreement")) }
  if named {
    if not doctoral and ("publications","contribution","image-declaration","no-commercial","biography").any(has) {block(width:100%,above:6pt,below:6pt,[Diese ausgefüllten Bestandteile gehören zur Dissertation. Wählen Sie die Promotionsarbeit, wenn diese Angaben Bestandteil Ihrer Arbeit sind.])}
    if doctoral and has("publications") { part([Publikationsverzeichnis], s("publications")) }
    if doctoral and has("contribution") { part([Erklärung über den Eigenanteil], s("contribution")) }
    next()
    plain(if doctoral { [Eidesstattliche Versicherung] } else { [Erklärung über Eigenständigkeit] })
    if has("declaration") { s("declaration") } else if doctoral {
      [Ich versichere an Eides statt, dass ich die eingereichte Dissertation selbstständig und ohne unzulässige fremde Hilfe verfasst, andere als die in ihr angegebene Literatur und angegebene weitere Hilfsmittel (z. B. Auswertungsprogramme, textgenerierende Systeme, KI-Anwendungen o. Ä.) nicht benutzt und dass ich alle ganz oder annähernd übernommenen Textstellen sowie verwendete Grafiken und Tabellen kenntlich gemacht habe. Außerdem versichere ich, dass die vorgelegte elektronische mit der schriftlichen Version der Dissertation übereinstimmt und die Abhandlung in dieser oder ähnlicher Form noch nicht anderweitig als Promotionsleistung vorgelegt und bewertet wurde.]
    } else {
      [Hiermit versichere ich, dass ich die Arbeit selbständig angefertigt und außer den im Quellen- und Literaturverzeichnis sowie in den Anmerkungen genannten Hilfsmitteln keine weiteren benutzt habe. Alle Stellen der Arbeit, die anderen Werken dem Wortlaut oder dem Sinn nach entnommen sind, habe ich unter Angabe der Quellen als Entlehnung kenntlich gemacht.]
      parbreak()
      [Falls ich Tools generativer Künstlicher Intelligenz in meiner Arbeit genutzt habe, wurden die Art und der Umfang der Nutzung mit den Prüfenden vorab verbindlich vereinbart und alle Arbeitsschritte, bei denen generative Künstliche Intelligenz genutzt wurde, im Anhang der Arbeit dokumentiert.]
    }
    v(20pt)
    grid(columns: (40mm,1fr), align: left + top, row-gutter: 14pt,
      [Ort und Datum:], [#g("signature_place") #g("submission_date")], [Name, Vorname:], names,
      [Unterschrift:], line(length: 100%, stroke: .5pt))
    if not doctoral and g("print_copy") == "yes" {
      next()
      plain([Übereinstimmungserklärung], listed: false)
      [Hiermit erkläre ich, #names, dass die beiliegende Druckversion meiner #docname in Inhalt und Form der in Submit-Exam am #g("submission_date") als PDF eingereichten Arbeit identisch ist.]
      v(25pt)
      grid(columns: (1fr,1fr), column-gutter: 12mm, align: left + top, g("submission_date"), [],
        line(length: 100%), line(length: 100%), [Datum], [Unterschrift])
    }
    if doctoral and has("image-declaration") { part([Erklärung zu digitalen Abbildungen], s("image-declaration")) }
    if doctoral and has("no-commercial") { part([Versicherung zur kommerziellen Vermittlung oder Beratung], s("no-commercial")) }
    if doctoral and has("biography") { part([Lebenslauf], s("biography")) }
  }
}
