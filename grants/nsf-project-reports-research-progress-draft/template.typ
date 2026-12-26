#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  set document(title:if has(m("title")){m("title")}else{"Research proposal"})
  set page(paper:"us-letter",margin:25.4mm,numbering:"1",number-align:center+bottom)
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
    sec("abstract","Summary")
    sec("goals","Accomplishments: Major Goals")
    sec("accomplishments","Accomplishments: Activities and Results")
    sec("training","Accomplishments: Training and Professional Development")
    sec("dissemination","Accomplishments: Dissemination")
    sec("next-period","Accomplishments: Next Reporting Period")
    sec("products","Products and Research Outputs")
    sec("participants","Participants and Collaborating Organizations")
    sec("impact","Impact")
    sec("change","Changes in Approach")
    sec("problems","Problems and Resolutions")
    sec("special","Special Reporting Requirements")
    sec("public-outcomes","Project Outcomes Report for the Public (up to 800 words)")
    if has(s("body")){s("body")}
    refs()
    sec("appendix","Supporting figures and tables")
  }
  let mode=m("document_part",d:"draft")
  if mode=="draft"{all()}
  else if mode=="progress"{
    sec("goals","Accomplishments: Major Goals")
    sec("accomplishments","Accomplishments: Activities and Results")
    sec("training","Accomplishments: Training and Professional Development")
    sec("dissemination","Accomplishments: Dissemination")
    sec("next-period","Accomplishments: Next Reporting Period")
    sec("products","Products and Research Outputs")
    sec("participants","Participants and Collaborating Organizations")
    sec("impact","Impact")
    sec("change","Changes in Approach")
    sec("problems","Problems and Resolutions")
    sec("special","Special Reporting Requirements")
    if has(s("body")){s("body")}
    refs()
  }
  else if mode=="public"{
    sec("public-outcomes","Project Outcomes Report for the Public (up to 800 words)")
  }
  else if mode=="support"{
    sec("appendix","Supporting figures and tables")
  }
}
