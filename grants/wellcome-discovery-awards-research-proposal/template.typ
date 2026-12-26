#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=m("document_part",d:"vision")
  set document(title:if has(m("title")){m("title")}else{[Wellcome Research Proposal]})
  set page(paper:"a4",margin:20mm,numbering:if mode in ("references","summary"){none}else{"1"},number-align:center+bottom)
  set text(font:("Arial",)+latin-sans,size:11pt,lang:"en",region:"GB",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:3pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(sticky:true,above:12pt,below:4.5pt)
  set figure(gap:9pt)
  show figure:set par(spacing:6pt)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(leading:3pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table.cell:set text(size:11pt)
  show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
  show footnote.entry:set text(size:11pt)
  let title()=if m("include_title",d:"yes")=="yes" and has(m("title")){
    block(width:100%,sticky:true,below:6pt,text(weight:"bold",m("title")))
  }
  let narrative(b)={
    set par(spacing:10pt)
    b
  }
  if mode=="vision"{
    title()
    for (key,label) in (("aims",[Aims and research questions]),("outcomes",[Expected outcomes]),("background",[Background]),("approach",[Approach and challenges]),("workplan",[Workplan and milestones])){
      if has(s(key)){heading(label);narrative(s(key))}
    }
    if has(s("body")){narrative(s("body"))}
  }else if mode=="additional"{
    title()
    if has(s("additional-information")){narrative(s("additional-information"))}else if has(s("body")){narrative(s("body"))}
  }else if mode=="references"{
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:3pt,entry-spacing:3pt,hanging-indent:10mm)}else{title()}
  }else if mode=="summary"{
    if has(s("abstract")){narrative(s("abstract"))}else if has(s("body")){narrative(s("body"))}else{title()}
  }
}
