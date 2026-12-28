#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={
    let x=meta.at(k,default:d)
    if x==none {d} else {x}
  }
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not m("is_blind",d:false)
  let names=if named {m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)} else {()}
  let degree=m("degree",d:"Doctor of Philosophy")
  let integrated=m("integrated",d:"traditional")=="integrated"
  let binding=m("binding",d:"single")
  let margins=if binding=="double" {(inside:40mm,outside:20mm,top:20mm,bottom:20mm)} else if binding=="digital" {20mm} else {(left:40mm,right:20mm,top:20mm,bottom:20mm)}
  let lead=if m("line_spacing",d:"1.5")=="2" {15.6pt} else {8.7pt}
  let gap=lead+12pt
  let flip()=pagebreak(weak:true)
  set document(title:if has(m("title")) {m("title")} else {"Bournemouth University Research Degree Thesis"},author:names)
  set page(paper:"a4",margin:margins,numbering:none,number-align:center+bottom)
  set text(font:("Arial",) + latin-sans,size:12pt,lang:"en",region:"GB",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:gap,justify:true,first-line-indent:0pt)
  align(center,{
    set par(leading:6pt,spacing:12pt,justify:false)
    v(13mm)
    text(size:24pt,weight:"bold")[Bournemouth University]
    v(16mm)
    if has(m("title")) {block(width:100%,text(size:16pt,weight:"bold",m("title")))}
    if has(m("subtitle")) {m("subtitle")}
    v(18mm)
    if names.len()>0 {text(size:15pt,weight:"bold",names.join(", "))}
    v(18mm)
    [#(if integrated {"An integrated thesis"} else {"A thesis"}) submitted in partial fulfilment of the requirements of Bournemouth University for the degree of]
    parbreak()
    text(size:15pt,weight:"bold",degree)
    v(12mm)
    if has(m("department")) {m("department");parbreak()}
    if has(m("collaborating_establishment")) {m("collaborating_establishment");parbreak()}
    if has(m("submission_date")) {m("submission_date")}
  })
  set page(numbering:"1")
  let front-title(t,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:h=>block(width:100%,sticky:true,above:0pt,below:gap,align(center,text(size:14pt,weight:"bold",h.body)))
    heading(t)
  }
  let part(t,c)=if has(c){
    flip()
    front-title(t)
    c
  }
  if named {
    let copyright=if has(s("copyright")) {s("copyright")} else {m("copyright")}
    let ai=if has(s("ai_declaration")) {s("ai_declaration")} else {m("ai_declaration")}
    part([Copyright Statement],copyright)
    part([AI Use Declaration],ai)
  }
  if has(s("abstract")) {
    flip()
    front-title([Abstract])
    set par(leading:6pt,spacing:9pt)
    align(center,{
      if names.len()>0 {names.join(", ");parbreak()}
      if has(m("title")) {text(weight:"bold",m("title"))}
      if has(m("subtitle")) {parbreak();m("subtitle")}
    })
    s("abstract")
  }
  context if query(heading.where(outlined:true)).len()>0 {
    flip()
    front-title([Table of Contents])
    show outline.entry:e=>block(width:100%,above:if e.level==1 {6pt} else {0pt},below:2pt,e)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,t) in ((table,[List of Tables]),(image,[List of Figures])) {
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none) {
      flip()
      front-title(t)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  part([List of Additional Materials],s("additional_material"))
  if named {
    part([Preface],s("preface"))
    part([Acknowledgements],s("acknowledgements"))
    part([Declaration],s("declaration"))
  }
  part([Definitions],s("definitions"))
  if has(s("body")) or has(s("appendix")) or has(s("bibliography")) {
    flip()
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1 {"Chapter "+str(ns.pos().first())+":"} else {numbering("1.1",..ns.pos())})
    show heading:set block(sticky:true,above:gap+3pt,below:gap)
    show heading.where(level:1):h=>{
      flip()
      block(width:100%,sticky:true,above:0pt,below:gap,align(center,text(size:15pt,weight:"bold",h)))
    }
    show heading.where(level:2):set text(size:13pt,weight:"bold")
    show heading.where(level:3):set text(size:12pt,weight:"bold")
    show heading.where(level:4):set text(size:12pt,weight:"bold",style:"italic")
    set figure(gap:8pt)
    show figure.caption:set text(size:12pt)
    show figure.caption:set par(leading:lead,justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set text(size:12pt)
    show footnote.entry:set par(leading:0pt,spacing:2pt)
    show quote.where(block:true):set par(leading:0pt,spacing:3pt)
    if has(s("body")) {s("body")}
    if has(s("bibliography")) {
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:12pt,leading:0pt,entry-spacing:12pt,hanging-indent:0pt)
    }
    if has(s("appendix")) {
      counter(figure.where(kind:table)).update(0)
      show figure.where(kind:table):set figure(numbering:n=>"A-"+str(n))
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1 {"Appendix "+numbering("A",ns.pos().first())} else {numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      s("appendix")
    }
    part([Glossary],s("abbreviations"))
  }
}
