#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none {d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not m("is_blind",d:false)
  let names=if named {m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)}else{()}
  let degree=if m("degree",d:"Doctor of Philosophy")=="Other doctorate" and has(m("degree_title")){m("degree_title")}else{m("degree",d:"Doctor of Philosophy")}
  let sz=int(m("body_size",d:"10"))*1pt
  let lineheight=if m("spacing",d:"1.5")=="2"{sz*2.3}else{sz*1.725}
  let lead=lineheight - sz
  set document(title:m("title"),author:names)
  set text(font:latin-serif,size:sz,lang:"en",region:"AU",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:25mm,numbering:none)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  align(center,{
    set text(size:11pt)
    set par(leading:3pt,spacing:3pt)
    if m("logo",d:"include")=="include" and has(s("cover-logo")){
      show image:set image(alt:"University of Wollongong logo")
      show figure.where(kind:image):set figure(numbering:none,outlined:false)
      show figure.where(kind:image):it=>it.body
      s("cover-logo")
    }
    v(1.1fr)
    if has(m("title")){block(width:100%,text(size:16pt,weight:"bold",m("title")))}
    v(.8fr)
    if names.len()>0 {names.join(", ")}
    v(.8fr)
    if named and has(m("supervisors")){[Supervisors:];parbreak();m("supervisors")}
    v(.8fr)
    [This thesis is presented as part of the requirement for the conferral of the degree:]
    parbreak()
    degree
    v(.8fr)
    if m("rtp",d:"no")=="yes" {[This research has been conducted with the support of the Australian Government Research Training Program Scholarship]}
    v(.9fr)
    [University of Wollongong]
    if has(m("school")){parbreak();m("school")}
    v(.8fr)
    if has(m("submission_date")){m("submission_date")}
    v(.1fr)
  })
  fresh()
  counter(figure.where(kind:image)).update(0)
  set page(margin:(left:40mm,right:20mm,top:30mm,bottom:20mm),numbering:"1",number-align:center+bottom)
  if has(s("abstract")) or has(s("body")) or has(s("bibliography")) or has(s("appendix")){counter(page).update(1)}
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:calc.max(0pt,lineheight - sz),align(center,text(size:16pt,weight:"bold",it.body)))
    heading(x)
  }
  let front(x,body)=if has(body){fresh();front-title(x);body}
  front([Abstract],s("abstract"))
  if named {front([Acknowledgments],s("acknowledgements"))}
  if named and names.len()>0 and (has(s("body")) or has(s("abstract"))) {
    fresh()
    front-title([Certification])
    emph([I, #names.join(", "), declare this thesis, submitted in fulfilment of the requirements for the conferral of the #degree from the University of Wollongong, is wholly my own work unless otherwise referenced or acknowledged. This document has not been submitted for qualifications at any other academic institution.])
    if m("ai_use",d:"unset")=="none"{parbreak();emph([No generative AI tools were used in the preparation of this thesis.])}
    if m("ai_use",d:"unset")!="none" and has(s("ai-declaration")){parbreak();s("ai-declaration")}
    if has(s("certification-addendum")){parbreak();s("certification-addendum")}
    v(2em)
    line(length:55mm,stroke:.5pt)
    parbreak()
    emph(strong(names.join(", ")))
    if has(m("signature_date")){parbreak();emph(m("signature_date"))}
  }
  front([List of Names or Abbreviations],s("abbreviations"))
  context if query(heading.where(outlined:true)).len()>0 {
    fresh()
    front-title([Table of Contents],listed:false)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context {
    let tabs=query(figure.where(kind:table,outlined:true)).any(f=>f.caption!=none)
    let figs=query(figure.where(kind:image,outlined:true)).any(f=>f.caption!=none)
    if tabs or figs{
      fresh()
      front-title([List of Tables, Figures and Illustrations])
      if tabs {outline(title:none,target:figure.where(kind:table,outlined:true),indent:0pt)}
      if figs {if tabs {v(lead)};outline(title:none,target:figure.where(kind:image,outlined:true),indent:0pt)}
    }
  }
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
    fresh()
    counter(heading).update(0)
    set par(spacing:lead + sz*.5)
    set heading(numbering:"1.1")
    show heading:set block(sticky:true,above:lead + sz,below:lead)
    show heading.where(level:1):set heading(supplement:[Chapter])
    show heading.where(level:1):it=>context {
      fresh()
      if it.numbering!=none {
        block(width:100%,sticky:true,above:0pt,below:lead,align(center,text(size:16pt,weight:"bold",[Chapter #counter(heading).at(it.location()).first()])))
        block(width:100%,sticky:true,above:calc.max(0pt,lead),below:lead,text(size:14pt,weight:"bold",it.body))
      } else {
        block(width:100%,sticky:true,above:0pt,below:lead,align(center,text(size:16pt,weight:"bold",it.body)))
      }
    }
    let section-numbering=if m("subheadings",d:"plain")=="plain"{none}else{"1.1"}
    show heading.where(level:2):set heading(numbering:section-numbering)
    show heading.where(level:3):set heading(numbering:section-numbering)
    show heading.where(level:4):set heading(numbering:section-numbering)
    show heading.where(level:5):set heading(numbering:section-numbering)
    show heading.where(level:6):set heading(numbering:section-numbering)
    show heading.where(level:2):set text(size:12pt,weight:"bold")
    show heading.where(level:2):set block(above:calc.max(0pt,lineheight - 12pt) + sz)
    show heading.where(level:3):set text(size:sz,weight:"bold")
    show heading.where(level:4):set text(size:sz,weight:"bold",style:"italic")
    set figure(gap:6pt)
    show figure:set par(spacing:6pt)
    show figure.caption:set text(size:sz)
    show figure.caption:set par(leading:3pt,justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set text(size:sz)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set text(size:sz)
    show footnote.entry:set par(leading:0pt,spacing:0pt)
    if has(s("body")){s("body")}
    if has(s("bibliography")){
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:sz,leading:lead,entry-spacing:lead,hanging-indent:.5in)
    }
    if has(s("appendix")){
      fresh()
      heading(numbering:none,[Appendices])
      counter(heading).update(0)
      set heading(numbering:"1.1")
      show heading.where(level:1):set heading(supplement:[Appendix])
      show heading.where(level:1):it=>context {
        let n=counter(heading).at(it.location()).first()
        if n>1{fresh()}
        block(width:100%,sticky:true,above:0pt,below:lead,text(size:14pt,weight:"bold",[Appendix #n]))
        block(width:100%,sticky:true,above:lead,below:lead,text(size:12pt,weight:"bold",it.body))
      }
      s("appendix")
    }
    if has(s("supplementary")){
      heading(numbering:none,[Other Supplementary Materials])
      s("supplementary")
    }
  }
}
