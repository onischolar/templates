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
  let doctor = degree == "doctor-phil"
  let approved = g("publication_stage", default: "approved") == "approved"
  let typ = if degree == "bachelor" {[Bachelorarbeit]} else if doctor {[Dissertation]} else {[Masterarbeit]}
  let sans = g("font_variant", default: "serif") == "sans"
  let body-size = if sans {11pt} else {12pt}
  let lead = body-size * .5
  let next() = pagebreak(weak: true)
  let c(t) = block(width: 100%, align(center, t))
  let h0(t, listed: true) = heading(level: 1, numbering: none, outlined: listed, t)
  set document(title: meta.title, author: if named {meta.authors.map(a => a.name)} else {()})
  set page(paper: "a4", margin: (left: 25mm, right: 25mm, top: 30mm, bottom: 30mm), numbering: none)
  set text(font: if sans {("Arial",)+latin-sans} else {latin-serif}, lang: "de", region: "DE", size: body-size, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: lead, spacing: 6pt)
  {
    set text(font: if doctor {latin-serif} else {latin-sans}, size: 12pt)
    set par(justify: false, leading: 4pt, spacing: 6pt)
    if doctor {
      v(15mm)
      c(text(size: 19pt, weight: "bold", meta.title))
      v(15mm)
      c(if approved {[Von der Philosophischen Fakultät]} else {[Der Philosophischen Fakultät]})
      c([der Gottfried Wilhelm Leibniz Universität Hannover])
      c([zur Erlangung des Grades #if g("doctor_gender") == "female" {[einer Doktorin]} else {[eines Doktors]} der Philosophie (Dr. phil.)])
      c(if approved {[genehmigte Dissertation]} else {[vorgelegte Dissertation]})
      v(14mm)
      if named and author not in (none, "") {c([von #author])}
      if not approved and named {
        v(18mm)
        if g("birthdate") != "" or g("birthplace") != "" {c([geboren am #g("birthdate") in #g("birthplace")])}
      }
      v(1fr)
      if approved and g("submission_year") != "" {c(g("submission_year"))}
      v(15mm)
    } else {
      pad(left: 15mm, right: 5mm, [
        #v(29mm)
        #block(width: 100%, text(weight: "bold", [Gottfried Wilhelm Leibniz Universität Hannover]))
        #block(width: 100%, [Philosophische Fakultät])
        #block(width: 100%, [Institut für Soziologie])
        #v(14mm)
        #block(width: 100%, text(size: 18pt, weight: "bold", meta.title))
        #v(8mm)
        #block(width: 100%, text(size: 18pt, weight: "bold", typ))
        #if g("program") != "" {block(width: 100%, text(size: 16pt, [im Studiengang #g("program")]))}
        #if named and author not in (none, "") {block(width: 100%, text(size: 16pt, [von #author]))}
        #v(10mm)
        #if named {
          let r = ()
          if g("advisor") != "" {r += ([Erstprüfende/r:], g("advisor"))}
          if g("second_advisor") != "" {r += ([Zweitprüfende/r:], g("second_advisor"))}
          if g("student_id") != "" {r += ([Matrikelnummer:], g("student_id"))}
          if r.len() > 0 {grid(columns: (auto, 1fr), align: left + top, column-gutter: 5mm, row-gutter: 4pt, ..r)}
          v(10mm)
          let dates = ()
          if g("start_date") != "" {dates += ([Ausgabedatum:],g("start_date"))}
          if g("submission_date") != "" {dates += ([Abgabedatum:],g("submission_date"))}
          if dates.len() > 0 {grid(columns: (auto, 1fr), align: left + top, column-gutter: 5mm, row-gutter: 4pt, ..dates)}
        }
      ])
    }
  }
  next()
  if doctor and approved and named {
    v(15mm)
    let r = ()
    if g("advisor") != "" {r += ([Referentin/Referent:],g("advisor"))}
    if g("second_advisor") != "" {r += ([Korreferentin/Korreferent:],g("second_advisor"))}
    if g("defense_date") != "" {r += ([Tag der mündlichen Prüfung:],g("defense_date"))}
    if r.len() > 0 {grid(columns: (auto, 1fr), align: left + top, column-gutter: 4mm, row-gutter: 5pt, ..r)}
    next()
  }
  if not doctor {counter(page).update(1)}
  set page(numbering: "1", footer: context align(center, counter(page).display("1")))
  set heading(numbering: "1.1", supplement: [Abschnitt])
  show heading: set text(font: latin-sans, size: 12pt, weight: "bold")
  show heading: set block(sticky: true, above: 14pt, below: 10pt)
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 1): set block(above: 16pt, below: 12pt)
  show heading.where(level: 2): set text(size: 13pt)
  let front(t, b, listed: true) = {
    h0(t, listed: listed)
    b
    next()
  }
  context if query(heading.where(outlined: true)).len() > 0 {
    front([Inhaltsverzeichnis], outline(title: none, depth: 3), listed: false)
  }
  if has("abstract") {front([Zusammenfassung],s("abstract"))}
  if has("abstract-en") {front([Abstract],s("abstract-en"))}
  if named and has("acknowledgements") {front([Danksagung],s("acknowledgements"))}
  context if query(figure.where(kind: image, outlined: true)).len() > 0 {
    front([Abbildungsverzeichnis], outline(title: none, target: figure.where(kind: image, outlined: true)))
  }
  context if query(figure.where(kind: table, outlined: true)).len() > 0 {
    front([Tabellenverzeichnis], outline(title: none, target: figure.where(kind: table, outlined: true)))
  }
  if has("symbols") {front([Abkürzungsverzeichnis],s("symbols"))}
  counter(heading).update(0)
  show figure.where(kind: image): set figure(supplement: [Abbildung], numbering: "1")
  show figure.where(kind: table): set figure(supplement: [Tabelle], numbering: "1")
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 10pt)
  show figure.caption: cap => block(width: 100%, sticky: cap.position == top, align(left,cap))
  show figure: set block(above: 9pt, below: 9pt)
  set table(align: left + top)
  show table.cell: set align(left + top)
  show table.cell: set par(justify: false, first-line-indent: 0pt, spacing: 6pt)
  set math.equation(numbering: "(1)", supplement: [Gleichung])
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 2pt, spacing: 6pt)
  {
    set par(spacing: lead + 6pt)
    s("body")
  }
  if has("bibliography") or has("bib_manual") {
    next()
    h0([Literaturverzeichnis])
    render-bib(s("bibliography"), size: body-size, leading: lead, hanging-indent: 16pt)
  }
  if has("appendix") {
    next()
    h0([Anhang])
    counter(heading).update(0)
    {
      set heading(numbering: "A.1", supplement: [Anhang])
      set par(spacing: lead + 6pt)
      s("appendix")
    }
  }
  if named and doctor and has("contribution") {next(); h0([Eigenanteil]); s("contribution")}
  if named and doctor and has("publications") {next(); h0([Publikationsverzeichnis]); s("publications")}
  if named and doctor and has("biography") {next(); h0([Lebenslauf]); s("biography")}
  if named {
    if has("ai-documentation") {
      next()
      h0([Dokumentation der KI-Nutzung])
      s("ai-documentation")
    }
    next()
    h0([Eigenständigkeitserklärung],listed: false)
    if has("declaration") {s("declaration")} else if doctor {
      [Ich erkläre an Eides statt, dass ich die vorliegende Dissertation selbstständig verfasst und die benutzten Hilfsmittel vollständig angegeben habe. Ich erkläre außerdem, dass diese Dissertation nicht schon früher als Prüfungsarbeit verwendet worden ist.]
    } else {
      [Hiermit erkläre ich an Eides statt gegenüber dem Institut für Soziologie der Leibniz Universität Hannover, dass die vorliegende Arbeit selbstständig und nur unter Zuhilfenahme der im Literaturverzeichnis bzw. der folgenden Tabelle genannten Quellen und Hilfsmittel angefertigt wurde. Alle Stellen der Arbeit, die anderen Werken dem Wortlaut oder dem Sinn nach entnommen wurden, sind kenntlich gemacht. Dies schließt die Verwendung von text- oder anderen inhaltsgenerierenden IT-Werkzeugen wie Chat-GPT ein, deren Einsatz nachfolgend verbindlich eingeordnet und benannt wird.]
      parbreak()
      [Nach der Nutzung von KI habe ich den Inhalt überprüft und bearbeitet und übernehme die volle Verantwortung für jegliche von der KI erzeugten Inhalte.]
      v(4mm)
      {
        set text(size: 11pt)
        set par(justify: false, leading: 3pt)
        let check = box(width: 9pt,height: 9pt,stroke: .6pt)
        table(columns: (1fr,), stroke: .6pt, inset: 5pt, align: left + top,
          table.header([*Einsatz KI*]),
          [#check Es wurde keine KI eingesetzt.],
          [#check Es wurde KI eingesetzt, Art und Umfang sind im Dokumentationssheet dargestellt.],
        )
        v(3mm)
        table(columns: (1fr,), stroke: .6pt, inset: 5pt, align: left + top,
          table.header([*Plagiatsprüfung und Hinweise zum Datenschutz*]),
          [#check Die Hinweise zum Datenschutz gem. Art. 13 DSGVO habe ich zur Kenntnis genommen.],
          [Mit der Übermittlung meiner Arbeit auch an externe Dienste zur Plagiatsprüfung und zur Erkennung von KI-generierten Inhalten durch geeignete Software erkläre ich mich einverstanden.],
          [#check ja],
          [#check nein],
        )
      }
    }
    v(20mm)
    line(length: 65%)
    [Ort, Datum, Unterschrift]
  }
}
