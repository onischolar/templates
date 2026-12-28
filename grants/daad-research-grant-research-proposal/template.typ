#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let present(v) = v not in (none, "", [], [ ])
  let german = g("document_language") == "de" or g("lang").starts-with("de")
  let schedule = g("document_type") == "schedule"
  let title = g("title")
  let authors = if meta.at("is_blind", default: false) { () } else { meta.at("authors", default: ()) }
  let applicant = if authors.len() > 0 { authors.first().at("name", default: "") } else { "" }
  let section(k, label) = if present(s(k)) {
    heading(level: 1, numbering: none, label)
    s(k)
  }
  let line(label, value) = if present(value) {
    block(width: 100%, above: 2pt, below: 2pt)[#strong(label) #value]
  }
  set document(title: title, author: if present(applicant) { (applicant,) } else { () })
  set page(paper: "a4", margin: 25mm, number-align: center + bottom, numbering: "1")
  set text(font: latin-serif, size: 11pt, fill: black, lang: if german { "de" } else { "en" }, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, leading: 4pt, spacing: 8pt, justify: false)
  set heading(numbering: "1.1")
  show heading: set block(above: 12pt, below: 6pt, sticky: true)
  show heading: set text(size: 11pt, weight: "bold")
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 2): set text(size: 12pt)
  show heading.where(level: 4): set text(style: "italic")
  show heading.where(level: 5): set text(weight: "regular", style: "italic")
  show heading.where(level: 6): set text(weight: "regular", style: "italic")
  set table(inset: 5pt, align: left + top)
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 4pt)
  set figure(gap: 6pt)
  show figure: set block(above: 8pt, below: 8pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 10pt)
  set math.equation(numbering: "(1)")
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3pt, spacing: 4pt)
  block(width: 100%, below: 10pt, sticky: true, {
    set text(size: 12pt, weight: "bold")
    if schedule { if german { [Zeitplan des Forschungsvorhabens] } else { [Research timetable] } }
    else { if german { [Forschungsvorhaben] } else { [Research proposal] } }
    parbreak()
    text(size: 18pt, title)
  })
  if present(applicant) { line(if german { [Bewerber/in:] } else { [Applicant:] }, applicant) }
  if not meta.at("is_blind", default: false) {
    line(if german { [Einrichtung:] } else { [Host institution:] }, g("host_institution"))
    line(if german { [Betreuung:] } else { [Host supervisor:] }, g("host_supervisor"))
  }
  line(if german { [Zeitraum:] } else { [Research period:] }, g("funding_period"))
  v(5pt)
  if schedule {
    // The timetable is uploaded independently. Do not repeat the research proposal.
    s("body")
  } else {
    section("abstract", if german { [Zusammenfassung] } else { [Summary] })
    section("background", if german { [Forschungsstand und theoretischer Rahmen] } else { [Research context and theoretical framework] })
    section("objectives", if german { [Forschungsfragen und Ziele] } else { [Research questions and objectives] })
    section("methods", if german { [Forschungsstrategie und Methoden] } else { [Research strategy and methods] })
    s("body")
    section("significance", if german { [Wissenschaftliche Bedeutung] } else { [Academic significance] })
    section("ethics", if german { [Forschungsethik und mögliche Schwierigkeiten] } else { [Research ethics and anticipated difficulties] })
    if not meta.at("is_blind", default: false) { section("acknowledgements", if german { [Danksagung] } else { [Acknowledgements] }) }
    if present(s("appendix")) {
      heading(level: 1, numbering: none, if german { [Anhang] } else { [Appendix] })
      {
        set heading(numbering: "A.1", supplement: if german { [Anhang] } else { [Appendix] })
        counter(heading).update(0)
        s("appendix")
      }
    }
    if present(s("bibliography")) or present(s("bib_manual")) or slots.at("bib_entries", default: ()).len() > 0 {
      heading(level: 1, numbering: none, if german { [Literaturverzeichnis] } else { [References] })
      render-bib(s("bibliography"), size: 10.5pt, leading: 4pt, entry-spacing: 5pt)
    }
  }
}
