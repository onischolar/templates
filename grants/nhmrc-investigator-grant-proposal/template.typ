#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  set document(title:if has(m("title")){m("title")}else{[Investigator Grant Proposal]})
  let id=m("application_id")
  let surname=if meta.is_blind{""}else{m("surname")}
  let head=if has(id) or has(surname){text(size:12pt,[#id #h(1fr) #surname])}else{none}
  set page(paper:"a4",margin:20mm,header:head,numbering:"1",number-align:bottom+center,footer-descent:7pt)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"AU",top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:8pt,below:4pt)
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  set table(align:left+top,inset:3pt)
  show table.cell:set text(size:12pt)
  show footnote.entry:set text(size:12pt)
  let mode=m("document_part",d:"combined")
  if mode!="references"{
    heading(level:1,[Research Proposal])
    if has(s("body")){s("body")}
    if has(s("variables")){
      heading(level:2,[Integration of sex, gender, variations of sex characteristics and sexual orientation])
      s("variables")
    }
  }
  if mode!="research" and has(s("bibliography")){
    if mode=="combined"{pagebreak(weak:true)}
    heading(level:1,[References])
    render-bib(s("bibliography"),size:12pt,leading:2pt,entry-spacing:4pt)
  }
}
