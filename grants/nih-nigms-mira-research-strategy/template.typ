#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=m("document_part",d:"strategy")
  set document(title:if has(m("title")){m("title")}else{"NIH NIGMS MIRA R35 Research Strategy and Attachments"},author:())
  set page(paper:"us-letter",margin:.5in,numbering:none,number-align:right+bottom)
  set text(font:latin-sans,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:6pt,first-line-indent:0pt,justify:false)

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

  if mode=="working" {title()} else if has(m("title")) and not ("background","gaps","recent-progress","future-plans","rigor","resources","abstract","institutional-commitment","career-support","body","bibliography",).any(k=>has(s(k))) {title()}
  if mode=="strategy" {
    sec("background","Background")
    sec("gaps","Key gaps and challenges")
    sec("recent-progress","Recent Progress")
    sec("future-plans","Overview of Future Research Plans")
    sec("rigor","Rigor and reproducibility")
    sec("resources","Balance of effort and resources")
    if has(s("body")){s("body")}
  }
  else if mode=="abstract" {
    sec("abstract","Project Summary / Abstract")
    if has(s("body")){s("body")}
  }
  else if mode=="letter" {
    sec("institutional-commitment","Institutional commitment")
    sec("resources","Research support and resources")
    sec("career-support","Career development and mentoring")
    if has(s("body")){s("body")}
  }
  else if mode=="references" {
    refs("Bibliography & References Cited")
  }
  else {
    sec("background","Background")
    sec("gaps","Key gaps and challenges")
    sec("recent-progress","Recent Progress")
    sec("future-plans","Overview of Future Research Plans")
    sec("rigor","Rigor and reproducibility")
    sec("resources","Balance of effort and resources")
    if has(s("body")){s("body")}
    sec("abstract","Project Summary / Abstract")
    sec("institutional-commitment","Institutional commitment")
    sec("career-support","Career development and mentoring")
    refs("References")
  }
}
