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
  set text(font:latin-sans,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:10pt,below:5pt)
  set figure(gap:7pt)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:3pt,spacing:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table.cell:set text(size:12pt)
  show table.cell:set par(leading:3pt,spacing:3pt)
  show footnote.entry:set text(size:10pt)
  let sec(k,label)={if has(s(k)){heading(level:1,label);s(k);parbreak()}}
  let refs()={if has(s("bibliography")){heading(level:1,[References]);render-bib(s("bibliography"),size:12pt,leading:3pt,entry-spacing:3pt,hanging-indent:8mm)}}
  let all()={
    sec("abstract",[Summary])
    sec("technical","Science/Technical/Management")
    sec("osdmp","Open Science and Data Management Plan")
    sec("mentoring","Mentoring Plan or Agreement")
    sec("readiness","Research Readiness Statement")
    sec("biosketch","Biosketches")
    sec("support","Current and Pending Support")
    sec("resources","Statements, Letters, and Facility, Equipment, and Other Resources")
    sec("acknowledgements","Acknowledgements")
    sec("budget","Budget and Narrative")
    if has(s("body")){s("body")}
    refs()
    sec("appendix",[Appendix])
  }
  let mode=m("document_part",d:"draft")
  if mode=="draft"{all()}
  else if mode=="anonymous"{
    sec("technical","Science/Technical/Management")
    if has(s("body")){s("body")}
    refs()
    sec("osdmp","Open Science and Data Management Plan")
    sec("mentoring","Mentoring Plan or Agreement")
  }
  else if mode=="resources"{
    sec("readiness","Research Readiness Statement")
    sec("biosketch","Biosketches")
    sec("support","Current and Pending Support")
    sec("resources","Statements, Letters, and Facility, Equipment, and Other Resources")
    sec("acknowledgements","Acknowledgements")
    sec("budget","Budget and Narrative")
    if has(s("body")){s("body")}
  }
  if not ("abstract","body","technical","osdmp","mentoring","readiness","biosketch","support","resources","acknowledgements","budget","bibliography","appendix",).any(k=>has(s(k))) and has(m("title")){m("title")}
}
