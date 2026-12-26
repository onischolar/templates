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
  set text(font:latin-serif,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:10pt,below:5pt)
  set figure(gap:7pt)
  show table.cell:set text(size:12pt)
  let sec(k,label,level:2)={
    heading(level:level,label)
    if has(s(k)){s(k);parbreak()}
  }
  let refs(label:[References])={
    if has(s("bibliography")){
      heading(level:1,label)
      render-bib(s("bibliography"),size:12pt,leading:2pt,entry-spacing:3pt,hanging-indent:6mm)
    }
  }
  heading(level:1,[Research security self-assessment])
  if has(m("title")){m("title");parbreak()}
  heading(level:1,"A. Self-assessment")
  sec("partners","1. Collaborators with research security risks (yes/no)")
  sec("critical-tech","2. Critical technology sector (yes/no)")
  sec("dual-use","3. Dual-use potential of outputs or equipment (yes/no)")
  sec("other-risks","4. Other identifiable research security risks (yes/no)")
  heading(level:1,"B. Risk factors and management")
  sec("justifications","Justification of each answer")
  sec("assessment","Risk description, impact and probability")
  sec("management","Risk management plan")
  if has(s("abstract")){s("abstract")}
  if has(s("body")){s("body")}
  refs()
  if has(s("appendix")){s("appendix")}
}
