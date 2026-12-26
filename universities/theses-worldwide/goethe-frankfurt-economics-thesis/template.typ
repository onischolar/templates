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
  let degree-label = if degree == "bachelor" { [Bachelorarbeit] } else if doctoral { [Dissertation] } else { [Masterarbeit] }
  let next() = pagebreak(weak: true)
  let lead = 8.7pt
  set document(title: meta.title, author: if named { meta.authors.map(a => a.name) } else { () })
  set text(font: latin-serif, lang: "de", size: 12pt, top-edge: 1em, bottom-edge: 0pt, fill: black)
  set par(justify: true, leading: lead, spacing: lead, first-line-indent: 0pt)
  set page(paper: "a4", margin: (inside: 3cm, outside: 4cm, top: 3cm, bottom: 2cm), numbering: none)
  let centerline(c, size: 12pt, weight: "regular") = block(width: 100%, align(center, text(size: size, weight: weight, c)))
  {
    set par(justify: false, leading: 4pt, spacing: 4pt)
    v(2cm)
    centerline(meta.title, size: 18pt, weight: "bold")
    v(18pt)
    centerline(degree-label, size: 14pt, weight: "bold")
    v(1fr)
    if doctoral {
      centerline([zur Erlangung des Grades Doctor rerum politicarum (Dr. rer. pol.)])
      v(16pt)
      centerline([am Fachbereich Wirtschaftswissenschaften])
      centerline([der Johann Wolfgang Goethe-Universität Frankfurt am Main])
      v(1fr)
      if names not in (none, "") {
        centerline([vorgelegt von])
        centerline(names, size: 14pt)
      }
    } else {
      if named and g("advisor") != "" {
        centerline([Themensteller:in])
        centerline(g("advisor"))
      }
      centerline([Fachbereich Wirtschaftswissenschaften])
      centerline([Goethe-Universität Frankfurt am Main])
      v(1fr)
      let rows = if named {(
        if names not in (none, "") { ([Vorgelegt von:], names) },
        if g("student_id") != "" { ([Matrikelnummer:], g("student_id")) },
        if g("programme") != "" { ([Studiengang:], g("programme")) },
        if g("semester") != "" { ([Fachsemester:], g("semester")) },
        if g("birthdate") != "" { ([Geburtsdatum:], g("birthdate")) },
        if g("address") != "" { ([Anschrift:], g("address")) },
        if g("phone") != "" { ([Telefon:], g("phone")) },
        if g("email") != "" { ([E-Mail:], g("email")) },
      ).filter(x => x != none) } else { () }
      if rows.len() > 0 {
        grid(columns: (36mm, 1fr), column-gutter: 5mm, row-gutter: 3pt, align: left + top, ..rows.flatten())
      }
    }
    v(1fr)
    if named { centerline([Frankfurt am Main#if g("submission_date") != "" { [, #g("submission_date")] }]) }
    v(10pt)
  }
  next()
  set page(numbering: "I", number-align: center + bottom, footer-descent: 60%)
  set heading(numbering: "1.1", supplement: [Kapitel])
  show heading: set text(weight: "bold", size: 12pt)
  show heading: set block(sticky: true, above: lead, below: lead)
  show heading.where(level: 1): set text(size: 14pt)
  let plain(t, listed: true) = heading(level: 1, numbering: none, outlined: listed, t)
  let part(t, c, listed: true) = { next(); plain(t, listed: listed); c }
  context if query(heading.where(outlined: true)).len() > 0 {
    part([Inhaltsverzeichnis], outline(title: none, depth: 4), listed: false)
  }
  let listings(title, target) = context if query(target).len() > 0 {
    part(title, outline(title: none, target: target))
  }
  listings([Abbildungsverzeichnis], figure.where(kind: image, outlined: true))
  listings([Tabellenverzeichnis], figure.where(kind: table, outlined: true))
  if has("symbols") { part([Abkürzungs- und Symbolverzeichnis], s("symbols")) }
  let appendix-target = heading.where(supplement: [Anhang], level: 1)
  listings([Anhangsverzeichnis], appendix-target)
  // The departmental BA/MA sequence starts the contents on II. A supplied
  // summary is kept after the front lists, rather than creating a new title leaf.
  if has("abstract") { part([Zusammenfassung], s("abstract")) }
  if has("abstract-en") { part([Abstract], s("abstract-en")) }
  if named and doctoral and has("acknowledgements") { part([Danksagung], s("acknowledgements")) }
  next()
  set page(numbering: "1", number-align: center + bottom)
  counter(page).update(1)
  counter(heading).update(0)
  set figure(numbering: "1", gap: 8pt)
  show figure.where(kind: image): set figure(supplement: [Abb.])
  show figure.where(kind: table): set figure(supplement: [Tab.])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set figure.caption(separator: [: ])
  show figure.caption: set text(size: 10pt)
  show figure.caption: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
  show figure: set block(above: lead, below: lead)
  // Compact illustrations occupy a top/bottom location; native breakable
  // figures and long tables remain naturally paginated.
  show figure: f => context {
    if f.kind in (image, table) and f.placement == none and measure(f.body, width: 14cm).height < 8cm {
      place(bottom, float: true, clearance: lead, f)
    } else { f }
  }
  set math.equation(numbering: "(1)", supplement: [Gleichung])
  set table(align: left + top)
  show table.cell: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
  show table.cell: set text(size: 10pt)
  set footnote.entry(gap: 4pt, clearance: 14pt, separator: line(length: 33%, stroke: .4pt))
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
  show quote.where(block: true): set par(leading: 3pt, spacing: 3pt)
  {
    set par(spacing: lead + 6pt)
    show heading: set block(above: lead + 8pt, below: lead, sticky: true)
    s("body")
  }
  if has("appendix") {
    set par(spacing: lead + 6pt)
    show heading: set block(above: lead + 8pt, below: lead, sticky: true)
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
    } else {
      heading(level: 1)[Anhang]
      a
    }
  }
  if has("bibliography") {
    part([Literaturverzeichnis], render-bib(s("bibliography"), size: 12pt, leading: lead, hanging-indent: 1.25em))
  }
  if has("ai-documentation") {
    part([Verzeichnis der verwendeten KI], s("ai-documentation"))
  }
  if not doctoral and named and has("acknowledgements") {
    part([Danksagung], s("acknowledgements"), listed: false)
  }
  if named {
    next()
    plain(if doctoral { [Erklärung] } else { [Eigenständigkeitserklärung] }, listed: false)
    if has("declaration") { s("declaration") } else if doctoral {
      [Ich habe die vorgelegte Dissertation selbst verfasst und dabei nur die von mir angegebenen Quellen und Hilfsmittel benutzt. Alle Textstellen, die wörtlich oder sinngemäß aus veröffentlichten oder nicht veröffentlichten Schriften entnommen sind, sowie alle Angaben, die auf mündlichen Auskünften beruhen, sind als solche kenntlich gemacht.]
    } else {
      [Ich versichere hiermit, dass ich die vorliegende Arbeit selbständig und ohne Benutzung anderer als der angegebenen Quellen und Hilfsmittel verfasst habe. Wörtlich übernommene Sätze oder Satzteile sind als Zitat belegt, Visualisierungen und andere Anlehnungen, hinsichtlich Aussage und Umfang, unter Quellenangabe kenntlich gemacht. Die Arbeit hat in gleicher oder ähnlicher Form noch keiner Prüfungsbehörde vorgelegen und ist nicht veröffentlicht. Sie wurde nicht, auch nicht auszugsweise, für eine andere Prüfungs- oder Studienleistung verwendet. Zudem versichere ich, dass die von mir abgegebenen schriftlichen (gebundenen) Versionen der vorliegenden Arbeit mit der abgegebenen elektronischen Version inhaltlich übereinstimmen.]
      parbreak()
      [Darüber hinaus bin ich mir bewusst, dass die Nutzung maschinell generierter Inhalte keine Garantie für die Qualität von Inhalten und Text gewährleistet. Ich versichere, dass ich mich generierender Künstliche Intelligenz-Tools (KI-Tools) lediglich als Hilfsmittel bedient habe und in der vorliegenden Arbeit mein gestalterischer Einfluss überwiegt. Des Weiteren versichere ich, sämtliche Textpassagen, Visualisierungen, Datengenerierungen, Datentransformationen und jeder sonstige inhaltlich wesentliche Beitrag, welche/r unter Zuhilfenahme KI-gestützter Programme verfasst wurde/n, entsprechend gekennzeichnet sowie mit einem Hinweis auf das verwendete KI-gestützte Programm versehen zu haben. Ich versichere, dass ich keine KI-gestützten Programme verwendet habe, deren Nutzung der Prüfer / die Prüferin nachweisbar ausgeschlossen hat. Ich habe die „Handreichung für Studierende zum Umgang mit KI-gestützten Programmen“ zur Kenntnis genommen.]
    }
    v(20pt)
    grid(columns: (1fr, 1fr), column-gutter: 12mm, align: left + top,
      g("submission_date"), [],
      line(length: 100%, stroke: .5pt), line(length: 100%, stroke: .5pt),
      [Datum], [Unterschrift])
  }
}
