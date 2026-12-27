#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=m("document_part",d:"narrative")
  set document(title:m("title"),author:())
  set page(paper:"us-letter",margin:1in,numbering:none,number-align:right+bottom)
  set text(font:("Arial",)+latin-sans,size:11pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:6pt,first-line-indent:0pt,justify:false)

  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  set table(align:left+top)
  show heading:set block(sticky:true,above:12pt,below:5pt)
  set figure(gap:8pt)
  show figure.caption:set par(leading:3pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table.cell:set par(leading:2pt,spacing:3pt,justify:false)
  let answer(c)={
    show heading:set text(size:11pt,weight:"bold",style:"italic")
    show heading.where(level:3):set text(weight:"regular")
    show heading.where(level:4):set text(weight:"regular")
    c
  }
  let sec(k,l)={if has(s(k)){if l!=""{heading(level:1,l)};answer(s(k));parbreak()}}
  let refs(l)={if has(s("bibliography")) or s("bib_manual")!=none or slots.at("bib_entries",default:()).len()>0{if l!=""{heading(level:1,l)};render-bib(s("bibliography"),size:11pt,leading:3pt,entry-spacing:3pt,hanging-indent:8mm)}}
  let title()=if has(m("title")){heading(level:1,m("title"))}

  if mode=="working" {title()} else if has(m("title")) and not ("organization-background","fiscal-health","programming-history","purpose","abstract","project-description","schedule","engagement","goals","partners","roles","budget-notes","body","bibliography",).any(k=>has(s(k))) {title()}
  if mode=="narrative" {
    sec("organization-background","5. Organization Background (2,500 characters)")
    sec("fiscal-health","7. Fiscal Health (1,000 characters)")
    sec("programming-history","8. Arts Programming History (five examples, 750 characters each)")
    sec("purpose","10. Project Purpose (200 characters)")
    sec("abstract","11. Project Summary (500 characters)")
    sec("project-description","12. Project Description (5,000 characters)")
    if has(s("body")){answer(s("body"))}
    sec("schedule","13b. Schedule of Key Project Dates (1,500 characters)")
    sec("engagement","14. Engagement with Intended Community, Participants and Audience (2,000 characters)")
    sec("goals","15. Project Goals and Monitoring (1,000 characters)")
    sec("partners","16. Selection of Project Partners and Key Individuals (1,500 characters)")
    sec("roles","17d. Individual Bio / Partner Description and Role (1,000 characters each)")
    sec("budget-notes","18. Additional Project Budget Notes (750 characters)")
    refs("Draft references (not a portal field)")
  }
  else {
    sec("organization-background","5. Organization Background (2,500 characters)")
    sec("fiscal-health","7. Fiscal Health (1,000 characters)")
    sec("programming-history","8. Arts Programming History (five examples, 750 characters each)")
    sec("purpose","10. Project Purpose (200 characters)")
    sec("abstract","11. Project Summary (500 characters)")
    sec("project-description","12. Project Description (5,000 characters)")
    if has(s("body")){answer(s("body"))}
    sec("schedule","13b. Schedule of Key Project Dates (1,500 characters)")
    sec("engagement","14. Engagement with Intended Community, Participants and Audience (2,000 characters)")
    sec("goals","15. Project Goals and Monitoring (1,000 characters)")
    sec("partners","16. Selection of Project Partners and Key Individuals (1,500 characters)")
    sec("roles","17d. Individual Bio / Partner Description and Role (1,000 characters each)")
    sec("budget-notes","18. Additional Project Budget Notes (750 characters)")
    refs("References")
  }
}
