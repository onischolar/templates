#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=m("document_part",d:"description")
  set document(title:m("title"),author:())
  set page(paper:"us-letter",margin:1in,numbering:none,number-align:right+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:false)
  show table.cell:set text(size:11pt)
  show figure.caption:set text(size:11pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  set table(align:left+top)
  show heading:set block(sticky:true,above:12pt,below:5pt)
  set figure(gap:8pt)
  show figure.caption:set par(leading:3pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table.cell:set par(leading:2pt,spacing:3pt,justify:false)
  let answer(c)={
    show heading:set text(size:12pt,weight:"bold",style:"italic")
    show heading.where(level:3):set text(weight:"regular")
    show heading.where(level:4):set text(weight:"regular")
    c
  }
  let sec(k,l)={if has(s(k)){if l!=""{heading(level:1,l)};answer(s(k));parbreak()}}
  let refs(l)={if has(s("bibliography")) or s("bib_manual")!=none or slots.at("bib_entries",default:()).len()>0{if l!=""{heading(level:1,l)};render-bib(s("bibliography"),size:12pt,leading:4pt,entry-spacing:3pt,hanging-indent:8mm)}}
  let title()=if has(m("title")){heading(level:1,m("title"))}

  if mode=="working" {title()} else if has(m("title")) and not ("response","responsiveness","problem","background","objectives","workplan","related-research","market","abstract","budget","body","bibliography",).any(k=>has(s(k))) {title()}
  if mode=="description" {
    sec("response","Response to Previous Review (resubmission only)")
    sec("responsiveness","Responsiveness to USDA SBIR/STTR Program Priorities")
    sec("problem","Identification and Significance of the Problem or Opportunity")
    sec("background","Background and Rationale")
    sec("objectives","Technical Objectives")
    sec("workplan","Work Plan")
    sec("related-research","Related Research or Research and Development")
    sec("market","Potential Commercial Applications and Follow-on Funding")
    if has(s("body")){answer(s("body"))}
  }
  else if mode=="summary" {
    sec("abstract","Summary / Abstract")
    if has(s("body")){answer(s("body"))}
  }
  else if mode=="budget" {
    sec("budget","Budget Justification")
    if has(s("body")){answer(s("body"))}
  }
  else if mode=="references" {
    refs("References")
  }
  else {
    sec("response","Response to Previous Review (resubmission only)")
    sec("responsiveness","Responsiveness to USDA SBIR/STTR Program Priorities")
    sec("problem","Identification and Significance of the Problem or Opportunity")
    sec("background","Background and Rationale")
    sec("objectives","Technical Objectives")
    sec("workplan","Work Plan")
    sec("related-research","Related Research or Research and Development")
    sec("market","Potential Commercial Applications and Follow-on Funding")
    if has(s("body")){answer(s("body"))}
    sec("abstract","Summary / Abstract")
    sec("budget","Budget Justification")
    refs("References")
  }
}
