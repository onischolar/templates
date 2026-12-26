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
  set document(title:if has(m("title")){m("title")}else{tr([Beschreibung des Vorhabens – Heisenberg-Förderung],[DFG Heisenberg Project Description])})
  let folio(max:none)=context {
    let marks=query(<dfg-supplement-start>)
    let start=if marks.len()>0{marks.first().location().page()}else{999999}
    let supplemental=de and max==17 and here().page()>=start
    let n=if supplemental{here().page()-start+1}else{here().page()}
    let full=counter(page).final().first()
    let cap=if supplemental{8}else{max}
    text(size:8.5pt,[DFG-Vordruck 53.19 – 09/22 #h(1fr) Seite #n von #(if max!=none and de{[max. #cap]}else{full})])
  }
  set page(paper:"a4",margin:(left:25mm,right:25mm,top:25mm,bottom:15mm),header:folio(max:none),footer:none,numbering:none,header-ascent:12mm)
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
  block(text(weight:"bold",tr([Beschreibung des Vorhabens – Heisenberg-Förderung],[Project Description – Heisenberg Grant])))
  if names.len()>0{block(above:15pt,text(weight:"bold",names.join(", ")+if has(m("city")){", "+m("city")}else{""}))}
  if has(m("title")){block(above:15pt,text(weight:"bold",m("title")))}
  if has(m("title")) or names.len()>0{
    block(above:8pt,below:6pt,line(length:100%,stroke:0.5pt))
  }
  block(above:12pt,text(weight:"bold",tr([Beschreibung des Vorhabens],[Project Description])))
  sec(1,"1",[Information zum Antrag],[Proposal information],"")
  let choice=m("proposal_type",d:"none")
  block([#if choice=="new"{"[x]"}else{"[ ]"} #tr([Erstantrag (60 Monate)],[New Heisenberg grant (60 months)])])
  block([#if choice=="renewal"{"[x]"}else{"[ ]"} #tr([Fortsetzung (24 Monate)],[Renewal (24 months)])])
  sec(1,"2",[Beschreibung des eigenen wissenschaftlichen Profils und der Pläne zur Zielerreichung bzw. Bericht über bisherige Arbeiten],[Academic profile in relation to programme objectives, plans, or previous work for renewal],"profile")
  body("profile")
  sec(1,"3",[Auflistung der vorgesehenen wissenschaftlichen Themen],[List of planned research topics],"research-topics")
  body("research-topics")
  sec(1,"4",[Darstellung der Forschungsziele und Methoden],[Description of research objectives and methods],"")
  sec(2,"4.1",[Forschungsziele und Methoden unter Verweis auf den aktuellen Forschungsstand],[Research objectives and methods with reference to the state of the art],"body")
  {set heading(offset:2);body("body")}
  sec(2,"4.2",[Relevanz der geplanten Arbeiten für die Erreichung des Programmziels],[Relevance of proposed work to attaining the programme objective],"relevance")
  body("relevance")
  sec(2,"4.3",[Forschungsziele einer parallel beantragten DFG-Sachbeihilfe],[Research objectives of a concurrently proposed DFG research grant],"")
  sec(3,"4.3.1",[Titel der Sachbeihilfe],[Title of the proposed research grant],"grant-title")
  body("grant-title")
  sec(3,"4.3.2",
    [Darlegung der Bezüge],
    [Links between the Heisenberg grant and the research grant],
    "grant-links")
  body("grant-links")
  sec(3,"4.3.3",[Relevanz zur Erreichung des Programmziels],[Relevance in attaining the programme objectives],"grant-relevance")
  body("grant-relevance")
  sec(1,"5",[Projekt- und themenbezogenes Literaturverzeichnis],[Project- and subject-related list of publications],"bibliography")
  if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:3.5pt,entry-spacing:4.2pt)}
  sec(1,"6",[Begründung für die Wahl des Arbeitsplatzes bzw. der Arbeitsplätze],[Reasons for selecting host institution(s)],"host")
  body("host")
  sec(1,"7",[Publikationskosten],[Publication costs],"publication-cost")
  body("publication-cost")
  sec(1,"8",[Zusammenarbeit mit anderen Forschenden],[Cooperation with other researchers],"")
  sec(2,"8.1",[Vereinbarte wissenschaftliche Zusammenarbeit],[Researchers with whom you have agreed to cooperate],"cooperation")
  body("cooperation")
  sec(2,"8.2",[Wissenschaftliche Zusammenarbeit in den letzten drei Jahren],[Researchers with whom you have collaborated in the past three years],"past-cooperation")
  body("past-cooperation")
  sec(1,"9",[Weitere Antragstellungen],[Other submissions],"")
  sec(2,"9.1",[Laufende DFG-Förderung oder Mitarbeit in DFG-Projekten],[Current funding or participation in DFG-funded projects],"dfg-funding")
  body("dfg-funding")
  sec(2,"9.2",[Laufende Drittmittelförderung des Forschungsvorhabens],[Third-party funding for the proposed research],"third-party")
  body("third-party")
  sec(2,"9.3",[Weitere beantragte oder geplante Anträge],[Other pending or planned grant or fellowship applications],"other-proposals")
  body("other-proposals")
}
