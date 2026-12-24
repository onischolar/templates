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
  let published = g("publication_stage", default: "submitted") == "approved"
  let typ = if degree == "bachelor" {[Bachelorarbeit]} else if doctor {
    if g("cumulative") == "cumulative" {[Kumulative Dissertation]} else {[Dissertation]}
  } else {[Masterarbeit]}
  let next() = pagebreak(weak: true)
  let c(t) = block(width: 100%, align(center,t))
  let h0(t, listed: true) = heading(level: 1, numbering: none, outlined: listed,t)
  set document(title: meta.title, author: if named {meta.authors.map(a => a.name)} else {()})
  set page(paper: "a4", margin: 25.4mm, numbering: if doctor {none} else {"1"}, footer: if doctor {none} else {context align(right,counter(page).display("1"))})
  set text(font: latin-serif, lang: "de", region: "DE", size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  let lead = if doctor {11pt} else {6pt}
  set par(justify: doctor, leading: lead, spacing: lead, first-line-indent: (amount: 12.7mm, all: true))
  {
    set par(justify: false, first-line-indent: 0pt, leading: 8pt, spacing: 6pt)
    if doctor {
      c([Technische Universität Dortmund])
      c([Fakultät Erziehungswissenschaft, Psychologie und Bildungsforschung])
      v(1fr)
      c(text(size: 16pt, weight: "bold",meta.title))
      v(1fr)
      c(typ)
      c([zur Erlangung des akademischen Grades])
      c([#if g("doctor_gender") == "female" {[Doktorin]} else {[Doktor]} der Philosophie (Dr. phil.)])
      v(12mm)
      if named and author not in ("",none,[]) {
        c([vorgelegt von])
        c(text(size: 14pt,author))
        if not published and (g("birthdate") != "" or g("birthplace") != "") {c([geboren am #g("birthdate") in #g("birthplace")])}
        if not published and g("student_id") != "" {c([Matrikelnummer #g("student_id")])}
      }
      v(1fr)
      if named {
        if g("advisor") != "" {c([#if published {[Erstgutachter/in:]} else {[Vorgeschlagene/r Erstgutachter/in:]} #g("advisor")])}
        if g("second_advisor") != "" {c([#if published {[Zweitgutachter/in:]} else {[Vorgeschlagene/r Zweitgutachter/in:]} #g("second_advisor")])}
      }
      if g("submission_date") != "" {v(6mm);c(g("submission_date"))}
      v(8mm)
    } else {
      v(20mm)
      c(strong(meta.title))
      v(1em)
      if named and author not in ("",none,[]) {c(author)}
      c([Technische Universität Dortmund])
      c([Fakultät Erziehungswissenschaft, Psychologie und Bildungsforschung])
      c(g("institute", default: "Institut für Psychologie – Entwicklungspsychologie"))
      c([#typ · #g("program", default: "Psychologie")])
      if named and g("student_id") != "" {c([Matrikelnummer: #g("student_id")])}
      if named and g("advisor") != "" {c([Erstgutachter/in: #g("advisor")])}
      if named and g("second_advisor") != "" {c([Zweitgutachter/in: #g("second_advisor")])}
      if g("submission_date") != "" {c(g("submission_date"))}
    }
  }
  next()
  set heading(numbering: if doctor {"1.1"} else {none}, supplement: [Abschnitt])
  show ref: r => if r.element != none and r.element.func() == heading and r.element.numbering == none {link(r.target,r.element.body)} else {r}
  show heading.where(level: 1): set text(weight: "bold")
  show heading.where(level: 1): set block(sticky: true, above: lead, below: lead)
  show heading.where(level: 1): set par(first-line-indent: 0pt)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set text(weight: "bold")
  show heading.where(level: 2): set block(sticky: true, above: lead, below: lead)
  show heading.where(level: 2): set par(first-line-indent: 0pt)
  show heading.where(level: 3): set text(weight: "bold", style: "italic")
  show heading.where(level: 3): set block(sticky: true, above: lead, below: lead)
  show heading.where(level: 3): set par(first-line-indent: 0pt)
  let ending(x) = if x.fields().at("text", default: "").ends-with(".") {x} else {[#x.]}
  let toc() = {
    h0([Inhaltsverzeichnis],listed: false)
    {
      set par(first-line-indent: 0pt,justify: false)
      outline(title: none,depth: 3)
    }
    next()
  }
  if doctor {
    context if query(heading.where(outlined: true)).len() > 0 {toc()}
    counter(page).update(1)
  }
  set page(numbering: "1", footer: context align(if doctor and calc.even(counter(page).get().first()) {left} else {right},counter(page).display("1")))
  if has("abstract") {
    h0([Zusammenfassung])
    {
      set par(first-line-indent: 0pt)
      s("abstract")
    }
    next()
  }
  if has("abstract-en") {
    h0([Abstract])
    {
      set par(first-line-indent: 0pt)
      s("abstract-en")
    }
    next()
  }
  if named and (not doctor or published) and has("acknowledgements") {h0([Danksagung]);s("acknowledgements");next()}
  if not doctor {
    context if query(heading.where(outlined: true)).any(h => h.level >= 2 or h.numbering != none) {toc()}
  }
  counter(heading).update(0)
  show figure.where(kind: image): set figure(supplement: [Abbildung], numbering: "1")
  show figure.where(kind: table): set figure(supplement: [Tabelle], numbering: "1")
  show figure.where(kind: image): set figure.caption(position: top)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: cap => context block(width: 100%, sticky: true, above: 0pt, below: 0pt, align(left, {
    set par(first-line-indent: 0pt)
    strong([#cap.supplement #cap.counter.display(cap.numbering)])
    linebreak()
    emph(cap.body)
  }))
  show figure: set block(above: lead, below: lead)
  set table(align: left + top)
  show table.cell: set align(left + top)
  show table.cell: set par(first-line-indent: 0pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [Gleichung])
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3pt)
  if doctor {
    show heading.where(level: 4): set text(weight: "bold")
    show heading.where(level: 5): set text(weight: "bold", style: "italic")
    s("body")
  } else {
    show heading.where(level: 4): h => {strong(ending(h.body)); text(weight: "regular")[ ]}
    show heading.where(level: 5): h => {strong(emph(ending(h.body))); text(weight: "regular")[ ]}
    oni-run-in-headings(s("body"),levels: (4,5))
  }
  if has("bibliography") or has("bib_manual") {
    next()
    h0([Literaturverzeichnis])
    render-bib(s("bibliography"),size: 12pt,leading: lead,hanging-indent: 12.7mm)
  }
  if doctor {
    context if query(figure.where(kind: table,outlined: true)).len() > 0 {
      next(); h0([Tabellenverzeichnis])
      set par(first-line-indent: 0pt, justify: false)
      outline(title: none,target: figure.where(kind: table,outlined: true))
    }
    context if query(figure.where(kind: image,outlined: true)).len() > 0 {
      next(); h0([Abbildungsverzeichnis])
      set par(first-line-indent: 0pt, justify: false)
      outline(title: none,target: figure.where(kind: image,outlined: true))
    }
  }
  if has("appendix") {
    next()
    h0([Anhang])
    counter(heading).update(0)
    {
      set heading(numbering: "A.1", supplement: [Anhang])
      if doctor {s("appendix")} else {
        show heading.where(level: 4): h => {strong(ending(h.body)); text(weight: "regular")[ ]}
        show heading.where(level: 5): h => {strong(emph(ending(h.body))); text(weight: "regular")[ ]}
        oni-run-in-headings(s("appendix"),levels: (4,5))
      }
    }
  }
  if named and doctor and has("contribution") {next();h0([Eigener Anteil an den Publikationen]);s("contribution")}
  if named and doctor and has("publications") {next();h0([Publikationsverzeichnis]);s("publications")}
  if named and not doctor {
    next()
    set page(margin: (left: 14mm, right: 14mm, top: 12mm, bottom: 12mm), numbering: none, footer: none)
    h0([Eidesstattliche Versicherung], listed: false)
    {
      set text(font: latin-sans, size: 10pt)
      set par(first-line-indent: 0pt, justify: false, leading: 2.5pt, spacing: 4pt)
      c([*Affidavit*])
      v(4mm)
      grid(columns: (2fr, 1fr), column-gutter: 7mm, align: left + top, [#author #linebreak() Name, Vorname / Surname, first name], [#g("student_id") #linebreak() Matrikelnummer / Student ID])
      v(4mm)
      [#typ / #if degree == "bachelor" {[Bachelor’s thesis]} else {[Master’s thesis]}]
      parbreak()
      [Titel / Title]
      block(width: 100%, stroke: .5pt, inset: 4pt, meta.title)
      let panel(b) = block(width: 100%, stroke: .5pt, inset: 4pt,b)
      let sig() = {v(7mm);grid(columns: (1fr,1fr), column-gutter: 7mm, align: left+top,[#line(length: 100%) #linebreak() Ort, Datum / Place, date],[#line(length: 100%) #linebreak() Unterschrift / Signature])}
      if has("declaration") {s("declaration")} else {
        grid(columns: (1fr,1fr), column-gutter: 4mm, align: left+top,
          panel([Ich versichere hiermit an Eides statt, dass ich die vorliegende Abschlussarbeit mit dem oben genannten Titel selbstständig und ohne unzulässige fremde Hilfe erbracht habe. Ich habe keine anderen als die angegebenen Quellen und Hilfsmittel benutzt sowie wörtliche und sinngemäße Zitate kenntlich gemacht. Die Arbeit hat in gleicher oder ähnlicher Form noch keiner Prüfungsbehörde vorgelegen.]),
          panel([I declare in lieu of oath that I have completed the present thesis with the above-mentioned title independently and without any unauthorized assistance. I have not used any other sources or aids than the ones listed and have documented quotations and paraphrases as such. The thesis in its current or similar version has not been submitted to an auditing institution before.]))
      }
      sig()
      v(4mm)
      grid(columns: (1fr,1fr), column-gutter: 4mm, align: left+top,
        panel([*Belehrung:* #parbreak() Wer vorsätzlich gegen eine die Täuschung über Prüfungsleistungen betreffende Regelung einer Hochschulprüfungsordnung verstößt, handelt ordnungswidrig. Die Ordnungswidrigkeit kann mit einer Geldbuße von bis zu 50.000,00 € geahndet werden. Zuständige Verwaltungsbehörde für die Verfolgung und Ahndung von Ordnungswidrigkeiten ist der Kanzler/die Kanzlerin der Technischen Universität Dortmund. Im Falle eines mehrfachen oder sonstigen schwerwiegenden Täuschungsversuches kann der Prüfling zudem exmatrikuliert werden (§ 63 Abs. 5 Hochschulgesetz – HG –). #parbreak() Die Abgabe einer falschen Versicherung an Eides statt wird mit Freiheitsstrafe bis zu 3 Jahren oder mit Geldstrafe bestraft. #parbreak() Die Technische Universität Dortmund wird ggf. elektronische Vergleichswerkzeuge (wie z.B. die Software „turnitin“) zur Überprüfung von Ordnungswidrigkeiten in Prüfungsverfahren nutzen. #parbreak() Die oben stehende Belehrung habe ich zur Kenntnis genommen:]),
        panel([*Official notification:* #parbreak() Any person who intentionally breaches any regulation of university examination regulations relating to deception in examination performance is acting improperly. This offense can be punished with a fine of up to EUR 50,000.00. The competent administrative authority for the pursuit and prosecution of offenses of this type is the Chancellor of TU Dortmund University. In the case of multiple or other serious attempts at deception, the examinee can also be unenrolled, Section 63 (5) North Rhine-Westphalia Higher Education Act (Hochschulgesetz, HG). #parbreak() The submission of a false affidavit will be punished with a prison sentence of up to three years or a fine. #parbreak() As may be necessary, TU Dortmund University will make use of electronic plagiarism-prevention tools (e.g. the “turnitin” service) in order to monitor violations during the examination procedures. #parbreak() I have taken note of the above official notification:]))
      sig()
      v(4mm)
      c(text(size: 9pt, weight: "bold", [Please be aware that solely the German version of the affidavit (“Eidesstattliche Versicherung”) for the Bachelor’s/Master’s thesis is the official and legally binding version.]))
    }
  }
  if named and doctor {
    next()
    h0([Eidesstattliche Versicherung])
    if has("declaration") {s("declaration")} else {
      [Hiermit versichere ich schriftlich und eidesstattlich gemäß § 11 Abs. 2 PromO vom 08.05.2013, dass die von mir vorgelegte Dissertation selbstständig verfasst wurde und alle in Anspruch genommenen Quellen und Hilfen in der Dissertation vermerkt sind. Die von mir eingereichte Dissertation ist weder in der gegenwärtigen noch in einer anderen Fassung an der Technischen Universität Dortmund oder an einer anderen Hochschule im Zusammenhang mit einer staatlichen oder akademischen Prüfung vorgelegt worden.]
    }
    v(18mm)
    line(length: 70%)
    [Ort, Datum, Unterschrift]
  }
}
