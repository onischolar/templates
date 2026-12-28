#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")={
    let x=meta.at(k,default:d)
    if x==none{d}else{x}
  }
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  show: oni-academic-defaults.with(continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:4pt),align(left,[Table #counter(figure.where(kind:table)).display() (continued)]))
  })
  show: oni-figures
  let choice=m("degree",d:"phd")
  let degree=if choice=="phd"{"Doctor of Philosophy"}else if choice=="mphil"{"Master of Philosophy"}else if has(m("degree_title")){m("degree_title")}else if choice=="masters"{"Master"}else{""}
  let pub=m("publication_type",d:"none")
  let named=not m("is_blind",d:false)
  let names=if named{m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)}else{()}
  let sz=int(m("body_size",d:"12"))*1pt
  let lead=if m("spacing",d:"1.5")=="1"{0pt}else if m("spacing",d:"1.5")=="2"{sz}else{sz*.5}
  let family=if m("font_family",d:"serif")=="sans"{latin-sans}else{latin-serif}
  set document(title:m("title"),author:names)
  set text(font:family,size:sz,lang:"en",region:"AU",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:1in,numbering:none)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  let title(x,listed:true)={
    set heading(numbering:none,outlined:listed,bookmarked:true)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:6pt,text(size:11pt,weight:"bold",it.body))
    heading(x)
  }
  let signer(k)=if has(s(k)){
    show image:set image(alt:"Candidate-provided signature")
    show figure.where(kind:image):set figure(numbering:none,outlined:false)
    show figure.where(kind:image):it=>it.body
    s(k)
  }
  {
    set text(font:("Arial",)+latin-sans,size:12pt)
    set par(leading:4pt,spacing:4pt)
    v(110pt)
    text(size:11pt,[THESIS])
    v(36pt)
    if has(m("title")){text(size:18pt,weight:"bold",m("title"))}
    if has(m("subtitle")){parbreak();text(size:18pt,m("subtitle"))}
    v(26pt)
    if names.len()>0{
      text(size:16pt,weight:"regular",[ #names.join(", ") #if has(m("qualifications")){m("qualifications")}])
    }
    v(70pt)
    [This thesis is presented for the degree of]
    parbreak()
    [#degree of Murdoch University]
    if named and has(m("college")){parbreak();m("college")}
    if named and has(m("discipline")){parbreak();m("discipline")}
    if has(m("submission_year")){v(6pt);str(m("submission_year"))}
    v(1fr)
    align(left,text(size:5pt,[CRICOS Provider Code: 00125J]))
  }
  fresh()
  set page(numbering:"i",number-align:center+bottom)
  if named and has(s("declaration")){
    fresh()
    title("THESIS DECLARATION")
    s("declaration")
    if has(s("approvals")){parbreak();s("approvals")}
    if has(s("signature")){parbreak();[Signature: ];signer("signature")}
    if has(m("declaration_date")){parbreak();[Date: #m("declaration_date")]}
  }
  fresh()
  counter(figure.where(kind:image)).update(0)
  if has(s("abstract")){
    fresh()
    title("ABSTRACT")
    s("abstract")
  }
  context if query(heading.where(outlined:true)).len()>0{
    fresh()
    title("TABLE OF CONTENTS",listed:false)
    set par(leading:3pt,spacing:3pt)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  if named and has(s("acknowledgements")){
    fresh()
    title("ACKNOWLEDGEMENTS")
    s("acknowledgements")
  }
  if named and pub=="none" and has(s("authorship")){block(width:100%,above:6pt,below:6pt,[The authorship declaration is printed for sole or co-authored publication-based theses. Select the applicable publication type.])}
  if named and pub!="none" and has(s("authorship")){
    fresh()
    title(if pub=="sole"{"AUTHORSHIP DECLARATION: SOLE AUTHOR PUBLICATIONS"}else{"AUTHORSHIP DECLARATION: CO-AUTHORED PUBLICATIONS"})
    s("authorship")
    if has(s("authorship-signature")){parbreak();signer("authorship-signature")}
    if has(m("authorship_date")){parbreak();[Date: #m("authorship_date")]}
  }
  fresh()
  counter(figure.where(kind:image)).update(0)
  context for (kind,label) in ((table,"LIST OF TABLES"),(image,"LIST OF FIGURES")){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      fresh()
      title(label)
      set par(leading:3pt,spacing:3pt)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
    fresh()
    set page(numbering:"1",number-align:center+bottom)
    counter(page).update(1)
    counter(heading).update(0)
    set par(spacing:lead+sz*.5)
    set heading(numbering:"1.1")
    show heading:set block(sticky:true,above:lead+sz,below:lead)
    show heading.where(level:1):it=>{
      fresh()
      block(width:100%,sticky:true,above:0pt,below:lead,text(size:sz+2pt,weight:"bold",it))
    }
    show heading.where(level:2):set text(size:sz,weight:"bold")
    show heading.where(level:3):set text(size:sz,weight:"bold",style:"italic")
    set figure(gap:6pt)
    show figure:set par(spacing:6pt)
    show figure.caption:set text(size:sz)
    show figure.caption:set par(leading:3pt,justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set par(leading:0pt,spacing:0pt)
    if has(s("body")){s("body")}
    if has(s("bibliography")){
      fresh()
      heading(numbering:none,"References")
      render-bib(s("bibliography"),size:sz,leading:lead,entry-spacing:lead,hanging-indent:.5in)
    }
    if has(s("appendix")){
      fresh()
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{"Appendix "+numbering("A",ns.pos().first())}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:"Appendix")
      s("appendix")
    }
  }
}
