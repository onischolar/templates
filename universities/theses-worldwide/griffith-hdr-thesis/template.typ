#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"") = {
    let x=meta.at(k,default:d)
    if x==none {d} else {x}
  }
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not m("is_blind",d:false)
  let names=if named {m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)} else {()}
  let degree=if m("degree",d:"Doctor of Philosophy")=="Professional doctorate" {m("degree_title",d:"Professional doctorate")} else {m("degree",d:"Doctor of Philosophy")}
  let lead=if m("spacing",d:"1.5")=="2" {15.6pt} else {8.7pt}
  let bodyfont=if m("font_family",d:"sans")=="serif" {latin-serif} else {latin-sans}
  set document(title:m("title"),author:names)
  set text(font:bodyfont,size:12pt,lang:"en",region:"AU",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(left:30mm,right:30mm,top:25mm,bottom:25mm),numbering:none)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:1em)
  let fresh()=pagebreak(weak:true)
  align(center,{
    set text(font:latin-sans,size:12pt)
    set par(leading:6pt,spacing:6pt,justify:false,first-line-indent:0pt)
    v(.22fr)
    if has(m("title")) {block(width:100%,text(size:18pt,weight:"bold",m("title")))}
    v(.55fr)
    if names.len()>0 {names.join(", ")}
    if named and has(m("qualifications")) {parbreak();m("qualifications")}
    if m("logo",d:"include")=="include" and has(s("cover-logo")) {
      v(.45fr)
      show image:set image(alt:"Griffith University logo")
      show figure.where(kind:image):set figure(numbering:none,outlined:false)
      show figure.where(kind:image):it=>it.body
      s("cover-logo")
    }
    v(.7fr)
    if has(m("school")) {m("school");parbreak()}
    if has(m("group")) {m("group");parbreak()}
    [Griffith University]
    v(.7fr)
    [Submitted in fulfilment of the requirements of the degree of]
    parbreak()
    degree
    v(.5fr)
    if has(m("submission_date")) {m("submission_date")}
    v(.15fr)
  })
  fresh()
  counter(figure.where(kind:image)).update(0)
  set page(numbering:"i",number-align:center+bottom)
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,align(center,text(size:16pt,weight:"bold",it.body)))
    heading(x)
  }
  let front(x,body)=if has(body) {fresh();front-title(x);body}
  front([Abstract],s("abstract"))
  if named and names.len()>0 and (has(s("body")) or has(s("abstract"))) {
    fresh()
    front-title([Statement of Originality])
    [This work has not previously been submitted for a degree or diploma in any university. To the best of my knowledge and belief, the thesis contains no material previously published or written by another person except where due reference is made in the thesis itself.]
    if has(s("originality-addendum")) {parbreak();s("originality-addendum")}
    v(2em)
    set par(first-line-indent:0pt)
    [Signed: #line(length:45mm,stroke:.5pt)]
    parbreak()
    names.join(", ")
    if has(m("signature_date")) {parbreak();m("signature_date")}
  }
  if named {front([Acknowledgement of Papers included in this Thesis],s("publication-contributions"))}
  front([Preface],s("preface"))
  if named {front([Acknowledgements],s("acknowledgements"))}
  context if query(heading.where(outlined:true)).len()>0 {
    fresh()
    front-title([Table of Contents],listed:false)
    set par(first-line-indent:0pt,justify:false)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,label) in ((table,[List of Tables]),(image,[List of Figures])) {
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none) {
      fresh()
      front-title(label)
      set par(first-line-indent:0pt,justify:false)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  front([List of Abbreviations],s("abbreviations"))
  fresh()
  set page(numbering:"1")
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) {
    counter(page).update(1)
    counter(heading).update(0)
    set heading(numbering:"1.1")
    show heading:set block(sticky:true,above:lead,below:lead)
    show heading.where(level:1):it=>{
      fresh()
      block(width:100%,sticky:true,above:0pt,below:lead,text(size:16pt,weight:"bold",it))
    }
    show heading.where(level:2):set text(size:14pt,weight:"bold")
    show heading.where(level:2):set block(above:lead - 2pt)
    show heading.where(level:3):set text(size:12pt,weight:"bold")
    show heading.where(level:4):set text(size:12pt,weight:"bold",style:"italic")
    set figure(gap:6pt)
    show figure:set par(spacing:6pt,first-line-indent:0pt)
    show figure.caption:set text(size:11pt)
    show figure.caption:set par(leading:3pt,justify:false,first-line-indent:0pt)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set text(size:11pt)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false,first-line-indent:0pt)
    show footnote.entry:set text(size:11pt)
    show footnote.entry:set par(leading:0pt,spacing:0pt,first-line-indent:0pt)
    if has(s("body")) {s("body")}
    if has(s("bibliography")) {
      heading(numbering:none,[References])
      set par(first-line-indent:0pt)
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
