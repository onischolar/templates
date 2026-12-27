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
  set page(paper:"a4",margin:(top:25mm,bottom:15mm,left:25mm,right:20mm),numbering:"1",number-align:right+bottom)
  set text(font:("Arial",)+latin-sans,size:11pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:4.2pt,spacing:7.6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(sticky:true,above:12pt,below:5pt)
  show heading.where(level:2):set text(size:11pt,weight:"bold")
  show heading.where(level:3):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:5):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:6):set text(size:11pt,weight:"regular",style:"italic")
  set table(align:left+top)
  show table.cell:set par(leading:4.2pt,spacing:7.6pt,justify:false)
  set figure(gap:8pt)
  show figure.caption:set par(leading:4.2pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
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
    render-bib(s("bibliography"),size:11pt,leading:4.2pt,entry-spacing:7.6pt,hanging-indent:8mm)
  }
  let de=m("cv_language",d:"en")=="de"
  let tr(d,e)=if de{d}else{e}
  set text(lang:tr("de","en"))
  set page(numbering:none,header:context{
    set text(size:8.5pt)
    [#tr("DFG-Vordruck","DFG form") 53.200 – 07/25 #h(1fr) #tr("Seite","Page") #counter(page).display() #tr("von","of") #counter(page).final().first()]
  })
  show heading:set block(above:12pt,below:5pt,sticky:true)
  block(text(weight:"bold",[Curriculum Vitae]))
  if has(title){block(text(weight:"bold",title))}
  let person=if authors.len()>0{authors.join(", ")}else{""}
  heading(tr("Persönliche Daten","Personal Data"))
  table(columns:(36%,64%),stroke:.5pt+black,inset:4pt,align:left+top,
    [#tr("Titel","Title")],m("academic_title"),
    [#tr("Vorname","First name")],m("given_name"),
    [#tr("Name","Last name")],if has(m("family_name")){m("family_name")}else{person},
    [#tr("Aktuelle Position","Current position")],m("position"),
    [#tr("Aktuelle Institution(en)/Ort(e), Land","Current institution(s)/site(s), country")],m("institution"),
    [#tr("Identifikatoren/ORCID","Identifiers/ORCID")],m("orcid"),
  )
  heading(tr("Qualifizierung und Werdegang","Qualifications and Career"))
  table(columns:(36%,64%),stroke:.5pt+black,inset:4pt,align:left+top,
    table.header(strong(tr("Stationen","Stages")),strong(tr("Zeiträume und nähere Einzelheiten","Periods and Details"))),
    tr("Schule, Land","School, country"),[#s("schooling")],
    tr("Studium","Degree programme"),[#s("degree")],
    tr("Promotion","Doctorate"),[#s("doctorate")],
    tr("Stationen des wissenschaftlichen/beruflichen Werdegangs","Stages of academic/professional career"),[#s("career")],
  )
  sec("career-supplement",tr("Ergänzende Angaben zum Werdegang","Supplementary Career Information"))
  sec("research-activities",tr("Engagement im Wissenschaftssystem","Activities in the Research System"))
  sec("supervision",tr("Betreuung von Wissenschaftler*innen in frühen Karrierephasen","Supervision of Researchers in Early Career Phases"))
  if has(s("category-a")) or has(s("category-b")) or has(s("bibliography")){
    heading(tr("Wissenschaftliche Ergebnisse","Scientific Results"))
    heading(level:2,tr("Kategorie A – Fachaufsätze in Peer Review-Zeitschriften, Beiträge zu Konferenzen mit Peer Review oder Sammelbänden sowie Buchpublikationen","Category A – Articles in peer-reviewed journals, contributions to peer-reviewed conferences or to anthology volumes, and book publications"))
    if has(s("category-a")){ans(s("category-a"))}
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:4.2pt,entry-spacing:5pt,hanging-indent:5mm)}
    sec("category-b",tr("Kategorie B – Jede weitere Form öffentlich gemachter Ergebnisse","Category B – Any other form of published results"),level:2)
  }
  sec("distinctions",tr("Wissenschaftliche Auszeichnungen","Academic Distinctions"))
  sec("other",tr("Sonstige Angaben","Other Information"))
  if has(s("body")){ans(s("body"))}
  if has(s("abstract")){ans(s("abstract"))}
  sec("appendix",tr("Anhang","Appendix"))
}
