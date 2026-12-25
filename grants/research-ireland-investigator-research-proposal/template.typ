#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=m("document_part",d:"idea")
  set document(title:m("title"))
  set page(paper:"a4",margin:25mm,numbering:if mode in ("abstract","lay-abstract"){none}else{"1"},number-align:center+bottom)
  set text(font:("Calibri",)+latin-sans,size:11pt,lang:"en",region:"IE",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:1pt,spacing:4pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(sticky:true,above:4pt,below:4pt)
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
  if mode=="idea"{
    title()
    if has(s("research-idea")){s("research-idea")}else if has(s("body")){s("body")}
  }else if mode=="plan"{
    title()
    if has(s("research-plan")){s("research-plan")}else if has(s("body")){s("body")}
  }else if mode=="references"{
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:1pt,entry-spacing:4pt,hanging-indent:10mm)}else{title()}
  }else if mode=="abstract"{
    if has(s("abstract")){s("abstract")}else if has(s("body")){s("body")}else{title()}
  }else if mode=="lay-abstract"{
    if has(s("lay-abstract")){s("lay-abstract")}else if has(s("body")){s("body")}else{title()}
  }
}
