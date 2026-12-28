#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, d: "") = meta.at(k, default: d)
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [])
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name).filter(n => n != "").join(", ") } else { "" }
  let degree = g("degree", d: "master")
  let doctoral = degree == "doctor"
  let kind = if doctoral { [Dissertation] } else if degree == "bachelor" { [Bachelorarbeit] } else { [Masterarbeit] }
  let lead = 6pt
  let next() = pagebreak(weak: true)
  let centered(c, size: 12pt) = block(width: 100%, align(center, text(size: size, c)))
  set document(title: meta.title, author: if named { meta.authors.map(a => a.name) } else { () })
  set page(paper: "a4", margin: (left: 30mm, right: 30mm, top: 25mm, bottom: 20mm), numbering: none)
  set text(font: latin-serif, lang: "de", size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: lead, spacing: 10pt)
  if doctoral {
    {
      set par(justify: false, leading: 5pt, spacing: 5pt)
      v(27mm)
      centered(meta.title, size: 18pt)
      v(32mm)
      centered([Dissertation], size: 15pt)
      centered([zur Erlangung des Grades])
      let dr = g("doctor_degree", d: "dr-m")
      centered(if dr == "dr-f" { [einer Doktorin der Philosophie (Dr. phil.)] } else if dr == "phd" { [eines Doctor of Philosophy (Ph. D.)] } else { [eines Doktors der Philosophie (Dr. phil.)] })
      v(12pt)
      centered([am Fachbereich Philosophie und Geisteswissenschaften])
      centered([der Freien Universität Berlin])
      v(15mm)
      if names not in (none, "") {
        centered([vorgelegt von])
        centered(names)
      }
      v(1fr)
      centered([Berlin #g("submission_year")])
    }
    if named and (g("advisor") != "" or g("second_advisor") != "" or g("defense_date") != "") {
      next()
      set par(justify: false, leading: lead, spacing: lead)
      v(35mm)
      let rows = (
        if g("advisor") != "" { ([Erstgutachter/in:], g("advisor")) },
        if g("second_advisor") != "" { ([Zweitgutachter/in:], g("second_advisor")) },
        if g("defense_date") != "" { ([Tag der Disputation:], g("defense_date")) },
      ).filter(x => x != none)
      grid(columns: (42mm, 1fr), align: left + top, row-gutter: 8pt, ..rows.flatten())
    }
  } else {
    set par(justify: false, leading: 4pt, spacing: 4pt)
    block([Freie Universität Berlin])
    block([Fachbereich Philosophie und Geisteswissenschaften])
    block([Institut für Deutsche und Niederländische Philologie])
    block(kind)
    if named and g("advisor") != "" { block([Erstgutachter/in: #g("advisor")]) }
    if named and g("second_advisor") != "" { block([Zweitgutachter/in: #g("second_advisor")]) }
    v(1fr)
    centered(meta.title, size: 16pt)
    v(1fr)
    if named {
      align(right, {
        if g("submission_date") != "" { block([Abgabedatum: #g("submission_date")]) }
        if names not in (none, "") { block(names) }
        if g("email") != "" { block(g("email")) }
        v(13pt)
        if g("semester") != "" { block(g("semester")) }
        if g("department") != "" { block(g("department")) }
        if g("student_id") != "" { block([Matr.-Nr. #g("student_id")]) }
      })
    }
  }
  next()
  set page(numbering: "1", number-align: right + bottom, footer-descent: 45%)
  set heading(numbering: "1.1", supplement: [Kapitel])
  show heading: set text(weight: "bold", size: 12pt)
  show heading: set block(sticky: true, above: lead, below: lead)
  show heading.where(level: 1): set text(size: 16pt)
  show heading.where(level: 2): set text(size: 14pt)
  let plain(t, listed: true) = heading(level: 1, numbering: none, outlined: listed, t)
  let part(t, c, listed: true) = { next(); plain(t, listed: listed); c }
  if not doctoral and has("abstract") { part([Zusammenfassung], s("abstract"), listed: false) }
  if not doctoral and has("abstract-en") { part([Abstract], s("abstract-en"), listed: false) }
  if named and has("acknowledgements") { part([Danksagung], s("acknowledgements"), listed: false) }
  context if query(heading.where(outlined: true)).len() > 0 {
    part([Inhaltsverzeichnis], outline(title: none, depth: 4), listed: false)
  }
  let listing(t, target) = context if query(target).len() > 0 { part(t, outline(title: none, target: target)) }
  listing([Abbildungsverzeichnis], figure.where(kind: image, outlined: true))
  listing([Tabellenverzeichnis], figure.where(kind: table, outlined: true))
  if has("symbols") { part([Abkürzungsverzeichnis], s("symbols")) }
  next()
  counter(heading).update(0)
  set figure(numbering: "1", gap: 7pt)
  show figure.where(kind: image): set figure(supplement: [Abbildung])
  show figure.where(kind: table): set figure(supplement: [Tabelle])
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
  show footnote.entry: set par(justify: true, leading: 2pt, spacing: 3pt, first-line-indent: 0pt)
  show quote.where(block: true): set text(size: 10pt)
  show quote.where(block: true): set par(leading: 2pt, spacing: 2pt)
  show quote.where(block: true): set block(inset: (left: 20mm, right: 20mm))
  s("body")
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
  if has("ai-documentation") { part([Dokumentation verwendeter KI-Hilfsmittel], s("ai-documentation")) }
  let manual = slots.at("bib_manual", default: none)
  let raw = slots.bib_entries
  let numeric = raw.any(e => e.label != none)
  let entries = if numeric { raw } else { raw.sorted(key: e => e.at("order", default: e.index)) }
  if manual not in (none, []) or entries.len() > 0 {
    next()
    plain([Literaturverzeichnis])
    set par(justify: true, leading: lead, spacing: lead)
    if manual not in (none, []) { manual }
    if numeric {
      oni-bib-default(mode: "hanging", entries: entries, leading: lead, hanging-indent: 1.5em)
    } else {
    let primary-keys = g("primary_sources").split(regex("[,\\s]+")).filter(k => k != "")
    let primary = entries.filter(e => e.key in primary-keys or e.id in primary-keys)
    let secondary = entries.filter(e => not (e.key in primary-keys or e.id in primary-keys))
    if primary.len() > 0 {
      plain([Primärliteratur], listed: false)
      oni-bib-default(mode: "hanging", entries: primary, leading: lead, hanging-indent: 1.5em)
    }
    if secondary.len() > 0 {
      plain([Sekundärliteratur], listed: false)
      oni-bib-default(mode: "hanging", entries: secondary, leading: lead, hanging-indent: 1.5em)
    }
    }
  }
  if not doctoral and named and (has("publications") or has("contribution") or has("biography")){block(width:100%,above:6pt,below:6pt,[Vorveröffentlichungen, Eigenanteilserklärung und Lebenslauf gehören zur Promotionsfassung. Wählen Sie die Dissertation, wenn diese zutrifft.])}
  if doctoral {
    if has("abstract") { part([Zusammenfassung], s("abstract")) }
    if has("abstract-en") { part([Abstract], s("abstract-en")) }
    if named and has("publications") { part([Liste der Vorveröffentlichungen], s("publications")) }
    if named and has("contribution") { part([Erklärung über den Eigenanteil], s("contribution")) }
    if named and has("biography") { part([Lebenslauf], s("biography")) }
  }
  if named and (names not in (none, "") or has("declaration")) {
    next()
    plain([Eigenständigkeitserklärung])
    if has("declaration") {
      s("declaration")
    } else {
      set par(justify: false, leading: 3pt, spacing: 6pt)
      set text(size: 11pt)
      grid(columns: (2fr, 1fr), align: left + top, column-gutter: 5mm, names, g("student_id"),
        line(length: 100%, stroke: .5pt), line(length: 100%, stroke: .5pt),
        [Name, Vorname (bitte Druckschrift)], [Matrikelnummer])
      v(4pt)
      [*Erklärung zur #kind*]
      [mit dem #if doctoral { [Titel] } else { [Thema] }]
      block(meta.title)
      [1. Hiermit versichere ich,]
      list(
        [dass ich die von mir vorgelegte Arbeit selbständig abgefasst habe, und],
        if doctoral { [dass ich keine weiteren Hilfsmittel verwendet habe als diejenigen, die im Vorfeld explizit zugelassen und von mir angegeben wurden, und] } else { [dass ich keine weiteren Hilfsmittel verwendet habe als diejenigen, die im Vorfeld explizit von meinen Prüfer\*innen zugelassen und von mir angegeben wurden, und] },
        [dass ich die Stellen der Arbeit, die dem Wortlaut oder dem Sinn nach anderen Werken (dazu zählen auch Internetquellen) entnommen sind, unter Angabe der Quelle kenntlich gemacht wurden, und],
        ..if doctoral { ([dass die Arbeit nicht schon einmal in einem früheren Promotionsverfahren angenommen oder abgelehnt wurde.],) } else { (
          [dass ich Stellen der Arbeit, die dem Wortlaut oder dem Sinn nach KI-basierten Tools (insbesondere Textgeneratoren) entnommen sind, unter Angabe der Quelle kenntlich mache, die genutzten Tools im Anhang der Arbeit dokumentiere und die Art der Nutzung angebe, und],
          [dass ich die vorliegende Arbeit noch nicht für andere Prüfungen eingereicht habe.]
        ) }
      )
      [2. Mir ist bewusst,]
      if doctoral {
        list([dass Verstöße gegen die Grundsätze der Selbstständigkeit als Täuschung betrachtet und entsprechend der Promotionsordnung geahndet werden.])
      } else {
        list(
          [dass ich diese Prüfung nicht bestanden habe, wenn ich die mir bekannte Frist für die Einreichung meiner Arbeit versäume,],
          [dass ich, sofern ich zur Erstellung dieser Arbeit KI-basierter Tools verwendet habe, die Verantwortung für eventuell durch die KI generierte fehlerhafte oder verzerrte (bias) Inhalte, fehlerhafte Referenzen, Verstöße gegen das Datenschutz- und Urheberrecht oder Plagiate trage,],
          [dass ich im Falle eines Täuschungsversuchs diese Prüfung nicht bestanden habe, und],
          [dass ich im Falle eines schwerwiegenden Täuschungsversuchs ggf. die Gesamtprüfung endgültig nicht bestanden habe und in diesem Studiengang bzw. Studienangebot nicht mehr weiter studieren darf.]
        )
      }
      v(25pt)
      grid(columns: (1fr, 1fr), align: left + top, column-gutter: 10mm, g("submission_date"), [],
        line(length: 100%, stroke: .5pt), line(length: 100%, stroke: .5pt),
        [Ort, Datum], [Unterschrift])
    }
  }
}
