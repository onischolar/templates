#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, d: "") = meta.at(k, default: d)
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [])
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name).filter(n => n != "").join(", ") } else { "" }
  let has-name = names not in ("", none, [])
  let degree = g("degree", d: "master")
  let doctoral = degree == "doctor"
  let approved = doctoral and g("doctoral_stage", d: "submitted") == "approved"
  let degree-label = if degree == "bachelor" { [Bachelorarbeit] } else { [Masterarbeit] }
  let degree-form = g("doctoral_title", d: "ing-m")
  let doctor-title = if degree-form == "ing-f" { [einer Doktorin der Ingenieurwissenschaften] } else if degree-form == "nat-f" { [einer Doktorin der Naturwissenschaften] } else if degree-form == "nat-m" { [eines Doktors der Naturwissenschaften] } else { [eines Doktors der Ingenieurwissenschaften] }
  let next() = pagebreak(weak: true)
  let lead = 8.7pt
  let chapter = state("rwth-mechanical-chapter", "")
  let item-number(n) = {
    let c = chapter.get()
    if c == "" { str(n) } else { [#c.#n] }
  }
  set document(title: meta.title, author: if named { meta.authors.map(a => a.name) } else { () })
  set text(font: latin-serif, lang: "de", size: 12pt, top-edge: 1em, bottom-edge: 0pt, fill: black)
  set par(justify: true, leading: lead, spacing: lead, first-line-indent: 0pt)
  set page(paper: "a4", margin: (left: 30mm, right: 25mm, top: 25mm, bottom: 25mm), numbering: none)
  let centered(c, size: 12pt, weight: "regular") = block(width: 100%, align(center, text(size: size, weight: weight, c)))
  {
    set par(justify: false, leading: 4pt, spacing: 4pt)
    if doctoral {
      v(26mm)
      centered(meta.title, size: 16pt, weight: "bold")
      if g("title_en") != "" { centered(g("title_en"), size: 14pt) }
      v(28mm)
      if approved {
        centered([Von der Fakultät für Maschinenwesen der Rheinisch-Westfälischen Technischen Hochschule Aachen zur Erlangung des akademischen Grades #doctor-title genehmigte Dissertation])
      } else {
        centered([Der Fakultät für Maschinenwesen der Rheinisch-Westfälischen Technischen Hochschule Aachen vorgelegte Dissertation zur Erlangung des akademischen Grades #doctor-title])
      }
      v(15mm)
      if has-name {
        centered(if approved { [vorgelegt von] } else { [von] })
        centered(names)
      }
      if approved and named {
        v(28mm)
        let reviewers = (g("advisor"),g("second_advisor")).filter(x => x != "")
        if reviewers.len() > 0 {
          grid(columns: (34mm, 1fr), align: left + top, row-gutter: 3pt,
            [Berichter/in:], reviewers.map(x => [#x]).join(linebreak()))
        }
        v(10pt)
        if g("defense_date") != "" { [Tag der mündlichen Prüfung: #g("defense_date")] }
        v(10pt)
        [Diese Dissertation ist auf den Internetseiten der Universitätsbibliothek online verfügbar.]
      }
    } else {
      set text(font: latin-sans, size: 12pt)
      v(13mm)
      [Diese Arbeit wurde vorgelegt #if named and g("institute") != "" { [am #g("institute")] } else { [an der Fakultät für Maschinenwesen] }]
      v(13mm)
      block(width: 100%, text(size: 15pt, weight: "bold", meta.title))
      v(10mm)
      degree-label
      v(20mm)
      if has-name { [von]; linebreak(); names }
      if named and g("student_id") != "" { v(4mm); [Matrikelnummer: #g("student_id")] }
      v(15mm)
      if named and g("advisor") != "" { [1. Prüfer/in: #g("advisor")] }
      if named and g("second_advisor") != "" { parbreak(); [2. Prüfer/in: #g("second_advisor")] }
      v(15mm)
      if named and g("submission_date") != "" { [Datum: #g("submission_date")] }
      v(1fr)
      [RWTH Aachen University · Fakultät für Maschinenwesen]
    }
  }
  next()
  set page(numbering: "I", number-align: right + bottom)
  set heading(numbering: "1.1", supplement: [Kapitel])
  show heading: set text(weight: "bold", size: 12pt)
  show heading: set block(sticky: true, above: lead, below: lead)
  show heading.where(level: 1): set text(size: 14pt)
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
  if has("symbols") { part([Abkürzungs- und Symbolverzeichnis], s("symbols")) }
  next()
  set page(numbering: "1", number-align: right + bottom)
  counter(page).update(1)
  counter(heading).update(0)
  set figure(numbering: item-number, gap: 8pt)
  show figure.where(kind: image): set figure(supplement: [Abb.])
  show figure.where(kind: table): set figure(supplement: [Tab.])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set figure.caption(separator: [: ])
  show figure.caption: set text(size: 10pt)
  show figure.caption: set par(leading: 3pt, spacing: 3pt)
  show figure.caption: c => block(width: 100%, sticky: c.position == top, align(left, c))
  show figure: set block(above: lead, below: lead)
  set math.equation(numbering: n => [(#item-number(n))], supplement: [Gleichung])
  set table(align: left + top)
  show table.cell: set par(leading: 3pt, spacing: 3pt)
  show table.cell: set text(size: 10pt)
  set footnote.entry(gap: 4pt, clearance: 14pt, separator: line(length: 33%, stroke: .4pt))
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 3pt, spacing: 3pt)
  let chapter-start(h) = {
    next()
    if h.numbering != none {
      chapter.update(numbering(h.numbering, counter(heading).at(h.location()).first()))
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    h
  }
  {
    show heading.where(level: 1): chapter-start
    set par(spacing: lead + 6pt)
    show heading: set block(above: lead + 8pt, below: lead, sticky: true)
    s("body")
  }
  if has("bibliography") { part([Literaturverzeichnis], render-bib(s("bibliography"), size: 12pt, leading: lead, hanging-indent: 1.5em)) }
  if has("appendix") {
    set par(spacing: lead + 6pt)
    show heading: set block(above: lead + 8pt, below: lead, sticky: true)
    next()
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: [Anhang])
    show heading.where(level: 1): chapter-start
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
  if named and not doctoral and has("publications") {block(width:100%,above:6pt,below:6pt,[Vorveröffentlichungen und eigene Beiträge werden in der Dissertation ausgegeben. Wählen Sie den entsprechenden Doktorgrad.])}
  if doctoral and named and has("publications") { part([Vorveröffentlichungen und eigene Beiträge], s("publications")) }
  if has("ai-documentation") { part([Dokumentation der verwendeten KI], s("ai-documentation")) }
  if named and has("declaration") { part([Erklärung], s("declaration")) }
}
