#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
 show: oni-academic-defaults
 show: oni-figures
 let m(k)=meta.at(k,default:"")
 let s(k)=slots.at(k,default:none)
 let has(x)=x not in (none,"",[],[ ],())
 let mode=m("document_part")
 let title=m("title")
 let filled=("objectives","work-packages","impact","dissemination","special-actions","review-followup","exploitation","open-science","deviations","resource-use","subcontracting","in-kind","body","appendix","bibliography").any(k=>has(s(k)))
 let red=rgb("#a50021")
 set document(title:if has(title){title}else{"Horizon Europe Technical Report Part B"},author:())
 set page(paper:"a4",margin:(left:28mm,right:28mm,top:27.5mm,bottom:28mm),numbering:none,
   header:{
     set text(size:8pt,fill:rgb("#595959"))
     set par(leading:2pt)
     if (m("project_number"),m("acronym"),m("call_id")).any(has){align(left,[Project: #m("project_number") — #m("acronym") — #m("call_id")])}
     align(right,[EU Grants: Periodic report (HE): V1.1 – 01.05.2023])
   }
 )
 set text(font:("Arial",)+latin-sans,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
 set par(leading:2pt,spacing:6pt,justify:false)
 set heading(numbering:none)
 show heading:set text(weight:"bold",size:11pt,fill:red)
 show heading.where(level:2):set text(size:10pt)
 show heading:set block(above:10pt,below:5pt,sticky:true)
 set table(align:left+top)
 show table.cell:set par(leading:2pt,spacing:3pt,justify:false)
 set figure(gap:8pt)
 show figure.caption:set par(leading:3pt,justify:false)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 let answer-content(k)={
   show heading: set text(size:10pt,weight:"bold",style:"normal")
   show heading.where(level:2):set text(size:10pt,style:"italic")
   s(k)
 }
 let sec(k,l,level:2)=if has(s(k)){heading(level:level,l);answer-content(k);parbreak()}
 let tag(t)=block(sticky:true,text(size:8pt,fill:rgb("#595959"),t))
 let bib=has(s("bibliography")) or s("bib_manual")!=none or slots.at("bib_entries",default:()).len()>0
 let info-table(t,rows)=table(
   columns:(42%,58%),inset:7pt,align:left+top,stroke:0.6pt+rgb("#b2b2b2"),
   fill:(x,y)=>if x==0 or y==0{rgb("#d9d9d9")}else{white},
   table.header(table.cell(colspan:2)[#strong(t)]),
   ..rows.map(r=>(strong(r.first()),r.last())).flatten()
 )
 if mode!="working"{
   align(center,text(fill:red,weight:"bold",size:11pt)[TECHNICAL REPORT (PART B)])
   heading(level:1,[COVER PAGE])
   info-table("PROJECT",(("Project number:",m("project_number")),("Project name:",title),("Project acronym:",m("acronym"))))
   v(14pt)
   info-table("REPORTING PERIOD",(("RP number:",m("period_number")),("Duration:",m("duration"))))
   if filled{pagebreak(weak:true)}
 }else if has(title){heading(level:1,title)}
 if filled {
   tag("#@PER-REP-HE@#")
   tag("#@PRO-GRE-PG@#")
   heading(level:1,[1. EXPLANATION OF THE WORK CARRIED OUT AND OVERVIEW OF THE PROGRESS])
   sec("objectives","1.1 Objectives")
   tag("#@WRK-PLA-WP@#")
   sec("work-packages","1.2 Explanation of the work carried out per WP")
   tag("#§WRK-PLA-WP§# #@IMP-ACT-IA@#")
   sec("impact","1.3 Impact")
   sec("dissemination","1.4 Update of the plan for exploitation and dissemination of results")
   tag("#§IMP-ACT-IA§#")
   sec("special-actions","Programme-specific information")
   tag("#§PRO-GRE-PG§# #@FOL-UP-FU@#")
   sec("review-followup","2. FOLLOW-UP OF RECOMMENDATIONS AND COMMENTS FROM PREVIOUS REVIEW(S)",level:1)
   tag("#§FOL-UP-FU§# #@IMP-ACT-IA@#")
   sec("exploitation","3. EXPLOITATION PRIMARILY IN NON-ASSOCIATED THIRD COUNTRIES",level:1)
   tag("#§IMP-ACT-IA§# #@CON-MET-CM@#")
   sec("open-science","4. OPEN SCIENCE",level:1)
   tag("#§CON-MET-CM§# #@WRK-PLA-WP@#")
   if ("deviations","resource-use","subcontracting","in-kind").any(k=>has(s(k))){
     heading(level:1,[5. DEVIATIONS FROM ANNEX 1 AND ANNEX 2])
     sec("deviations","5.1 Tasks/objectives")
     sec("resource-use","5.2 Use of resources")
     sec("subcontracting","5.2.1 Unforeseen subcontracting")
     sec("in-kind","5.2.2 Unforeseen use of in-kind contributions")
   }
   if has(s("body")){answer-content("body")}
   tag("#§WRK-PLA-WP§#")
   if bib {
     heading(level:1,[References])
     render-bib(s("bibliography"),size:10pt,leading:3pt,entry-spacing:3pt)
   }
   sec("appendix","Annexes",level:1)
 }
}
