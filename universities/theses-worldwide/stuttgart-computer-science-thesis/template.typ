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
  let approved = g("publication_stage", default: "approved") == "approved"
  let female = g("doctor_gender") == "female"
  let degree-title = if degree == "doctor-nat" {
    if female {[einer Doktorin der Naturwissenschaften (Dr. rer. nat.)]} else {[eines Doktors der Naturwissenschaften (Dr. rer. nat.)]}
  } else if degree == "doctor-phil" {
    if female {[einer Doktorin der Philosophie (Dr. phil.)]} else {[eines Doktors der Philosophie (Dr. phil.)]}
  } else {
    if female {[einer Doktor-Ingenieurin (Dr.-Ing.)]} else {[eines Doktor-Ingenieurs (Dr.-Ing.)]}
  }
  let typ = if degree == "bachelor" {[Bachelorarbeit]} else if doctor {[Dissertation]} else {[Masterarbeit]}
  let next() = pagebreak(weak: true)
  let odd() = {
    next()
    metadata("stu-empty")
    pagebreak(to: "odd", weak: true)
  }
  let blank() = {
    let p = here().page()
    query(metadata.where(value: "stu-empty")).any(m => m.location().page() == p) and not query(heading.where(level: 1)).any(h => h.location().page() == p) and not query(metadata.where(value: "stu-main")).any(m => m.location().page() == p)
  }
  let c(t, size: 12pt, bold: false) = block(width: 100%, align(center, text(size: size, weight: if bold {"bold"} else {"regular"}, t)))
  let h0(t, listed: true) = heading(level: 1, numbering: none, outlined: listed, t)
  let foot() = context {
    if not blank() {
      let n = counter(page).get().first()
      align(if doctor {center} else if calc.odd(n) {right} else {left}, text(size: 11pt, str(n)))
    }
  }
  let running() = context {
    let p = here().page()
    let hs = query(heading).filter(h => h.location().page() <= p and h.numbering != none and h.level <= (if calc.odd(p) {2} else {1}))
    if not blank() and hs.len() > 0 and not hs.any(h => h.level == 1 and h.location().page() == p) {
      let h = hs.last()
      align(if calc.odd(p) {right} else {left}, text(font: latin-sans, size: 11pt, [#numbering(h.numbering, ..counter(heading).at(h.location())) #h.body]))
      line(length: 100%, stroke: .4pt)
    }
  }
  set document(title: meta.title, author: if named {meta.authors.map(a => a.name)} else {()})
  set page(paper: "a4", margin: (left: 28mm, right: 28mm, top: 28mm, bottom: 25mm), numbering: none)
  set text(font: latin-serif, lang: "de", region: "DE", size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  let lead = if doctor {6pt} else {2.45pt}
  set par(justify: true, leading: lead, spacing: if doctor {8pt} else {5pt})
  {
    set text(font: latin-sans, size: 12pt)
    set par(justify: false, leading: 3pt, spacing: 4pt)
    if doctor {
      v(12mm)
      c(meta.title, size: 18pt, bold: true)
      v(1fr)
      c([Von der Fakultät Informatik, Elektrotechnik und Informationstechnik der Universität Stuttgart])
      c([zur Erlangung der Würde #degree-title])
      c(if approved {[genehmigte Abhandlung]} else {[vorgelegte Abhandlung]})
      v(1fr)
      c([Vorgelegt von])
      if named and author not in ("", none, []) {
        c(author)
        if g("birthplace") != "" {c([aus #g("birthplace")])}
      }
      v(1fr)
      if named {
        let rows = ()
        if g("advisor") != "" {rows += ([Hauptberichter:], g("advisor"))}
        if g("second_advisor") != "" {rows += ([Mitberichter:], g("second_advisor"))}
        if g("third_advisor") != "" {rows += ([Weitere Mitberichter:], g("third_advisor"))}
        if g("submission_date") != "" {rows += ([Tag der Einreichung:], g("submission_date"))}
        if approved and g("defense_date") != "" {rows += ([Tag der mündlichen Prüfung:], g("defense_date"))}
        if rows.len() > 0 {grid(columns: (auto, 1fr), align: left + top, column-gutter: 7mm, row-gutter: 5pt, ..rows)}
      }
      v(1fr)
      c([#g("institute", default: "Institut für Informatik") der Universität Stuttgart])
      if g("submission_year") != "" {c(g("submission_year"))}
      v(15mm)
    } else {
      c([Universität Stuttgart], size: 14pt, bold: true)
      v(5mm)
      c(g("institute", default: "Institut für Informatik"))
      v(8mm)
      c(g("institute_address", default: "Universitätsstraße 32, 70569 Stuttgart"))
      v(1fr)
      c(typ, size: 14pt, bold: true)
      v(9mm)
      c(meta.title, size: 18pt, bold: true)
      if named and author not in ("", none, []) {v(8mm); c(author, size: 14pt)}
      v(1fr)
      if named {
        let rows = ()
        if g("program") != "" {rows += ([Studiengang:], g("program"))}
        if g("advisor") != "" {rows += ([1. Prüfer:], g("advisor"))}
        if g("second_advisor") != "" {rows += ([2. Prüfer:], g("second_advisor"))}
        if g("supervisor") != "" {rows += ([Betreuer:], g("supervisor"))}
        if g("start_date") != "" {rows += ([begonnen am:], g("start_date"))}
        if g("submission_date") != "" {rows += ([beendet am:], g("submission_date"))}
        if rows.len() > 0 {
          grid(columns: (auto, 1fr), align: left + top, column-gutter: 7mm, row-gutter: 8pt, ..rows)
        }
      }
      v(15mm)
    }
  }
  if doctor {next()} else {odd()}
  set page(numbering: "1", footer: foot(), footer-descent: 16%)
  set heading(numbering: "1.1", supplement: [Abschnitt])
  show heading: set text(font: latin-sans, size: 12pt, weight: "bold")
  show heading: set block(sticky: true, above: 14pt, below: 12pt)
  show heading.where(level: 1): set text(size: if doctor {18pt} else {24pt})
  show heading.where(level: 1): set block(above: 16pt, below: if doctor {16pt} else {24pt})
  show heading.where(level: 2): set text(size: 16pt)
  show heading.where(level: 2): set block(above: 18pt, below: 16pt)
  show heading.where(level: 3): set text(size: 13pt)
  let front(t, body, listed: false) = {
    h0(t, listed: listed)
    body
    if doctor {next()} else {odd()}
  }
  let toc() = context if query(heading.where(outlined: true)).len() > 0 {
    front([Inhaltsverzeichnis], outline(title: none, depth: 3))
  }
  let fig-list() = context if query(figure.where(kind: image, outlined: true)).len() > 0 {
    front([Abbildungsverzeichnis], outline(title: none, target: figure.where(kind: image, outlined: true)), listed: doctor)
  }
  let tab-list() = context if query(figure.where(kind: table, outlined: true)).len() > 0 {
    front([Tabellenverzeichnis], outline(title: none, target: figure.where(kind: table, outlined: true)), listed: doctor)
  }
  let abstract(t, key) = if has(key) {
    {
      if not doctor {show heading.where(level: 1): set text(size: 16pt)}
      front(t, s(key), listed: doctor)
    }
  }
  if doctor {
    toc()
    fig-list()
    tab-list()
    if has("symbols") {front([Abkürzungsverzeichnis], s("symbols"), listed: true)}
    abstract([Kurzzusammenfassung], "abstract")
    abstract([Abstract], "abstract-en")
  } else {
    abstract([Kurzfassung], "abstract")
    abstract([Abstract], "abstract-en")
    toc()
    fig-list()
    tab-list()
    if has("symbols") {front([Abkürzungsverzeichnis], s("symbols"))}
  }
  if named and has("acknowledgements") {front([Danksagung], s("acknowledgements"))}
  counter(heading).update(0)
  metadata("stu-main")
  set page(header: running(), header-ascent: 22%)
  let chapter = state("stu-chapter", "")
  let num(n) = {
    let x = chapter.get()
    if x == "" {str(n)} else {[#x.#n]}
  }
  let start-number(x) = {
    chapter.update(x)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    if not doctor {counter(math.equation).update(0)}
  }
  show figure.where(kind: image): set figure(supplement: [Abbildung], numbering: num)
  show figure.where(kind: table): set figure(supplement: [Tabelle], numbering: num)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 11pt, weight: if doctor {"bold"} else {"regular"})
  show figure.caption: cap => block(width: 100%, sticky: cap.position == top, align(if doctor {left} else {center}, cap))
  show figure: set block(above: 10pt, below: 10pt)
  set table(align: left + top)
  show table.cell: set align(left + top)
  show table.cell: set par(justify: false, first-line-indent: 0pt)
  set math.equation(numbering: if doctor {"(1)"} else {n => [(#num(n))]}, supplement: [Gleichung])
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 2pt, spacing: 3pt)
  set footnote.entry(clearance: 14pt)
  {
    show heading.where(level: 1): h => context {
      let n = counter(heading).get().first()
      if n > 1 {
        if doctor {next()} else {odd()}
      }
      start-number(str(n))
      h
    }
    s("body")
  }
  let ai-section = has("ai-documentation") or g("ai_use") == "none"
  let bib-section = has("bibliography") or has("bib_manual")
  if doctor {next()} else if bib-section or has("appendix") or ai-section {odd()} else if named {next()}
  set page(header: none)
  if bib-section {
    h0([Literaturverzeichnis])
    render-bib(s("bibliography"), size: 12pt, leading: lead, hanging-indent: 16pt)
    if doctor {next()} else if has("appendix") or ai-section {odd()} else if named {next()}
  }
  if has("appendix") {
    h0([Anhang])
    counter(heading).update(0)
    {
      set heading(numbering: "A.1", supplement: [Anhang])
      show heading.where(level: 1): h => context {
        let n = counter(heading).get().first()
        if n > 1 {next()}
        start-number(numbering("A", n))
        h
      }
      s("appendix")
    }
    if doctor {next()} else if ai-section {odd()} else if named {next()}
  }
  if not doctor {
    if ai-section {
      h0([Nutzung von KI-Tools], listed: false)
      if has("ai-documentation") {s("ai-documentation")}
      else {[Es wurden keine KI-Outputs als wesentliche Teile der Arbeit übernommen.]}
      next()
    }
    if named {
      set page(numbering: none, footer: none)
      h0([Erklärung], listed: false)
      if has("declaration") {s("declaration")}
      else {
        [Hiermit erkläre ich, dass ich die vorliegende Arbeit selbstständig verfasst und dabei keine anderen als die angegebenen Quellen und Hilfsmittel benutzt habe. Sämtliche wörtlichen oder sinngemäßen Übernahmen und Zitate aus anderen Werken sind kenntlich gemacht und nachgewiesen. Ich versichere, dass ich keine Hilfsmittel verwendet habe, deren Nutzung die Prüferin oder der Prüfer explizit ausgeschlossen hat.]
        parbreak()
        [Im Anhang „Nutzung von KI-Tools“ habe ich dokumentiert, inwiefern KI-Tools zur Erstellung wesentlicher Teile dieser Arbeit verwendet wurden. Mit Abgabe der Arbeit übernehme ich die volle Verantwortung für alle Inhalte. Die Grundsätze zur KI-Nutzung für Studierende an der Universität Stuttgart habe ich zur Kenntnis genommen und befolgt.]
        parbreak()
        [Weder diese Arbeit noch wesentliche Teile daraus waren bisher Gegenstand eines anderen Prüfungsverfahrens. Ich habe diese Arbeit bisher weder teilweise noch vollständig veröffentlicht. Das elektronische Exemplar stimmt mit allen eingereichten Exemplaren überein.]
      }
      v(25mm)
      line(length: 75%)
      [Datum, Unterschrift des/der Studierenden]
    }
  } else {
    if has("ai-documentation") {front([Dokumentation der KI-Nutzung], s("ai-documentation"), listed: true)}
    if named and has("contribution") {front([Eigenanteil], s("contribution"), listed: true)}
    if named and has("publications") {front([Publikationsverzeichnis], s("publications"), listed: true)}
    if named and has("biography") {front([Lebenslauf], s("biography"), listed: true)}
    if named and not approved {
      h0([Selbstständigkeitserklärung], listed: false)
      if has("declaration") {s("declaration")} else {[Hiermit erkläre ich, dass ich die Dissertation, abgesehen von den ausdrücklich bezeichneten Hilfsmitteln, selbstständig verfasst habe.]}
      v(25mm)
      line(length: 75%)
      [Datum, Unterschrift]
    }
  }
}
