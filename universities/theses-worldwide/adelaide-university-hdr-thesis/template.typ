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
  set page(paper:"a4",margin:(left:30mm,right:25mm,top:25mm,bottom:25mm),numbering:none)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  align(center,{
    set par(leading:6pt,spacing:10pt)
    v(1fr)
    if has(m("title")) {block(width:100%,text(size:18pt,weight:"bold",m("title")))}
    v(1fr)
    if names.len()>0 {text(size:14pt,names.join(", "));parbreak()}
    if named and has(m("qualifications")) {m("qualifications");parbreak()}
    if has(degree) {[Thesis submitted for the degree of #degree];parbreak()}
    if has(m("school")) {m("school");parbreak()}
    [Adelaide University]
    if has(m("submission_date")) {parbreak();m("submission_date")}
    v(1fr)
  })
  fresh()
  set page(numbering:"i",number-align:center+bottom)
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,text(size:16pt,weight:"bold",it.body))
    heading(x)
  }
  let front(x,body)=if has(body) {fresh();front-title(x);body}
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
  front([Glossary and Abbreviations],s("glossary"))
  front([Abstract],s("abstract"))
  front([Impact Statement],s("impact"))
  if named and names.len()>0 and (has(s("body")) or has(s("abstract"))) {
    fresh()
    front-title([Declaration])
    [I certify that this work contains no material which has been accepted for the award of any other degree or diploma in my name, in any university or other tertiary institution and, to the best of my knowledge and belief, contains no material previously published or written by another person, except where due reference has been made in the text. In addition, I certify that no part of this work will, in the future, be used in a submission in my name, for any other degree or diploma in any university or other tertiary institution without the prior approval of Adelaide University and where applicable, any partner institution responsible for the joint award of this degree.]
    if m("publication",d:"none")=="published" {
      [The author acknowledges that copyright of published works contained within the thesis resides with the copyright holder(s) of those works.]
    }
    parbreak()
    [I give permission for the digital version of my thesis to be made available online via the University’s digital research repository, the Library Search and also through web search engines, unless permission has been granted by the University to restrict access for a period of time.]
    if m("rtp",d:"no")=="yes" {
      parbreak()
      [This research was supported by an Australian Government Research Training Program (RTP) Scholarship doi.org/10.82133/C42F-K220.]
    }
    if has(s("additional-declarations")) {
      parbreak()
      s("additional-declarations")
    }
    v(1em)
    grid(columns:(auto,1fr,auto,1fr),column-gutter:8pt,align:left+horizon,[Signature:],line(length:100%),[Date:],if has(m("signature_date")) {m("signature_date")}else{line(length:100%)})
  }
  if named {front([Acknowledgements],s("acknowledgements"))}
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) {
    fresh()
    set page(numbering:"1")
    counter(page).update(1)
    counter(heading).update(0)
    set par(spacing: lead + 12pt*0.5)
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
  }
}
