#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  set document(title:if has(m("title")){m("title")}else{"Research proposal"})
  set page(paper:"us-letter",margin:25.4mm,numbering:none,number-align:center+bottom)
  set text(font:latin-serif,size:11pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(sticky:true,above:10pt,below:5pt)
  set figure(gap:7pt)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(leading:2pt,spacing:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table.cell:set text(size:11pt)
  show table.cell:set par(leading:2pt,spacing:3pt)
  show footnote.entry:set text(size:10pt)
  let sec(k,label)={if has(s(k)){heading(level:1,label);s(k);parbreak()}}
  let refs()={if has(s("bibliography")){heading(level:1,[Bibliography]);render-bib(s("bibliography"),size:11pt,leading:2pt,entry-spacing:3pt,hanging-indent:8mm)}}
  let all()={
    sec("abstract",[Summary])
    sec("contribution","Significance and contribution")
    sec("methods","Organization and methods")
    sec("competencies","Competencies, skills, and access")
    sec("product","Final product and dissemination")
    sec("workplan","Work plan")
    sec("resume","Résumé")
    sec("sample","Editions or translations")
    sec("database","Database entry")
    sec("visual","Visual materials")
    if has(s("body")){s("body")}
    refs()
    sec("appendix",[Appendix])
  }
  let mode=m("document_part",d:"draft")
  if mode=="draft"{all()}
  else if mode=="narrative"{
    sec("contribution","Significance and contribution")
    sec("methods","Organization and methods")
    sec("competencies","Competencies, skills, and access")
    sec("product","Final product and dissemination")
    if has(s("body")){s("body")}
  }
  else if mode=="workplan"{
    sec("workplan","Work plan")
    if has(s("body")){s("body")}
  }
  else if mode=="references"{
    refs()
  }
  else if mode=="resume"{
    sec("resume","Résumé")
    if has(s("body")){s("body")}
  }
  else if mode=="sample"{
    sec("sample","Editions or translations")
    if has(s("body")){s("body")}
  }
  else if mode=="database"{
    sec("database","Database entry")
    if has(s("body")){s("body")}
  }
  else if mode=="visual"{
    sec("visual","Visual materials")
    if has(s("body")){s("body")}
  }
  if not ("abstract","body","contribution","methods","competencies","product","workplan","resume","sample","database","visual","bibliography","appendix",).any(k=>has(s(k))) and has(m("title")){m("title")}
}
