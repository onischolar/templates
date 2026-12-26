#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=m("document_part",d:"plan")
  set document(title:if has(m("title")){m("title")}else{"PCORI Broad Pragmatic Studies Research Plan Draft"})
  set page(paper:"us-letter",margin:0.5in,numbering:none,number-align:right+bottom)
  set text(font:("Calibri",)+latin-sans,size:11pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:4pt,spacing:5pt,first-line-indent:0pt,justify:false)
  show table.cell:set text(size:8pt)
  show figure.caption:set text(size:8pt)
  set heading(numbering:none)
  show heading:set text(weight:"bold")
  show heading:set block(sticky:true,above:12pt,below:5pt)
  set figure(gap:8pt)
  show figure.caption:set par(leading:3pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table.cell:set par(leading:2pt,spacing:3pt,justify:false)
  let sec(k,l)={if has(s(k)){if l!=""{heading(level:1,l)};s(k);parbreak()}}
  let refs(l)={if has(s("bibliography")){if l!=""{heading(level:1,l)};render-bib(s("bibliography"),size:11pt,leading:3pt,entry-spacing:3pt,hanging-indent:8mm)}}
  let title()=if has(m("title")){heading(level:1,m("title"))}
  set page(header:text(size:10pt,m("pi")),numbering:"1",number-align:right+bottom)

  if mode=="working" or not (("background", "aims", "design", "analytic-plan", "recruitment", "engagement", "size-scope", "pcornet", "research-team", "dissemination", "aggregate-results", "human-subjects", "enrollment-table", "consortium", "patient-costs", "mentorship", "mentorship-budget", "additional-information", "body", "bibliography").any(k=>has(s(k)))) {title()}
  if mode=="plan" {
    sec("background","Research Strategy — A. Research Question / Background")
    sec("aims","B. Specific Aims")
    sec("design","C. Study Design or Methods")
    sec("analytic-plan","D. Analytic Plan")
    sec("recruitment","E. Recruitment Plan and Participant Information")
    sec("engagement","F. Engagement Approach")
    if has(s("body")){s("body")}
    sec("size-scope","Justification of Study Size and Scope for Budgets Greater Than $5 Million Direct")
    sec("pcornet","Category 3: PCORnet Studies")
    sec("research-team","Research Team and Environment")
    sec("dissemination","Dissemination and Implementation Potential")
    sec("aggregate-results","Return of Aggregate Study Results")
    sec("human-subjects","Protection of Human Subjects")
    sec("enrollment-table","Racial/Ethnic and Sex/Gender Enrollment Table")
    sec("consortium","Consortium Contractual Arrangements")
    refs("References Cited")
    sec("patient-costs","Appendix: Description and Justification of Request for Patient Care Costs Coverage")
    sec("mentorship","Appendix: Description and Justification of Request for Structured Mentorship Funding")
    sec("mentorship-budget","Appendix: Budget Table for Structured Mentorship Funding")
    sec("additional-information","Appendix: Additional Information")
  }
  else {
    sec("background","Research Strategy — A. Research Question / Background")
    sec("aims","B. Specific Aims")
    sec("design","C. Study Design or Methods")
    sec("analytic-plan","D. Analytic Plan")
    sec("recruitment","E. Recruitment Plan and Participant Information")
    sec("engagement","F. Engagement Approach")
    if has(s("body")){s("body")}
    sec("size-scope","Justification of Study Size and Scope for Budgets Greater Than $5 Million Direct")
    sec("pcornet","Category 3: PCORnet Studies")
    sec("research-team","Research Team and Environment")
    sec("dissemination","Dissemination and Implementation Potential")
    sec("aggregate-results","Return of Aggregate Study Results")
    sec("human-subjects","Protection of Human Subjects")
    sec("enrollment-table","Racial/Ethnic and Sex/Gender Enrollment Table")
    sec("consortium","Consortium Contractual Arrangements")
    sec("patient-costs","Appendix: Description and Justification of Request for Patient Care Costs Coverage")
    sec("mentorship","Appendix: Description and Justification of Request for Structured Mentorship Funding")
    sec("mentorship-budget","Appendix: Budget Table for Structured Mentorship Funding")
    sec("additional-information","Appendix: Additional Information")
    refs("References")
  }
}
