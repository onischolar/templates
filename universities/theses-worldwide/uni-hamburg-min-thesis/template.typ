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
  let degree-label = if degree == "bachelor" { [Bachelorarbeit] } else if doctoral { [Dissertation zur Erlangung des Doktorgrades] } else { [Masterarbeit] }
  let lead = 6.4pt
  let next() = pagebreak(weak: true)
  set document(title: meta.title, author: if named { meta.authors.map(a => a.name) } else { () })
  set text(font: latin-serif, lang: "de", size: 13pt, top-edge: 1em, bottom-edge: 0pt, fill: black)
  set par(justify: true, leading: lead, spacing: 13pt, first-line-indent: 0pt)
  set page(paper: "a4", margin: (left: 25mm, right: 25mm, top: 23.5mm, bottom: 23.5mm), numbering: none)
  let centerline(c, size: 13pt, weight: "regular") = block(width: 100%, align(center, text(size: size, weight: weight, c)))
  {
    set par(justify: false, leading: 4pt, spacing: 4pt)
    if doctoral {
      v(4cm)
      centerline(meta.title, size: 16pt)
      v(2cm)
      centerline(degree-label)
      centerline([an der Fakultät für Mathematik, Informatik und Naturwissenschaften])
      centerline([Fachbereich #g("department", d: "Informatik")])
      centerline([der Universität Hamburg])
      v(18pt)
      if names not in ("", none, []) { centerline([vorgelegt von #names]) }
      v(18pt)
      centerline([Hamburg#if named and g("submission_year") != "" { [, #g("submission_year")] }])
    } else {
      centerline([Universität Hamburg], size: 16pt)
      centerline([MIN-Fakultät · Fachbereich Informatik])
      v(2fr)
      centerline(meta.title, size: 18pt, weight: "bold")
      v(18pt)
      centerline(degree-label, size: 14pt)
      if g("programme") != "" { centerline(g("programme")) }
      v(2fr)
      let rows = if named {(
        if names not in ("", none, []) { ([Name:], names) },
        if g("student_id") != "" { ([Matrikel-Nr.:], g("student_id")) },
        if g("advisor") != "" { ([Erstgutachter:in:], g("advisor")) },
        if g("second_advisor") != "" { ([Zweitgutachter:in:], g("second_advisor")) },
      ).filter(x => x != none) } else { () }
      if rows.len() > 0 { grid(columns: (42mm, 1fr), align: left + top, column-gutter: 4mm, row-gutter: 6pt, ..rows.flatten()) }
      v(1fr)
      if named and g("submission_date") != "" { centerline([Hamburg, #g("submission_date")]) }
    }
  }
  if doctoral and named {
    next()
    v(1fr)
    grid(columns: (42mm, 1fr), align: left + top, column-gutter: 4mm, row-gutter: 6pt,
      [Erstgutachter:in:], g("advisor"),
      [Zweitgutachter:in:], g("second_advisor"))
  }
  next()
  set page(numbering: "I", number-align: right + bottom, footer-descent: 50%)
  set heading(numbering: "1.1", supplement: [Kapitel])
  show heading: set text(weight: "bold", size: 13pt)
  show heading: set block(sticky: true, above: lead, below: lead)
  show heading.where(level: 1): set text(size: 15pt)
  let plain(t, listed: true) = heading(level: 1, numbering: none, outlined: listed, t)
  let part(t, c, listed: true) = { next(); plain(t, listed: listed); c }
  if has("abstract") { 
    part([Zusammenfassung], s("abstract"))
    if meta.keywords_list.len() > 0 { parbreak(); [*Schlüsselwörter:* #meta.keywords_list.join("; ")] }
  }
  if has("abstract-en") {
    part([Abstract], s("abstract-en"))
    if meta.keywords_en_list.len() > 0 { parbreak(); [*Keywords:* #meta.keywords_en_list.join("; ")] }
  }
  if named and has("acknowledgements") { part([Danksagung], s("acknowledgements")) }
  context if query(heading.where(outlined: true)).len() > 0 {
    part([Inhaltsverzeichnis], outline(title: none, depth: 4), listed: false)
  }
  let listings(title, target) = context if query(target).len() > 0 {
    part(title, outline(title: none, target: target))
  }
  listings([Abbildungsverzeichnis], figure.where(kind: image, outlined: true))
  listings([Tabellenverzeichnis], figure.where(kind: table, outlined: true))
  if has("symbols") { part([Abkürzungsverzeichnis], s("symbols")) }
  next()
  set page(numbering: "1", number-align: right + bottom)
  counter(page).update(1)
  counter(heading).update(0)
  set figure(numbering: "1", gap: 8pt)
  show figure.where(kind: image): set figure(supplement: [Abb.])
  show figure.where(kind: table): set figure(supplement: [Tab.])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set figure.caption(separator: [: ])
  show figure.caption: set text(size: 11pt)
  show figure.caption: set par(leading: 1pt, spacing: 1pt)
  show figure.caption: c => block(width: 100%, sticky: c.position == top, align(left, c))
  show figure: set block(above: lead, below: lead)
  set math.equation(numbering: "(1)", supplement: [Gleichung])
  set table(align: left + top)
  show table.cell: set par(leading: 1pt, spacing: 1pt)
  show table.cell: set text(size: 11pt)
  set footnote.entry(gap: 4pt, clearance: 14pt, separator: line(length: 33%, stroke: .4pt))
  show footnote.entry: set text(size: 11pt)
  show footnote.entry: set par(leading: 1pt, spacing: 1pt)
  show quote.where(block: true): set par(leading: 1pt, spacing: 1pt)
  s("body")
  if has("bibliography") { part([Literaturverzeichnis], render-bib(s("bibliography"), size: 13pt, leading: lead, hanging-indent: 1.25em)) }
  if has("appendix") {
    next()
    counter(heading).update(0)
    set heading(numbering: (..n) => [Anhang #numbering("A.1", ..n.pos())], supplement: [Anhang])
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
  if named and not doctoral and has("publications") {block(width:100%,above:6pt,below:6pt,[Vorveröffentlichungen werden in der Dissertation ausgegeben. Wählen Sie die Promotionsarbeit.])}
  if doctoral and named and has("publications") { part([Vorveröffentlichungen], s("publications")) }
  if has("ai-documentation") { part([Dokumentation der verwendeten KI], s("ai-documentation")) }
  if named {
    next()
    plain([Eidesstattliche Versicherung], listed: true)
    if has("declaration") { s("declaration") } else if doctoral {
      [Hiermit versichere ich an Eides statt, die vorliegende Dissertationsschrift selbst verfasst und keine anderen als die angegebenen Hilfsmittel und Quellen benutzt zu haben.]
      parbreak()
      [Sofern im Zuge der Erstellung der vorliegenden Dissertationsschrift generative Künstliche Intelligenz (gKI) basierte elektronische Hilfsmittel verwendet wurden, versichere ich, dass meine eigene Leistung im Vordergrund stand und dass eine vollständige Dokumentation aller verwendeten Hilfsmittel gemäß der Guten wissenschaftlichen Praxis vorliegt. Ich trage die Verantwortung für eventuell durch die gKI generierte fehlerhafte oder verzerrte Inhalte, fehlerhafte Referenzen, Verstöße gegen das Datenschutz- und Urheberrecht oder Plagiate.]
    } else {
      let course = if degree == "bachelor" { "Bachelorstudiengang" } else { "Masterstudiengang" }
      [Hiermit versichere ich an Eides statt, dass ich die vorliegende Arbeit im #course Informatik selbstständig verfasst und keine anderen als die angegebenen Hilfsmittel – insbesondere keine im Quellenverzeichnis nicht benannten Internet-Quellen – benutzt habe. Alle Stellen, die wörtlich oder sinngemäß aus Veröffentlichungen entnommen wurden, sind als solche kenntlich gemacht. Ich versichere weiterhin, dass ich die Arbeit vorher nicht in einem anderen Prüfungsverfahren eingereicht habe. Sofern im Zuge der Erstellung der vorliegenden Abschlussarbeit generative Künstliche Intelligenz (gKI) basierte elektronische Hilfsmittel verwendet wurden, versichere ich, dass meine eigene Leistung im Vordergrund stand und dass eine vollständige Dokumentation aller verwendeten Hilfsmittel gemäß der Guten Wissenschaftlichen Praxis vorliegt. Ich trage die Verantwortung für eventuell durch die gKI generierte fehlerhafte oder verzerrte Inhalte, fehlerhafte Referenzen, Verstöße gegen das Datenschutz- und Urheberrecht oder Plagiate.]
    }
    let signature() = {
      v(20pt)
      grid(columns: (1fr, 1fr), column-gutter: 12mm, align: left + top,
        [Hamburg#if g("submission_date") != "" { [, #g("submission_date")] }], [],
        line(length: 100%, stroke: .5pt), line(length: 100%, stroke: .5pt),
        [Ort, Datum], [Unterschrift])
    }
    signature()
    if doctoral and g("printed_copy") == "yes" {
      v(12pt)
      [Ich versichere, dass das vorliegende Exemplar und die beim zuständigen Fach-Promotionsausschuss eingereichten elektronischen und ausgedruckten Exemplare identisch sind.]
      signature()
    }
    if not doctoral and g("publication_consent") == "yes" {
      v(12pt)
      [Ich stimme der Einstellung der Arbeit in die Bibliothek des Fachbereichs Informatik zu.]
      signature()
    }
  }
}
