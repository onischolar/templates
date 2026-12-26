#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  set document(title:if has(m("title")){m("title")}else{"Research proposal"})
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:latin-serif,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:7pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:13pt,below:5pt)
  set figure(gap:7pt)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:2pt,spacing:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table.cell:set text(size:12pt)
  show table.cell:set par(leading:2pt,spacing:3pt)
  show footnote.entry:set text(size:10pt)
  let sec(k,label)={if has(s(k)){heading(level:1,label);s(k);parbreak()}}
  let refs()={
    if has(s("bibliography")) {
      heading(level:1,[References])
      if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:2pt,entry-spacing:3pt,hanging-indent:8mm)}
    }
  }
  let all()={
    if has(m("title")){heading(level:1,m("title"))}
    sec("abstract","Abstract (150 words)")
    sec("proposed-programme","Proposed Programme (2,500 words, including references)")
    if has(s("body")){s("body")}
    refs()
    sec("plan-action","Plan of Action (800 words)")
    sec("outputs","Planned Research Outputs (300 words)")
    sec("publication","Publication and Dissemination Plans (500 words)")
    sec("data","Digital Resource and Deposit of Datasets (500 words)")
    sec("overseas","Overseas Travel and Institutions")
    sec("research-leave","Research Leave or Permission")
    sec("biri","British International Research Institutes (500 words)")
    sec("languages","Language Competence")
    sec("participants","Other Participants")
    sec("roles","Role of Other Participants")
    sec("collaboration","Added Value of Collaboration")
    sec("subject","Endangered or Emerging Subject Areas (300 words)")
    sec("ethics","Ethical Issues")
    sec("funding","Other Sources of Funding")
    sec("resubmission","Resubmission Details (500 words)")
    sec("appendix","Questionnaire sample")
  }
  let mode=m("document_part",d:"draft")
  if mode=="draft"{all()}
  else if mode=="questionnaire"{
    sec("appendix","Questionnaire sample")
  }
}
