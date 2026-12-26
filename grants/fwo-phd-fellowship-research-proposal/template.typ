#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=m("document_part",d:"fundamental")
  set document(title:if has(m("title")){m("title")}else{"FWO PhD Fellowship Research Proposal"})
  set page(paper:"a4",margin:25mm,numbering:none,number-align:right+bottom)
  set text(font:("Calibri",)+latin-sans,size:11pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:6pt,first-line-indent:0pt,justify:false)

  set heading(numbering:none)
  show heading:set text(weight:"bold",size:11pt)
  show heading:set block(sticky:true,above:12pt,below:5pt)
  set figure(gap:8pt)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(leading:3pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table.cell:set par(leading:2pt,spacing:3pt,justify:false)
  let sec(k,l)={if has(s(k)){if l!=""{heading(level:1,l)};s(k);parbreak()}}
  let refs(l)={if has(s("bibliography")){if l!=""{heading(level:1,l)};render-bib(s("bibliography"),size:11pt,leading:3pt,entry-spacing:3pt,hanging-indent:8mm)}}
  let title()=if has(m("title")){heading(level:1,m("title"))}
  let headline=if mode=="strategic" { "PHD FELLOWSHIP STRATEGIC BASIC RESEARCH" } else { "PHD FELLOWSHIP FUNDAMENTAL RESEARCH" }
  if mode!="working" { align(center,text(weight:"bold")[#headline#linebreak()PROJECT OUTLINE]); v(6pt) }

  if mode=="working" {title()}
  if mode=="fundamental" {
    sec("rationale","Rationale and positioning with respect to the state of the art")
    sec("objectives","Scientific research objectives")
    sec("methodology","Research methodology and work plan")
    if has(s("body")){s("body")}
    refs("References")
  }
  else if mode=="strategic" {
    sec("rationale","Rationale and positioning with respect to the state of the art")
    sec("objectives","Scientific research objectives")
    sec("methodology","Research methodology and work plan")
    if has(s("body")){s("body")}
    refs("References")
    if has(s("potential")){pagebreak();align(center,text(weight:"bold")[PHD FELLOWSHIP STRATEGIC BASIC RESEARCH#linebreak()APPLICATION POTENTIAL]);v(6pt);sec("potential","Strategic dimension and application potential")}
  }
  else {
    sec("rationale","Rationale and positioning with respect to the state of the art")
    sec("objectives","Scientific research objectives")
    sec("methodology","Research methodology and work plan")
    if has(s("body")){s("body")}
    if has(s("potential")){pagebreak();align(center,text(weight:"bold")[PHD FELLOWSHIP STRATEGIC BASIC RESEARCH#linebreak()APPLICATION POTENTIAL]);v(6pt);sec("potential","Strategic dimension and application potential")}
    refs("References")
  }
}
