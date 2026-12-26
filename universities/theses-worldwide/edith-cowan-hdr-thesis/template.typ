#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  show: oni-academic-defaults.with(continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:4pt),align(left,[Table #counter(figure.where(kind:table)).display() (continued)]))
  })
  show: oni-figures
  let selected=m("degree",d:"phd")
  let degree=if selected=="phd"{"Doctor of Philosophy"}else if selected=="ma"{"Master of Arts by Research"}else if selected=="msc"{"Master of Science by Research"}else{m("degree_title")}
  let named=not m("is_blind",d:false)
  let names=if named{m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)}else{()}
  let orc=if has(m("orcid")){m("orcid")}else if named and m("authors",d:()).len()>0{m("authors",d:()).first().at("orcid",default:"")}else{""}
  let size=int(m("body_size",d:"12"))*1pt
  let lead=size*.5
  let margin=if m("binding",d:"digital")=="duplex"{(inside:40mm,outside:20mm,top:25mm,bottom:25mm)}else{(left:25mm,right:25mm,top:25mm,bottom:25mm)}
  set document(title:m("title"),author:names)
  set text(font:latin-serif,size:size,lang:"en",region:"AU",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:margin,binding:left,numbering:none)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed,bookmarked:true)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,text(size:14pt,weight:"bold",it.body))
    heading(x)
  }
  if m("cover_logo",d:"no")=="yes" and has(s("cover-logo")){
    align(right,{
      show image:set image(alt:"Authorised Edith Cowan University mark provided by candidate")
      show figure.where(kind:image):set figure(numbering:none,outlined:false)
      show figure.where(kind:image):it=>it.body
      box(s("cover-logo"))
    })
  }
  align(center,{
    set par(leading:6pt,spacing:6pt)
    v(.65fr)
    if has(m("title")){text(size:18pt,weight:"bold",m("title"))}
    if has(m("subtitle")){parbreak();text(size:14pt,m("subtitle"))}
    v(.7fr)
    if names.len()>0{strong(names.join(", "))}
    if named and has(orc){parbreak();[ORCID iD: #orc]}
    v(.85fr)
    if m("thesis_type",d:"standard")=="exegesis"{[An exegesis submitted for the degree of]}else if m("thesis_type",d:"standard")=="publication"{[A thesis with publication submitted for the degree of]}else{[A thesis submitted for the degree of]}
    if has(degree){parbreak();strong(degree)}
    v(.7fr)
    [Edith Cowan University]
    if named and has(m("school")){parbreak();m("school")}
    v(.7fr)
    if has(m("submission_date")){m("submission_date")}
    v(.3fr)
  })
  fresh();counter(figure.where(kind:image)).update(0)
  set page(numbering:"i",number-align:center+bottom)
  if named and has(s("declaration")){
    fresh();front-title("Declaration");s("declaration")
    if has(m("ethics_approval")){parbreak();[Ethics approval / exemption number: #m("ethics_approval")]}
    if has(s("signature")){
      parbreak()
      show image:set image(alt:"Candidate-provided signature image")
      show figure.where(kind:image):set figure(numbering:none,outlined:false)
      show figure.where(kind:image):it=>it.body
      s("signature")
    }else if has(m("signature_text")){parbreak();[Signed: #m("signature_text")]}
    if has(m("declaration_date")){parbreak();[Date: #m("declaration_date")]}
  }
  fresh();counter(figure.where(kind:image)).update(0)
  let front(x,body)=if has(body){fresh();front-title(x);body}
  if named{front("Acknowledgement of Country",s("country-acknowledgement"))}
  context if query(heading.where(outlined:true)).len()>0{
    fresh();front-title("Table of Contents",listed:false)
    set par(leading:3pt,spacing:3pt)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,name) in ((table,"List of Tables"),(image,"List of Figures")){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      fresh();front-title(name)
      set par(leading:3pt,spacing:3pt)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  front("Abstract",s("abstract"))
  if named{
    front("Acknowledgements",s("acknowledgements"))
    front("List of Publications",s("publications"))
    front("Statement of Attribution or Contribution",s("contributions"))
    front("Funding Acknowledgement",s("funding"))
    front("Copyright Statement",s("copyright"))
    front("Confidentiality Statement",s("confidentiality"))
  }
  front("List of Abbreviations",s("abbreviations"))
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
    fresh();set page(numbering:"1",number-align:center+bottom);counter(page).update(1)
    counter(heading).update(0)
    set par(spacing:lead+size*.5)
    set heading(numbering:"1.1")
    show heading:set block(sticky:true,above:lead+size,below:lead)
    show heading.where(level:1):it=>block(width:100%,sticky:true,above:0pt,below:lead,text(size:size+2pt,weight:"bold",it))
    show heading.where(level:2):set text(size:size,weight:"bold")
    show heading.where(level:3):set text(size:size,weight:"bold",style:"italic")
    set figure(gap:6pt)
    show figure:set par(spacing:6pt)
    show figure.caption:set text(size:size)
    show figure.caption:set par(leading:3pt,justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set text(size:size)
    show footnote.entry:set par(leading:0pt,spacing:0pt)
    let seq(c)=if c.has("children"){c.children}else{(c,)}
    let major(x)=x.func()==heading and (x.fields().at("level",default:auto)==1 or (x.fields().at("level",default:auto)==auto and x.fields().at("depth",default:1)==1))
    let flow(c)={for x in seq(c){if major(x){fresh()};x}}
    if has(s("body")){flow(s("body"))}
    if has(s("bibliography")){fresh();heading(numbering:none,"References");render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:.5in)}
    if has(s("appendix")){
      fresh();counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{"Appendix "+numbering("A",ns.pos().first())}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:"Appendix")
      flow(s("appendix"))
    }
  }
}
