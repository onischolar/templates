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
  let award=if m("degree",d:"phd")=="other" {m("degree_title")} else {(phd:"Doctor of Philosophy",mphil:"Master of Philosophy",other:"Professional Doctorate",).at(m("degree",d:"phd"),default:"Doctor of Philosophy")}
  let sz=12pt
  let lead=if m("line_spacing",d:"one-half")=="double" {sz*1.3} else {sz*.725}
  let gap=lead+5pt
  let jump()=pagebreak(weak:true)
  set document(title:if has(m("title")){m("title")}else{"Queen Margaret University Thesis"},author:names)
  set page(paper:"a4",margin:(left:40mm,right:25mm,top:20mm,bottom:40mm),numbering:none)
  set text(font:if m("font",d:"serif")=="sans"{("Arial",)+latin-sans}else{("Times New Roman",)+latin-serif},size:sz,lang:"en",region:"GB",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:gap,justify:true,first-line-indent:0pt)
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
  
  align(center+horizon,{
 set text(size:20pt)
 set par(leading:10pt,spacing:25pt,justify:false)
 if has(m("title")){upper(m("title"));parbreak()}
 if names.len()>0{upper(names.join(", "));parbreak()}
 if has(award){[A thesis submitted in partial fulfilment of the requirements for the degree of];parbreak();award}
 parbreak()
 [QUEEN MARGARET UNIVERSITY]
 if has(m("submission_year")){parbreak();m("submission_year")}
 if has(m("cc_license")){parbreak();text(size:12pt,m("cc_license"))}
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
  set page(numbering:"i",number-align:center+bottom)
  if has(s("abstract")){
 jump()
 front-title([Abstract])
 set par(leading:0pt,spacing:8pt)
 s("abstract")
 if meta.at("keywords_list",default:()).len()>0{parbreak();[*Keywords:* #meta.keywords_list.join(", ")]}
 }
 if named and has(s("acknowledgements")){
 jump()
 front-title([Acknowledgements])
 set par(leading:0pt,spacing:8pt)
 s("acknowledgements")
 }
 if named {part([Declaration],s("declaration"))}
  context if query(heading.where(outlined:true)).len()>0{
    jump()
    front-title([Table of Contents],listed:false)
    set par(leading:sz/2,spacing:sz/2)
    show outline.entry:e=>block(width:100%,above:if e.level==1 {5pt}else{0pt},below:2pt,e)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,t) in ((image,[List of Figures]),(table,[List of Tables])){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      jump()
      front-title(t)
      set par(leading:3pt,spacing:4pt)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  part([List of Abbreviations],s("abbreviations"))
  part([Glossary],s("glossary"))
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
    jump()
    set page(numbering:"1",number-align:center+bottom)
    counter(page).update(1)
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
      render-bib(s("bibliography"),size:sz,leading:0pt,entry-spacing:gap,hanging-indent:.5in)
    }
    if has(s("appendix")){
      jump()
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1 {"Appendix "+numbering("A",ns.pos().first())} else {numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      s("appendix")
    }
    
  }
  part([Index],s("index"))
}
