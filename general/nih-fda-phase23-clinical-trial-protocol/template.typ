#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let authors=if m("is_blind",d:false){()}else{meta.at("authors",default:()).map(a=>a.at("name",default:"")).filter(x=>has(x))}
  let title=m("title")
  set document(title:if has(title){title}else{none},author:authors)
  set page(paper:"us-letter",margin:1in,numbering:none,number-align:right+bottom)
  set text(font:("Calibri",)+latin-sans,size:11pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:2.5pt,spacing:8pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(sticky:true,above:12pt,below:5pt)
  show heading.where(level:5):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:6):set text(size:11pt,weight:"regular",style:"italic")
  set table(align:left+top)
  show table.cell:set par(leading:2.5pt,spacing:8pt,justify:false)
  set figure(gap:8pt)
  show figure.caption:set par(leading:2.5pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  let ans(c)={
    show heading:set text(size:11pt,weight:"regular",style:"italic")
    show heading:set block(above:12pt,below:5pt,sticky:true)
    c
  }
  let sec(k,l,level:1)=if has(s(k)){
    heading(level:level,l)
    ans(s(k))
    parbreak()
  }
  let bib(l)=if has(s("bibliography")){
    heading(level:1,l)
    render-bib(s("bibliography"),size:11pt,leading:2.5pt,entry-spacing:8pt,hanging-indent:8mm)
  }
  let social=m("protocol_type",d:"ind-ide")=="bssr"
  let full-running=if has(m("short_title")){m("short_title")}else{title}
  let ptitle=if has(full-running) and full-running.len()>65{
    let short=full-running.split(" ").fold((out:"",done:false),(a,w)=>if a.done{a}else if a.out.len()+w.len()+1<=60{(out:if a.out==""{w}else{a.out+" "+w},done:false)}else{(out:a.out,done:true)}).out
    if short!=""{short+"…"}else{full-running}
  }else{full-running}
  let fields=(
    (1,"statement-of-compliance","STATEMENT OF COMPLIANCE",""),
    ..if social{((1,"investigators-signature","INVESTIGATOR’S SIGNATURE",""),)}else{()},
    (1,"protocol-summary","PROTOCOL SUMMARY","1"),
    (2,"synopsis","SYNOPSIS","1.1"),
    (2,"schema","SCHEMA","1.2"),
    if social{(2,"schedule-of-activities","SCHEDULE OF ACTIVITIES","1.3")}else{(2,"schedule-of-activities-soa","SCHEDULE OF ACTIVITIES (SOA)","1.3")},
    (1,"introduction","INTRODUCTION","2"),
    (2,"study-rationale","STUDY RATIONALE","2.1"),
    (2,"background","BACKGROUND","2.2"),
    (2,"risk-benefit-assessment","RISK/BENEFIT ASSESSMENT","2.3"),
    (3,"known-potential-risks","Known Potential Risks","2.3.1"),
    (3,"known-potential-benefits","Known Potential Benefits","2.3.2"),
    (3,"assessment-of-potential-risks-and-benefits","Assessment of Potential Risks and Benefits","2.3.3"),
    (1,"objectives-and-endpoints","OBJECTIVES AND ENDPOINTS","3"),
    (1,"study-design","STUDY DESIGN","4"),
    (2,"overall-design","OVERALL DESIGN","4.1"),
    (2,"scientific-rationale-for-study-design","SCIENTIFIC RATIONALE FOR STUDY DESIGN","4.2"),
    if social{(2,"justification-for-intervention","JUSTIFICATION FOR INTERVENTION","4.3")}else{(2,"justification-for-dose","JUSTIFICATION FOR DOSE","4.3")},
    if social{(2,"end-of-study-definition","END-OF-STUDY DEFINITION","4.4")}else{(2,"end-of-study-definition","END OF STUDY DEFINITION","4.4")},
    (1,"study-population","STUDY POPULATION","5"),
    (2,"inclusion-criteria","INCLUSION CRITERIA","5.1"),
    (2,"exclusion-criteria","EXCLUSION CRITERIA","5.2"),
    (2,"lifestyle-considerations","LIFESTYLE CONSIDERATIONS","5.3"),
    (2,"screen-failures","SCREEN FAILURES","5.4"),
    (2,"strategies-for-recruitment-and-retention","STRATEGIES FOR RECRUITMENT AND RETENTION","5.5"),
    if social{(1,"study-intervention-s-or-experimental-manipulation-s","STUDY INTERVENTION(S) OR EXPERIMENTAL MANIPULATION(S)","6")}else{(1,"study-intervention","STUDY INTERVENTION","6")},
    if social{(2,"study-intervention-s-or-experimental-manipulation-s-administ","STUDY INTERVENTION(S) OR EXPERIMENTAL MANIPULATION(S) ADMINISTRATION","6.1")}else{(2,"study-intervention-s-administration","STUDY INTERVENTION(S) ADMINISTRATION","6.1")},
    if social{(3,"study-intervention-or-experimental-manipulation-description","Study Intervention or Experimental Manipulation Description","6.1.1")}else{(3,"study-intervention-description","Study Intervention Description","6.1.1")},
    if social{(3,"administration-and-or-dosing","Administration and/or Dosing","6.1.2")}else{(3,"dosing-and-administration","Dosing and Administration","6.1.2")},
    if social{(2,"fidelity","FIDELITY","6.2")}else{(2,"preparation-handling-storage-accountability","PREPARATION/HANDLING/STORAGE/ACCOUNTABILITY","6.2")},
    if social{(3,"interventionist-training-and-tracking","Interventionist Training and Tracking","6.2.1")}else{(3,"acquisition-and-accountability","Acquisition and accountability","6.2.1")},
    ..if not social{((3,"formulation-appearance-packaging-and-labeling","Formulation, Appearance, Packaging, and Labeling","6.2.2"),)}else{()},
    ..if not social{((3,"product-storage-and-stability","Product Storage and Stability","6.2.3"),)}else{()},
    ..if not social{((3,"preparation","Preparation","6.2.4"),)}else{()},
    (2,"measures-to-minimize-bias-randomization-and-blinding","MEASURES TO MINIMIZE BIAS: RANDOMIZATION AND BLINDING","6.3"),
    if social{(2,"study-intervention-experimental-manipulation-adherence","STUDY INTERVENTION/EXPERIMENTAL MANIPULATION ADHERENCE","6.4")}else{(2,"study-intervention-compliance","STUDY INTERVENTION COMPLIANCE","6.4")},
    (2,"concomitant-therapy","CONCOMITANT THERAPY","6.5"),
    if social{(3,"rescue-therapy","Rescue Therapy","6.5.1")}else{(3,"rescue-medicine","Rescue Medicine","6.5.1")},
    if social{(1,"study-intervention-experimental-manipulation-discontinuation","STUDY INTERVENTION/EXPERIMENTAL MANIPULATION DISCONTINUATION AND PARTICIPANT DISCONTINUATION/WITHDRAWAL","7")}else{(1,"study-intervention-discontinuation-and-participant-discontin","STUDY INTERVENTION DISCONTINUATION AND PARTICIPANT DISCONTINUATION/WITHDRAWAL","7")},
    if social{(2,"discontinuation-of-study-intervention-experimental-manipulat","DISCONTINUATION OF STUDY INTERVENTION/EXPERIMENTAL MANIPULATION","7.1")}else{(2,"discontinuation-of-study-intervention","DISCONTINUATION OF STUDY INTERVENTION","7.1")},
    (2,"participant-discontinuation-withdrawal-from-the-study","PARTICIPANT DISCONTINUATION/WITHDRAWAL FROM THE STUDY","7.2"),
    (2,"lost-to-follow-up","LOST TO FOLLOW-UP","7.3"),
    (1,"study-assessments-and-procedures","STUDY ASSESSMENTS AND PROCEDURES","8"),
    if social{(2,"endpoint-and-other-non-safety-assessments","ENDPOINT AND OTHER NON-SAFETY ASSESSMENTS","8.1")}else{(2,"efficacy-assessments","EFFICACY ASSESSMENTS","8.1")},
    if social{(2,"safety-assessments","SAFETY ASSESSMENTS","8.2")}else{(2,"safety-and-other-assessments","SAFETY AND OTHER ASSESSMENTS","8.2")},
    (2,"adverse-events-and-serious-adverse-events","ADVERSE EVENTS AND SERIOUS ADVERSE EVENTS","8.3"),
    if social{(3,"definition-of-adverse-events","Definition of Adverse Events","8.3.1")}else{(3,"definition-of-adverse-events-ae","Definition of Adverse Events (AE)","8.3.1")},
    if social{(3,"definition-of-serious-adverse-events","Definition of Serious Adverse Events","8.3.2")}else{(3,"definition-of-serious-adverse-events-sae","Definition of Serious Adverse Events (SAE)","8.3.2")},
    (3,"classification-of-an-adverse-event","Classification of an Adverse Event","8.3.3"),
    (4,"severity-of-event","Severity of Event","8.3.3.1"),
    if social{(4,"relationship-to-study-intervention-experimental-manipulation","Relationship to Study INTERVENTION/Experimental Manipulation","8.3.3.2")}else{(4,"relationship-to-study-intervention","Relationship to Study INTERVENTION","8.3.3.2")},
    (4,"expectedness","Expectedness","8.3.3.3"),
    (3,"time-period-and-frequency-for-event-assessment-and-follow-up","Time Period and Frequency for Event Assessment and Follow-Up","8.3.4"),
    (3,"adverse-event-reporting","Adverse Event Reporting","8.3.5"),
    (3,"serious-adverse-event-reporting","Serious Adverse Event Reporting","8.3.6"),
    (3,"reporting-events-to-participants","Reporting Events to Participants","8.3.7"),
    (3,"events-of-special-interest","Events of Special Interest","8.3.8"),
    (3,"reporting-of-pregnancy","Reporting of Pregnancy","8.3.9"),
    (2,"unanticipated-problems","UNANTICIPATED PROBLEMS","8.4"),
    if social{(3,"definition-of-unanticipated-problems","Definition of Unanticipated Problems","8.4.1")}else{(3,"definition-of-unanticipated-problems-up","Definition of Unanticipated Problems (UP)","8.4.1")},
    if social{(3,"unanticipated-problems-reporting","Unanticipated Problems Reporting","8.4.2")}else{(3,"unanticipated-problem-reporting","Unanticipated Problem Reporting","8.4.2")},
    (3,"reporting-unanticipated-problems-to-participants","Reporting Unanticipated Problems to Participants","8.4.3"),
    (1,"statistical-considerations","STATISTICAL CONSIDERATIONS","9"),
    (2,"statistical-hypotheses","STATISTICAL HYPOTHESES","9.1"),
    (2,"sample-size-determination","SAMPLE SIZE DETERMINATION","9.2"),
    (2,"populations-for-analyses","POPULATIONS FOR ANALYSES","9.3"),
    (2,"statistical-analyses","STATISTICAL ANALYSES","9.4"),
    (3,"general-approach","General Approach","9.4.1"),
    if social{(3,"analysis-of-the-primary-endpoint-s","Analysis of the Primary Endpoint(s)","9.4.2")}else{(3,"analysis-of-the-primary-efficacy-endpoint-s","Analysis of the Primary Efficacy Endpoint(s)","9.4.2")},
    (3,"analysis-of-the-secondary-endpoint-s","Analysis of the Secondary Endpoint(s)","9.4.3"),
    (3,"safety-analyses","Safety Analyses","9.4.4"),
    (3,"baseline-descriptive-statistics","Baseline Descriptive Statistics","9.4.5"),
    (3,"planned-interim-analyses","Planned Interim Analyses","9.4.6"),
    (3,"sub-group-analyses","Sub-Group Analyses","9.4.7"),
    if social{(3,"tabulation-of-individual-participant-data","Tabulation of Individual Participant Data","9.4.8")}else{(3,"tabulation-of-individual-participant-data","Tabulation of Individual participant Data","9.4.8")},
    (3,"exploratory-analyses","Exploratory Analyses","9.4.9"),
    (1,"supporting-documentation-and-operational-considerations","SUPPORTING DOCUMENTATION AND OPERATIONAL CONSIDERATIONS","10"),
    (2,"regulatory-ethical-and-study-oversight-considerations","REGULATORY, ETHICAL, AND STUDY OVERSIGHT CONSIDERATIONS","10.1"),
    (3,"informed-consent-process","Informed Consent Process","10.1.1"),
    (4,"consent-assent-and-other-informational-documents-provided-to","Consent/assent and Other Informational Documents Provided to participants","10.1.1.1"),
    (4,"consent-procedures-and-documentation","Consent Procedures and Documentation","10.1.1.2"),
    (3,"study-discontinuation-and-closure","Study Discontinuation and Closure","10.1.2"),
    (3,"confidentiality-and-privacy","Confidentiality and Privacy","10.1.3"),
    (3,"future-use-of-stored-specimens-and-data","Future Use of Stored Specimens and Data","10.1.4"),
    (3,"key-roles-and-study-governance","Key Roles and Study Governance","10.1.5"),
    (3,"safety-oversight","Safety Oversight","10.1.6"),
    (3,"clinical-monitoring","Clinical Monitoring","10.1.7"),
    (3,"quality-assurance-and-quality-control","Quality Assurance and Quality Control","10.1.8"),
    (3,"data-handling-and-record-keeping","Data Handling and Record Keeping","10.1.9"),
    (4,"data-collection-and-management-responsibilities","Data Collection and Management Responsibilities","10.1.9.1"),
    (4,"study-records-retention","Study Records Retention","10.1.9.2"),
    (3,"protocol-deviations","Protocol Deviations","10.1.10"),
    (3,"publication-and-data-sharing-policy","Publication and Data Sharing Policy","10.1.11"),
    (3,"conflict-of-interest-policy","Conflict of Interest Policy","10.1.12"),
    (2,"additional-considerations","ADDITIONAL CONSIDERATIONS","10.2"),
    if social{(2,"abbreviations-and-special-terms","ABBREVIATIONS AND SPECIAL TERMS","10.3")}else{(2,"abbreviations","ABBREVIATIONS","10.3")},
    (2,"protocol-amendment-history","PROTOCOL AMENDMENT HISTORY","10.4"),
  )
  let pi=if m("is_blind",d:false){""}else if has(m("principal_investigator")){m("principal_investigator")}else{authors.join(", ")}
  if has(title){align(center,block(above:24pt,below:14pt,text(size:20pt,weight:"bold",title)))}
  let cover-field(l,v)=if has(v){align(center,block(above:9pt,below:3pt,text(size:14pt,weight:"bold",[ #l: #v ])))}
  cover-field("Protocol Number",m("protocol_number"))
  cover-field("National Clinical Trial (NCT) Identified Number",m("nct_number"))
  cover-field("Principal Investigator",pi)
  cover-field(if social{"Sponsor"}else{"IND/IDE Sponsor"},m("sponsor"))
  if social{
    cover-field("Grant Title",m("grant_title"))
    cover-field("Grant Number",m("grant_number"))
  }
  cover-field("Funded by",m("funding"))
  cover-field("Version Number",m("version"))
  if has(m("date")){align(center,block(above:8pt,text(size:14pt,weight:"bold",m("date"))))}
  sec("changes","Summary of changes from previous version")
  let synopsis-data=(
    ("synopsis-objectives","Objectives"),
    ("synopsis-endpoints","Endpoints"),
    ("synopsis-population","Study Population"),
    ("synopsis-phase",if social{"Phase or Stage"}else{"Phase"}),
    ("synopsis-sites","Description of Sites/Facilities Enrolling Participants"),
    ("synopsis-intervention",if social{"Description of Study Intervention/Experimental Manipulation"}else{"Description of Study Intervention"}),
    ("synopsis-study-duration","Study Duration"),
    ("synopsis-participant-duration","Participant Duration"),
  )
  let syn-present=synopsis-data.any(x=>has(s(x.first())))
  let synopsis-table()={
    let rows=(("Title",title),)+if social{(("Grant Number",m("grant_number")),)}else{()}
    let rows=rows+(("Study Description",[#s("synopsis") #s("abstract")]),)+synopsis-data.map(x=>(x.last(),s(x.first())))
    table(columns:(27%,73%),align:left+top,stroke:none,inset:4pt,..rows.map(x=>(strong(x.first()),[#x.last()])).flatten())
  }
  let signature(label,name,position,affiliation)={
    block(above:12pt,label)
    v(20pt)
    grid(columns:(2fr,1fr),gutter:10pt,align:left+top,[Signed: #line(length:70%,stroke:.5pt)],[Date: #line(length:65%,stroke:.5pt)])
    if has(name){block([Name: #name])}
    if has(position){block([Title: #position])}
    if has(affiliation){block([Affiliation: #affiliation])}
  }
  let any-content=syn-present or fields.any(a=>has(s(a.at(1)))) or ("body","bibliography","abstract","appendix","confidentiality","acknowledgements").any(k=>has(s(k)))
  if any-content {
    if social and has(s("confidentiality")){
      pagebreak(weak:true)
      sec("confidentiality","CONFIDENTIALITY STATEMENT")
    }
    pagebreak(weak:true)
    set page(numbering:"i",number-align:right+bottom)
    counter(page).update(1)
    {
      set text(size:10pt)
      set par(leading:1.5pt,spacing:1.5pt)
      outline(title:[Table of Contents],depth:3,indent:1em)
    }
    pagebreak(weak:true)
    counter(page).update(1)
    set page(numbering:"1",number-align:right+bottom,header:{
      set text(size:9pt)
      set par(leading:2pt,spacing:0pt)
      grid(columns:(65%,35%),align:(left+top,right+top),gutter:4pt,
        ptitle,if has(m("version")){[Version #m("version")]}else{[]},
        if has(m("protocol_number")){[Protocol #m("protocol_number")]}else{[]},m("date"))
    })
    show heading.where(level:1):it=>block(width:100%,fill:rgb("#4f81bd"),inset:4pt,sticky:true,above:14pt,below:7pt,text(fill:white,weight:"bold",size:11pt,it.body))
    show heading.where(level:2):it=>block(width:100%,fill:rgb("#dbe5f1"),inset:4pt,sticky:true,above:13pt,below:6pt,text(fill:rgb("#243f60"),size:11pt,weight:"regular",it.body))
    show heading.where(level:3):it=>block(width:100%,stroke:(top:.6pt+rgb("#4f81bd"),left:.6pt+rgb("#4f81bd")),inset:4pt,sticky:true,above:12pt,below:5pt,text(fill:rgb("#243f60"),size:11pt,it.body))
    show heading.where(level:4):it=>block(width:100%,stroke:(top:.5pt+rgb("#4f81bd")),inset:4pt,sticky:true,above:10pt,below:5pt,text(fill:rgb("#365f91"),size:11pt,it.body))
    for (level,key,lab,num) in fields{
      let related=if num!=""{fields.filter(x=>x.at(3).starts-with(num+"."))}else{()}
      let abstract-here=key=="synopsis" and (has(s("abstract")) or syn-present)
      let signature-here=social and key=="investigators-signature"
      if has(s(key)) or abstract-here or signature-here or related.any(x=>has(s(x.at(1)))) or (num=="1" and (syn-present or has(s("abstract")))){
        if signature-here{pagebreak(weak:true)}
        heading(level:level,outlined:true,if num!=""{num+"   "+lab}else{lab})
        if key=="synopsis"{synopsis-table()}else if has(s(key)){ans(s(key))}
        if signature-here{
          signature("Principal Investigator or Clinical Site Investigator",pi,m("investigator_position"),m("investigator_affiliation"))
          if has(m("investigator_address")){block([Address: #m("investigator_address")])}
          if has(m("investigator_phone")){block([Telephone: #m("investigator_phone")])}
          if has(m("investigator_email")){block([Email: #m("investigator_email")])}
          if has(m("site_investigator")){signature("Additional Clinical Site Investigator",m("site_investigator"),m("site_position"),m("site_affiliation"))}
          pagebreak(weak:true)
        }
      }
    }
    if has(s("body")){ans(s("body"))}
    sec("acknowledgements","Acknowledgments")
    bib("11   REFERENCES")
    sec("appendix","Appendix")
  }else if not has(title){block(text(size:14pt,weight:"bold",[Clinical Trial Protocol]))}

  let bssr-only = (
    "confidentiality", "schedule-of-activities", "justification-for-intervention", "study-intervention-s-or-experimental-manipulation-s",
    "study-intervention-s-or-experimental-manipulation-s-administ", "study-intervention-or-experimental-manipulation-description", "administration-and-or-dosing", "fidelity",
    "interventionist-training-and-tracking", "study-intervention-experimental-manipulation-adherence", "rescue-therapy", "study-intervention-experimental-manipulation-discontinuation",
    "discontinuation-of-study-intervention-experimental-manipulat", "endpoint-and-other-non-safety-assessments", "safety-assessments", "definition-of-adverse-events",
    "definition-of-serious-adverse-events", "relationship-to-study-intervention-experimental-manipulation", "definition-of-unanticipated-problems", "unanticipated-problems-reporting",
    "analysis-of-the-primary-endpoint-s", "abbreviations-and-special-terms",
  )
  if not social and bssr-only.any(k=>slots.at(k, default:none) not in (none,"",[],[ ],())) {
    let notice = if meta.lang_code=="zh" { "当前导出件不包含已填写的其他栏目。请将研究方案类型切换为“行为与社会科学”查看该方案专有栏目。" } else { "Content entered for another form is not included in this export. Choose Behavioral/social sciences under Protocol type to review the fields specific to that protocol." }
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(notice))
  }
}
