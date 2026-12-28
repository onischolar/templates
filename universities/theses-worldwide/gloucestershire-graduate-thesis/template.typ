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
  let award=if m("degree",d:"phd")=="other" {m("degree_title")} else {(phd:"Doctor of Philosophy",mphil:"Master of Philosophy",mres:"Master of Research",msc:"Master of Science by Research",ma:"Master of Arts by Research",other:"Other research degree",).at(m("degree",d:"phd"),default:"Doctor of Philosophy")}
  let sz=12pt
  let lead=if m("line_spacing",d:"one-half")=="double"{sz*1.3}else{sz*.725}
  let gap=lead+5pt
  let jump()=pagebreak(weak:true)
  set document(title:if has(m("title")){m("title")}else{"University of Gloucestershire Thesis"},author:names)
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:sz,lang:"en",region:"GB",fill:black,top-edge:1em,bottom-edge:0pt)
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
  
  align(center,{
    set par(leading:lead,spacing:12pt)
    v(.6fr)
    if has(m("title")){upper(m("title"))}
    if has(m("subtitle")){parbreak();upper(m("subtitle"))}
    if has(m("volume")){parbreak();m("volume")}
    v(.4fr)
    if names.len()>0{upper(names.join(", "))}
    v(.5fr)
    [A thesis submitted to the University of Gloucestershire in accordance with the requirements for the degree of #award#if has(m("school")){[ in the #m("school")]}]
    if has(m("collaboration")){parbreak();m("collaboration")}
    v(.4fr)
    if has(m("submission_date")){m("submission_date")}
    if has(m("word_count")){parbreak();[Word Count: #m("word_count")]}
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
  set page(numbering:"1",number-align:center+bottom)
  part([Abstract],s("abstract"))
  if named and has(s("declaration")){
    jump()
    front-title([Author’s Declaration])
    s("declaration")
    if has(s("signature")) or has(m("signature_date")){
      v(19pt)
      if has(s("signature")){
        show image:set image(alt:"Candidate signature")
        show figure.where(kind:image):set figure(numbering:none,outlined:false)
        show figure.where(kind:image):it=>it.body
        box(s("signature"))
      }
      v(8pt)
      [Signed: #line(length:45mm) #h(10mm) Date: #if has(m("signature_date")){m("signature_date")}else{line(length:30mm)}]
    }
  }
  if named{part([Acknowledgements],s("acknowledgements"))}
  context if query(heading.where(outlined:true)).len()>0{
    jump()
    front-title([Table of Contents],listed:false)
    set par(leading:3pt,spacing:5pt)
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
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
    jump()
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
}
