#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=m("document_part",d:"narrative")
  set document(title:if has(m("title")){m("title")}else{"IES Education Research Project Narrative"})
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:right+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:5pt,first-line-indent:0pt,justify:false)
  show table.cell:set text(size:10pt)
  show figure.caption:set text(size:10pt)
  set heading(numbering:none)
  show heading:set text(weight:"bold")
  show heading:set block(sticky:true,above:12pt,below:5pt)
  set figure(gap:8pt)
  show figure.caption:set par(leading:3pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table.cell:set par(leading:2pt,spacing:3pt,justify:false)
  let sec(k,l)={if has(s(k)){if l!=""{heading(level:1,l)};s(k);parbreak()}}
  let refs(l)={if has(s("bibliography")){if l!=""{heading(level:1,l)};render-bib(s("bibliography"),size:12pt,leading:4pt,entry-spacing:3pt,hanging-indent:8mm)}}
  let title()=if has(m("title")){heading(level:1,m("title"))}

  if mode=="working" or not (("background", "research-plan", "methods", "personnel", "resources", "appendix", "abstract", "participants", "consent", "risk", "knowledge", "sites", "body", "bibliography").any(k=>has(s(k)))) {title()}
  if mode=="narrative" {
    sec("background","Significance")
    sec("research-plan","Research plan")
    sec("methods","Methods")
    sec("personnel","Personnel")
    sec("resources","Resources")
    if has(s("body")){s("body")}
    sec("appendix","Appendices")
  }
  else if mode=="summary" {
    sec("abstract","Project Summary / Abstract")
  }
  else if mode=="references" {
    refs("References")
  }
  else if mode=="subjects" {
    sec("participants","Study population and recruitment")
    sec("consent","Consent and procedures")
    sec("risk","Potential risks and protection")
    sec("knowledge","Importance of knowledge")
    sec("sites","Sites of human-subject research")
  }
  else {
    sec("background","Significance")
    sec("research-plan","Research plan")
    sec("methods","Methods")
    sec("personnel","Personnel")
    sec("resources","Resources")
    if has(s("body")){s("body")}
    sec("appendix","Appendices")
    sec("abstract","Project Summary / Abstract")
    sec("participants","Study population and recruitment")
    sec("consent","Consent and procedures")
    sec("risk","Potential risks and protection")
    sec("knowledge","Importance of knowledge")
    sec("sites","Sites of human-subject research")
    refs("References")
  }
}
