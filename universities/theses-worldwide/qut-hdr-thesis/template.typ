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
  if degree in ("Other","Professional Doctorate") and has(m("other_degree")) {degree=m("other_degree")}
  let kws=m("keywords")
  let lead=if m("spacing",d:"2")=="2" {15.6pt}else{8.7pt}
  set document(title:m("title"),author:names)
  set text(font:latin-sans,size:12pt,lang:"en",region:"AU",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(left:40mm,right:25mm,top:25mm,bottom:25mm),numbering:none)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  align(center,{
    set par(leading:6pt,spacing:10pt)
    v(1fr)
    if has(m("title")) {block(width:100%,text(size:24pt,weight:"bold",upper(m("title"))))}
    v(1fr)
    if names.len()>0 {text(size:16pt,weight:"bold",names.join(", "));parbreak()}
    if named and has(m("qualifications")) {m("qualifications");parbreak()}
    if has(degree) {[Submitted in fulfilment of the requirement for the degree of #degree];parbreak()}
    if has(m("school")) {m("school");parbreak()}
    if has(m("faculty")) {m("faculty");parbreak()}
    [Queensland University of Technology]
    if has(m("submission_date")) {parbreak();m("submission_date")}
    v(1fr)
  })
  fresh()
  set page(numbering:"i",number-align:right+bottom)
  counter(page).update(1)
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,align(center,text(size:14pt,weight:"bold",it.body)))
    heading(x)
  }
  let front(x,body)=if has(body) {fresh();front-title(x);body}
  if has(kws) {
    fresh()
    front-title([Keywords])
    text(style:"italic",kws)
  }
  front([Abstract],s("abstract"))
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
  front([List of Publications],s("publications"))
  front([Supplementary Material],s("supplementary-material"))
  front([List of Abbreviations],s("abbreviations"))
  if named and names.len()>0 and (has(s("body")) or has(s("abstract"))) {
    fresh()
    front-title([Statement of Original Authorship])
    if has(m("partner")) {
      [The work contained in this joint thesis undertaken between QUT and #m("partner") has not been previously submitted to meet requirements for an award at these or any other higher education institution.]
    } else {
      [The work contained in this thesis has not been previously submitted to meet requirements for an award at this or any other higher education institution.]
    }
    [ To the best of my knowledge and belief, the thesis contains no material previously published or written by another person except where due reference is made.]
    v(2em)
    grid(columns:(auto,1fr),row-gutter:14pt,column-gutter:10pt,align:left+horizon,[Signature:],line(length:100%),[Date:],if has(m("signature_date")) {m("signature_date")}else{line(length:100%)})
  }
  if named {front([Acknowledgements],s("acknowledgements"))}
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
    let emit-bib()={
      if has(s("bibliography")) {
        heading(numbering:none,[Bibliography])
        render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)
      }
    }
    let emit-app()={
      if has(s("appendix")) {
        counter(heading).update(0)
        set heading(numbering:(..ns)=>if ns.pos().len()==1 {"Appendix "+numbering("A",ns.pos().first())}else{numbering("A.1",..ns.pos())})
        show heading.where(level:1):set heading(supplement:[Appendix])
        s("appendix")
      }
    }
    if m("end_order",d:"appendix-first")=="bib-first" {
      emit-bib()
      emit-app()
    } else {
      emit-app()
      emit-bib()
    }
  }
}
