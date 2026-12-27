#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=m("document_part",d:"project")
  set document(title:if has(m("title")){m("title")}else{"SSHRC Connection Grants Proposal Attachments"},author:())
  set page(paper:"us-letter",margin:.75in,numbering:none,number-align:right+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:5pt,first-line-indent:0pt,justify:false)

  set heading(numbering:none)
  show heading:set text(weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  set table(align:left+top)
  show heading:set block(sticky:true,above:12pt,below:5pt)
  set figure(gap:8pt)
  show figure.caption:set par(leading:3pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table.cell:set par(leading:2pt,spacing:3pt,justify:false)
  let sec(k,l)={if has(s(k)){if l!=""{heading(level:1,l)};s(k);parbreak()}}
  let refs(l)={if has(s("bibliography")) or s("bib_manual")!=none or slots.at("bib_entries",default:()).len()>0{if l!=""{heading(level:1,l)};render-bib(s("bibliography"),size:12pt,leading:4pt,entry-spacing:3pt,hanging-indent:8mm)}}
  let title()=if has(m("title")){heading(level:1,m("title"))}

  if mode=="working" {title()} else if has(m("title")) and not ("project","objectives","research","audience","connection","feasibility","results-management","training","capacity","participants","skills","career","abstract","budget","body","bibliography",).any(k=>has(s(k))) {title()}
  if mode=="project" {
    sec("project","Description of the proposed project")
    sec("objectives","Overall goal and specific objectives")
    sec("research","Research to be mobilized")
    sec("audience","Main audiences")
    sec("connection","Importance of connections")
    sec("feasibility","Feasibility within one year")
    sec("results-management","Management of results")
    if has(s("body")){s("body")}
  }
  else if mode=="training" {
    sec("training","Nature and extent of training")
    sec("capacity","Capacity to provide training")
    sec("participants","Number and level of participants")
    sec("skills","Specialized skills")
    sec("career","Career development opportunities")
    if has(s("body")){s("body")}
  }
  else if mode=="summary" {
    sec("abstract","Summary of proposal")
    if has(s("body")){s("body")}
  }
  else if mode=="references" {
    refs("List of references or bibliography")
  }
  else if mode=="budget" {
    sec("budget","Budget justification")
    if has(s("body")){s("body")}
  }
  else {
    sec("project","Description of the proposed project")
    sec("objectives","Overall goal and specific objectives")
    sec("research","Research to be mobilized")
    sec("audience","Main audiences")
    sec("connection","Importance of connections")
    sec("feasibility","Feasibility within one year")
    sec("results-management","Management of results")
    if has(s("body")){s("body")}
    sec("training","Nature and extent of training")
    sec("capacity","Capacity to provide training")
    sec("participants","Number and level of participants")
    sec("skills","Specialized skills")
    sec("career","Career development opportunities")
    sec("abstract","Summary of proposal")
    sec("budget","Budget justification")
    refs("References")
  }
}
