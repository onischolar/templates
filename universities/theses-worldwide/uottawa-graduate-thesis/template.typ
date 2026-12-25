#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not m("is_blind",d:false)
  let names=if named{m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)}else{()}
  let fr=m("lang_code",d:"en")=="fr"
  let bilingual(en,frtext)=if fr{frtext}else{en}
  let doctoral=m("degree",d:"doctoral")=="doctoral"
  let degree=if has(m("degree_title")){m("degree_title")}else if doctoral{bilingual([Doctor of Philosophy],[Doctorat])}else{bilingual([Master’s degree],[Maîtrise])}
  let lineheight=if m("spacing",d:"2")=="1.5"{18pt}else{24pt}
  let lead=lineheight - 12pt
  set document(title:m("title"),author:names)
  set text(font:latin-serif,size:12pt,lang:if fr{"fr"}else{"en"},region:"CA",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:1in,numbering:none)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  align(center,{
    set par(leading:5pt,spacing:3pt)
    if m("logo",d:"no")=="yes" and has(s("cover-logo")){
      show image:set image(alt:"uOttawa official mark provided with permission")
      show figure.where(kind:image):set figure(numbering:none,outlined:false)
      show figure.where(kind:image):it=>it.body
      s("cover-logo")
    }
    v(.4fr)
    if has(m("title")){block(width:100%,strong(upper(m("title"))))}
    v(1.05fr)
    if names.len()>0{strong(names.join(", "))}
    v(.55fr)
    if fr{
      [Thèse soumise à l’Université d’Ottawa]
      parbreak()
      [dans le cadre des exigences du programme]
    }else{
      [Thesis submitted to the University of Ottawa]
      parbreak()
      [in partial Fulfillment of the requirements for the]
    }
    parbreak()
    degree
    v(.45fr)
    if has(m("school")){m("school");parbreak()}
    if has(m("faculty")){m("faculty");parbreak()}
    bilingual([University of Ottawa],[Université d’Ottawa])
    if named and has(m("supervisors")){parbreak();bilingual([Supervisor(s):],[Direction de thèse :]) + [ #m("supervisors")]}
    if has(m("cotutelle")){parbreak();m("cotutelle")}
    v(1.45fr)
    if named and names.len()>0{strong([© #names.join(", "), Ottawa, Canada#if has(m("submission_date")){[, #m("submission_date")]}])}
    v(.2fr)
  })
  fresh()
  counter(figure.where(kind:image)).update(0)
  set page(numbering:"i",number-align:center+bottom)
  if has(s("body")) or has(s("abstract")) or has(s("bibliography")) or has(s("appendix")){counter(page).update(2)}
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,align(center,text(size:14pt,weight:"bold",it.body)))
    heading(x)
  }
  let front(x,body)=if has(body){fresh();front-title(x);body}
  context if query(heading.where(outlined:true)).len()>0{
    fresh()
    front-title(bilingual([Table of Contents],[Table des matières]),listed:false)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,label) in ((table,bilingual([List of Tables],[Liste des tableaux])),(image,bilingual([List of Figures],[Liste des figures]))){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      fresh()
      front-title(label)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  front(bilingual([Legend],[Légende]),s("legend"))
  let english-summary()=if has(s("abstract")){fresh();front-title([Abstract]);text(lang:"en",region:"CA",s("abstract"))}
  let french-summary()=if has(s("abstract-fr")){fresh();front-title([Résumé]);text(lang:"fr",region:"CA",s("abstract-fr"))}
  if fr{french-summary();english-summary()}else{english-summary();french-summary()}
  if named{
    front(bilingual([Preface],[Préface]),s("preface"))
    front(bilingual([Acknowledgements],[Remerciements]),s("acknowledgements"))
    front(bilingual([Qualifications],[Diplômes]),s("qualifications"))
    front(bilingual([Thesis Committee],[Jury de thèse]),s("committee"))
  }
  fresh()
  set page(numbering:"1")
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
    counter(page).update(1)
    counter(heading).update(0)
    set par(spacing:lead+6pt)
    set heading(numbering:"1.1")
    show heading:set block(sticky:true,above:lead+12pt,below:lead)
    show heading.where(level:1):it=>{
      fresh()
      block(width:100%,sticky:true,above:0pt,below:lead,align(center,text(size:14pt,weight:"bold",it)))
    }
    show heading.where(level:2):set text(size:12pt,weight:"bold")
    show heading.where(level:3):set text(size:12pt,weight:"bold",style:"italic")
    set figure(gap:6pt)
    show figure:set par(spacing:6pt)
    show figure.caption:set text(size:11pt)
    show figure.caption:set par(leading:3pt,justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set text(size:11pt)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(leading:0pt,spacing:0pt)
    if has(s("body")){s("body")}
    if has(s("bibliography")){
      heading(numbering:none,bilingual([Bibliography],[Bibliographie]))
      render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)
    }
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{bilingual("Appendix ","Annexe ")+numbering("A",ns.pos().first())}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:bilingual([Appendix],[Annexe]))
      s("appendix")
    }
  }
}
