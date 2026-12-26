#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=m("document_part",d:"application")
  set document(title:if has(m("title")){m("title")}else{"Eureka Eurostars Collaborative R&D Draft and Technical Annex"})
  set page(paper:"a4",margin:20mm,numbering:"1",number-align:right+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:5pt,first-line-indent:0pt,justify:false)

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

  if mode=="working" or not (("application-team", "application-details", "what", "why", "revenue", "excluded-experts", "results", "business-case", "commercialisation", "markets", "sdgs", "social-risk", "innovation", "state-of-art", "technical-risk", "project-management", "international", "ipr", "civilian-purpose", "ethics", "finance", "funding", "expertise", "cooperation", "previous-funding", "contribution", "financial-situation", "tasks", "impact", "public-funding", "project-financing", "declarations", "work-packages", "technical-context", "body", "bibliography").any(k=>has(s(k)))) {title()}
  if mode=="application" {
    sec("application-team","1. Project details: consortium")
    sec("application-details","Project details and implementation")
    sec("what","Goals")
    sec("why","Rationale")
    sec("revenue","Revenue")
    sec("excluded-experts","Expert exclusions")
    sec("results","2. Project questions: planned results")
    sec("business-case","Business case")
    sec("commercialisation","Commercialisation and market timing")
    sec("markets","Market conditions")
    sec("sdgs","Sustainable development")
    sec("social-risk","Social and environmental risks")
    sec("innovation","Technical method and innovation")
    sec("state-of-art","State of the art")
    sec("technical-risk","Technical risk")
    sec("project-management","Project management capability")
    sec("international","International collaboration")
    sec("ipr","IP rights strategy")
    sec("civilian-purpose","Civilian scope")
    sec("ethics","Legal and ethical issues")
    sec("finance","3. Organisation: project costs and financial information")
    sec("funding","Funding and financing")
    sec("expertise","Partner expertise")
    sec("cooperation","Prior cooperative R&D")
    sec("previous-funding","Prior R&D funding")
    sec("contribution","Reasons for participation and contribution")
    sec("financial-situation","Financial capacity")
    sec("tasks","Organisation tasks")
    sec("impact","Organisational impacts")
    sec("public-funding","Public funding requested")
    sec("project-financing","Project financing")
    sec("declarations","4. Declaration preparation notes")
    sec("work-packages","5. Work packages and milestones")
    if has(s("body")){s("body")}
    refs("Supporting references (draft only)")
  }
  else if mode=="technical" {
    sec("technical-context","Technical supporting information")
    if has(s("body")){s("body")}
    refs("References")
  }
  else {
    sec("application-team","1. Project details: consortium")
    sec("application-details","Project details and implementation")
    sec("what","Goals")
    sec("why","Rationale")
    sec("revenue","Revenue")
    sec("excluded-experts","Expert exclusions")
    sec("results","2. Project questions: planned results")
    sec("business-case","Business case")
    sec("commercialisation","Commercialisation and market timing")
    sec("markets","Market conditions")
    sec("sdgs","Sustainable development")
    sec("social-risk","Social and environmental risks")
    sec("innovation","Technical method and innovation")
    sec("state-of-art","State of the art")
    sec("technical-risk","Technical risk")
    sec("project-management","Project management capability")
    sec("international","International collaboration")
    sec("ipr","IP rights strategy")
    sec("civilian-purpose","Civilian scope")
    sec("ethics","Legal and ethical issues")
    sec("finance","3. Organisation: project costs and financial information")
    sec("funding","Funding and financing")
    sec("expertise","Partner expertise")
    sec("cooperation","Prior cooperative R&D")
    sec("previous-funding","Prior R&D funding")
    sec("contribution","Reasons for participation and contribution")
    sec("financial-situation","Financial capacity")
    sec("tasks","Organisation tasks")
    sec("impact","Organisational impacts")
    sec("public-funding","Public funding requested")
    sec("project-financing","Project financing")
    sec("declarations","4. Declaration preparation notes")
    sec("work-packages","5. Work packages and milestones")
    if has(s("body")){s("body")}
    sec("technical-context","Technical supporting information")
    refs("References")
  }
}
