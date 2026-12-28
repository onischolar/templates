#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"") = {
    let x=meta.at(k,default:d)
    if x==none or x=="" {d} else {x}
  }
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not m("is_blind",d:false)
  let names=if named {m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)} else {()}
  let award=if m("degree",d:"phd")=="other" {m("degree_title")} else {(phd:"Doctor of Philosophy",mphil:"Master of Philosophy",msc:"Master of Science (by Research)",ma:"Master of Arts (by Research)",md:"Doctor of Medicine",dba:"Doctor of Business Administration",edd:"Doctor of Education",other:"Other research degree",).at(m("degree",d:"phd"),default:"Doctor of Philosophy")}
  let sz=11pt
  let lead=sz*.725
  let gap=lead+6pt
  let jump()=pagebreak(weak:true)
  set document(title:if has(m("title")){m("title")}else{"Aston University Thesis"},author:names)
  set page(paper:"a4",margin:(left:20mm,right:15mm,top:15mm,bottom:15mm),numbering:none)
  set text(font:("Arial",)+latin-sans,size:sz,lang:"en",region:"GB",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:gap,justify:false,first-line-indent:0pt)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(leading:3pt,spacing:4pt)
  show quote.where(block:true):set block(inset:(left:1.5em,right:1.5em))
  show quote.where(block:true):set par(leading:3pt,spacing:6pt)
  set figure(gap:6pt)
  show figure.caption: set text(size:sz)
  show figure.caption: set par(leading:3pt,spacing:3pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table.cell:set par(leading:2.5pt,spacing:3pt,justify:false)
  show figure.caption:set text(size:10pt)
  show table.cell:set text(size:10pt)
  set page(numbering:if m("pagination",d:"continuous")=="roman"{"i"}else{"1"},number-align:right+bottom)
  align(center,{
    set par(leading:lead,spacing:8pt)
    if has(m("title")){upper(m("title"))}
    if has(m("subtitle")){parbreak();m("subtitle")}
    if has(m("volume")){parbreak();upper(m("volume"))}
    v(1fr)
    if names.len()>0{upper(names.join(", "));parbreak()}
    if has(award){award}
    v(.7fr)
    [ASTON UNIVERSITY]
    if has(m("submission_date")){parbreak();m("submission_date")}
    if named and names.len()>0{
      v(14pt)
      [© #names.join(", ")#if has(m("submission_year")){[, #m("submission_year")]}]
      parbreak()
      [#names.join(", ") asserts their moral right to be identified as the author of this thesis.]
      if has(s("copyright-statement")){v(.4fr);s("copyright-statement")}
    }
    v(.3fr)
  })
  let front-title(t,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:h=>block(width:100%,above:0pt,below:gap,sticky:true,text(size:sz+3pt,weight:"bold",h.body))
    heading(t)
  }
  let part(t,c,listed:true)=if has(c){
    jump()
    front-title(t,listed:listed)
    c
  }
  jump()
  set page(numbering:"1",number-align:right+bottom)
  set page(numbering:if m("pagination",d:"continuous")=="roman"{"i"}else{"1"},number-align:right+bottom,header:if named and m("submission_mode",d:"examination")=="final" and has(m("running_author")) {align(left,text(size:10pt,[#m("running_author"), #m("award_abbrev",d:"PhD") Thesis, Aston University #m("submission_year")]))}else{none})
  if has(s("abstract")){
    jump()
    front-title([Aston University])
    set par(leading:2pt,spacing:6pt)
    if has(m("title")){m("title");parbreak()}
    if names.len()>0{names.join(", ");parbreak()}
    award
    if has(m("submission_year")){parbreak();str(m("submission_year"))}
    parbreak()
    s("abstract")
    if m("keywords_list",d:()).len()>0{parbreak();[Keywords: #m("keywords_list",d:()).join(", ")]}
  }
  part([Abstract in English],s("abstract-en"))
  if named {part([Dedication],s("dedication"));part([Personal Acknowledgements],s("acknowledgements"));part([Collaborator Acknowledgements],s("contribution"))}
  context if query(heading.where(outlined:true)).len()>0{
    jump()
    front-title([Table of Contents],listed:false)
    set par(leading:3pt,spacing:5pt)
    show outline.entry:e=>block(width:100%,above:if e.level==1 {5pt}else{0pt},below:2pt,e)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  part([List of Abbreviations],s("abbreviations"))
  context for (kind,t) in ((image,[List of Figures]),(table,[List of Tables])){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      jump()
      front-title(t)
      set par(leading:3pt,spacing:4pt)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
    jump()
    if m("pagination",d:"continuous")=="roman"{
      counter(page).update(1)
      set page(numbering:"1",number-align:right+bottom)
    }
    counter(heading).update(0)
    set heading(numbering:"1.1")
    show heading:set block(sticky:true,above:gap+6pt,below:gap)
    show heading.where(level:1):h=>{jump()
      block(width:100%,above:0pt,below:gap,sticky:true,text(size:sz+4pt,weight:"bold",h))
    }
    show heading.where(level:2):set text(size:sz+2pt,weight:"bold")
    show heading.where(level:3):set text(size:sz,weight:"bold")
    show heading.where(level:4):set text(size:sz,weight:"bold",style:"italic")
    show heading.where(level:5):set text(size:sz,weight:"regular",style:"italic")
    show heading.where(level:6):set text(size:sz,weight:"regular",style:"italic")
    if has(s("body")){s("body")}
    if has(s("bibliography")){
      jump()
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:sz,leading:2pt,entry-spacing:7pt,hanging-indent:.5in)
    }
    if has(s("appendix")){
      jump()
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1 {"Appendix "+numbering("A",ns.pos().first())} else {numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      s("appendix")
    }
    
  }
}
