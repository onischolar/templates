#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:4pt),align(left,[Table #counter(figure.where(kind:table)).display() (continued)]))
  })
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let choice=m("degree",d:"phd")
  let degree=if choice=="phd"{"Doctor of Philosophy (PhD)"}else if choice=="mphil"{"Master of Philosophy (MPhil)"}else{m("degree_title")}
  let full=choice in ("phd","mphil")
  let named=not m("is_blind",d:false)
  let names=if named{m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)}else{()}
  let lead=if m("spacing",d:"1.5")=="2"{11pt}else{5.5pt}
  let body-font=if m("font_family",d:"serif")=="sans"{latin-sans}else{latin-serif}
  let left-margin=if m("binding",d:"digital")=="bound"{40mm}else{20mm}
  set document(title:m("title"),author:names)
  set text(font:body-font,size:11pt,lang:"en",region:"NZ",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(left:left-margin,right:20mm,top:20mm,bottom:20mm),numbering:none)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed,bookmarked:true)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,align(left,text(weight:"bold",it.body)))
    heading(x)
  }
  align(center,{
    set text(font:latin-sans,size:16pt)
    set par(leading:5pt,spacing:5pt,justify:false)
    v(.55fr)
    if has(m("title")){m("title")}
    if has(m("subtitle")){parbreak();m("subtitle")}
    v(1fr)
    if names.len()>0{names.join(", ")}
    v(1.65fr)
    [A #m("component",d:"thesis") submitted to]
    parbreak()
    [Auckland University of Technology]
    parbreak()
    [in #if not full{[partial ]}fulfilment of the requirements for the degree of]
    if has(degree){parbreak();degree}
    v(1.25fr)
    if has(m("submission_year")){[#m("submission_year")]}
    if named and has(m("school")){parbreak();m("school")}
    v(.8fr)
  })
  fresh()
  set page(numbering:"1",number-align:center+bottom)
  let front(x,body)=if has(body){fresh();front-title(x);body}
  if has(s("abstract")){
    fresh()
    front-title([Abstract])
    s("abstract")
    if has(m("keywords")){parbreak();[*Keywords:* #m("keywords")]}
  }
  context if query(heading.where(outlined:true)).len()>0{
    fresh()
    front-title([Table of Contents],listed:false)
    set par(leading:3pt,spacing:3pt)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,label) in ((image,[List of Figures]),(table,[List of Tables])){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      fresh()
      front-title(label)
      set par(leading:3pt,spacing:3pt)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  if named{
    if has(s("declaration")){
      fresh()
      front-title([Attestation of Authorship])
      s("declaration")
      if has(m("declaration_signed")){parbreak();m("declaration_signed")}
    }
    front([Co-Authored Works],s("coauthorship"))
    front([Declaration of Collaboration],s("collaboration"))
    front([Acknowledgements],s("acknowledgements"))
    front([Intellectual Property Rights],s("intellectual-property"))
    front([Confidential Material],s("confidential-material"))
  }
  fresh()
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) or has(s("glossary")) or has(s("copyright")){
    counter(heading).update(0)
    set par(spacing: lead + 11pt*0.5)
    set heading(numbering:"1.1")
    show heading:set block(sticky:true,above:lead,below:lead)
    show heading.where(level:1):it=>block(width:100%,sticky:true,above:0pt,below:lead,text(weight:"bold",it))
    show heading.where(level:2):set text(weight:"bold")
    show heading.where(level:3):set text(weight:"bold",style:"italic")
    set figure(gap:6pt)
    show figure:set par(spacing:6pt)
    show figure.caption:set text(size:11pt)
    show figure.caption:set par(leading:0pt,justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:if m("figure_style",d:"apa")=="apa"{top}else{bottom})
    show table.cell:set text(size:11pt)
    show table.cell:set par(leading:0pt,spacing:0pt,justify:false)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(leading:0pt,spacing:0pt)
    show quote.where(block:true):set par(leading:0pt,spacing:0pt)
    let seq(c)=if c.has("children"){c.children}else{(c,)}
    let major(x)=x.func()==heading and (x.fields().at("level",default:auto)==1 or (x.fields().at("level",default:auto)==auto and x.fields().at("depth",default:1)==1))
    let flow(c)={for x in seq(c){if major(x){fresh()};x}}
    if has(s("body")){flow(s("body"))}
    if has(s("bibliography")){fresh();heading(numbering:none,[References]);render-bib(s("bibliography"),size:11pt,leading:0pt,entry-spacing:5.5pt,hanging-indent:.5in)}
    if has(s("glossary")){fresh();heading(numbering:none,[Glossary]);s("glossary")}
    if has(s("appendix")){
      fresh()
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{"Appendix "+numbering("A",ns.pos().first())}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      flow(s("appendix"))
    }
    if named and has(s("copyright")){fresh();heading(numbering:none,[Copyright Statement]);s("copyright")}
  }
}
