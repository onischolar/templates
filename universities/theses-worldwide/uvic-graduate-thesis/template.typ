#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not m("is_blind",d:false)
  let names=if named{m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)}else{()}
  let selected=m("degree",d:"Doctor of Philosophy")
  let degree=if selected=="Other degree" and has(m("degree_title")){m("degree_title")}else{selected}
  let doctoral=selected=="Doctor of Philosophy" or (selected=="Other degree" and m("degree_level",d:"doctoral")=="doctoral")
  let kind=if doctoral{"Dissertation"}else{"Thesis"}
  let sz=int(m("body_size",d:"12"))*1pt
  let lead=if m("spacing",d:"1.5")=="2"{sz}else{sz*.5}
  let body-font=if m("font_family",d:"sans")=="serif"{latin-serif}else{latin-sans}
  set document(title:m("title"),author:names)
  set text(font:body-font,size:sz,lang:"en",region:"CA",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:1in,numbering:none,footer-descent:10%)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  let title-details()={
    set text(size:14pt,weight:"regular")
    set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
    if has(m("title")){block(width:100%,m("title"))}
    v(12pt)
    if names.len()>0{[by];v(12pt);names.join(", ")}
    v(9pt)
    if named and has(s("previous-degrees")){text(size:12pt,s("previous-degrees"))}
  }
  align(center,{
    set text(size:14pt)
    set par(leading:4pt,spacing:4pt)
    v(.5fr)
    title-details()
    v(.9fr)
    [A #kind Submitted in Partial Fulfillment of the]
    parbreak()
    [Requirements for the Degree of]
    v(10pt)
    upper(degree)
    v(10pt)
    if has(m("school")){m("school")}
    v(.9fr)
    if named and names.len()>0{[©#names.join(", ")#if has(m("copyright_year")){[, #m("copyright_year")]}];parbreak()}
    [University of Victoria]
    v(.3fr)
    set text(size:12pt)
    let license=m("license",d:"all-rights-reserved")
    if license=="all-rights-reserved"{
      [All rights reserved. This #lower(kind) may not be reproduced in whole or in part, by photocopy or other means, without the permission of the author.]
    }else{
      [This work is licensed under a Creative Commons #if license=="CC BY 4.0"{[Attribution 4.0 International License]}else if license=="CC BY-NC 4.0"{[Attribution-NonCommercial 4.0 International License]}else{[Attribution-NonCommercial-NoDerivatives 4.0 International License]} (#license).]
    }
    v(.28fr)
    [We acknowledge and respect the Lək̓ʷəŋən (Songhees and Xʷsepsəm/Esquimalt) Peoples on whose territory the university stands, and the Lək̓ʷəŋən and W̱SÁNEĆ Peoples whose historical relationships with the land continue to this day.]
    v(.3fr)
  })
  fresh()
  set page(numbering:"i",number-align:right+top)
  if has(s("body")) or has(s("abstract")) or has(s("bibliography")) or has(s("appendix")) or has(s("introduction")){counter(page).update(2)}
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,align(center,text(size:14pt,weight:"bold",it.body)))
    heading(x)
  }
  let front(x,body)=if has(body){fresh();front-title(x);body}
  if has(s("body")) or has(s("abstract")) or has(s("supervisory-committee")) or has(s("introduction")){
    align(center,title-details())
    v(32pt)
    {
      set heading(numbering:none,outlined:true)
      show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,text(size:14pt,it.body))
      heading([Supervisory Committee])
    }
    if named and has(s("supervisory-committee")){s("supervisory-committee")}
  }
  front([Abstract],s("abstract"))
  context if query(heading.where(outlined:true)).len()>0{
    fresh()
    front-title([Table of Contents])
    set par(leading:3pt,spacing:3pt)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,label) in ((table,[List of Tables]),(image,[List of Figures])){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      fresh()
      front-title(label)
      set par(leading:3pt,spacing:3pt)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  front([List of Abbreviations],s("abbreviations"))
  front([Glossary],s("glossary"))
  if named{front([Acknowledgements],s("acknowledgements"));front([Dedication],s("dedication"));front([Frontispiece],s("frontispiece"))}
  fresh()
  set page(numbering:"1")
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) or has(s("introduction")) or has(s("conclusion")){
    counter(page).update(1)
    fresh()
    counter(heading).update(0)
    set par(spacing:lead + sz*0.5)
    let words=("One","Two","Three","Four","Five","Six","Seven","Eight","Nine","Ten","Eleven","Twelve","Thirteen","Fourteen","Fifteen","Sixteen","Seventeen","Eighteen","Nineteen","Twenty")
    set heading(numbering:(..ns)=>if ns.pos().len()==1{"Chapter "+words.at(ns.pos().first()-1,default:str(ns.pos().first()))}else{numbering("1.1",..ns.pos())})
    show heading:set block(sticky:true,above:lead + sz,below:lead)
    show heading.where(level:1):it=>block(width:100%,sticky:true,above:0pt,below:lead,align(center,text(size:14pt,weight:"bold",it)))
    show heading.where(level:2):set text(size:sz,weight:"bold")
    show heading.where(level:3):set text(size:sz,weight:"bold",style:"italic")
    set figure(gap:6pt)
    show figure:set par(spacing:6pt)
    show figure.caption:set text(size:10pt)
    show figure.caption:set par(leading:3pt,justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set text(size:10pt)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(leading:0pt,spacing:0pt)
    let seq(c)=if c.has("children"){c.children}else{(c,)}
    let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
    let flow(c)={for x in seq(c){if major(x){fresh()};x}}
    if has(s("introduction")){
      set heading(numbering:none)
      if not seq(s("introduction")).any(major){heading([Introduction])}
      flow(s("introduction"))
    }
    counter(heading).update(0)
    if has(s("body")){flow(s("body"))}
    if has(s("conclusion")){
      set heading(numbering:none)
      fresh()
      if not seq(s("conclusion")).any(major){heading([Conclusion])}
      flow(s("conclusion"))
    }
    if has(s("bibliography")){fresh();heading(numbering:none,[References]);render-bib(s("bibliography"),size:sz,leading:0pt,entry-spacing:lead,hanging-indent:.5in)}
    if has(s("appendix")){
      fresh()
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{"Appendix "+numbering("A",ns.pos().first())}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      flow(s("appendix"))
    }
  }
}
