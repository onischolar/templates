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
  let degree=if m("degree",d:"Doctor of Philosophy")=="Other research degree" and has(m("degree_title")){m("degree_title")}else{m("degree",d:"Doctor of Philosophy")}
  let sz=int(m("body_size",d:"11"))*1pt
  let lineheight=if m("spacing",d:"1.5")=="1.15"{sz*1.3225}else{sz*1.725}
  let lead=lineheight - sz
  let bodyfont=if m("font_family",d:"serif")=="sans"{latin-sans}else{latin-serif}
  set document(title:m("title"),author:names)
  set text(font:bodyfont,size:sz,lang:"en",region:"AU",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(inside:35mm,outside:25mm,top:25mm,bottom:25mm),numbering:none)
  set par(leading:lead,spacing:8pt,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  let recto()={
    [#metadata(none)<utas-recto-end>]
    pagebreak(to:"odd",weak:true)
    [#metadata(none)<utas-recto-start>]
  }
  align(center,{
    set text(font:latin-sans,size:12pt)
    set par(leading:4pt,spacing:4pt)
    if m("logo",d:"include")=="include" and has(s("cover-logo")){
      show image:set image(alt:"University of Tasmania public logo")
      show figure.where(kind:image):set figure(numbering:none,outlined:false)
      show figure.where(kind:image):it=>it.body
      s("cover-logo")
    }
    v(1fr)
    if has(m("title")){block(width:100%,text(size:18pt,weight:"bold",m("title")))}
    v(.5fr)
    if names.len()>0{names.join(", ")}
    if named and has(m("qualifications")){parbreak();m("qualifications")}
    v(.5fr)
    if has(m("school")){m("school");parbreak()}
    [University of Tasmania]
    if has(m("submission_date")){parbreak();m("submission_date")}
    v(1fr)
    [#if m("partial",d:"no")=="yes"{[Submitting in partial fulfilment]}else{[Submitted in fulfilment]} of the requirements for the degree of]
    parbreak()
    degree
  })
  fresh()
  counter(figure.where(kind:image)).update(0)
  let footer= context{
    let p=here().page()
    let blank=calc.even(p) and query(<utas-recto-end>).any(x=>x.location().page()==p - 1) and query(<utas-recto-start>).any(x=>x.location().page()==p + 1)
    if not blank{align(center,counter(page).display())}
  }
  set page(numbering:"i",footer:footer)
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:8pt,text(size:18pt,weight:"bold",upper(it.body)))
    heading(x)
  }
  let front(x,body)=if has(body){fresh();front-title(x);body}
  let sign()={
    v(6pt)
    if m("confirm_signature",d:"unset")=="confirm"{names.join(", ")}else{line(length:55mm,stroke:.5pt)}
    if has(m("signature_date")){parbreak();m("signature_date")}
  }
  if named{
    if has(s("dedication")){fresh();align(center+horizon,s("dedication"))}
    front([Approvals],s("approvals"))
    if names.len()>0 and (has(s("body")) or has(s("abstract"))){
      fresh()
      front-title([Declaration of Originality])
      [This thesis contains no material which has been accepted for a degree or diploma by the University or any other institution, except by way of background information and duly acknowledged in the thesis, and to the best of my knowledge and belief no material previously published or written by another person except where due acknowledgement is made in the text of the thesis, nor does the thesis contain any material that infringes copyright.]
      sign()
      let access=m("access",d:"unset")
      if access!="unset" or has(s("access-custom")){
        v(8pt)
        front-title([Statement of Authority of Access])
        if access=="open"{[This thesis may be made available for loan and limited copying and communication in accordance with the Copyright Act 1968.]}
        else if access=="copy-embargo"{[This thesis may be made available for loan. Copying and communication of any part of this thesis is prohibited for two years from the date this statement was signed; after that time limited copying and communication is permitted in accordance with the Copyright Act 1968.]}
        else if access=="full-embargo"{[This thesis is not to be made available for loan or copying for two years following the date this statement was signed. Following that time, the thesis may be made available for loan and limited copying and communication in accordance with the Copyright Act 1968.]}
        else if has(s("access-custom")){s("access-custom")}
        sign()
      }
      if has(s("published-work")){fresh();front-title([Statement Regarding Published Work]);s("published-work");sign()}
      if has(s("ethical-conduct")){fresh();front-title([Statement of Ethical Conduct]);s("ethical-conduct");sign()}
      if has(s("co-authorship")){fresh();front-title([Statement of Co-Authorship]);s("co-authorship");sign()}
    }
    if has(s("acknowledgements")) or m("rtp",d:"no")=="yes"{
      fresh()
      front-title([Acknowledgements])
      if has(s("acknowledgements")){s("acknowledgements")}
      if m("rtp",d:"no")=="yes"{parbreak();[This research was supported by an Australian Government Research Training Program (RTP) Scholarship.]}
    }
  }
  context if query(heading.where(outlined:true)).len()>0{
    fresh()
    front-title([Table of Contents],listed:true)
    line(length:100%,stroke:.5pt)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,label) in ((image,[List of Figures]),(table,[List of Tables])){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      fresh()
      front-title(label)
      line(length:100%,stroke:.5pt)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  front([List of Abbreviations],s("abbreviations"))
  front([Abstract],s("abstract"))
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
    recto()
    set page(numbering:"1",footer:footer)
    counter(page).update(1)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[Chapter #ns.pos().first()]}else{numbering("1.1",..ns.pos())})
    show heading:set text(font:latin-sans,weight:"bold")
    show heading:set block(sticky:true,above:8pt,below:lead)
    show heading.where(level:1):it=>{
      if it.numbering==none {fresh()}else{recto();counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)}
      block(width:100%,sticky:true,above:0pt,below:lead,text(size:18pt,weight:"bold",it))
    }
    show heading.where(level:2):set text(size:16pt,weight:"bold")
    show heading.where(level:3):set text(size:14pt,weight:"bold")
    set figure(gap:6pt,numbering:n=>[#counter(heading).get().first().#n])
    show figure:set par(spacing:6pt)
    show figure.caption:set text(size:11pt)
    show figure.caption:set par(leading:3pt,justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set text(size:11pt)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(leading:0pt,spacing:0pt)
    if has(s("body")){s("body")}
    if has(s("bibliography")){
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:sz,leading:lead,entry-spacing:8pt,hanging-indent:.5in)
    }
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{"Appendix "+numbering("A",ns.pos().first())}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      show heading.where(level:1):it=>context {
        fresh()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        block(width:100%,sticky:true,above:0pt,below:lead,text(size:18pt,weight:"bold",[#numbering(it.numbering,..counter(heading).at(it.location())) #h(.3em) #it.body]))
      }
      set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
      s("appendix")
    }
  }
}
