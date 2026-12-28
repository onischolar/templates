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
  let selected=m("degree",d:"Doctor of Philosophy")
  let degree=if selected=="Other degree"{m("degree_title")}else{selected}
  let named=not m("is_blind",d:false)
  let names=if named{m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)}else{()}
  let lead=if m("spacing",d:"1.5")=="2"{15.6pt}else{8.7pt}
  set document(title:m("title"),author:names)
  set text(font:latin-serif,size:12pt,lang:"en",region:"IE",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:25.4mm,numbering:none)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed,bookmarked:true)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,text(size:14pt,weight:"bold",it.body))
    heading(x)
  }
  align(center,{
    set text(font:("Aptos",)+latin-sans,size:12pt)
    set par(leading:13.65pt,spacing:13.65pt,justify:false)
    text(size:20pt,[Ollscoil na hÉireann, Corcaigh])
    parbreak()
    text(size:20pt,weight:"bold",[National University of Ireland, Cork])
    parbreak()
    if m("cover_logo",d:"no")=="yes" and has(s("cover-logo")){
      show image:set image(alt:"Authorised UCC artwork supplied by candidate")
      show figure.where(kind:image):set figure(numbering:none,outlined:false)
      show figure.where(kind:image):it=>it.body
      s("cover-logo")
    }
    v(16pt)
    if has(m("title")){strong(m("title"))}
    if has(m("subtitle")){parbreak();strong(m("subtitle"))}
    v(16pt)
    if names.len()>0{
      [Thesis presented by]
      parbreak()
      strong([#names.join(", ")#if has(m("qualifications")){[, #m("qualifications")]}])
      if has(m("orcid")){parbreak();strong([#m("orcid")])}
      parbreak()
    }
    [for the degree of]
    if has(degree){parbreak();strong(degree)}
    v(16pt)
    strong([University College Cork])
    if named and has(m("school")){parbreak();strong(m("school"))}
    if named and has(m("head")){parbreak();[Head of School/Department: #m("head")]}
    if named and has(m("supervisors")){parbreak();[Supervisory team: #m("supervisors")]}
    if has(m("submission_year")){v(16pt);[#m("submission_year")]}
  })
  fresh()
  counter(figure.where(kind:image)).update(0)
  counter(page).update(1)
  set page(margin:(left:40mm,right:25.4mm,top:25.4mm,bottom:25.4mm),numbering:"i",number-align:center+bottom)
  let front(x,body)=if has(body){fresh();front-title(x);body}
  context if query(heading.where(outlined:true)).len()>0{
    fresh()
    front-title([Table of Contents],listed:false)
    set par(leading:3pt,spacing:3pt)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  if named and has(s("declaration")){
    fresh()
    front-title([Declaration])
    s("declaration")
    if has(m("declaration_date")){parbreak();[#m("declaration_date")]}
  }
  if has(s("abstract")){
    fresh();front-title([Abstract]);s("abstract")
    if has(m("keywords")){parbreak();[*Keywords:* #m("keywords")]}
  }
  if named{front([Acknowledgements],s("acknowledgements"));front([Dedication],s("dedication"))}
  context for (kind,label) in ((table,[List of Tables]),(image,[List of Figures])){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      fresh();front-title(label)
      set par(leading:3pt,spacing:3pt)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  front([List of Abbreviations],s("abbreviations"))
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
    fresh()
    set page(numbering:"1",number-align:center+bottom)
    counter(page).update(1)
    counter(heading).update(0)
    set heading(numbering:"1.1")
    set par(spacing: lead + (lead + 12pt) / 2)
    show heading:set block(sticky:true,above: lead + ((lead + 12pt) / 2),below:lead)
    show heading.where(level:1):it=>block(width:100%,sticky:true,above:0pt,below:lead,text(size:14pt,weight:"bold",it))
    show heading.where(level:2):set text(size:12pt,weight:"bold")
    show heading.where(level:3):set text(size:12pt,weight:"bold",style:"italic")
    set figure(gap:6pt)
    show figure:set par(spacing:6pt)
    show figure.caption:set text(size:12pt)
    show figure.caption:set par(leading:3pt,justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    show table.cell:set text(size:12pt)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set text(size:11pt)
    show footnote.entry:set par(leading:2pt,spacing:2pt)
    let seq(c)=if c.has("children"){c.children}else{(c,)}
    let major(x)=x.func()==heading and (x.fields().at("level",default:auto)==1 or (x.fields().at("level",default:auto)==auto and x.fields().at("depth",default:1)==1))
    let flow(c)={for x in seq(c){if major(x){fresh()};x}}
    if has(s("body")){flow(s("body"))}
    if has(s("bibliography")){fresh();heading(numbering:none,[References]);render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}
    if has(s("appendix")){
      fresh()
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{"Appendix "+numbering("A",ns.pos().first())}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      flow(s("appendix"))
    }
  }
}
