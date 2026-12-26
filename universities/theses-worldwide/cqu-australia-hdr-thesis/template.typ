#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")={
    let x=meta.at(k,default:d)
    if x==none or x==""{d}else{x}
  }
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not m("is_blind",d:false)
  let authors=if named{m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)}else{()}
  let degree=m("degree",d:"phd")
  let award=if degree=="phd"{"Doctor of Philosophy"}else if degree=="masters"{m("degree_title",d:"Master by Research")}else if degree=="portfolio"{"Doctor of Philosophy (by Portfolio)"}else{m("degree_title",d:"Professional Doctorate")}
  let ff=m("font_family",d:"times")
  let sz=if ff=="arial"{11pt}else{12pt}
  let family=if ff=="arial"{("Arial",)+latin-sans}else if ff=="calibri"{("Calibri",)+latin-sans}else{latin-serif}
  let lead=if m("line_spacing",d:"apa")=="apa"{sz}else{sz*.5}
  let jump()=pagebreak(weak:true)
  show:oni-academic-defaults.with(repeat-caption:true,continued:(p,last)=>if p>0{block(width:100%,inset:(bottom:4pt),align(left,[(continued)]))})
  show:oni-figures
  set document(title:m("title"),author:authors)
  set text(font:family,size:sz,fill:black,lang:"en",region:"AU",top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(inside:3.18cm,outside:2.54cm,top:2.54cm,bottom:2.54cm),numbering:none)
  set par(leading:lead,spacing:lead+sz*.5,justify:true,first-line-indent:0pt)
  let front(title,body,listed:true)={
    jump()
    set heading(numbering:none,outlined:listed,bookmarked:true)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,align(center,text(size:14pt,weight:"bold",it.body)))
    heading(title)
    body
  }
  align(center,{
    v(1fr)
    if has(m("title")){text(size:18pt,weight:"bold",m("title"))}
    if has(m("subtitle")){parbreak();text(size:16pt,m("subtitle"))}
    v(28pt)
    if authors.len()>0{authors.join(", ")}
    v(28pt)
    award
    v(20pt)
    [Central Queensland University]
    if has(m("conferral_date")){v(18pt);m("conferral_date")}
    if has(m("school")){v(14pt);m("school")}
    if named and has(m("supervisors")){v(14pt);m("supervisors")}
    v(1fr)
  })
  jump()
  counter(page).update(1)
  set page(numbering:"i",number-align:center+bottom)
  if has(s("abstract")){front([Abstract],s("abstract"))}
  if named and has(s("acknowledgements")){front([Acknowledgements],s("acknowledgements"))}
  if named and (has(s("declaration")) or has(m("declaration"))){
    front([RHD Thesis Declaration],if has(s("declaration")){s("declaration")}else{m("declaration")})
  }
  context if query(heading.where(outlined:true)).len()>0{
    front([Table of Contents],{
      set par(justify:false,first-line-indent:0pt,leading:lead,spacing:lead)
      outline(title:none,target:heading.where(outlined:true),indent:1.5em)
    },listed:false)
  }
  jump()
  context for (kind,label) in ((table,[List of Tables]),(image,[List of Figures])){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      front(label,{
        set par(justify:false,leading:lead,spacing:lead)
        outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
      })
    }
  }
  if has(s("captioned-content")){front([List of Other Captioned Content],s("captioned-content"))}
  if named and has(s("publications")){front([Publications by the Candidate Relevant to the Thesis],s("publications"))}
  if named and has(s("additional-publications")){front([Additional Publications by the Candidate Relevant to the Thesis but not Forming Part of it],s("additional-publications"))}
  if named and has(s("previous-publications")){front([Previously Published Work Relating to the Thesis, but not Forming Part of the Examinable Material],s("previous-publications"))}
  if named and (has(s("contribution")) or has(m("contribution"))){
    front([Declarations of Authorship and Contribution],if has(s("contribution")){s("contribution")}else{m("contribution")})
  }
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
    jump()
    set page(numbering:"1",number-align:center+bottom)
    counter(page).update(1)
    counter(heading).update(0)
    set heading(numbering:"1.1")
    show heading:set par(justify:false,first-line-indent:0pt)
    show heading:set block(sticky:true,above:lead+sz*.6,below:lead)
    show heading.where(level:1):set text(size:14pt,weight:"bold")
    show heading.where(level:1):it=>{
      if it.numbering!=none{jump()}
      block(width:100%,sticky:true,above:0pt,below:lead,it)
    }
    show heading.where(level:2):set text(size:sz,weight:"bold")
    show heading.where(level:3):set text(size:sz,weight:"bold")
    show heading.where(level:4):set text(size:sz,style:"italic")
    set figure(gap:6pt)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:set text(size:sz)
    show figure.caption:set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
    show table.cell:set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
    show footnote.entry:set par(leading:3pt,spacing:3pt)
    if has(s("body")){s("body")}
    if has(s("bibliography")){
      jump()
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:sz,leading:lead,entry-spacing:lead,hanging-indent:.5in)
    }
    if has(s("appendix")){
      jump()
      counter(heading).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[])
      show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
      s("appendix")
    }
  }
}
