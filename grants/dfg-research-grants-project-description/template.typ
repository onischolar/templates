#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  let part(k)=slots.at(k,default:none)
  let has(k)=part(k) not in (none,[],[ ])
  let de=meta.at("lang_code",default:"de")=="de"
  let tr(d,e)=if de {d} else {e}
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name).filter(n=>n!="")} else {()}
  let city=meta.at("city",default:"")
  let form=if meta.at("format",default:"elan")=="offline" {"54.012"} else {"53.01"}
  let header(max)=context {
    let folio=if max==8 {here().page()-locate(<dfg-supplement-start>).page()+1} else {here().page()}
    text(size:8.5pt,[#tr([DFG-Vordruck],[DFG form]) #form – 09/26 #h(1fr) #tr([Seite],[page]) #folio #tr([von max.],[of max.]) #max])
  }
  show:oni-academic-defaults
  show:oni-figures.with(layout:p=>{
    if p.above {p.words;p.captions;v(4pt);p.body} else {p.body;p.captions}
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  })
  set document(title:if meta.title in (none,[],"") {tr([Beschreibung des Vorhabens],[Project Description])} else {meta.title},author:names)
  set page(paper:"a4",margin:(left:25mm,right:20mm,top:25mm,bottom:15mm),header:header(17),footer:none,numbering:none)
  set text(font:("Arial",)+latin-sans,size:11pt,lang:tr("de","en"),top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:4.2pt,spacing:7.6pt)
  set heading(numbering:"1.1")
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(above:7.6pt,below:7.6pt,sticky:true)
  show figure.caption:set text(size:10pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set align(left)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:4pt)
  set table(inset:3pt,align:left+top)
  block(text(weight:"bold",tr([Beschreibung des Vorhabens - Projektanträge],[Project Description – Project Proposals])))
  if names.len()>0 {
    block(text(weight:"bold",{
      names.join(", ")
      if city not in (none,[],"") {[, #city]}
    }))
  }
  if meta.title not in (none,[],"") {block(text(weight:"bold",meta.title))}
  let core=("starting-point","duration","objectives","body","research-data","data-characteristics","data-documentation","data-storage","data-legal","data-reuse","data-responsibility","diversity","bibliography").any(has)
  if core {
    line(length:100%,stroke:.5pt+black)
    block(above:12pt,below:7.6pt,text(weight:"bold",tr([Beschreibung des Vorhabens],[Project Description])))
    heading(level:1,tr([Ausgangslage],[Starting Point]))
    block(text(weight:"bold",tr([Stand der Forschung und eigene Vorarbeiten],[State of the art and preliminary work])))
    if has("starting-point"){part("starting-point")}
    heading(level:1,tr([Ziele und Arbeitsprogramm],[Objectives and work programme]))
    heading(level:2,tr([Voraussichtliche Gesamtdauer des Projekts],[Anticipated total duration of the project]))
    if has("duration"){part("duration")}
    heading(level:2,tr([Ziele],[Objectives]))
    if has("objectives"){part("objectives")}
    heading(level:2,tr([Arbeitsprogramm inkl. vorgesehener Untersuchungsmethoden],[Work programme incl. proposed research methods]))
    if has("body"){
      set heading(offset:2)
      part("body")
    }
    counter(heading).update((2,3))
    heading(level:2,tr([Umgang mit Forschungsdaten],[Handling of research data]))
    if has("research-data"){part("research-data")}
    if has("data-characteristics"){
      heading(level:3,numbering:none,tr("Datenbeschreibung","Data description"))
      part("data-characteristics")
    }
    if has("data-documentation"){
      heading(level:3,numbering:none,tr("Dokumentation und Datenqualität","Documentation and data quality"))
      part("data-documentation")
    }
    if has("data-storage"){
      heading(level:3,numbering:none,tr("Speicherung und technische Archivierung","Storage and technical archiving"))
      part("data-storage")
    }
    if has("data-legal"){
      heading(level:3,numbering:none,tr("Rechtliche Verpflichtungen und Rahmenbedingungen","Legal obligations and conditions"))
      part("data-legal")
    }
    if has("data-reuse"){
      heading(level:3,numbering:none,tr("Datenaustausch und langfristige Datenzugänglichkeit","Data exchange and long-term accessibility"))
      part("data-reuse")
    }
    if has("data-responsibility"){
      heading(level:3,numbering:none,tr("Verantwortlichkeiten und Ressourcen","Responsibilities and resources"))
      part("data-responsibility")
    }

    heading(level:2,tr([Relevanz von Geschlecht und/oder Diversität im Forschungsvorhaben],[Relevance of sex, gender and/or diversity in the research project]))
    if has("diversity"){part("diversity")}
    counter(heading).update((2,))
    heading(level:1,tr([Projekt- und themenbezogenes Literaturverzeichnis],[Project- and subject-related list of publications]))
    if has("bibliography"){
      render-bib(part("bibliography"),size:9pt,leading:3.5pt,entry-spacing:3.5pt)
    }
  }
  let structured-context=("ethics", "animals", "genetic-resources", "safety", "dual-use", "international-risks", "sustainability", "employment", "first-time", "project-group", "cooperation-germany", "cooperation-abroad", "past-collaboration", "commercial-cooperation", "commercial-participation", "equipment", "other-submissions", "other-information").any(has)
  let structured-modules=("staff", "equipment-small", "travel", "visiting", "animal-expenses", "other-costs", "publication-expenses", "instrumentation-small", "instrumentation-large", "pi-position", "replacements", "clinician-substitutes", "mercator", "workshops", "science-communication", "equity-diversity").any(has)
  if has("research-context") or has("requested-modules") or structured-context or structured-modules {
    pagebreak(weak:true)
    set page(header:header(8))
    [#metadata(none)#<dfg-supplement-start>]
    counter(heading).update((3,))
    heading(level:1,tr([Begleitinformationen zum Forschungskontext],[Supplementary information on the research context]))
    if has("research-context"){
      set heading(offset:1)
      part("research-context")
    } else if structured-context {
      heading(level:2,tr([Angaben zu ethischen und/oder rechtlichen Aspekten des Vorhabens],[Ethical and/or legal aspects of the project]))
      heading(level:3,tr([Allgemeine ethische Aspekte und Verpflichtungen],[General ethical aspects and obligations]))
      if has("ethics") {part("ethics")}
      heading(level:3,tr([Erläuterungen zu den vorgesehenen Untersuchungen bei Versuchen an Tieren],[Descriptions of proposed investigations involving experiments on animals]))
      if has("animals") {part("animals")}
      heading(level:3,tr([Erläuterungen zu Forschungsvorhaben an genetischen Ressourcen (oder darauf bezogenem traditionellem Wissen) aus dem Ausland],[Descriptions of projects involving genetic resources (or associated traditional knowledge) from a foreign country]))
      if has("genetic-resources") {part("genetic-resources")}
      heading(level:3,tr([Erläuterungen zu möglichen sicherheitsrelevanten Aspekten],[Explanations regarding possible safety-related aspects]))
      if has("safety") {part("safety")}
      heading(level:4,tr([Dual-Use Research of Concern; Außenwirtschaftsrecht],[Dual Use Research of Concern; foreign trade law]))
      if has("dual-use") {part("dual-use")}
      heading(level:4,tr([Risiken in internationalen Kooperationen],[Risks in international cooperation]))
      if has("international-risks") {part("international-risks")}
      heading(level:3,tr([Reflexion zu ökologischen Nachhaltigkeitsaspekten in der Planung und Durchführung des Vorhabens],[Considerations on aspects of ecological sustainability in the planning and implementation of the project]))
      if has("sustainability") {part("sustainability")}
      heading(level:2,tr([Angaben zur Dienststellung],[Employment status information]))
      if has("employment") {part("employment")}
      heading(level:2,tr([Angaben zur Erstantragstellung],[First-time proposal data]))
      if has("first-time") {part("first-time")}
      heading(level:2,tr([Zusammensetzung der Projektarbeitsgruppe],[Composition of the project group]))
      if has("project-group") {part("project-group")}
      heading(level:2,tr([Zusammenarbeit mit Wissenschaftler*innen in Deutschland in diesem Projekt],[Researchers in Germany with whom you have agreed to cooperate on this project]))
      if has("cooperation-germany") {part("cooperation-germany")}
      heading(level:2,tr([Zusammenarbeit mit Wissenschaftler*innen im Ausland in diesem Projekt],[Researchers abroad with whom you have agreed to cooperate on this project]))
      if has("cooperation-abroad") {part("cooperation-abroad")}
      heading(level:2,tr([Wissenschaftler*innen, mit denen in den letzten drei Jahren wissenschaftlich zusammengearbeitet wurde],[Researchers with whom you have collaborated scientifically within the past three years]))
      if has("past-collaboration") {part("past-collaboration")}
      heading(level:2,tr([Projektrelevante Zusammenarbeit mit erwerbswirtschaftlichen Unternehmen],[Project-relevant cooperation with commercial enterprises]))
      if has("commercial-cooperation") {part("commercial-cooperation")}
      heading(level:2,tr([Projektrelevante Beteiligungen an erwerbswirtschaftlichen Unternehmen],[Project-relevant participation in commercial enterprises]))
      if has("commercial-participation") {part("commercial-participation")}
      heading(level:2,tr([Apparative Ausstattung],[Scientific equipment]))
      if has("equipment") {part("equipment")}
      heading(level:2,tr([Weitere Antragstellungen],[Other submissions]))
      if has("other-submissions") {part("other-submissions")}
      heading(level:2,tr([Weitere Angaben],[Other information]))
      if has("other-information") {part("other-information")}
    }
    counter(heading).update((4,))
    heading(level:1,tr([Beantragte Module/Mittel],if form=="54.012" {[Requested modules/funds]} else {[Requested modules]}))
    if has("requested-modules"){
      set heading(offset:1)
      part("requested-modules")
    } else if structured-modules {
      heading(level:2,tr([Basismodul],[Basic Module]))
      heading(level:3,tr([Personalmittel],[Funding for Staff]))
      if has("staff") {part("staff")}
      heading(level:3,tr([Sachmittel],[Direct Project Costs]))
      heading(level:4,tr([Geräte bis 10.000 Euro, Software und Verbrauchsmaterial],[Equipment up to €10,000, Software and Consumables]))
      if has("equipment-small") {part("equipment-small")}
      heading(level:4,tr([Reisemittel],[Travel]))
      if has("travel") {part("travel")}
      heading(level:4,tr([Mittel für wissenschaftliche Gäste (ausgenommen Mercator-Fellow)],[Visiting Researchers (excluding Mercator Fellows)]))
      if has("visiting") {part("visiting")}
      heading(level:4,tr([Mittel für Versuchstiere],[Expenses for Laboratory Animals]))
      if has("animal-expenses") {part("animal-expenses")}
      heading(level:4,tr([Sonstige Mittel],[Other Costs]))
      if has("other-costs") {part("other-costs")}
      heading(level:4,tr([Publikationsmittel],[Project-related Publication Expenses]))
      if has("publication-expenses") {part("publication-expenses")}
      heading(level:3,tr([Investitionsmittel],[Instrumentation]))
      heading(level:4,tr([Geräte über 10.000 Euro],[Equipment Exceeding €10,000]))
      if has("instrumentation-small") {part("instrumentation-small")}
      heading(level:4,tr([Großgeräte über 50.000 Euro],[Major Instrumentation Exceeding €50,000]))
      if has("instrumentation-large") {part("instrumentation-large")}
      heading(level:2,tr([Modul Eigene Stelle],[Module Temporary Position for Principal Investigator]))
      if has("pi-position") {part("pi-position")}
      heading(level:2,tr([Modul Vertretung],[Module Replacements]))
      if has("replacements") {part("replacements")}
      heading(level:2,tr([Modul Rotationsstellen],[Module Temporary Substitutes for Clinicians]))
      if has("clinician-substitutes") {part("clinician-substitutes")}
      heading(level:2,tr([Modul Mercator Fellow],[Module Mercator Fellows]))
      if has("mercator") {part("mercator")}
      heading(level:2,tr([Modul Projektspezifische Workshops],[Module Project-Specific Workshops]))
      if has("workshops") {part("workshops")}
      heading(level:2,tr([Modul Wissenschaftskommunikation],[Module Science Communication]))
      if has("science-communication") {part("science-communication")}
      heading(level:2,tr([Modul Pauschale für Chancengleichheitsmaßnahmen],[Module Standard Allowance for Equity and Diversity]))
      if has("equity-diversity") {part("equity-diversity")}
    }
  }
}
