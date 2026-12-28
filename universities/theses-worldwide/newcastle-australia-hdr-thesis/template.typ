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
  let degree=m("degree",d:"Doctor of Philosophy")
  let sz=int(m("body_size",d:"12"))*1pt
  let lineheight=if m("spacing",d:"1.5")=="2"{sz*2.3}else{sz*1.725}
  let lead=lineheight - sz
  let bodyfont=if m("font_family",d:"sans")=="serif"{latin-serif}else{latin-sans}
  set document(title:m("title"),author:names)
  set text(font:bodyfont,size:sz,lang:"en",region:"AU",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:25mm,numbering:none)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  align(center,{
    set text(font:latin-sans,size:12pt)
    set par(leading:5pt,spacing:5pt)
    v(1fr)
    if has(m("title")){block(width:100%,text(size:16pt,m("title")))}
    v(.45fr)
    if names.len()>0{
      names.join(", ")
      if has(m("qualifications")){[ #m("qualifications")]}
    }
    v(.45fr)
    [A thesis submitted in #if m("partial",d:"no")=="yes"{[partial ]}fulfilment of the requirements for the degree of]
    parbreak()
    [#degree#if has(m("discipline")){[ in #m("discipline")]}]
    v(.45fr)
    [The University of Newcastle, Australia]
    if has(m("submission_date")){parbreak();m("submission_date")}
    if m("rtp",d:"no")=="yes"{
      v(.45fr)
      [This research was supported by the Commonwealth through an Australian Government Research Training Program Scholarship (DOI: #link("https://doi.org/10.82133/C42F-K220","https://doi.org/10.82133/C42F-K220")).]
    }
    v(1fr)
  })
  fresh()
  let margin=if m("binding",d:"single")=="duplex"{(inside:40mm,outside:20mm,top:30mm,bottom:20mm)}else{(left:40mm,right:20mm,top:30mm,bottom:20mm)}
  set page(margin:margin,numbering:"1",number-align:center+bottom)
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,align(center,text(size:16pt,weight:"bold",it.body)))
    heading(x)
  }
  let front(x,body)=if has(body){fresh();front-title(x);body}
  let sign()={
    v(2em)
    line(length:60mm,stroke:.5pt)
    parbreak()
    names.join(", ")
    if has(m("signature_date")) {parbreak();m("signature_date")}
  }
  if named and names.len()>0 and (has(s("body")) or has(s("abstract"))){
    fresh()
    front-title([Statement of Originality])
    [I hereby certify that the work embodied in the thesis is my own work, conducted under normal supervision. The thesis contains no material which has been accepted, or is being examined, for the award of any other degree or diploma in any university or other tertiary institution and, to the best of my knowledge and belief, contains no material previously published or written by another person, except where due reference has been made.]
    parbreak()
    [I give consent to the final version of my thesis being made available worldwide when deposited in the University’s Digital Repository, subject to the provisions of the Copyright Act 1968 and any approved embargo.]
    sign()
    if m("thesis_kind",d:"traditional")=="publication"{
      fresh()
      front-title([Thesis by Publication])
      [I hereby certify that this thesis is in the form of a series of papers. I have included as part of the thesis a written declaration from each co-author, endorsed in writing by the Deputy Head of School (Research Training)/Head of School, attesting to my contribution to any jointly authored papers.]
      sign()
    }
    if m("thesis_kind",d:"traditional")=="coauthored"{
      fresh()
      front-title([Acknowledgement of Authorship])
      [I hereby certify that the work embodied in this thesis contains published paper/s/scholarly work of which I am a joint author. I have included as part of the thesis a written declaration endorsed in writing by my supervisor, attesting to my contribution to the joint publication/s/scholarly work.]
      sign()
    }
    front([Contribution Statements],s("contribution-statements"))
  }
  if named{front([Acknowledgements],s("acknowledgements"))}
  front([Abstract],s("abstract"))
  context if query(heading.where(outlined:true)).len()>0{
    fresh()
    front-title([Table of Contents],listed:false)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,label) in ((table,[List of Tables]),(image,[List of Figures])){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      fresh()
      front-title(label)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  front([List of Abbreviations],s("abbreviations"))
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
    fresh()
    counter(heading).update(0)
    set par(spacing:lead + lineheight/2)
    set heading(numbering:"1.1")
    show heading:set block(sticky:true,above:lead + lineheight,below:lead)
    show heading.where(level:1):it=>{
      fresh()
      block(width:100%,sticky:true,above:0pt,below:lead,text(size:16pt,weight:"bold",it))
    }
    show heading.where(level:2):set text(size:14pt,weight:"bold")
    show heading.where(level:2):set block(above:calc.max(0pt,lineheight - 14pt) + lineheight)
    show heading.where(level:3):set text(size:sz,weight:"bold")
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
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{"Appendix "+numbering("A",ns.pos().first())}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      s("appendix")
    }
  }
}
