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
  let size=if m("font_size",d:"12")=="11" {11pt}else{12pt}
  let lead=if m("spacing",d:"1.5")=="2" {size*1.3}else{size*.725}
  let roman=m("front_numbering",d:"roman")=="roman"
  set document(title:m("title"),author:names)
  set text(font:latin-sans,size:size,lang:"en",region:"GB",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(left:30mm,right:20mm,top:15mm,bottom:25mm),numbering:none)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  {
    set par(leading:6pt,spacing:6pt)
    align(right,{
      if m("logo",d:"include")=="include" and has(s("cover-logo")) {
        show image:set image(alt:"University of Reading crest")
        show figure.where(kind:image):set figure(numbering:none,outlined:false)
        show figure.where(kind:image):it=>it.body
        s("cover-logo")
      }
      text(size:16pt,weight:"bold",[UNIVERSITY OF READING])
    })
    v(1fr)
    if has(m("title")) {block(width:100%,text(size:28pt,m("title")))}
    if has(degree) {text(size:16pt,degree);parbreak()}
    if has(m("department")) {text(size:11pt,weight:"bold",m("department"));parbreak()}
    v(.3fr)
    if names.len()>0 {text(size:16pt,names.join(", "));parbreak()}
    if has(m("submission_date")) {text(size:11pt,weight:"bold",m("submission_date"))}
    v(2.2fr)
  }
  fresh()
  counter(figure.where(kind:image)).update(0)
  set page(margin:25mm,numbering:if roman {"i"}else{"1"},number-align:center+bottom)
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,text(size:size + 2pt,weight:"bold",it.body))
    heading(x)
  }
  let front(x,body)=if has(body) {fresh();front-title(x);body}
  if named and names.len()>0 and (has(s("body")) or has(s("abstract"))) {
    fresh()
    front-title([Declaration])
    [I confirm that this is my own work and the use of all material from other sources has been properly and fully acknowledged.]
    if m("declaration_confirm")=="confirm" {parbreak();names.join(", ")}
  }
  front([Abstract],s("abstract"))
  if named {
    front([Acknowledgements],s("acknowledgements"))
    front([Statement of Contribution],s("contribution"))
  }
  context if query(heading.where(outlined:true)).len()>0 {
    fresh()
    front-title([Table of Contents],listed:false)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,title) in ((table,[List of Tables]),(image,[List of Figures])) {
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption != none) {
      fresh()
      front-title(title)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) {
    fresh()
    set page(numbering:"1")
    if roman {counter(page).update(1)}
    counter(heading).update(0)
    set heading(numbering:"1.1")
    set par(spacing: lead + (lead + size) / 2)
    show heading:set block(sticky:true,above: lead + ((lead + size) / 2),below:lead)
    show heading.where(level:1):it=>{
      fresh()
      block(width:100%,sticky:true,above:0pt,below:lead,text(size:size + 4pt,weight:"bold",it))
    }
    show heading.where(level:2):set text(size:size + 2pt,weight:"bold")
    show heading.where(level:2):set block(above:lead - 2pt + ((lead + size) / 2))
    show heading.where(level:3):set text(size:size,weight:"bold")
    show heading.where(level:4):set text(size:size,weight:"bold",style:"italic")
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
      render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:.5in)
    }
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1 {"Appendix "+numbering("A",ns.pos().first())}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      s("appendix")
    }
  }
}
