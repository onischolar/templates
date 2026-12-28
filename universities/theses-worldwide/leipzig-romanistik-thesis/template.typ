#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [])
  let named = not meta.is_blind
  let author = if named {meta.authors.map(a => a.name).filter(x => x != "" and x != none).join(", ")} else {""}
  let degree = get("degree", default: "master")
  let doctor = degree == "doctor"
  let program = get("program", default: [Romanische Studien])
  let next() = pagebreak(weak:true)
  let centered(body) = block(width:100%,align(center,body))
  let field(label,value) = if value != "" and value != none { [#label #value]; parbreak() }
  let h0(title, listed:true) = heading(level:1, numbering:none, outlined:listed, title)
  let part(title, content) = {next();h0(title);content}
  set document(title:meta.title,author:if named {meta.authors.map(a=>a.name)} else {()})
  set page(paper:"a4",margin:(top:25mm,bottom:20mm,left:25mm,right:25mm),numbering:none)
  set text(font:latin-serif,lang:"de",region:"DE",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:6pt,spacing:6pt)
  if doctor {
    v(10mm)
    centered(text(size:12pt,meta.title))
    v(31mm)
    centered([An der Philologischen Fakultät der Universität Leipzig])
    centered([eingereichte])
    v(20mm)
    centered([DISSERTATION])
    v(20mm)
    centered([zur Erlangung des akademischen Grades])
    v(20mm)
    centered([Doctor philosophiae])
    centered([(Dr. phil.)])
    if named {
      v(17mm)
      [von]
      parbreak()
      author
    }
    if get("award_year") != "" {
      v(10mm)
      centered([Dissertation, Universität Leipzig, #get("award_year")])
      if get("original_title") != "" {centered([Originaltitel: #get("original_title")])}
    }
  } else {
    set par(justify:false)
    centered([Universität Leipzig])
    centered([Institut für Romanistik])
    centered([Studiengang #program])
    v(20mm)
    if degree == "staatsexamen" {
      centered(strong[Wissenschaftliche Abschlussarbeit im Rahmen der Ersten Staatsprüfung])
      centered(strong[für das Lehramt an #if get("school_type") == "oberschulen" {[Oberschulen]} else {[Gymnasien]} im Fach #program])
    } else {
      centered(strong[Abschlussarbeit zur Erlangung des akademischen Grads])
      centered(strong(if degree == "bachelor" {[Bachelor of Arts]} else {[Master of Arts]}))
    }
    v(24mm)
    centered(text(size:16pt,weight:"bold",meta.title))
    if named {
      v(27mm)
      grid(columns:(1fr,1fr),column-gutter:16mm,align:left+top,
        {
          [vorgelegt von:]
          parbreak()
          if author != "" {author;parbreak()}
          field([geboren am],get("birth_details"))
          v(10pt)
          field([],get("address"))
          field([],get("city"))
          field([],get("email"))
          v(6pt)
          field([Matrikelnummer:],get("student_id"))
          field([Abgabedatum:],get("submission_date"))
        },
        {
          [eingereicht bei:]
          parbreak()
          if get("advisor") != "" {[#get("advisor")];parbreak();[als Erstgutachter:in];parbreak()}
          v(10pt)
          if get("second_advisor") != "" {[#get("second_advisor")];parbreak();[als Zweitgutachter:in];parbreak()}
          v(15pt)
          field([Wort-/Zeichenzahl:],get("word_count"))
        }
      )
    }
  }
  set heading(numbering:"1.1",supplement:[Abschnitt])
  show heading: set text(weight:"bold",size:12pt)
  show heading: set block(sticky:true,above:12pt,below:6pt)
  show heading.where(level:1): set text(size:14pt)
  show heading.where(level:2): set text(size:12pt)
  show heading.where(level:3): set text(size:12pt)
  next()
  if has("abstract") {h0([Zusammenfassung],listed:false);slot("abstract");if meta.keywords.len()>0 {parbreak();[#strong[Schlüsselwörter:] #meta.keywords]};next()}
  if has("abstract-en") {h0([Abstract],listed:false);slot("abstract-en");if meta.keywords_en.len()>0 {parbreak();[#strong[Keywords:] #meta.keywords_en]};next()}
  if named and has("acknowledgements") {h0([Danksagung],listed:false);slot("acknowledgements");next()}
  context if query(heading.where(outlined:true)).len()>0 {
    h0([Inhaltsverzeichnis],listed:false)
    outline(title:none,depth:4)
    next()
  }
  context if query(figure.where(kind:image, outlined:true)).len()>0 {
    h0([Abbildungsverzeichnis],listed:false)
    outline(title:none,target:figure.where(kind:image,outlined:true))
    next()
  }
  context if query(figure.where(kind:table, outlined:true)).len()>0 {
    h0([Tabellenverzeichnis],listed:false)
    outline(title:none,target:figure.where(kind:table,outlined:true))
    next()
  }
  if has("symbols") {h0([Abkürzungsverzeichnis],listed:false);slot("symbols");next()}
  set page(numbering:"1",number-align:bottom+center)
  counter(page).update(1)
  counter(heading).update(0)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Abbildung])
  show figure.where(kind:table):set figure(supplement:[Tabelle])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:bottom)
  show figure.caption: set text(size:11pt)
  show figure.caption: cap => block(width:100%,sticky:cap.position==top,align(left,cap))
  show figure:set block(above:6pt,below:6pt)
  set math.equation(numbering:"(1)",supplement:[Gleichung])
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table.cell:set par(justify:false,first-line-indent:0pt,spacing:6pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
  set footnote.entry(clearance:12pt)
  show quote.where(block:true):set text(size:11pt)
  show quote.where(block:true):set par(leading:1.5pt,spacing:1.5pt)
  show quote.where(block:true):set block(inset:(left:15mm))
  {
    set par(spacing: 12pt)
    slot("body")
  }
  if has("bibliography") or has("primary-sources") {
    part([Literaturverzeichnis],{
      if has("primary-sources") {
        heading(level:2,numbering:none,outlined:false,[Primärliteratur])
        set text(size:11pt)
        set par(leading:1.5pt,spacing:1.5pt)
        slot("primary-sources")
      }
      if has("bibliography") {
        if has("primary-sources") {heading(level:2,numbering:none,outlined:false,[Sekundärliteratur])}
        render-bib(slot("bibliography"),size:11pt,leading:1.5pt,hanging-indent:15pt)
      }
    })
  }
  if has("appendix") {
    next()
    h0([Anhang])
    counter(heading).update(0)
    {
      set heading(numbering:"A.1",supplement:[Anhang])
      set par(spacing: 12pt)
      slot("appendix")
    }
  }
  if has("ai-documentation") {part([Dokumentation verwendeter KI-Hilfsmittel],slot("ai-documentation"))}
  if not doctor and named and (has("publications") or has("biography") or has("contribution")){block(width:100%,above:6pt,below:6pt,[Publikationsverzeichnis, Eigenanteilserklärung und Lebenslauf gehören zur Promotionsfassung. Wählen Sie die Dissertation, falls zutreffend.])}
  if doctor and named {
    if has("publications") {part([Publikationsverzeichnis],slot("publications"))}
    if has("contribution") {part([Erklärung zum Eigenanteil],slot("contribution"))}
    if has("biography") {part([Lebenslauf],slot("biography"))}
  }
  if named and (not doctor or has("declaration")) {
    next()
    h0([Selbstständigkeitserklärung],listed:true)
    if has("declaration") {slot("declaration")}
    else {
      [Ich erkläre hiermit, dass ich zur Anfertigung der vorliegenden Arbeit keine anderen als die angegebenen Quellen und Hilfsmittel verwendet und dass ich keine nicht genannte fremde Hilfe in Anspruch genommen habe. Mir ist bekannt, dass eine nicht der Wahrheit entsprechende Erklärung als Täuschung im Sinne der Prüfungsordnung für den Studiengang #program an der Universität Leipzig gilt.]
      v(25mm)
      grid(columns:(1fr,1fr),align:left+top,column-gutter:15mm,line(length:100%),line(length:100%),[Ort, Datum],[Unterschrift])
    }
  }
}
