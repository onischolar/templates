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
  set text(font:("Arial",)+latin-sans,size:11pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(sticky:true,above:10pt,below:5pt)
  set figure(gap:7pt)
  show table.cell:set text(size:11pt)
  let answer-content(k)={
    show heading: set text(size: 11pt, weight: "bold", style: "normal")
    show heading.where(level: 2): set text(size: 11pt, weight: "bold", style: "italic")
    show heading.where(level: 3): set text(size: 11pt, weight: "regular", style: "italic")
    show heading.where(level: 4): set text(size: 11pt, weight: "regular", style: "italic")
    show heading.where(level: 5): set text(size: 11pt, weight: "regular", style: "italic")
    show heading.where(level: 6): set text(size: 11pt, weight: "regular", style: "italic")
    s(k)
  }
  let sec(k,label,level:2)={
    heading(level:level,label)
    if has(s(k)){answer-content(k);parbreak()}
  }
  let refs(label:[References])={
    if has(s("bibliography")){
      heading(level:1,label)
      render-bib(s("bibliography"),size:9pt,leading:2pt,entry-spacing:3pt,hanging-indent:6mm)
    }
  }
  show heading.where(level:1):set text(size:14pt)
  show figure.caption:set text(size:9pt)
  if has(m("title")){text(size:14pt,weight:"bold",m("title"));parbreak()}
  if has(s("abstract")){answer-content("abstract")}
  heading(level:1,"1. Excellence")
  sec("state-of-art","1.1 State of the art, knowledge needs and project objectives")
  sec("methodology","1.2 Research questions and hypotheses, theoretical approach and methodology")
  sec("ethics","1.3 Ethical issues")
  sec("novelty","1.4 Novelty and ambition")
  if has(s("body")){answer-content("body")}
  heading(level:1,"2. Impact")
  if m("scheme",d:"researcher")=="mobility" {
    sec("career-prospects","2.1 Potential for enhancement of the career prospects of the researcher")
    sec("academic-impact","2.2 Potential for academic impact of the research project")
    sec("societal-impact","2.3 Potential for societal impact of the research project (optional)")
    sec("communication","2.4 Measures for communication and exploitation")
  } else {
    sec("academic-impact","2.1 Potential for academic impact of the research project")
    sec("societal-impact","2.2 Potential for societal impact of the research project (optional)")
    sec("communication","2.3 Measures for communication and exploitation")
  }
  heading(level:1,"3. Implementation")
  sec("team","3.1 Project manager and project group")
  sec("management","3.2 Project organisation and management")
  refs()
  if has(s("appendix")){answer-content("appendix")}
}
