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
  let award=if m("degree",d:"phd")=="other" {m("degree_title")} else {(phd:"Doctor of Philosophy",mphil:"Master of Philosophy",other:"Other research degree",).at(m("degree",d:"phd"),default:"Doctor of Philosophy")}
  let sz=12pt
  let lead=if m("line_spacing",d:"one-half")=="double"{sz*1.3}else{sz*.725}
  let gap=10pt
  let jump()=pagebreak(weak:true,to:"odd")
  set document(title:if has(m("title")){m("title")}else{"University of Chichester Thesis"},author:names)
  set page(paper:"a4",margin:(inside:40mm,outside:15mm,top:25mm,bottom:25mm),numbering:none)
  set text(font:latin-serif,size:sz,lang:"en",region:"GB",fill:black,top-edge:1em,bottom-edge:0pt)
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
  
  align(center+horizon,{
 set par(leading:6pt,spacing:18pt)
 [University of Chichester]
 if has(m("department")){parbreak();m("department")}
 v(18pt)
 if has(m("title")){text(size:20pt,weight:"bold",m("title"));parbreak()}
 if has(m("volume")){m("volume");parbreak()}
 if names.len()>0{[ #names.join(", ") #if has(m("qualifications")){m("qualifications")} ];parbreak()}
 if has(award){award}
 if has(m("submission_date")){parbreak();m("submission_date")}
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
  if ("abstract","abstract-en","accompanying-material","declaration","acknowledgements","abbreviations","body","appendix","glossary","bibliography","index").any(k=>has(s(k))){
    jump()
  }
  set page(numbering:"1",number-align:center+bottom)
  let english=m("lang_code",d:"en")=="en"
  let generic=s("abstract")
  let explicit=s("abstract-en")
  let primary=if english and has(generic) and has(explicit){
    if generic==explicit{generic}else{[#generic #parbreak() #explicit]}
  }else if english and not has(generic){explicit}else{generic}
  if has(primary){
 jump()
 align(center,{
 set par(leading:3pt,spacing:8pt)
 [UNIVERSITY OF CHICHESTER]
 parbreak()
 front-title(underline([ABSTRACT]))
 if has(m("department")){upper(m("department"));parbreak()}
 if has(award){underline(award)}
 if has(m("title")){parbreak();upper(m("title"))}
 if names.len()>0{parbreak();[by #names.join(", ")]}
 })
 v(8pt)
 set par(leading:if m("abstract_spacing",d:"one-half")=="single"{0pt}else{sz/2},spacing:5pt,first-line-indent:12pt)
 primary
 }
 if not english{part([Summary in English],explicit)}
 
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
  part([List of Accompanying Material],s("accompanying-material"))
 if named {part([Author’s Declaration],s("declaration"));part([Acknowledgements],s("acknowledgements"))}
 part([Definitions and Abbreviations],s("abbreviations"))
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
    if has(s("appendix")){
      jump()
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1 {"Appendix "+numbering("A",ns.pos().first())} else {numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      s("appendix")
    }
    part([Glossary],s("glossary"))
    if has(s("bibliography")){
      jump()
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:sz,leading:lead,entry-spacing:gap,hanging-indent:.5in)
    }
    part([Index],s("index"))
  }
}
