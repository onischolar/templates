#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=m("document_part",d:"proposal")
  set document(title:if has(m("title")){m("title")}else{"Formas Career Grant Research Project Draft"},author:())
  set page(paper:"a4",margin:25mm,numbering:none,number-align:right+bottom)
  set text(font:("Verdana",)+latin-sans,size:11pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:5pt,first-line-indent:0pt,justify:false)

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
  let refs(l)={if has(s("bibliography")) or s("bib_manual")!=none or slots.at("bib_entries",default:()).len()>0{if l!=""{heading(level:1,l)};render-bib(s("bibliography"),size:11pt,leading:3pt,entry-spacing:3pt,hanging-indent:8mm)}}
  let title()=if has(m("title")){heading(level:1,m("title"))}

  if mode=="working" {title()} else if has(m("title")) and not ("swedish-title","english-title","popular-science","swedish-summary","abstract","knowledge","career","implementation","organisations","societal-relevance","body","bibliography",).any(k=>has(s(k))) {title()}
  if mode=="proposal" {
    sec("swedish-title","Swedish title")
    sec("english-title","English title")
    sec("popular-science","Popular science description (Swedish)")
    sec("swedish-summary","Swedish summary")
    sec("abstract","English summary")
    sec("knowledge","Knowledge contributions")
    sec("career","Skills, qualifications and career development")
    sec("implementation","Implementation")
    sec("organisations","Home and host organisations")
    sec("societal-relevance","Societal relevance")
    if has(s("body")){s("body")}
    refs("List of references")
  }
  else {
    sec("swedish-title","Swedish title")
    sec("english-title","English title")
    sec("popular-science","Popular science description (Swedish)")
    sec("swedish-summary","Swedish summary")
    sec("abstract","English summary")
    sec("knowledge","Knowledge contributions")
    sec("career","Skills, qualifications and career development")
    sec("implementation","Implementation")
    sec("organisations","Home and host organisations")
    sec("societal-relevance","Societal relevance")
    if has(s("body")){s("body")}
    refs("References")
  }
}
