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
  let lead=if m("spacing",d:"1.5")=="2" {12pt}else{6pt}
  set document(title:m("title"),author:names)
  set text(font:latin-serif,size:12pt,lang:"en",region:"AU",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(left:25mm,right:25mm,top:20mm,bottom:25mm),numbering:none)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  align(center,{
    set text(font:latin-sans,size:14pt)
    set par(leading:5pt,spacing:5pt)
    if m("logo",d:"include")=="include" and has(s("cover-logo")) {
      show image:set image(alt:"RMIT University logo")
      show figure.where(kind:image):set figure(numbering:none,outlined:false)
      show figure.where(kind:image):it=>it.body
      s("cover-logo")
    }
    v(.65fr)
    if has(m("title")) {block(width:100%,text(size:18pt,m("title")))}
    v(.25fr)
    if has(degree) {
      [A #m("thesis_kind",d:"thesis") submitted in fulfilment of the requirements for the degree of]
      parbreak()
      degree
    }
    v(.6fr)
    if names.len()>0 {text(size:18pt,names.join(", "))}
    if named and has(m("qualifications")) {parbreak();m("qualifications")}
    if named and has(m("orcid")) {v(.3fr);link("https://orcid.org/"+m("orcid"),m("orcid"))}
    v(.8fr)
    if has(m("school")) {m("school");parbreak()}
    if has(m("college")) {m("college");parbreak()}
    [RMIT University]
    if has(m("location")) {parbreak();text(size:11pt,m("location"))}
    v(.4fr)
    if has(m("submission_date")) {m("submission_date")}
    v(.25fr)
  })
  fresh()
  counter(figure.where(kind:image)).update(0)
  set page(margin:(left:30mm,right:25mm,top:25mm,bottom:25mm),numbering:"i",number-align:center+bottom)
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,text(size:16pt,weight:"bold",it.body))
    heading(x)
  }
  let front(x,body)=if has(body) {fresh();front-title(x);body}
  if named and names.len()>0 and (has(s("body")) or has(s("abstract"))) {
    fresh()
    front-title([Declaration])
    [I certify that except where due acknowledgement has been made, this research is that of the author alone; the content of this research submission is the result of work which has been carried out since the official commencement date of the approved research program; any editorial work, paid or unpaid, carried out by a third party is acknowledged; and, ethics procedures and guidelines have been followed.]
    parbreak()
    [In addition, I certify that this submission contains no material previously submitted for award of any qualification at any other university or institution, unless approved for a joint-award with another institution, and acknowledge that no part of this work will, in the future, be used in a submission in my name, for any other qualification in any university or other tertiary institution without the prior approval of the University, and where applicable, any partner institution responsible for the joint-award of this degree.]
    parbreak()
    [I acknowledge that copyright of any published works contained within this thesis resides with the copyright holder(s) of those works. I give permission for the digital version of my research submission to be made available on the web, via the University’s digital research repository, unless permission has been granted by the University to restrict access for a period of time.]
    if m("rtp",d:"no")=="yes" {
      parbreak()
      [This research was supported by an Australian Government Research Training Program (RTP) Scholarship doi.org/10.82133/C42F-K220.]
    }
    if has(s("ai-declaration")) {parbreak();s("ai-declaration")}
    if m("declaration_confirm",d:"unset")=="confirm" {
      v(1em)
      names.join(", ")
      if has(m("signature_date")) {parbreak();m("signature_date")}
    }
  }
  if named {front([Acknowledgements],s("acknowledgements"))}
  front([Statement of Impact],s("impact"))
  context if query(heading.where(outlined:true)).len()>0 {
    fresh()
    front-title([Table of Contents],listed:false)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,label) in ((image,[List of Figures]),(table,[List of Tables])) {
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption != none) {
      fresh()
      front-title(label)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  front([List of Acronyms],s("abbreviations"))
  fresh()
  set page(numbering:"1")
  if has(s("abstract")) or has(s("body")) or has(s("bibliography")) or has(s("appendix")) {
    counter(page).update(1)
    front([Summary],s("abstract"))
  }
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) {
    fresh()
    set page(numbering:"1")
    counter(heading).update(0)
    set par(spacing:lead + 12pt*0.5)
    set heading(numbering:"1.1")
    show heading:set block(sticky:true,above:lead + 12pt,below:lead)
    show heading.where(level:1):it=>{
      fresh()
      block(width:100%,sticky:true,above:0pt,below:lead,text(size:16pt,weight:"bold",it))
    }
    show heading.where(level:2):set text(size:14pt,weight:"bold")
    show heading.where(level:2):set block(above:lead - 2pt + 12pt)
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
    if named and has(s("publications")) {
      set heading(numbering:none)
      heading([List of Publications])
      s("publications")
    }
  }
}
