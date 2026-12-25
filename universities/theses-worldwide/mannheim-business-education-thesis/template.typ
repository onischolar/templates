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
  let doctor = degree == "doctor-pol"
  let published = doctor and g("publication_stage", default: "submitted") == "approved"
  let typ = if degree == "bachelor" {[Bachelorarbeit]} else if doctor {[Inauguraldissertation]} else {[Masterarbeit]}
  let next() = pagebreak(weak: true)
  let c(t) = block(width: 100%, align(center, t))
  let h0(t, listed: true) = heading(level: 1, numbering: none, outlined: listed, t)
  set document(title: meta.title, author: if named {meta.authors.map(a => a.name)} else {()})
  set page(paper: if published {"a5"} else {"a4"}, margin: if published {(left: 20mm, right: 18mm, top: 20mm, bottom: 18mm)} else {(left: 25mm, right: 25mm, top: 25mm, bottom: 20mm)}, numbering: none)
  let sz = if published {10pt} else {11pt}
  let lead = sz * .5
  set text(font: ("Arial",) + latin-sans, lang: "de", region: "DE", size: sz, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: lead, spacing: 4pt, first-line-indent: (amount: 10mm, all: true))
  {
    set par(justify: false, first-line-indent: 0pt, leading: 4pt, spacing: 5pt)
    set text(size: if published {10pt} else {11pt})
    if doctor {
      v(if published {12mm} else {20mm})
      c(text(size: if published {16pt} else {20pt}, weight: "bold", meta.title))
      v(if published {13mm} else {25mm})
      c(typ)
      c([zur Erlangung des akademischen Grades #if g("doctor_gender") == "female" {[einer Doktorin]} else {[eines Doktors]} der Wirtschaftswissenschaften])
      c([der Universität Mannheim])
      v(if published {10mm} else {20mm})
      if named and author not in ("", none, []) {
        c([vorgelegt von])
        c([#author#if g("author_degree") != "" {[, #g("author_degree")]}])
      }
      if g("submission_date") != "" {v(8mm);c([Mannheim]);c(g("submission_date"))}
    } else {
      c([Universität Mannheim])
      c(g("institute", default: "Lehrstuhl für Wirtschaftspädagogik – Lernen im Arbeitsprozess"))
      c([#typ#if g("semester") != "" {text(" / " + g("semester"))}])
      if named and g("advisor") != "" {c(g("advisor"))}
      line(length: 100%, stroke: .4pt)
      v(15mm)
      c(text(size: 17pt, weight: "bold", meta.title))
      v(1fr)
      if named {
        let r = ()
        if author not in ("", none, []) {r += ([Vorname und Name:],author)}
        if g("student_id") != "" {r += ([Matrikelnummer:],g("student_id"))}
        if g("program") != "" {r += ([Studiengang:],g("program"))}
        if g("supervisor") != "" {r += ([Betreuung:],g("supervisor"))}
        if g("email") != "" {r += ([Email-Adresse:],g("email"))}
        if g("submission_date") != "" {r += ([Abgabedatum:],g("submission_date"))}
        if r.len() > 0 {grid(columns: (auto, 1fr), align: left + top, column-gutter: 5mm, row-gutter: 5pt, ..r)}
      }
      v(10mm)
    }
  }
  next()
  if doctor and named {
    v(1fr)
    let r = ()
    if g("dean") != "" {r += ([Dekan:],g("dean"))}
    if g("advisor") != "" {r += ([Referent:],g("advisor"))}
    if g("second_advisor") != "" {r += ([Korreferent:],g("second_advisor"))}
    if g("third_advisor") != "" {r += ([Weitere Korreferenten:],g("third_advisor"))}
    if g("defense_date") != "" {r += ([Tag der mündlichen Prüfung:],g("defense_date"))}
    if r.len() > 0 {grid(columns: (auto, 1fr), align: left + top, column-gutter: 5mm, row-gutter: 5pt, ..r)}
    next()
  }
  set heading(numbering: "1.1", supplement: [Abschnitt])
  show heading: set text(font: ("Arial",) + latin-sans, size: sz, weight: "bold")
  show heading: set block(sticky: true, above: 12pt, below: 9pt)
  show heading: set par(first-line-indent: 0pt)
  show heading.where(level: 1): set text(size: sz + 2pt)
  show heading.where(level: 2): set text(size: sz + 1pt)
  if doctor {
    counter(page).update(1)
  }
  set page(numbering: if doctor {"I"} else {none}, footer: if doctor {context align(right,counter(page).display("I"))} else {none})
  if has("abstract") {
    h0(if doctor {[Zusammenfassung]} else {[Abstract]}, listed: doctor)
    s("abstract")
    next()
  }
  if has("abstract-en") {
    h0(if doctor {[Abstract]} else {[Abstract (English)]}, listed: doctor)
    s("abstract-en")
    next()
  }
  if named and has("acknowledgements") {h0([Danksagung], listed: doctor);s("acknowledgements");next()}
  context if query(heading.where(outlined: true)).any(h => h.body != [Versicherung]) {
    h0([Inhaltsverzeichnis], listed: false)
    {
      set par(first-line-indent: 0pt, justify: false)
      outline(title: none, depth: if degree == "bachelor" {3} else {4})
    }
  }
  next()
  counter(page).update(1)
  counter(heading).update(0)
  set page(numbering: "1", footer: context align(right,counter(page).display("1")))
  show figure.where(kind: image): set figure(supplement: [Abbildung], numbering: "1")
  show figure.where(kind: table): set figure(supplement: [Tabelle], numbering: "1")
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: sz - 1pt)
  show figure.caption: cap => block(width: 100%, sticky: cap.position == top, align(if cap.position == top {left} else {center}, cap))
  show figure: set block(above: 9pt, below: 9pt)
  set table(align: left + top)
  show table.cell: set align(left + top)
  show table.cell: set par(justify: false, first-line-indent: 0pt)
  set math.equation(numbering: "(1)", supplement: [Gleichung])
  show footnote.entry: set text(font: latin-serif, size: 10pt)
  show footnote.entry: set par(leading: 5pt, first-line-indent: 0pt)
  s("body")
  if has("bibliography") or has("bib_manual") {
    next()
    h0([Literatur])
    render-bib(s("bibliography"), size: sz, leading: lead, hanging-indent: 15pt)
  }
  context if query(figure.where(kind: image, outlined: true)).len() > 0 {
    next()
    h0([Abbildungsverzeichnis])
    set par(first-line-indent: 0pt, justify: false)
    outline(title: none,target: figure.where(kind: image, outlined: true))
  }
  context if query(figure.where(kind: table, outlined: true)).len() > 0 {
    next()
    h0([Tabellenverzeichnis])
    set par(first-line-indent: 0pt, justify: false)
    outline(title: none,target: figure.where(kind: table, outlined: true))
  }
  if has("symbols") {next();h0([Abkürzungsverzeichnis]);s("symbols")}
  if has("appendix") {
    next()
    h0([Anhang])
    counter(heading).update(0)
    {
      set heading(numbering: "A.1", supplement: [Anhang])
      s("appendix")
    }
  }
  if doctor and named and has("contribution") {next();h0([Eigenanteil]);s("contribution")}
  if doctor and named and has("publications") {next();h0([Publikationsverzeichnis]);s("publications")}
  if has("ai-documentation") {next();h0([Verwendung KI-basierter Werkzeuge]);s("ai-documentation")}
  if named and not doctor {
    next()
    h0([Versicherung])
    if has("declaration") {s("declaration")} else {
      [Hiermit versichere ich, dass diese Arbeit von mir persönlich verfasst ist und dass ich keinerlei fremde Hilfe in Anspruch genommen habe. Ebenso versichere ich, dass diese Arbeit oder Teile daraus weder von mir selbst noch von anderen als Leistungsnachweise andernorts eingereicht wurden. Ausnahmen von Satz 2 sind kenntlich gemacht. Wörtliche oder sinngemäße Übernahmen aus anderen Schriften und Veröffentlichungen in gedruckter oder elektronischer Form sind gekennzeichnet. Sämtliche Sekundärliteratur und sonstige Quellen sind nachgewiesen und in der Bibliografie aufgeführt. Das Gleiche gilt für graphische Darstellungen und Bilder sowie für alle Internet-Quellen. Mir ist bekannt, dass im Fall einer falschen Versicherung die Arbeit mit „nicht ausreichend“ bewertet wird. Ich bin ferner damit einverstanden, dass meine Arbeit zum Zwecke eines Plagiatsabgleichs in elektronischer Form anonymisiert versendet und gespeichert werden kann. Mir ist bekannt, dass von der Korrektur der Arbeit abgesehen und die Prüfungsleistung mit „nicht ausreichend“ bewertet werden kann, wenn das Einverständnis nicht erteilt wird.]
    }
    v(20mm)
    line(length: 70%)
    [Ort, Datum, Unterschrift]
  }
  if doctor and named and not published and has("declaration") {
    next()
    h0([Eidesstattliche Erklärung])
    if has("declaration") {s("declaration")} else {
      [Hiermit versichere ich an Eides statt, dass ich die Dissertation selbstständig verfasst und alle für ihre Ausarbeitung verwendeten Hilfsmittel und Quellen angegeben habe.]
    }
    v(20mm)
    line(length: 70%)
    [Ort, Datum, Unterschrift]
  }
  if doctor and named and has("biography") {
    next()
    h0([Kurzlebenslauf])
    s("biography")
  }
}
