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
  let lead=8.7pt
  let roman=m("front_numbering",d:"roman")=="roman"
  set document(title:m("title"),author:names)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(left:40mm,right:20mm,top:20mm,bottom:20mm),numbering:none)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  align(center,{
    set text(size:14pt)
    set par(leading:7pt,spacing:7pt,justify:false)
    v(.65fr)
    if has(m("title")) {block(width:100%,m("title"))}
    if has(m("subtitle")) {parbreak();m("subtitle");parbreak()}
    if has(m("volume")) and has(m("volumes")) {[Volume #m("volume") of #m("volumes")];parbreak()}
    v(.9fr)
    if names.len()>0 {names.join(", ");parbreak()}
    if named and has(m("qualifications")) {m("qualifications");parbreak()}
    if has(degree) {[Submitted for the degree of #degree]}
    v(.6fr)
    [Heriot-Watt University]
    if has(m("school")) {parbreak();m("school")}
    if has(m("partner")) {parbreak();[Awarded jointly with #m("partner")]}
    if has(m("submission_date")) {parbreak();m("submission_date")}
    v(2.5fr)
    align(left,[The copyright in this thesis is owned by the author. Any quotation from the thesis or use of any of the information contained in it must acknowledge this thesis as the source of the quotation or information.])
    v(.5fr)
  })
  fresh()
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,align(center,text(size:14pt,weight:"bold",it.body)))
    heading(x)
  }
  let front(x,body,listed:true)=if has(body) {
    fresh()
    front-title(x,listed:listed)
    body
  }
  front([ABSTRACT],s("abstract"),listed:false)
  if named {
    front([DEDICATION],s("dedication"),listed:false)
    front([ACKNOWLEDGEMENTS],s("acknowledgements"),listed:false)
    if has(s("published-works")) {
      front([INCLUSION OF PUBLISHED WORKS FORM],{
        set table(stroke:.5pt,align:left+top)
        s("published-works")
      },listed:false)
    }
  }
  fresh()
  set page(numbering:if roman {"i"}else{"1"},number-align:center+bottom)
  counter(page).update(1)
  context if query(heading.where(outlined:true)).len()>0 {
    front-title([TABLE OF CONTENTS],listed:false)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,title) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])) {
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption != none) {
      fresh()
      front-title(title)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  front([GLOSSARY],s("glossary"))
  if named {front([LIST OF PUBLICATIONS],s("publications"))}
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) or has(s("published-papers")) or has(s("index")) {
    fresh()
    set page(numbering:"1",number-align:center+bottom)
    let start=m("first_page",d:"1")
    if start.match(regex("^\d+$")) != none {counter(page).update(calc.max(1,int(start)))} else {counter(page).update(1)}
    counter(heading).update(0)
    set par(spacing: lead + 12pt*0.5)
    set heading(numbering:(..ns)=>if ns.pos().len()==1 {"Chapter "+numbering("1",ns.pos().first())}else{numbering("1.1",..ns.pos())})
    show heading.where(level:1):set heading(supplement:[Chapter])
    show heading:set block(sticky:true,above:lead + 12pt,below:lead)
    show heading.where(level:1):it=>{
      fresh()
      block(width:100%,sticky:true,above:0pt,below:lead,align(center,text(size:14pt,weight:"bold",it)))
    }
    show heading.where(level:2):set text(size:12pt,weight:"bold")
    show heading.where(level:3):set text(size:12pt,weight:"bold",style:"italic")
    show heading.where(level:4):set text(size:12pt,weight:"bold",style:"italic")
    set figure(gap:6pt)
    show figure:set par(spacing:6pt)
    show figure.caption:set text(size:12pt)
    show figure.caption:set par(leading:6pt,justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set text(size:11pt)
    show table.cell:set par(leading:4pt,spacing:4pt,justify:false)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(leading:7.25pt,spacing:7.25pt)
    if has(s("body")) {s("body")}
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1 {"Appendix "+numbering("A",ns.pos().first())}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      s("appendix")
    }
    if named and has(s("published-papers")) {
      heading(numbering:none,[Published Papers])
      s("published-papers")
    }
    if has(s("bibliography")) {
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)
    }
    if has(s("index")) {heading(numbering:none,[Index]);s("index")}
  }
}
