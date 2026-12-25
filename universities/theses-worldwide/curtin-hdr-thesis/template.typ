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
  let lead=6pt
  let fonts=if m("font_family",d:"Arial")=="Times New Roman" {("Times New Roman",)+latin-serif}else{("Arial",)+latin-sans}
  set document(title:m("title"),author:names)
  set text(font:fonts,size:12pt,lang:"en",region:"AU",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(left:40mm,right:25mm,top:25mm,bottom:25mm),numbering:none)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  align(center,{
    set par(leading:6pt,spacing:6pt)
    set text(weight:"bold")
    v(.15fr)
    if has(m("school")) {m("school")}
    if has(m("faculty")) {parbreak();m("faculty")}
    v(.85fr)
    if has(m("title")) {block(width:100%,text(size:14pt,m("title")))}
    v(.6fr)
    if names.len()>0 {names.join(", ")}
    if named and has(m("orcid")) {parbreak();text(size:10pt,m("orcid"))}
    v(1.2fr)
    text(size:10pt,[
      This thesis is presented for the Degree of \
      #degree \
      of \
      Curtin University
    ])
    v(.6fr)
    if has(m("submission_date")) {m("submission_date")}
    v(.3fr)
  })
  fresh()
  set page(margin:20mm,numbering:"1",number-align:center+bottom)
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,text(size:16pt,weight:"bold",it.body))
    heading(x)
  }
  let front(x,body)=if has(body) {fresh();front-title(x);body}
  if named and names.len()>0 and (has(s("body")) or has(s("abstract"))) {
    fresh()
    set page(margin:(left:40mm,right:25mm,top:35mm,bottom:25mm))
    front-title([Declaration])
    [To the best of my knowledge and belief this thesis contains no material previously published by any other person except where due acknowledgement has been made.]
    parbreak()
    [This thesis contains no material which has been accepted for the award of any other degree or diploma in any university.]
    if has(s("ethics-declaration")) {parbreak();s("ethics-declaration")}
    v(2em)
    grid(columns:(auto,1fr),column-gutter:10pt,row-gutter:12pt,align:left+horizon,[Signature:],line(length:100%),[Date:],if has(m("signature_date")) {m("signature_date")}else{line(length:100%)})
    fresh()
  }
  if named {front([Acknowledgement of Country],s("country-acknowledgement"))}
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
  if named {
    front([Copyright Statement],s("copyright-statement"))
    front([Dedication],s("dedication"))
    front([Attribution of Research Outputs],s("attribution"))
  }
  front([Abstract],s("abstract"))
  if named {front([Acknowledgements],s("acknowledgements"))}
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) {
    fresh()
    set page(numbering:"1")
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
