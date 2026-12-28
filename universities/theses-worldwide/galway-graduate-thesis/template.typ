#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let ga=m("language",d:"en")=="ga"
  let tr(en,ir)=if ga{ir}else{en}
  show: oni-academic-defaults.with(continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:4pt),align(left,[#tr("Table","Tábla") #counter(figure.where(kind:table)).display() #tr("(continued)","(ar lean)")]))
  })
  show: oni-figures
  let chosen=m("degree",d:"phd")
  let degree=if chosen=="phd"{tr("Doctor of Philosophy","Dochtúir Fealsúnachta")}else if chosen=="md"{tr("Doctor of Medicine","Dochtúir Leighis")}else if chosen=="ma"{tr("Master of Arts","Máistir Ealaíon")}else if chosen=="msc"{tr("Master of Science","Máistir Eolaíochta")}else if chosen=="mlitt"{tr("Master of Letters","Máistir Litríochta")}else{m("degree_title")}
  let named=not m("is_blind",d:false)
  let names=if named{m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)}else{()}
  let lead=if m("spacing",d:"1.5")=="1"{1.8pt}else{8.7pt}
  set document(title:m("title"),author:names)
  set text(font:latin-serif,size:12pt,lang:if ga{"ga"}else{"en"},region:"IE",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(left:40mm,right:25mm,top:25mm,bottom:25mm),numbering:none)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed,bookmarked:true)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:6pt,text(size:14pt,weight:"bold",it.body))
    heading(x)
  }
  align(center,{
    set par(leading:6pt,spacing:6pt)
    v(.6fr)
    if has(m("title")){text(size:18pt,weight:"bold",m("title"))}
    if has(m("subtitle")){parbreak();text(size:14pt,m("subtitle"))}
    if has(m("volume")){parbreak();m("volume")}
    v(.85fr)
    tr("A thesis submitted for the degree of","Tráchtas curtha isteach don chéim")
    if has(degree){parbreak();strong(degree)}
    if names.len()>0{
      parbreak()
      tr("by","le")
      parbreak()
      strong([#names.join(", ")#if has(m("qualifications")){[, #m("qualifications")]}])
    }
    v(.7fr)
    strong(tr("University of Galway","Ollscoil na Gaillimhe"))
    if named and has(m("school")){parbreak();m("school")}
    v(.6fr)
    if named and has(m("supervisors")){[#tr("Supervisors:","Stiúrthóirí:") #m("supervisors")]}
    if named and has(m("head")){parbreak();[#tr("Head of School:","Ceann Scoile:") #m("head")]}
    v(.65fr)
    if has(m("submission_date")){m("submission_date")}
    v(.35fr)
  })
  fresh()
  set page(numbering:"1",number-align:center+bottom)
  let front(x,body)=if has(body){fresh();front-title(x);body}
  context if query(heading.where(outlined:true)).len()>0{
    fresh()
    front-title(tr("Table of Contents","Clár na nÁbhar"),listed:false)
    set par(leading:3pt,spacing:3pt)
    outline(title:none,target:heading.where(outlined:true),depth:3,indent:1.5em)
  }
  if named{front(tr("Declaration Regarding the Work","Dearbhú i ndáil leis an obair"),s("declaration"))}
  if has(s("abstract")){
    fresh();front-title(tr("Abstract","Achoimre"));s("abstract")
    if has(m("keywords")){parbreak();[*#tr("Keywords:","Eochairfhocail:")* #m("keywords")]}
  }
  if named{front(tr("Acknowledgements","Buíochas"),s("acknowledgements"));front(tr("Dedication","Tiomnú"),s("dedication"))}
  context for (kind,label) in ((table,tr("List of Tables","Liosta Táblaí")),(image,tr("List of Figures","Liosta Fíoracha"))){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      fresh();front-title(label)
      set par(leading:3pt,spacing:3pt)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  front(tr("List of Abbreviations","Liosta Giorrúcháin"),s("abbreviations"))
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
    fresh()
    set page(header:context{
      let heads=query(selector(heading.where(level:1)).after(<galway-body-start>)).filter(h=>h.location().page()<=here().page())
      if heads.len()>0{align(center,text(size:9pt,heads.last().body))}
    })
    [#metadata(none) <galway-body-start>]
    counter(heading).update(0)
    set par(spacing:lead+12pt*.5)
    set heading(numbering:"1.1")
    show heading:set block(sticky:true,above:lead+12pt,below:lead)
    show heading.where(level:1):it=>block(width:100%,sticky:true,above:0pt,below:lead,text(size:14pt,weight:"bold",it))
    show heading.where(level:2):set text(size:12pt,weight:"bold")
    show heading.where(level:3):set text(size:12pt,weight:"bold",style:"italic")
    set figure(gap:6pt)
    show figure:set par(spacing:6pt)
    show figure.caption:set text(size:11pt)
    show figure.caption:set par(leading:3pt,justify:false)
    show figure.where(kind:table):set figure(supplement:tr("Table","Tábla"))
    show figure.where(kind:image):set figure(supplement:tr("Figure","Fíor"))
    show table.cell:set text(size:11pt)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set text(size:11pt)
    show footnote.entry:set par(leading:0pt,spacing:0pt)
    let seq(c)=if c.has("children"){c.children}else{(c,)}
    let major(x)=x.func()==heading and (x.fields().at("level",default:auto)==1 or (x.fields().at("level",default:auto)==auto and x.fields().at("depth",default:1)==1))
    let flow(c)={for x in seq(c){if major(x){fresh()};x}}
    if has(s("body")){flow(s("body"))}
    if has(s("bibliography")){fresh();heading(numbering:none,tr("References","Tagairtí"));render-bib(s("bibliography"),size:11pt,leading:0pt,entry-spacing:4pt,hanging-indent:.5in)}
    if has(s("appendix")){
      fresh()
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{tr("Appendix ","Aguisín ")+numbering("A",ns.pos().first())}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:tr("Appendix","Aguisín"))
      flow(s("appendix"))
    }
  }
}
