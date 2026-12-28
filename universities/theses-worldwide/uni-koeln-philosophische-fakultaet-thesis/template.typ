#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, default: "") = meta.at(k, default: default)
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [])
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name).join(", ") } else { "" }
  let degree = g("degree", default: "master")
  let doctoral = degree == "doctor"
  let degree-label = if degree == "bachelor" { [Bachelorarbeit] } else { [Masterarbeit] }
  let next() = pagebreak(weak: true)
  let lead = 6pt
  let size = 12pt
  set document(title: meta.title, author: if named { meta.authors.map(a => a.name) } else { () })
  set page(paper: "a4", margin: 25mm, numbering: none)
  set text(font: latin-serif, lang: "de", size: size, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: lead, spacing: lead + 6pt, first-line-indent: 0pt)
  let cl(c, size: 12pt, weight: "regular") = align(center, text(size: size, weight: weight, c))
  if doctoral {
    {
      set text(font: latin-sans, size: 11pt)
      set par(leading: 11pt, spacing: 11pt, justify: false)
      v(70pt)
      cl(meta.title, size: 11pt)
      v(.7fr)
      cl([Inaugural-Dissertation], size: 11pt)
      v(22pt)
      cl([zur Erlangung des Doktorgrades der Philosophischen Fakultät der Universität zu Köln], size: 11pt)
      v(1fr)
      if g("programme") != "" { cl([im Fach #g("programme")], size: 11pt) }
      v(.7fr)
      if names not in (none, "") {
        cl([vorgelegt von], size: 11pt)
        v(22pt)
        cl(names, size: 11pt)
      }
      v(.7fr)
      if named and g("birthdate") != "" { cl([geb. am #g("birthdate")], size: 11pt) }
      if named and g("birthplace") != "" {
        v(22pt)
        cl([in #g("birthplace")], size: 11pt)
      }
      v(.8fr)
      if named and g("submission_date") != "" { cl(g("submission_date"), size: 11pt) }
      v(50pt)
    }
  } else {
    {
      set par(justify: false, leading: lead, spacing: 4pt)
      [Universität zu Köln#linebreak()Philosophische Fakultät]
      if g("programme") != "" { linebreak(); g("programme") }
      v(1fr)
      cl(degree-label, size: 14pt)
      v(16pt)
      cl(meta.title, size: 18pt, weight: "bold")
      if names not in (none, "") { v(12pt); cl(names, size: 14pt) }
      v(1fr)
      let rows = (
        if names not in (none, "") { ([Verfasser:in:], names) },
        if named and g("student_id") != "" { ([Matrikelnummer:], g("student_id")) },
        if named and g("advisor") != "" { ([Erstprüfer:in:], g("advisor")) },
        if named and g("second_advisor") != "" { ([Zweitprüfer:in:], g("second_advisor")) },
        if named and g("submission_date") != "" { ([Abgabedatum:], g("submission_date")) },
      ).filter(x => x != none)
      if rows.len() > 0 {
        grid(columns: (43mm, 1fr), row-gutter: 4pt, column-gutter: 5mm, align: left + top, ..rows.flatten())
      }
    }
  }
  next()
  set page(numbering: "1", number-align: center + bottom)
  set heading(numbering: (..nums) => if nums.pos().len() == 1 { [#numbering("1", ..nums.pos()).] } else { numbering("1.1", ..nums.pos()) }, supplement: [Kapitel])
  show heading: set text(weight: "bold")
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 2): set text(size: 12pt)
  show heading.where(level: 3): set text(size: 12pt)
  show heading.where(level: 4): set text(size: 12pt)
  show heading: set block(above: lead + 8pt, below: lead, sticky: true)
  let part(title, content, outlined: true) = {
    next()
    heading(level: 1, numbering: none, outlined: outlined, title)
    content
  }
  let optional(title, slot, private: false) = {
    if has(slot) and (named or not private) { part(title, s(slot)) }
  }
  optional([Zusammenfassung], "abstract")
  optional([Abstract], "abstract-en")
  context if query(heading).any(h => h.outlined) {
    part([Inhaltsverzeichnis], outline(title: none, depth: 4), outlined: false)
  }
  context if query(figure.where(kind: image)).len() > 0 {
    part([Abbildungsverzeichnis], outline(title: none, target: figure.where(kind: image)))
  }
  context if query(figure.where(kind: table)).len() > 0 {
    part([Tabellenverzeichnis], outline(title: none, target: figure.where(kind: table)))
  }
  optional([Abkürzungsverzeichnis], "symbols")
  next()
  set figure(numbering: "1", gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [Abb.])
  show figure.where(kind: table): set figure(supplement: [Tab.])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set figure.caption(separator: [: ])
  show figure.caption: set text(size: 10pt)
  show figure.caption: set par(leading: 4pt, spacing: 4pt, first-line-indent: 0pt)
  show figure: set block(above: lead, below: lead)
  set math.equation(numbering: "(1)", supplement: [Gleichung])
  set footnote.entry(gap: 4pt, clearance: 12pt, separator: line(length: 33%, stroke: .4pt))
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
  show table.cell: set par(leading: 4pt, spacing: 4pt, first-line-indent: 0pt)
  show table.cell: set text(size: 10pt)
  show quote.where(block: true): set par(leading: 3pt, spacing: 3pt)
  show quote.where(block: true): set text(size: 10pt)
  s("body")
  if has("bibliography") {
    part([Literaturverzeichnis], render-bib(s("bibliography"), size: 12pt, leading: lead, hanging-indent: 1.25em))
  }
  if has("appendix") {
    next()
    counter(heading).update(0)
    set heading(numbering: (..nums) => [Anhang #numbering("A.1", ..nums.pos())], supplement: [Anhang])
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
    } else {
      heading(level: 1)[Anhang]
      a
    }
  }
  optional([Danksagung], "acknowledgements", private: true)
  let signature(label: "Unterschrift") = {
    v(28pt)
    grid(columns: (1fr, 1fr), column-gutter: 15mm, align: left + top,
      g("submission_date"), [],
      line(length: 100%, stroke: .5pt), line(length: 100%, stroke: .5pt),
      [Datum], label)
  }
  let check(selected, body) = {
    grid(columns: (15pt, 1fr), column-gutter: 5pt, align: left + top,
      box(width: 10pt, height: 10pt, stroke: .5pt, align(center + horizon, if selected { text(size: 8pt)[×] } else { [] })), body)
  }
  if named and not doctoral {
    part([Eidesstattliche Versicherung], {
      if has("declaration") { s("declaration") } else {
        [Hiermit versichere ich an Eides statt, dass ich die vorliegende Arbeit selbstständig und ohne die Benutzung anderer als der angegebenen Hilfsmittel angefertigt habe. Alle Stellen, die wörtlich oder sinngemäß aus veröffentlichten und nicht veröffentlichten fremden Quellen, Forschungstexte bzw. Medien entnommen wurden, einschließlich mittels KI-Tools generierter Inhalte, sind als solche kenntlich gemacht. Die Arbeit ist in gleicher oder ähnlicher Form im Rahmen einer anderen Prüfung noch nicht vorgelegt worden.]
      }
      signature()
    })
  }
  if named and not doctoral and (has("ai-documentation") or has("biography")) {block(width:100%,above:6pt,below:6pt,[Die gesonderten Formulare zur KI-Dokumentation und zum Lebenslauf gehören zur Dissertation. Wählen Sie die Promotionsarbeit; für andere Abschlüsse nutzen Sie gegebenenfalls den Anhang.])}
  if named and doctoral {
    part([Erklärungen (gem. § 6 der Promotionsordnung)], {
      set text(size: 11pt)
      set par(leading: 3pt, spacing: 3pt)
      grid(columns: (39mm, 1fr), row-gutter: 6pt, align: left + top,
        [Promovend:in:], names, [Fach:], g("programme"), [Titel der Dissertation:], meta.title)
      v(12pt)
      let prior = g("prior_attempt")
      check(prior == "none", [Ich habe bisher noch keinen Versuch zum Erwerb eines Doktortitels einer Philosophischen oder einer anderen Fakultät unternommen und befinde mich in keinem schwebenden Verfahren.])
      v(8pt)
      check(prior in ("success", "failed", "ongoing"), [Ich habe einen Versuch zum Erwerb eines Doktortitels einer Philosophischen oder einer anderen Fakultät unternommen:])
      pad(left: 18pt, {
        check(prior == "success", [Das Verfahren war erfolgreich])
        check(prior == "failed", [Das Verfahren war erfolglos])
        check(prior == "ongoing", [Das Verfahren ist noch nicht abgeschlossen])
        [Entsprechende Unterlagen habe ich beigefügt.]
      })
      signature(label: "Unterschrift Promovend:in")
      v(16pt)
      if has("declaration") { s("declaration") } else {
        [Ich versichere eidesstattlich, dass ich die von mir vorgelegte Dissertation selbständig und ohne unzulässige Hilfe angefertigt, die benutzten Quellen und Hilfsmittel vollständig angegeben und die Stellen der Dissertation einschließlich Tabellen, Karten und Abbildungen, die anderen fremden Werken im Wortlaut oder dem Sinn nach entnommen sind, in jedem Einzelfall als Entlehnung kenntlich gemacht habe; dass diese Dissertation noch keiner anderen Fakultät oder Hochschule zur Prüfung vorgelegen hat; dass sie, gegebenenfalls abgesehen von einer durch die Vorsitzende oder den Vorsitzenden des Promotionsausschusses nach Rücksprache mit der Betreuerin beziehungsweise dem Betreuer vorab genehmigten Teilpublikation, noch nicht veröffentlicht worden ist sowie dass ich eine solche Veröffentlichung vor Abschluss des Promotionsverfahrens nicht vornehmen werde. Die Bestimmungen in §§ 20 und 21 der Promotionsordnung sind mir bekannt. Die von mir vorgelegte Dissertation ist betreut worden von:]
      }
      parbreak()
      if g("advisor") != "" { g("advisor") }
      line(length: 65%, stroke: .5pt)
      [Name Erstbetreuer:in]
      signature(label: "Unterschrift Promovend:in")
    })
    part([Dokumentation genutzter KI-Anwendungen], {
      set text(size: 11pt)
      set par(leading: 3pt, spacing: 3pt)
      [Bei der Anfertigung meiner Dissertation habe ich KI-Anwendungen genutzt.]
      check(g("ai_used") == "yes", [Ja])
      check(g("ai_used") == "no", [Nein])
      v(10pt)
      [Die Nutzung der KI-Anwendungen wurde mit den betreuenden Personen abgestimmt.]
      check(g("ai_agreed") == "yes", [Ja])
      check(g("ai_agreed") == "no", [Nein])
      v(10pt)
      text(weight: "bold", [Auflistung der verwendeten KI-Anwendungen])
      if has("ai-documentation") {
        set table(align: left + top)
        show table.cell: set table.cell(align: left + top)
        s("ai-documentation")
      } else {
        table(columns: (1fr, 1fr, 1.2fr, 1.2fr), stroke: .4pt, align: left + top, inset: 6pt,
          table.header([KI-Anwendung (Version und Anbieter)], [Zweck der Nutzung], [Benutzt in folgenden Teilen der Arbeit], [Bemerkungen zur Nutzung]),
          ..range(6).map(_ => ([], [], [], [])).flatten())
      }
      v(12pt)
      [Ich versichere hiermit die Vollständigkeit und Richtigkeit der Angaben zur Nutzung von KI-Anwendungen.]
      parbreak()
      [Für den Fall, dass KI-Anwendungen bei der Anfertigung der Dissertation genutzt wurden, versichere ich, dass die Eigenständigkeit der wissenschaftlichen Leistung hiervon nicht beeinträchtigt ist. Ich versichere weiterhin die Einhaltung der Leitlinien guter wissenschaftlicher Praxis, auch im Hinblick auf die Nutzung von KI-basierten text- und inhaltgenerierenden Hilfsmitteln.]
      signature(label: "Unterschrift Promovend:in")
    })
    if has("biography") { part([Lebenslauf], { s("biography"); signature() }) }
  }
}
