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
  let doctor = degree == "doctor"
  let cover = g("cover", default: "preview") == "preview"
  let dtype = if doctor {[DISSERTATION | DOCTORAL THESIS]} else if degree == "diploma" {[DIPLOMARBEIT | DIPLOMA THESIS]} else {[MASTERARBEIT | MASTER'S THESIS]}
  let roman = g("folio",default:"degree-default") == "roman" or (g("folio",default:"degree-default") == "degree-default" and not doctor)
  let next() = pagebreak(weak: true)
  let c(t) = block(width: 100%,align(center,t))
  let h0(t, listed:true) = heading(level:1,numbering:none,outlined:listed,t)
  let size = 12pt
  let leading = 8.7pt
  set document(title: meta.title, author: if named {meta.authors.map(a=>a.name)} else {()})
  set page(paper:"a4",margin:(inside:30mm,outside:25mm,top:25mm,bottom:25mm),binding:if cover {left} else {right}, numbering:none)
  set text(font:latin-serif,lang:"de",region:"AT",size:size,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:leading,spacing:leading + 6pt)
  if cover {
    set text(font:latin-sans,size:14pt)
    set par(justify:false,leading:4pt,spacing:4pt,first-line-indent:0pt)
    align(right,text(size:14pt,[Universität Wien]))
    v(18mm)
    c(text(size:24pt,weight:"bold",dtype))
    v(14mm)
    c(text(size:11pt,[Titel | Title]))
    c(meta.title)
    v(12mm)
    if named and author not in (none, "") {
      c(text(size:11pt,[verfasst von | submitted by]))
      c([#author#if g("prior_degrees") != "" {[ #g("prior_degrees")]}])
      v(8mm)
    }
    c(text(size:11pt,[angestrebter akademischer Grad | in partial fulfilment of the requirements for the degree of]))
    c(g("academic_degree"))
    v(1fr)
    [Wien | Vienna#if g("submission_year") != "" {[, #g("submission_year")]}]
    v(3mm)
    set text(size:11pt)
    let rows=()
    if g("program_code") != "" {rows += ([Studienkennzahl lt. Studienblatt | Degree programme code as it appears on the student record sheet:],g("program_code"))}
    if g("program") != "" {
      rows += (if doctor {[Dissertationsgebiet lt. Studienblatt | Field of study as it appears on the student record sheet:]} else {[Studienrichtung lt. Studienblatt | Degree programme as it appears on the student record sheet:]},g("program"))
    }
    if named and g("advisor") != "" {rows += ([Betreut von | Supervisor:],g("advisor"))}
    if named and g("second_advisor") != "" {rows += ([Mitbetreut von | Co-Supervisor:],g("second_advisor"))}
    if rows.len()>0 {grid(columns:(47%,1fr),align:left+top,column-gutter:4mm,row-gutter:7pt,..rows)}
    v(13mm)
    next()
  }
  set heading(numbering:"1.1",supplement:[Abschnitt])
  show heading: set text(font:latin-serif,size:size,weight:"bold")
  show heading: set block(sticky:true,above:12pt,below:leading)
  show heading: set par(first-line-indent:0pt)
  show heading.where(level:1): set text(size:14pt)
  show heading.where(level:2): set text(size:13pt)
  let footer(style) = context {
    let n = here().page() + if cover {0} else {1}
    if calc.odd(n) {align(right,counter(page).display(style))} else {align(left,counter(page).display(style))}
  }
  if not roman and not cover {counter(page).update(2)}
  set page(numbering:if roman {none} else {"1"},footer:if roman {none} else {footer("1")})
  if named and has("dedication") {v(1fr);c(s("dedication"));v(1fr);next()}
  if named and has("acknowledgements"){h0([Danksagung],listed:false);s("acknowledgements");next()}
  if has("abstract"){h0([Zusammenfassung],listed:false);s("abstract");next()}
  if has("abstract-en"){h0([Abstract],listed:false);s("abstract-en");next()}
  if roman {counter(page).update(1)}
  set page(numbering:if roman {"I"} else {"1"},footer:footer(if roman {"I"} else {"1"}))
  context if query(heading.where(outlined:true)).len()>0 {
    h0([Inhaltsverzeichnis],listed:false)
    {
      set par(justify:false,first-line-indent:0pt,spacing:leading)
      outline(title:none,depth:4)
    }
    next()
  }
  if has("symbols"){h0([Abkürzungsverzeichnis]);s("symbols");next()}
  if has("abbreviations"){h0([Abkürzungsverzeichnis]);s("abbreviations");next()}
  if roman {counter(page).update(1)}
  counter(heading).update(0)
  set page(numbering:"1",footer:footer("1"))
  show figure.where(kind:image): set figure(supplement:[Abbildung],numbering:"1")
  show figure.where(kind:table): set figure(supplement:[Tabelle],numbering:"1")
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set text(size:11pt)
  show figure.caption: cap=>block(width:100%,sticky:cap.position==top,align(left,cap))
  show figure: set block(above:leading,below:leading)
  set table(align:left+top)
  show table.cell: set align(left+top)
  show table.cell: set par(justify:false,first-line-indent:0pt)
  set math.equation(numbering:"(1)",supplement:[Gleichung])
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(leading:5pt,first-line-indent:0pt)
  s("body")
  if has("bibliography") or has("bib_manual") {
    next()
    h0([Literaturverzeichnis])
    render-bib(s("bibliography"),size:size,leading:leading,hanging-indent:12pt)
  }
  if named and (g("ai_use",default:"unspecified")!="unspecified" or has("ai-documentation")) {
    next()
    h0([Dokumentation der KI-Nutzung in der vorliegenden Arbeit])
    if g("ai_use")=="none" {[Für die Erstellung der vorliegenden Arbeit wurden keine KI-Tools verwendet.]}
    if g("ai_use")=="proofreading" {[KI-Tools wurden ausschließlich zur Korrektur von Rechtschreibung und Grammatik verwendet.]}
    if g("ai_use")=="other" {[KI-Tools wurden auch für weitere Zwecke verwendet. Die verwendeten Hilfsmittel und die Überprüfung ihrer Ergebnisse sind nachfolgend dokumentiert.]}
    s("ai-documentation")
  }
  if has("appendix"){
    next()
    h0([Anhang])
    counter(heading).update(0)
    {set heading(numbering:"A.1",supplement:[Anhang]);s("appendix")}
  }
  if named and has("declaration"){next();h0([Eigenständigkeitserklärung]);s("declaration")}
}
