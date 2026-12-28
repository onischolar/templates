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
  let award=if m("degree",d:"phd")=="other" {m("degree_title")} else {(phd:"Doctor of Philosophy (PhD)",mphil:"Master of Philosophy (MPhil)",llm:"Master of Law (by Research)",prior:"Doctor of Philosophy by Prior Publication",sjd:"Doctor of Legal Science (Research)",other:"Professional Doctorate Degree",).at(m("degree",d:"phd"),default:"Doctor of Philosophy (PhD)")}
  let sz=12pt
  let lead=sz*.725
  let gap=9pt
  let jump()=pagebreak(weak:true)
  set document(title:if has(m("title")){m("title")}else{"Bond University Thesis"},author:names)
  set page(paper:"a4",margin:(inside:30mm,outside:20mm,top:20mm,bottom:30mm),numbering:none)
  set text(font:if m("font",d:"sans")=="serif"{("Times New Roman",)+latin-serif}else{("Arial",)+latin-sans},size:sz,lang:"en",region:"GB",fill:black,top-edge:1em,bottom-edge:0pt)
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
  
  [#metadata(none)<bond-title-page>]
  align(center,{
 set par(leading:5pt,spacing:12pt)
 v(.7fr)
 text(size:24pt,weight:"bold",[BOND UNIVERSITY])
 v(1.1fr)
 if has(m("title")){text(size:14pt,weight:"bold",m("title"));parbreak()}
 v(.65fr)
 if names.len()>0{text(size:14pt,names.join(", "));parbreak()}
 v(.65fr)
 if has(award){[Submitted in total fulfilment of the requirements of];parbreak();award}
 if has(m("submission_date")){parbreak();m("submission_date")}
 if has(m("school")){parbreak();(business:[Bond Business School],health:[Faculty of Health Sciences and Medicine],law:[Faculty of Law],society:[Faculty of Society and Design]).at(m("school"),default:m("school"))}
 v(.45fr)
 if has(m("supervisors")){m("supervisors");parbreak()}
 if has(m("funding")){v(8pt);text(size:11pt,style:"italic",m("funding"))}
 v(.8fr)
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
  part([Abstract],s("abstract"))
 if meta.at("keywords_list",default:()).len()>0{part([Keywords],meta.keywords_list.join(", "))}
 if named {
 if has(s("declaration")){
 jump()
 front-title([Statement of Authorship])
 s("declaration")
 v(24pt)
 [Signature: #box(width:65mm,line(length:100%,stroke:.5pt))]
 v(12pt)
 [Date: #box(width:38mm,line(length:100%,stroke:.5pt))]
 }
 part([Declaration of Author Contributions],s("contribution"))
 part([Research Outputs and Publications During Candidature],s("publications"))
 part([Ethics Declaration],s("ethics-declaration"))
 part([Copyright Declaration],s("copyright-statement"))
 part([Acknowledgements],s("acknowledgements"))
 }
  context if ("abstract","declaration","contribution","publications","ethics-declaration","copyright-statement","acknowledgements","body","bibliography","appendix","diagrams","abbreviations","glossary","index").any(k=>has(s(k))){
    jump()
    front-title([Table of Contents],listed:true)
    set par(leading:3pt,spacing:5pt)
    show outline.entry:e=>block(width:100%,above:if e.level==1 {5pt}else{0pt},below:2pt,e)
    link(<bond-title-page>)[Title Page #box(width:1fr,repeat[.]) i]
    parbreak()
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,t) in ((table,[List of Tables]),(image,[List of Figures])){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      jump()
      front-title(t)
      set par(leading:3pt,spacing:4pt)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  part([List of Diagrams],s("diagrams"))
 part([Abbreviations],s("abbreviations"))
  part([Glossary],s("glossary"))
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
    jump()
    set page(numbering:"1",number-align:center+bottom)
    counter(page).update(1)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1 { "Chapter "+str(ns.pos().first())+": " } else { numbering("1.1",..ns.pos()) })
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
      render-bib(s("bibliography"),size:sz,leading:lead,entry-spacing:gap,hanging-indent:.5in)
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
