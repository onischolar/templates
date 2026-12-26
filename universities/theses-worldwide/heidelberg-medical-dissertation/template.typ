#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, default: "") = meta.at(k, default: default)
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [])
  let named = not meta.is_blind
  let author = if named {meta.authors.map(a => a.name).filter(x => x != "" and x != none).join(", ")} else {""}
  let degree = g("degree", default: "med")
  let title = if degree == "dent" {[des Doktorgrades in der Zahnheilkunde]} else if degree == "hum" {[des Doctor scientiarum humanarum (Dr. sc. hum.)]} else {[des medizinischen Doktorgrades]}
  let next() = pagebreak(weak: true)
  let c(t) = block(width: 100%, align(center, t))
  let h0(t, listed: true) = heading(level: 1, numbering: none, outlined: listed, t)
  let sz = 12pt
  let lead = 6pt
  set document(title: meta.title, author: if named {meta.authors.map(a => a.name)} else {()})
  set page(paper: "a4", margin: (left: 30mm,right: 25mm,top: 25mm,bottom: 25mm),numbering: none)
  set text(font: latin-serif, lang: "de", region: "DE", size: sz, top-edge: 1em,bottom-edge: 0pt)
  set par(justify: true, leading: lead, spacing: lead)
  {
    set par(justify: false, spacing: 4pt, leading: 4pt, first-line-indent: 0pt)
    c([#if g("institute") != "" {[#g("institute") der Universität Heidelberg]} else {[Universität Heidelberg]}])
    if named and g("director") != "" {c([(Geschäftsführende/r Direktor/in: #g("director"))])}
    if g("department") != "" {c(g("department"))}
    if named and g("department_director") != "" {c([(Ärztliche/r Direktor/in: #g("department_director"))])}
    if g("cooperation") != "" {c([in Zusammenarbeit mit #g("cooperation")])}
    v(1fr)
    c(text(size: 16pt, meta.title))
    v(1fr)
    c([Inauguraldissertation])
    c([zur Erlangung #title])
    c([an der])
    c([Medizinischen Fakultät Heidelberg])
    c([der])
    c([Ruprecht-Karls-Universität])
    v(1fr)
    if named and author not in (none, "") {
      c([vorgelegt von])
      c(author)
      if g("birthplace") != "" {c([aus]);c(g("birthplace"))}
    }
    if g("submission_year") != "" {c(g("submission_year"))}
    v(10mm)
  }
  next()
  if named and (g("dean") != "" or g("advisor") != "") {
    v(1fr)
    grid(columns: (auto,1fr), align: left + top, column-gutter: 5mm,row-gutter: 8pt,
      [Dekan\*in:],g("dean"),
      [Doktormutter/Doktorvater:],g("advisor"))
    v(12mm)
    next()
  }
  if named and has("dedication") {v(1fr);c(s("dedication"));v(1fr);next()}
  set heading(numbering: "1.1", supplement: [Abschnitt])
  show heading: set block(sticky: true, above: 12pt, below: 6pt)
  show heading: set text(font: latin-serif, weight: "bold", size: sz)
  show heading: set par(first-line-indent: 0pt)
  show heading.where(level: 1): it => upper(it)
  show heading.where(level: 5): set heading(numbering: none, outlined: false)
  show outline.entry: it => if it.element.func() == heading and it.element.level == 1 {upper(it)} else {it}
  show ref: r => if r.element != none and r.element.func() == heading and r.element.numbering == none {link(r.target,r.element.body)} else {r}
  counter(page).update(1)
  set page(numbering: "1",footer: context align(right,counter(page).display("1")))
  context if query(heading.where(outlined: true)).len() > 0 {
    h0([Inhaltsverzeichnis],listed: false)
    {
      set par(first-line-indent: 0pt,justify: false)
      align(right,[Seite])
      outline(title: none,depth: 3)
    }
    next()
  }
  if has("symbols") {h0([Abkürzungsverzeichnis]);s("symbols");next()}
  show figure.where(kind: image): set figure(supplement: [Abb.], numbering: "1")
  show figure.where(kind: table): set figure(supplement: [Tab.], numbering: "1")
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 11pt)
  show figure.caption: cap => block(width: 100%,sticky: cap.position == top,align(left,cap))
  show figure: set block(above: 9pt,below: 9pt)
  set table(align: left + top)
  show table.cell: set align(left + top)
  show table.cell: set par(justify: false,first-line-indent: 0pt,spacing: lead)
  set math.equation(numbering: "(1)", supplement: [Gleichung])
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 5pt,spacing: lead)
  if g("figure_lists", default: "no") == "yes" {
    context if query(figure.where(kind: image, outlined: true)).len() > 0 {
      h0([Abbildungsverzeichnis])
      outline(title: none,target: figure.where(kind: image, outlined: true))
      next()
    }
    context if query(figure.where(kind: table, outlined: true)).len() > 0 {
      h0([Tabellenverzeichnis])
      outline(title: none,target: figure.where(kind: table, outlined: true))
      next()
    }
  }
  {
    set par(spacing: lead + 6pt)
    s("body")
  }
  if has("abstract") {
    next()
    heading(level: 1, [Zusammenfassung])
    s("abstract")
    if has("abstract-en") {heading(level: 2,numbering: none,[Summary]);s("abstract-en")}
  } else if has("abstract-en") {next();heading(level: 1,[Summary]);s("abstract-en")}
  if has("bibliography") or has("bib_manual") {
    next()
    heading(level: 1,[Literaturverzeichnis])
    render-bib(s("bibliography"),size: sz, leading: lead, hanging-indent: 10mm)
  }
  if named and (has("contribution") or has("publications")) {
    next()
    heading(level: 1,[Eigenanteil an Datenerhebung und -auswertung und eigene Veröffentlichungen])
    s("contribution")
    s("publications")
  }
  if has("appendix") {
    next()
    h0([Anhang])
    counter(heading).update(0)
    {set heading(numbering: "A.1",supplement: [Anhang]);set par(spacing: lead + 6pt);s("appendix")}
  }
  if named and has("biography") {next();h0([Lebenslauf]);s("biography")}
  if named and has("acknowledgements") {next();h0([Danksagung]);s("acknowledgements")}
  if named {
    next()
    h0([Eidesstattliche Versicherung])
    if has("declaration") {s("declaration")} else {
      [1. Bei der eingereichten Dissertation zu dem Thema #linebreak() #emph(meta.title) #linebreak() handelt es sich um meine eigenständig erbrachte Leistung.]
      [2. Ich habe nur die angegebenen Quellen und Hilfsmittel benutzt und mich keiner unzulässigen Hilfe Dritter bedient. Insbesondere habe ich wörtlich oder sinngemäß aus anderen Werken übernommene Inhalte als solche kenntlich gemacht.]
      [3. Die Arbeit oder Teile davon habe ich bislang nicht an einer Hochschule des In- oder Auslands als Bestandteil einer Prüfungs- oder Qualifikationsleistung vorgelegt.\*]
      [4. Die Richtigkeit der vorstehenden Erklärungen bestätige ich.]
      [5. Die Bedeutung der eidesstattlichen Versicherung und die strafrechtlichen Folgen einer unrichtigen oder unvollständigen eidesstattlichen Versicherung sind mir bekannt. Ich versichere an Eides statt, dass ich nach bestem Wissen die reine Wahrheit erklärt und nichts verschwiegen habe.]
    }
    v(15mm)
    grid(columns: (1fr,1fr), column-gutter: 15mm, [#line(length: 100%) Ort und Datum],[#line(length: 100%) Unterschrift])
    if not has("declaration") {
      v(8mm)
      text(size: 10pt)[\* Wenn dies nicht zutrifft, machen Sie folgende Angaben: Die Arbeit oder Teile davon habe ich wie folgt an einer Hochschule des In- oder Auslands als Bestandteil einer Prüfungs- oder Qualifikationsleistung vorgelegt:]
      text(size:10pt)[Titel der Arbeit: #linebreak() Hochschule und Jahr: #linebreak() Art der Prüfungs- oder Qualifikationsleistung:]
    }
    next()
    let used = g("ai_use",default: "no") == "yes"
    h0(if used {[Angaben zu den verwendeten KI-basierten elektronischen Hilfsmitteln]} else {[Erklärung über die Nichtverwendung von KI-basierten elektronischen Hilfsmitteln]})
    if used {
      [Zur Dokumentation der verwendeten KI-basierten Hilfsmittel ist der schriftlichen Ausarbeitung ein besonderer Anhang hinzugefügt, der eine Liste und Beschreibung aller dieser Hilfsmittel enthält. Dieser Anhang zur Dokumentation der verwendeten Hilfsmittel erfüllt folgende Kriterien:]
      [1. Auflistung der Ziele, für die die KI-basierten Hilfsmittel in der vorliegenden Arbeit eingesetzt wurden.]
      [2. Dokumentation der Verwendungsweise der KI-basierten Hilfsmittel.]
      [3. Nennung der Kapitel und Abschnitte der vorliegenden Arbeit, in denen die KI-basierten Hilfsmittel eingesetzt wurden, um Inhalte zu erzeugen.]
      [Der Gebrauch dieser Hilfsmittel inklusive Art, Ziel und Umfang des Gebrauchs wurde mit meinem offiziellen Betreuer / meiner offiziellen Betreuerin #g("advisor") abgesprochen.]
    } else {
      [Ich versichere hiermit, dass ich für die Erstellung der vorliegenden Dissertation keine KI-basierten elektronischen Hilfsmittel verwendet habe.]
    }
    [Mir ist bewusst, dass insbesondere der Versuch einer nicht dokumentierten Nutzung KI-basierter Hilfsmittel als Täuschungsversuch zu werten ist:]
    if degree == "hum" {
      [Gem. § 16 Abs. 2 der Promotionsordnung „Dr. sc. hum.“: „Ergibt sich vor Aushändigung der Promotionsurkunde, dass der Doktorand / Doktorandin bei einer Promotionsleistung getäuscht hat, so kann der Promotionsausschuss diese Promotionsleistung oder alle bisher erbrachten Promotionsleistungen für ungültig erklären. In besonders schweren Fällen kann der Promotionsausschuss die Annahme als Doktorand / Doktorandin endgültig widerrufen.“]
    } else {
      [Gem. § 16 Abs. 2 der Promotionsordnung „Dr. med. / dent.“: „Ergibt sich vor Aushändigung der Promotionsurkunde, dass der Kandidat/die Kandidatin bei einer Promotionsleistung getäuscht hat, so können einzelne oder alle Promotionsleistungen für ungültig erklärt werden. In schweren Fällen kann die Zulassung zum Promotionsverfahren zurückgenommen werden.“]
    }
    v(15mm)
    grid(columns: (1fr,1fr),column-gutter: 15mm,[#line(length: 100%) Ort und Datum],[#line(length: 100%) Unterschrift])
    if used and has("ai-documentation") {next();h0([Anhang zur Dokumentation der verwendeten KI-basierten Hilfsmittel]);s("ai-documentation")}
  }
}
