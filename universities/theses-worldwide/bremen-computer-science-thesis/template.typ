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
  let typ = if degree == "bachelor" {[Bachelorarbeit]} else if doctor {[Dissertation]} else {[Masterarbeit]}
  let female = g("doctor_gender") == "female"
  let next() = pagebreak(weak: true)
  let c(t) = block(width: 100%, align(center, t))
  let h0(t, listed: true) = heading(level: 1, numbering: none, outlined: listed, t)
  let cb(checked) = box(width: 11pt, height: 11pt, stroke: .6pt, align(center + horizon, if checked {[×]} else {[]}))
  let choice(checked, de, en) = block(width: 100%, grid(columns: (12pt, 1fr), column-gutter: 5pt, align: left + top, cb(checked), [#de #parbreak() #en]))
  set document(title: meta.title, author: if named {meta.authors.map(a => a.name)} else {()})
  set page(paper: "a4", margin: 25mm, numbering: none)
  set text(font: latin-serif, lang: "de", region: "DE", size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: 9pt, spacing: 6pt)
  {
    set par(justify: false, leading: 9pt, spacing: 6pt)
    if doctor {
      v(27mm)
      c(text(size: 21pt, meta.title))
      v(12mm)
      c([Zur Erlangung des akademischen Grades #if female {[einer]} else {[eines]}])
      c(text(weight: "bold", if degree == "doctor-nat" {
        if female {[Doktorin der Naturwissenschaften (Dr. rer. nat.)]} else {[Doktors der Naturwissenschaften (Dr. rer. nat.)]}
      } else {
        if female {[Doktorin der Ingenieurwissenschaften (Dr.-Ing.)]} else {[Doktors der Ingenieurwissenschaften (Dr.-Ing.)]}
      }))
      c([des Fachbereichs 3])
      c([der Universität Bremen])
      v(5mm)
      c([vorgelegte])
      c(text(size: 18pt, typ))
      if named and author not in ("", none, []) {c([von]); c(author)}
      v(12mm)
      if named {
        let r = ()
        if g("defense_date") != "" {r += ([Tag des Kolloquiums:], g("defense_date"))}
        if g("advisor") != "" {r += ([Erste/r Gutachter/in:], g("advisor"))}
        if g("second_advisor") != "" {r += ([Zweite/r Gutachter/in:], g("second_advisor"))}
        if g("supervisor") != "" {r += ([Betreuer/in:], g("supervisor"))}
        if r.len() > 0 {grid(columns: (auto, 1fr), align: left + top, column-gutter: 8mm, row-gutter: 4pt, ..r)}
      }
    } else {
      c(text(size: 22pt, weight: "bold", meta.title))
      v(14mm)
      c(typ)
      if named and author not in ("", none, []) {c([Autor/in: #author])}
      if named and g("student_id") != "" {c([Matrikelnummer: #g("student_id")])}
      if g("program") != "" {c([Studiengang: #g("program")])}
      c([Universität Bremen])
      c([Fachbereich: FB3 – Mathematik & Informatik])
      c([Arbeitsgruppe: #g("institute", default: "Digital Public")])
      if named and g("advisor") != "" {c([Erstprüfer/in: #g("advisor")])}
      if named and g("second_advisor") != "" {c([Zweitprüfer/in: #g("second_advisor")])}
      if g("exam_year") != "" {c([Prüfungsordnung (Jahr): #g("exam_year")])}
      if g("submission_date") != "" {c([Abgabedatum: #g("submission_date")])}
      if g("restriction") != "" {v(10mm); c(emph([Sperrvermerk – #g("restriction")]))}
    }
  }
  next()
  set heading(numbering: "1.1", supplement: [Abschnitt])
  show heading: set text(font: latin-serif, size: 12pt, weight: "bold")
  show heading: set block(sticky: true, above: 15pt, below: 12pt)
  show heading.where(level: 1): set text(size: 16pt)
  show heading.where(level: 2): set text(size: 14pt)
  if named and not doctor {
    {
      set text(font: latin-sans, size: 10pt)
      set par(justify: false, leading: 4pt, spacing: 8pt)
      h0([Eigenständigkeits- und Einverständniserklärung], listed: true)
      [Eigenständigkeits- und Einverständniserklärung zur Überprüfung mit Plagiatssoftware sowie die Erklärung zur Veröffentlichung bei Bachelor- und Masterarbeiten]
      parbreak()
      [Declarations of Authorship and Consent for Checking with Plagiarism Software and the Declaration of Publication for Bachelor's and Master's Thesis]
      v(4mm)
      grid(columns: (auto, 1fr), column-gutter: 5mm, row-gutter: 5pt, align: left + top,
        [Matrikelnr. / Student ID], g("student_id"),
        [Name / Name], author,
        [Titel der Arbeit / Title of Thesis], meta.title,
      )
      v(4mm)
      strong([A) Eigenständigkeitserklärung / Declaration of Authorship])
      parbreak()
      if has("declaration") {s("declaration")} else {
        [Ich versichere, dass ich die vorliegende Arbeit selbstständig verfasst und keine anderen als die angegebenen Quellen und Hilfsmittel verwendet habe. Alle Teile meiner Arbeit, die wortwörtlich oder dem Sinn nach anderen Werken entnommen sind, wurden unter Angabe der Quelle kenntlich gemacht. Gleiches gilt auch für Zeichnungen, Skizzen, bildliche Darstellungen sowie für Quellen aus dem Internet, dazu zählen auch KI-basierte Anwendungen oder Werkzeuge. Die Arbeit wurde in gleicher oder ähnlicher Form noch nicht als Prüfungsleistung eingereicht.]
        parbreak()
        [I hereby affirm that I have written the present work independently and have used no sources or aids other than those indicated. All parts of my work that have been taken from other works, either verbatim or in terms of meaning, have been marked as such, indicating the source. The same applies to drawings, sketches, pictorial representations and sources from the Internet, including AI-based applications or tools. The work has not yet been submitted in the same or a similar form as a final examination paper.]
      }
      v(4mm)
      choice(g("ai_used") == "yes", [Ich habe KI-basierte Anwendungen und/oder Werkzeuge genutzt und diese im Anhang „Nutzung KI basierte Anwendungen“ dokumentiert.], [I have used AI-based applications and/or tools and documented them in the appendix “Use of AI-based applications”.])
      v(1fr)
      [Stand: 11/24]
      next()
      strong([B) Erklärung zur Veröffentlichung von Bachelor- oder Masterarbeiten])
      parbreak()
      [Declaration regarding the publication of bachelor's or master's thesis]
      v(5mm)
      [Die Abschlussarbeit wird zwei Jahre nach Studienabschluss dem Archiv der Universität Bremen zur dauerhaften Archivierung angeboten. Archiviert werden:]
      parbreak()
      [Two years after graduation, the thesis is offered to the archive of the University of Bremen for permanent archiving. The following are archived:]
      parbreak()
      [1) Masterarbeiten mit lokalem oder regionalem Bezug sowie pro Studienfach und Studienjahr 10 % aller Masterarbeiten]
      parbreak()
      [Master's theses with a local or regional focus, as well as per subject and academic year 10% of all Master's thesis]
      parbreak()
      [2) Bachelorarbeiten des jeweils ersten und letzten Bachelorabschlusses pro Studienfach und Jahr.]
      parbreak()
      [Bachelor's thesis for the first and last bachelor's degrees per subject and year.]
      v(8mm)
      choice(g("archive_consent") == "yes", [Ich bin damit einverstanden, dass meine Abschlussarbeit im Universitätsarchiv für wissenschaftliche Zwecke von Dritten eingesehen werden darf.], [I agree that my thesis may be viewed by third parties in the university archive for academic purposes.])
      v(5mm)
      choice(g("archive_consent") == "after30", [Ich bin damit einverstanden, dass meine Abschlussarbeit nach 30 Jahren (gem. §7 Abs. 2 BremArchivG) im Universitätsarchiv für wissenschaftliche Zwecke von Dritten eingesehen werden darf.], [I agree that my thesis may be viewed by third parties for academic purposes in the university archive after 30 years (in accordance with §7 para. 2 BremArchivG).])
      v(5mm)
      choice(g("archive_consent") == "no", [Ich bin nicht damit einverstanden, dass meine Abschlussarbeit im Universitätsarchiv für wissenschaftliche Zwecke von Dritten eingesehen werden darf.], [I do not consent to my thesis being made available in the university archive for third parties to view for academic purposes.])
      v(1fr)
      [Stand: 11/24]
      next()
      strong([C) Einverständniserklärung zur elektronischen Überprüfung der Arbeit auf Plagiate])
      parbreak()
      [Declaration of consent for electronic checking of the work for plagiarism]
      v(5mm)
      [Eingereichte Arbeiten können nach § 18 des Allgemeinen Teil der Bachelor- bzw. der Masterprüfungsordnungen der Universität Bremen mit qualifizierter Software auf Plagiatsvorwürfe untersucht werden. Zum Zweck der Überprüfung auf Plagiate erfolgt das Hochladen auf den Server der von der Universität Bremen aktuell genutzten Plagiatssoftware.]
      parbreak()
      [Submitted papers can be checked for plagiarism using qualified software in accordance with § 18 of the General Section of the Bachelor's or Master's Examination Regulations of the University of Bremen. For the purpose of checking for plagiarism, the upload to the server is done using the plagiarism software currently used by the University of Bremen.]
      v(5mm)
      choice(g("storage_consent") == "yes", [Ich bin damit einverstanden, dass die von mir vorgelegte und verfasste Arbeit zum o.g. Zweck dauerhaft auf dem externen Server der aktuell von der Universität Bremen genutzten Plagiatssoftware, in einer institutionseigenen Bibliothek (Zugriff nur durch die Universität Bremen), gespeichert wird.], [I agree that the work I have submitted and written will be stored permanently on the external server of the plagiarism software currently used by the University of Bremen, in a library belonging to the institution (accessed only by the University of Bremen), for the above-mentioned purpose.])
      v(5mm)
      choice(g("storage_consent") == "no", [Ich bin nicht damit einverstanden, dass die von mir vorgelegte und verfasste Arbeit zum o.g. Zweck dauerhaft auf dem externen Server der aktuell von der Universität Bremen genutzten Plagiatssoftware, in einer institutionseigenen Bibliothek (Zugriff nur durch die Universität Bremen), gespeichert wird.], [I do not consent to the work I submitted and wrote being permanently stored on the external server of the plagiarism software currently used by the University of Bremen, in a library belonging to the institution (accessed only by the University of Bremen), for the above-mentioned purpose.])
      v(4mm)
      [Das Einverständnis der dauerhaften Speicherung des Textes ist freiwillig. Die Einwilligung kann jederzeit durch Erklärung gegenüber der Universität Bremen, mit Wirkung für die Zukunft, widerrufen werden. Weitere Informationen zur Überprüfung von schriftlichen Arbeiten durch die Plagiatsoftware sind im Nutzungs- und Datenschutzkonzept enthalten. Diese finden Sie auf der Internetseite der Universität Bremen.]
      parbreak()
      [Consent to the permanent storage of the text is voluntary. Consent can be withdrawn at any time by making a declaration to this effect to the University of Bremen, with effect for the future. Further information on the checking of written work using plagiarism software can be found in the data protection and usage concept. This can be found on the University of Bremen website.]
      parbreak()
      [Mit meiner Unterschrift versichere ich, dass ich die obenstehenden Erklärungen gelesen und verstanden habe und bestätige die Richtigkeit der gemachten Angaben.]
      parbreak()
      [With my signature, I confirm that I have read and understood the above explanations and confirm the accuracy of the information provided.]
      v(8mm)
      line(length: 65%)
      [Datum / Date, Unterschrift / Signature]
      v(1fr)
      [Stand: 11/24]
    }
    next()
  }
  counter(page).update(1)
  set page(numbering: "i", footer: context align(center, counter(page).display("i")))
  if has("abstract") {
    h0(if doctor {[Zusammenfassung]} else {[Abstract (Deutsch)]})
    s("abstract")
    if doctor {next()}
  }
  if has("abstract-en") {
    h0(if doctor {[Abstract]} else {[Abstract (English)]})
    s("abstract-en")
    if doctor {next()}
  }
  if named and has("acknowledgements") {h0([Danksagung]); s("acknowledgements")}
  context if query(heading.where(outlined: true)).any(h => h.body != [Eigenständigkeits- und Einverständniserklärung]) {
    h0([Inhaltsverzeichnis], listed: false)
    outline(title: none, depth: 3)
  }
  next()
  counter(page).update(1)
  counter(heading).update(0)
  set page(numbering: "1", footer: context align(center, counter(page).display("1")))
  show figure.where(kind: image): set figure(supplement: [Abbildung], numbering: "1")
  show figure.where(kind: table): set figure(supplement: [Tabelle], numbering: "1")
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 9pt, weight: "bold")
  show figure.caption: cap => block(width: 100%, sticky: cap.position == top, align(left,cap))
  show figure: set block(above: 10pt, below: 10pt)
  set table(align: left + top)
  show table.cell: set align(left + top)
  show table.cell: set par(justify: false, first-line-indent: 0pt, spacing: 6pt)
  set math.equation(numbering: "(1)", supplement: [Gleichung])
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 3pt, spacing: 6pt)
  {
    set par(spacing: 15pt)
    s("body")
  }
  if has("bibliography") or has("bib_manual") {
    next()
    h0([Literaturverzeichnis])
    render-bib(s("bibliography"), size: 12pt, leading: 9pt, hanging-indent: 16pt)
  }
  context if query(figure.where(kind: image, outlined: true)).len() > 0 {
    h0([Abbildungsverzeichnis])
    outline(title: none, target: figure.where(kind: image, outlined: true))
  }
  context if query(figure.where(kind: table, outlined: true)).len() > 0 {
    h0([Tabellenverzeichnis])
    outline(title: none, target: figure.where(kind: table, outlined: true))
  }
  if has("symbols") {h0([Abkürzungsverzeichnis]); s("symbols")}
  if has("appendix") {
    next()
    h0([Anhang])
    counter(heading).update(0)
    {
      set heading(numbering: "A.1", supplement: [Anhang])
      set par(spacing: 15pt)
      s("appendix")
    }
  }
  if has("ai-documentation") {h0([Nutzung KI basierte Anwendungen]);s("ai-documentation")}
  if g("restriction") != "" {h0([Sperrvermerk]);g("restriction")}
  if doctor and named {
    if has("contribution") {next(); h0([Eigenanteil]); s("contribution")}
    if has("publications") {next(); h0([Publikationsverzeichnis]); s("publications")}
    if has("biography") {next(); h0([Lebenslauf]); s("biography")}
    next()
    h0([Versicherung an Eides Statt], listed: false)
    if has("declaration") {s("declaration")} else {
      [Ich versichere an Eides statt, dass ich die Arbeit ohne unerlaubte fremde Hilfe selbstständig angefertigt habe, keine anderen als die von mir angegebenen Quellen und Hilfsmittel benutzt und die den benutzten Werken wörtlich oder inhaltlich entnommenen Stellen als solche kenntlich gemacht habe. Die zu Prüfungszwecken beigelegte elektronische Version der Dissertation ist identisch mit der abgegebenen gedruckten Version.]
    }
    v(20mm)
    line(length: 65%)
    [Ort, Datum, Unterschrift]
  }
}
