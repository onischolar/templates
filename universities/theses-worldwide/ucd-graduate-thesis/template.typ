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
  let sz=int(m("body_size",d:"11"))*1pt
  let lead=sz*.5
  set document(title:m("title"),author:names)
  set text(font:("Arial",)+latin-sans,size:sz,lang:"en",region:"IE",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(left:30mm,right:20mm,top:20mm,bottom:20mm),numbering:none)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  if m("outer_cover",d:"no")=="yes"{
    align(center,{
      v(1fr)
      if has(m("title")){text(size:18pt,weight:"bold",m("title"))}
      v(.6fr)
      if names.len()>0{names.join(", ")}
      v(.6fr)
      degree
      if has(m("award_year")){parbreak();[#m("award_year")]}
      v(1fr)
    })
    fresh()
  }
  align(center,{
    set par(leading:5pt,spacing:5pt)
    if m("cover_logo",d:"no")=="yes" and has(s("cover-logo")){
      show image:set image(alt:"Authorized University College Dublin mark supplied by candidate")
      show figure.where(kind:image):set figure(numbering:none,outlined:false)
      show figure.where(kind:image):it=>it.body
      s("cover-logo")
    }
    v(.55fr)
    if has(m("title")){block(width:100%,text(size:17pt,weight:"bold",m("title")))}
    v(.30fr)
    if names.len()>0{[By];v(.20fr);text(weight:"bold",[#names.join(", ")#if has(m("author_qualifications")){[, #m("author_qualifications")]}])}
    if named and has(m("student_number")){parbreak();strong([UCD Student Number: #m("student_number")])}
    v(.55fr)
    strong([The thesis is submitted to University College Dublin in #m("fulfilment",d:"fulfilment") of the requirements for the degree of #degree.])
    v(.50fr)
    if has(m("school")){strong(m("school"))}
    v(.35fr)
    if named and has(m("head_of_school")){[*Head of School:* #m("head_of_school")]}
    v(.28fr)
    if named and has(m("supervisors")){[*Principal Supervisor:* #m("supervisors")]}
    v(.65fr)
    if has(m("submission_date")){strong(m("submission_date"))}
    v(.28fr)
  })
  fresh()
  counter(figure.where(kind:image)).update(0)
  set page(numbering:"i",number-align:right+bottom)
  if has(s("body")) or has(s("abstract")) or has(s("bibliography")) or has(s("appendix")) or has(s("introduction")){counter(page).update(1)}
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,align(center,text(size:14pt,weight:"bold",it.body)))
    heading(x)
  }
  let front(x,body)=if has(body){fresh();front-title(x);body}
  context if query(heading.where(outlined:true)).len()>0{
    front-title([Table of Contents],listed:false)
    set par(leading:3pt,spacing:3pt)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  if has(s("abstract")){
    fresh()
    front-title([Abstract])
    text(lang:"en",region:"IE",s("abstract"))
  }
  if named{
    if has(s("declaration")){
      front([Statement of Original Authorship],s("declaration"))
    }else if m("authorship_confirmed",d:"no")=="yes"{
      front([Statement of Original Authorship],[I hereby certify that the submitted work is my own work, was completed while registered as a candidate for the degree stated on the Title Page, and I have not obtained a degree elsewhere on the basis of the research presented in this submitted work.])
    }
    front([Collaborations],s("collaboration"))
    front([Acknowledgements],s("acknowledgements"))
    front([Dedication],s("dedication"))
  }
  context for (kind,label) in ((table,[List of Tables]),(image,[List of Figures])){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      fresh()
      front-title(label)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  front([List of Abbreviations],s("abbreviations"))
  front([Glossary],s("glossary"))
  fresh()
  set page(numbering:"1")
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) or has(s("introduction")) or has(s("conclusion")){
    counter(page).update(1)
    counter(heading).update(0)
    set par(spacing:lead + sz*0.5)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{"Chapter "+str(ns.pos().first())+":"}else{numbering("1.1",..ns.pos())})
    show heading:set block(sticky:true,above:lead + sz,below:lead)
    show heading.where(level:1):it=>block(width:100%,sticky:true,above:0pt,below:lead,text(size:14pt,weight:"bold",it))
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
    show footnote.entry:set text(size:9pt)
    show footnote.entry:set par(leading:0pt,spacing:0pt)
    show quote.where(block:true):set par(leading:0pt,spacing:0pt)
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
