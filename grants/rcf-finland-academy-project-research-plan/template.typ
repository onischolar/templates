#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  set document(title:if has(m("title")){m("title")}else{"Research plan"})
  set page(paper:"a4",margin:20mm,numbering:"1",number-align:right+bottom)
  set text(font:("Calibri",)+latin-sans,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:10pt,below:5pt)
  set figure(gap:7pt)
  show table.cell:set text(size:12pt)
  let sec(k,label,level:2)={
    heading(level:level,label)
    if has(s(k)){s(k);parbreak()}
  }
  let refs(label:[References])={
    if has(s("bibliography")){
      heading(level:1,label)
      render-bib(s("bibliography"),size:10pt,leading:2pt,entry-spacing:3pt,hanging-indent:6mm)
    }
  }
  show figure.caption:set text(size:10pt)
  show table.cell:set text(size:10pt)
  if has(m("title")){text(size:14pt,weight:"bold",m("title"));parbreak()}
  if has(s("abstract")){s("abstract");parbreak()}
  heading(level:1,"1. Aim and objectives")
  sec("significance","1.1 Significance of research project in relation to current knowledge, research-based starting points:")
  sec("questions","1.2 Research questions and/or hypotheses")
  sec("impact","1.3 Expected research results and their anticipated scientific impact, potential for scientific breakthroughs and for promoting scientific renewal:")
  sec("special-objective","1.4 Special objective of call (concerns Academy Programmes and other thematic calls)")
  heading(level:1,"2. Implementation")
  sec("workplan","2.1 Work plan and schedule:")
  sec("methods","2.2 Research data and material, research methods and research environment:")
  sec("risks","2.3 Risk assessment and alternative implementation strategies:")
  sec("consortium","2.4 Added value of consortium (if the application is a consortium application):")
  if has(s("body")){s("body")}
  heading(level:1,"3. Applicant, research team and collaborators")
  sec("personnel","3.1 Project personnel and their project-relevant key merits:")
  sec("collaborators","3.2 Collaborators:")
  heading(level:1,"4. Responsible science")
  sec("responsible-science","4.1 Research ethics, equality and nondiscrimination, open science and sustainable development:")
  heading(level:1,"5. Societal effects and impact")
  sec("societal","5.1 Effects and impact beyond academia:")
  refs(label:[6. References])
  if not has(s("bibliography")){heading(level:1,[6. References])}
  if has(s("appendix")){s("appendix")}
}
