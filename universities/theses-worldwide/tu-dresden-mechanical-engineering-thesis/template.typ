#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [])
  let named = not meta.is_blind
  let authors = if named { meta.authors.map(a => a.name).filter(x => x != "" and x != none).join(", ") } else { "" }
  let degree = get("degree", default: "diplom")
  let doctor = degree == "doctor"
  let approved = get("publication_stage") == "approved"
  let kind = if degree == "bachelor" { "Bachelorarbeit" } else if degree == "master" { "Masterarbeit" } else if doctor { "Dissertation" } else { "Diplomarbeit" }
  let next() = pagebreak(weak: true)
  let c(body, size: 12pt, bold: false) = block(width: 100%, align(center, text(size: size, weight: if bold {"bold"} else {"regular"}, body)))
  let h0(t, listed: true) = heading(level: 1, numbering: none, outlined: listed, t)
  let part(t, body, listed: true) = { next(); h0(t, listed: listed); body }
  let book = if doctor { latin-serif } else { ("Univers 45 Light",) + latin-sans }
  let body-size = if doctor { 12pt } else { 11pt }
  let lead = if doctor { 6pt } else { 8.5pt }
  let running() = context {
    counter(footnote).update(0)
    align(center, text(size: 10pt, counter(page).display()))
  }
  set document(title: meta.title, author: if named {meta.authors.map(a=>a.name)} else {()})
  set page(paper: "a4", margin: (top: 25mm, bottom: 30mm, left: 30mm, right: 20mm), numbering: none, header-ascent: 40%)
  set text(font: book, lang: "de", region: "DE", size: body-size, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: false, leading: lead, spacing: lead + 6pt)
  if doctor {
    v(20mm)
    c(meta.title, size: 20pt, bold: true)
    v(24mm)
    c([Von der Fakultät Maschinenwesen der])
    c([Technischen Universität Dresden])
    v(14pt)
    c([zur Erlangung des akademischen Grades])
    v(14pt)
    c(if get("doctor_degree") == "phd" {[Doctor of Philosophy (Ph. D.)]} else {[Doktoringenieur (Dr.-Ing.)]}, size: 15pt)
    v(12pt)
    c(if approved {[angenommene Dissertation]} else {[Dissertation]})
    if named {
      v(20mm)
      c([vorgelegt von])
      c(authors, size: 16pt, bold: true)
    }
    v(1fr)
    c([Dresden #get("submission_year")])
    if named and (approved or get("advisor") != "") {
      next()
      v(50mm)
      if get("submission_date") != "" {[Tag der Einreichung: #get("submission_date")]; parbreak()}
      if get("chair") != "" { [Vorsitzender der Promotionskommission: #get("chair")]; parbreak() }
      if get("advisor") != "" { [1. Gutachter/in: #get("advisor")]; parbreak() }
      if get("second_advisor") != "" { [2. Gutachter/in: #get("second_advisor")]; parbreak() }
      if get("third_advisor") != "" { [3. Gutachter/in: #get("third_advisor")]; parbreak() }
      if approved and get("defense_date") != "" { [Tag der Verteidigung: #get("defense_date")] }
    }
  } else {
    v(0mm)
    text(size: 12pt, weight: "bold")[Technische Universität Dresden]
    linebreak()
    text(size: 10pt)[#strong[Fakultät Maschinenwesen] Institut für Technische Logistik und Arbeitssysteme]
    linebreak()
    text(size: 10pt)[Professur für Arbeitswissenschaft]
    v(111mm)
    if named { text(size: 12pt, authors); parbreak() }
    text(size: 33pt, weight: "bold", upper(kind))
    parbreak()
    text(size: 18pt, weight: "bold", meta.title)
    parbreak()
    text(size: 12pt)[Dresden#if get("submission_year") != "" {[, #get("submission_year")]}]
    next()
    v(20mm)
    c([Die #kind], size: 16pt)
    if degree == "diplom" {
      v(6pt)
      c([zur Erlangung des akademischen Grades], size: 16pt)
      v(6pt)
      c([Diplomingenieur:in (Dipl.-Ing.)], size: 16pt)
      c([für #get("subject", default: "Arbeitsgestaltung")], size: 16pt)
    }
    if named {
      v(27mm)
      set text(size: 12pt)
      let field(label, value) = if value != "" and value != none { [#label #value]; parbreak() }
      if get("company") != "" { field([Firma:], get("company")); field([Abteilung:], get("company_department")) }
      field([erarbeitet und eingereicht von:],authors)
      field([Matrikelnummer:],get("student_id"))
      field([Betreuende Person (TU Dresden):],get("advisor"))
      field([Weitere begutachtende Person:],get("second_advisor"))
      field([Betreuende Person (Unternehmen):],get("company_advisor"))
      field([Bearbeitungszeitraum:],get("work_period"))
    }
    if named and has("assignment") {
      next()
      h0([Aufgabenblatt], listed: false)
      slot("assignment")
    }
  }
  next()
  set page(numbering: "I", number-align: top + center, header: running())
  context {
    let pre = has("abstract") or has("abstract-en") or (named and has("acknowledgements")) or query(heading.where(outlined:true)).len()>0
    counter(page).update(if not pre {1} else if not doctor and named and has("assignment") {3} else {2})
  }
  set heading(numbering: "1.1", supplement: [Abschnitt])
  show heading: set text(size: body-size, weight: "bold")
  show heading: set block(sticky: true, above: 12pt, below: 12pt)
  show heading.where(level: 1): set text(size: 15pt)
  show heading.where(level: 1): set block(below: if doctor {12pt} else {24pt})
  show heading.where(level: 2): set text(size: 13pt)
  show heading.where(level: 2): set block(below: if doctor {12pt} else {24pt})
  show heading.where(level: 3): set text(size: 11pt)
  show heading.where(level: 3): set block(below: if doctor {12pt} else {21pt})
  show heading.where(level: 4): set heading(numbering: none, outlined: false)
  if has("abstract") {
    part([Abstract], slot("abstract"), listed: false)
    if meta.keywords.len() > 0 { parbreak(); [#strong[Schlüsselwörter:] #meta.keywords] }
  }
  if has("abstract-en") {
    part([Abstract], slot("abstract-en"), listed: false)
    if meta.keywords_en.len() > 0 { parbreak(); [#strong[Keywords:] #meta.keywords_en] }
  }
  context if query(heading.where(outlined:true)).len() > 0 {
    next()
    grid(columns: (1fr,auto), align: left+top, text(size:14pt,weight:"bold")[Inhalt], text(size:14pt,weight:"bold")[Seite])
    v(6pt)
    outline(title: none, depth: 3)
  }
  if named and has("acknowledgements") { part([Vorwort], slot("acknowledgements")) }
  next()
  set page(numbering: "1", header: running())
  counter(page).update(1)
  counter(heading).update(0)
  set figure(numbering: "1", gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [Abbildung])
  show figure.where(kind: table): set figure(supplement: [Tabelle])
  show figure.where(kind: image): set figure.caption(position: if doctor {bottom} else {top})
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 9pt)
  show figure.caption: set par(leading: 3pt, spacing: 3pt, justify: false)
  show figure.caption: cap => context {
    if cap.kind in (image, table) {
      block(width:100%, sticky:cap.position==top, align(left, {
        if doctor { cap }
        else {
          strong([#cap.supplement #cap.counter.display(cap.numbering)])
          linebreak()
          emph(cap.body)
        }
      }))
    } else {cap}
  }
  show figure: set block(above:lead, below:lead)
  set math.equation(numbering:"(1)",supplement:[Gleichung])
  set table(align:left+top, stroke: .35pt)
  show table.cell: set text(size:9pt)
  show table.cell: set par(leading:3pt, spacing:3pt, first-line-indent:0pt, justify:false)
  show footnote.entry: set text(size:9pt)
  show footnote.entry: set par(leading:3pt, spacing:3pt, first-line-indent:0pt)
  set footnote.entry(clearance:lead+11pt)
  {
    show heading.where(level: 1): it => { next(); it }
    slot("body")
  }
  if has("bibliography") { part([Literaturverzeichnis],render-bib(slot("bibliography"), size:body-size, leading:lead, hanging-indent:14pt)) }
  if has("symbols") { part([Abkürzungsverzeichnis],slot("symbols")) }
  if has("formula-symbols") { part([Formelverzeichnis],slot("formula-symbols")) }
  if has("glossary") { part([Glossar],slot("glossary")) }
  context if query(figure.where(kind:image,outlined:true)).len()>0 { part([Abbildungsverzeichnis],outline(title:none,target:figure.where(kind:image,outlined:true))) }
  context if query(figure.where(kind:table,outlined:true)).len()>0 { part([Tabellenverzeichnis],outline(title:none,target:figure.where(kind:table,outlined:true))) }
  if has("appendix") {
    next()
    h0([Anlagenverzeichnis])
    context {
      for h in query(heading.where(supplement:[Anlage])) {
        let n=counter(heading).at(h.location()).first()
        block(width:100%, [
          #link(h.location(),[Anlage #n])
          #box(width:1fr,repeat[.])
          #link(h.location(),numbering("1",..counter(page).at(h.location())))
        ])
      }
    }
    next()
    h0([Anlagen])
    counter(heading).update(0)
    {
      set heading(numbering: "1.1", supplement: [Anlage], outlined: false)
      show heading.where(level:1): h => context {
        if counter(heading).get().first() > 1 { next() }
        block(sticky:true,[
          #strong[Anlage #counter(heading).display("1")]
          #linebreak()
          #h.body
        ])
      }
      slot("appendix")
    }
  }
  if has("ai-documentation") { part([Dokumentation verwendeter KI-Hilfsmittel],slot("ai-documentation")) }
  if not doctor and named and (has("publications") or has("contribution") or has("biography")){block(width:100%,above:6pt,below:6pt,[Wissenschaftliche Beiträge, Eigenanteilserklärung und Lebenslauf gehören zur Promotionsfassung. Wählen Sie die Dissertation, falls zutreffend.])}
  if doctor and named {
    if has("publications") { part([Wissenschaftliche Beiträge],slot("publications")) }
    if has("contribution") { part([Erklärung zum Eigenanteil],slot("contribution")) }
    if has("biography") { part([Lebenslauf],slot("biography")) }
  }
  if named and (not doctor or not approved or has("declaration")) {
    next()
    set page(numbering:none,header:none)
    h0(if doctor {[Selbstständigkeitserklärung]} else {[Eidesstattliche Erklärung]},listed:false)
    v(18pt)
    if has("declaration") {slot("declaration")}
    else {
      [Ich erkläre an Eides statt, dass ich die vorliegende Arbeit selbstständig und nur unter Verwendung der angegebenen Quellen und Hilfsmittel angefertigt habe. Die Arbeit wurde bisher in gleicher oder ähnlicher Form weder veröffentlicht noch einer anderen Prüfungsbehörde vorgelegt.]
    }
    if not doctor or not approved {
      v(55pt)
      grid(columns:(1fr,1fr),align:left+top,column-gutter:20pt,[Dresden, #get("submission_date")],[],line(length:100%),line(length:100%),[Ort, Abgabetermin],[Unterschrift])
    }
  }
}
