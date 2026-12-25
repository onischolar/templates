#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={
    let x=meta.at(k,default:d)
    if x==none {d}else{x}
  }
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not m("is_blind",d:false)
  let names=if named {m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)}else{()}
  let degree=m("degree",d:"Doctor of Philosophy")
  if degree=="Other" {degree=m("other_degree")}
  let lead=if m("spacing",d:"1.5")=="2" {12pt}else{6pt}
  set document(title:m("title"),author:names)
  set text(font:latin-sans,size:12pt,lang:"en",region:"AU",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(left:40mm,right:20mm,top:20mm,bottom:20mm),numbering:none)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  align(center,{
    set par(leading:8pt,spacing:8pt)
    if has(m("title")) {block(width:100%,text(size:16pt,weight:"bold",m("title")))}
    v(.55fr)
    if names.len()>0 {text(weight:"bold",names.join(", "));parbreak()}
    if named and has(m("qualifications")) {text(style:"italic",m("qualifications"));parbreak()}
    v(1.25fr)
    if m("logo",d:"include")=="include" and has(s("cover-logo")) {
      show image:set image(alt:"The University of Western Australia crest")
      show figure.where(kind:image):set figure(numbering:none,outlined:false)
      show figure.where(kind:image):it=>it.body
      s("cover-logo")
      v(1em)
    }
    if has(degree) {[This thesis is presented for the degree of #degree];parbreak()}
    [The University of Western Australia]
    if has(m("school")) {parbreak();m("school")}
    if has(m("submission_date")) {parbreak();m("submission_date")}
    v(.5fr)
  })
  fresh()
  counter(figure.where(kind:image)).update(0)
  set page(numbering:"i",number-align:right+bottom)
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,align(right,text(size:16pt,it.body)))
    heading(x)
  }
  let front(x,body)=if has(body) {fresh();front-title(x);body}
  if named and names.len()>0 and (has(s("body")) or has(s("abstract"))) {
    fresh()
    front-title([THESIS DECLARATION])
    [I, #names.join(", "), certify that:]
    parbreak()
    [This thesis has been substantially accomplished during enrolment in this degree. All sources and contributions of other researchers have been acknowledged.]
    parbreak()
    [This thesis is my own work except for the contributions explicitly identified in the text or Authorship Declaration. It has not been submitted for the award of another degree or diploma.]
    parbreak()
    [No part will be submitted for another degree or diploma in my name without prior approval of The University of Western Australia and any applicable partner institution.]
    parbreak()
    [This thesis does not infringe copyright, trademarks, patents, or other rights.]
    if has(s("declaration-details")) {parbreak();s("declaration-details")}
    if m("rtp",d:"no")=="yes" {
      parbreak()
      [This research was supported by an Australian Government Research Training Program (RTP) Scholarship doi.org/10.82133/C42F-K220.]
    }
    if m("publication",d:"unset")=="published" {
      parbreak()
      [This thesis contains published work and/or work prepared for publication.]
    } else if m("publication",d:"unset")=="none" {
      parbreak()
      [This thesis does not contain work that I have published, nor work under review for publication.]
    }
    v(1em)
    grid(columns:(auto,1fr),column-gutter:10pt,row-gutter:10pt,align:left+horizon,[Signature:],line(length:100%),[Date:],if has(m("signature_date")) {m("signature_date")}else{line(length:100%)})
  }
  front([ABSTRACT],s("abstract"))
  if named {
    front([LIST OF PUBLICATIONS],s("publications"))
    front([ACKNOWLEDGEMENTS],s("acknowledgements"))
  }
  context if query(heading.where(outlined:true)).len()>0 {
    fresh()
    front-title([TABLE OF CONTENTS],listed:false)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,label) in ((image,[LIST OF FIGURES]),(table,[LIST OF TABLES])) {
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption != none) {
      fresh()
      front-title(label)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  front([LIST OF ABBREVIATIONS],s("abbreviations"))
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) {
    fresh()
    set page(numbering:"1")
    counter(page).update(1)
    counter(heading).update(0)
    set par(spacing:lead+6pt)
    set heading(numbering:"1.1")
    show heading:set block(sticky:true,above:lead+12pt,below:lead)
    show heading.where(level:1):it=>{
      fresh()
      block(width:100%,sticky:true,above:0pt,below:lead,text(size:16pt,weight:"bold",it))
    }
    show heading.where(level:2):set text(size:14pt,weight:"bold")
    show heading.where(level:2):set block(above:lead+10pt)
    show heading.where(level:3):set text(size:12pt,weight:"bold")
    show heading.where(level:4):set text(size:12pt,weight:"bold",style:"italic")
    set figure(gap:6pt)
    show figure:set par(spacing:6pt)
    show figure.caption:set text(size:11pt)
    show figure.caption:set par(leading:3pt,justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set text(size:11pt)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set text(size:11pt)
    show footnote.entry:set par(leading:0pt,spacing:0pt)
    if has(s("body")) {s("body")}
    if has(s("bibliography")) {
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)
    }
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1 {"Appendix "+numbering("A",ns.pos().first())}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      s("appendix")
    }
    if named and has(s("contribution")) {
      set heading(numbering:none)
      heading([Authorship Declaration])
      s("contribution")
    }
  }
}
