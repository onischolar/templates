#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let de=m("lang_code",d:"de")=="de"
  let tr(d,e)=if de{d}else{e}
  let names=if m("is_blind",d:false){()}else{m("authors",d:()).map(a=>a.name).filter(x=>x!="")}
  set document(title:if has(m("title")){m("title")}else{tr([Beschreibung des Vorhabens – Emmy Noether-Programm],[DFG Emmy Noether Project Description])})
  let folio(max:none)=context {
    let marks=query(<dfg-supplement-start>)
    let start=if marks.len()>0{marks.first().location().page()}else{999999}
    let supplemental=de and max==17 and here().page()>=start
    let n=if supplemental{here().page()-start+1}else{here().page()}
    let full=counter(page).final().first()
    let cap=if supplemental{8}else{max}
    text(size:8.5pt,[#tr([DFG-Vordruck],[DFG form]) 53.05 – 09/26 #h(1fr) #tr([Seite],[page]) #n #tr([von],[of]) #(if max!=none and de{[max. #cap]}else{full})])
  }
  set page(paper:"a4",margin:(left:25mm,right:25mm,top:25mm,bottom:15mm),header:folio(max:17),footer:none,numbering:none,header-ascent:12mm)
  set text(font:("Arial",)+latin-sans,size:11pt,lang:tr("de","en"),fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:4.15pt,spacing:7.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(above:14pt,below:5pt,sticky:true)
  show figure.caption:set text(size:11pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:7pt)
  set table(align:left+top,inset:3pt)
  show footnote.entry: set text(size:9pt)
  let sec(level,n,d,e,key)={
    show heading:set block(sticky:has(s(key)))
    heading(level:level,[#n #h(0.5em)#tr(d,e)])
  }
  let body(k)=if has(s(k)){s(k)}
  block(text(weight:"bold",tr([Beschreibung des Vorhabens – Emmy Noether-Programm],[Project Description – Emmy Noether Programme])))
  if names.len()>0{block(above:15pt,text(weight:"bold",names.join(", ")+if has(m("city")){", "+m("city")}else{""}))}
  if has(m("title")){block(above:15pt,text(weight:"bold",m("title")))}
  if has(m("title")) or names.len()>0{
    block(above:8pt,below:6pt,line(length:100%,stroke:0.5pt))
  }
  block(above:12pt,text(weight:"bold",tr([Beschreibung des Vorhabens],[Project Description])))
  text(size:9pt,style:"italic",tr([Kapitel 1–3 maximal 17 Seiten],[Sections 1–3 must not exceed 17 pages in total.]))
  sec(1,"1",[Ausgangslage],[Starting Point],"starting-point")
  block(text(weight:"bold",tr([Stand der Forschung und eigene Vorarbeiten],[State of the art and preliminary work])))
  body("starting-point")
  sec(1,"2",[Ziele und Arbeitsprogramm],[Objectives and work programme],"")
  sec(2,"2.1",[Voraussichtliche Gesamtdauer des Vorhabens],[Anticipated total duration of the project],"duration")
  body("duration")
  sec(2,"2.2",[Ziele],[Objectives],"objectives")
  body("objectives")
  sec(2,"2.3",[Arbeitsprogramm inkl. vorgesehener Untersuchungsmethoden],[Work programme incl. proposed research methods],"body")
  {set heading(offset:2);body("body")}
  sec(2,"2.4",[Umgang mit Forschungsdaten],[Handling of research data],"research-data")
  body("research-data")
  sec(2,"2.5",[Relevanz von Geschlecht und/oder Diversität im Forschungsvorhaben],[Relevance of sex, gender and/or diversity in the research project],"diversity")
  body("diversity")
  sec(2,"2.6",[Begründung für die Wahl der aufnehmenden Einrichtung/en],[Justification for the choice of host institution(s)],"host")
  body("host")
  sec(1,"3",[Projekt- und themenbezogenes Literaturverzeichnis],[Project- and subject-related list of publications],"bibliography")
  if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:3.5pt,entry-spacing:4.2pt)}
  if de{pagebreak(weak:true)}
  [#metadata(none)#<dfg-supplement-start>]
  sec(1,"4",[Begleitinformationen zum Forschungskontext],[Supplementary information on the research context],"")
  text(size:9pt,style:"italic",tr([Kapitel 4 ff. maximal 8 Seiten],[Section 4 et seq. must not exceed 8 pages.]))
  sec(2,"4.1",[Angaben zu ethischen und/oder rechtlichen Aspekten des Vorhabens],[Ethical and/or legal aspects of the project],"")
  sec(3,"4.1.1",[Allgemeine ethische Aspekte und Verpflichtungen],[General ethical aspects and obligations],"ethics")
  body("ethics")
  let choice=m("ethics_statement",d:"none")
  if choice!="none"{block([#tr([Ethikkommission erforderlich:],[Ethics committee statement required:]) #if choice=="yes"{tr([ja],[yes])}else{tr([nein],[no])}])}
  sec(3,"4.1.2",[Erläuterungen zu den vorgesehenen Untersuchungen bei Versuchen an Tieren],[Descriptions of proposed investigations involving experiments on animals],"animals")
  body("animals")
  sec(3,"4.1.3",[Erläuterungen zu Forschungsvorhaben an genetischen Ressourcen aus dem Ausland],[Descriptions of projects involving genetic resources (or associated traditional knowledge) from a foreign country],"genetic-resources")
  body("genetic-resources")
  sec(3,"4.1.4",[Erläuterungen zu möglichen sicherheitsrelevanten Aspekten],[Explanations regarding possible safety-related aspects],"")
  sec(4,"4.1.4.1",[Dual-Use Research of Concern; Außenwirtschaftsrecht],[Dual Use Research of Concern; foreign trade law],"dual-use")
  body("dual-use")
  sec(4,"4.1.4.2",[Risiken in internationalen Kooperationen],[Risks in international cooperation],"international-risks")
  body("international-risks")
  sec(3,"4.1.5",[Reflexion zu ökologischen Nachhaltigkeitsaspekten in der Planung und Durchführung des Vorhabens],[Considerations on ecological sustainability in project planning and implementation],"sustainability")
  body("sustainability")
  sec(2,"4.2",[Angaben zur Dienststellung],[Employment status information],"employment")
  body("employment")
  sec(2,"4.3",[Zusammensetzung der Projektarbeitsgruppe],[Composition of the project group],"group")
  body("group")
  sec(2,"4.4",[Zusammenarbeit mit Forschenden in Deutschland],[Researchers in Germany with whom you have agreed to cooperate],"cooperation-de")
  body("cooperation-de")
  sec(2,"4.5",[Zusammenarbeit mit Forschenden im Ausland],[Researchers abroad with whom you have agreed to cooperate],"cooperation-international")
  body("cooperation-international")
  sec(2,"4.6",[Wissenschaftliche Zusammenarbeit in den letzten drei Jahren],[Researchers with whom you have collaborated in the past three years],"past-collab")
  body("past-collab")
  sec(2,"4.7",[Vorhabenrelevante Zusammenarbeit mit erwerbswirtschaftlichen Unternehmen],[Project-relevant cooperation with commercial enterprises],"commercial-coop")
  body("commercial-coop")
  sec(2,"4.8",[Vorhabenrelevante Beteiligungen an erwerbswirtschaftlichen Unternehmen],[Project-relevant participation in commercial enterprises],"commercial-participation")
  body("commercial-participation")
  sec(2,"4.9",[Apparative Ausstattung],[Scientific equipment],"equipment")
  body("equipment")
  sec(2,"4.10",[Weitere Antragstellungen],[Other submissions],"other-submissions")
  body("other-submissions")
  sec(2,"4.11",[Weitere Angaben],[Other information],"other-information")
  body("other-information")
  sec(1,"5",[Beantragte Module],[Requested modules],"")
  sec(2,"5.1",[Modul Emmy Noether-Gruppenleitung],[Module Emmy Noether Group Leader],"group-leader")
  body("group-leader")
  sec(2,"5.2",[Basismodul],[Basic Module],"")
  sec(3,"5.2.1",[Personalmittel],[Funding for Staff],"staff")
  body("staff")
  sec(3,"5.2.2",[Sachmittel],[Direct Project Costs],"")
  sec(4,"5.2.2.1",[Geräte bis 10.000 EUR, Software und Verbrauchsmaterial],[Equipment up to €10,000, Software and Consumables],"equipment-small")
  body("equipment-small")
  sec(4,"5.2.2.2",[Reisemittel],[Travel Expenses],"travel")
  body("travel")
  sec(4,"5.2.2.3",[Wissenschaftliche Gäste (exkl. Mercator Fellows)],[Visiting Researchers (excluding Mercator Fellows)],"visiting")
  body("visiting")
  sec(4,"5.2.2.4",[Versuchstiere],[Expenses for Laboratory Animals],"animals-cost")
  body("animals-cost")
  sec(4,"5.2.2.5",[Sonstige Mittel],[Other Costs],"other-cost")
  body("other-cost")
  sec(4,"5.2.2.6",[Projektbezogene Publikationsmittel],[Project-related Publication Expenses],"publication-cost")
  body("publication-cost")
  sec(3,"5.2.3",[Investitionsmittel],[Instrumentation],"")
  sec(4,"5.2.3.1",[Geräte über 10.000 EUR],[Equipment Exceeding €10,000],"equipment-large")
  body("equipment-large")
  sec(4,"5.2.3.2",[Großgeräte über 50.000 EUR],[Major Instrumentation Exceeding €50,000],"major-instrumentation")
  body("major-instrumentation")
  sec(2,"5.3",[Modul Rotationsstellen],[Module Temporary Substitutes for Clinicians],"clinician")
  body("clinician")
  sec(2,"5.4",[Modul Mercator-Fellows],[Module Mercator Fellows],"mercator")
  body("mercator")
  sec(2,"5.5",[Modul Projektspezifische Workshops],[Module Project-Specific Workshops],"workshops")
  body("workshops")
  sec(2,"5.6",[Modul Wissenschaftskommunikation],[Module Science Communication],"science-communication")
  body("science-communication")
  sec(2,"5.7",[Modul Pauschale für Chancengleichheitsmaßnahmen],[Module Standard Allowance for Equity and Diversity],"equity")
  body("equity")
  sec(2,"5.8",[Modul Familienzuschlag],[Module Family Allowance],"family")
  body("family")
}
