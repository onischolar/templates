#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=m("document_part",d:"fellowship")
  set document(title:if has(m("title")){m("title")}else{"American Heart Association Research Award Plan"})
  set page(paper:"us-letter",margin:0.75in,numbering:none,number-align:right+bottom)
  set text(font:("Arial",)+latin-sans,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:4pt,spacing:5pt,first-line-indent:0pt,justify:false)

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

  if mode=="working" or not (("aims", "significance", "preliminary", "approach", "ethics", "career-goals", "career-activities", "mentor", "career-evaluation", "body", "bibliography").any(k=>has(s(k)))) {title()}
  if mode=="fellowship" {
    sec("aims","1. Specific Aims")
    sec("significance","2. Research Strategy — Significance")
    sec("preliminary","Preliminary Studies")
    sec("approach","Approach")
    if has(s("body")){s("body")}
    sec("ethics","Ethical aspects")
  }
  else if mode=="career" {
    sec("aims","1. Specific Aims")
    sec("significance","2. Background and Significance")
    sec("preliminary","3. Preliminary Studies")
    sec("approach","4. Research Design and Methods")
    if has(s("body")){s("body")}
    sec("ethics","Ethical aspects")
  }
  else if mode=="literature" {
    refs("Literature Cited")
  }
  else if mode=="development" {
    sec("career-goals","Career goals")
    sec("career-activities","Career development activities")
    sec("mentor","Mentoring")
    sec("career-evaluation","Evaluation and milestones")
  }
  else {
    sec("aims","1. Specific Aims")
    sec("significance","2. Research Strategy — Significance")
    sec("preliminary","Preliminary Studies")
    sec("approach","Approach")
    if has(s("body")){s("body")}
    sec("ethics","Ethical aspects")
    sec("career-goals","Career goals")
    sec("career-activities","Career development activities")
    sec("mentor","Mentoring")
    sec("career-evaluation","Evaluation and milestones")
    refs("References")
  }
}
