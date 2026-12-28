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
  let degree=if has(m("degree_title")){m("degree_title")}else{m("degree",d:"Doctor of Philosophy")}
  let sz=int(m("body_size",d:"11"))*1pt
  let lineheight=if m("spacing",d:"1.5")=="2"{sz*2.3}else{sz*1.725}
  let lead=lineheight - sz
  let arial=("Arial",)+latin-sans
  let calibri=("Calibri",)+latin-sans
  let family=if m("font_family",d:"serif")=="sans"{arial}else if m("font_family",d:"serif")=="sample"{calibri}else{latin-serif}
  let duplex=m("duplex",d:"yes")=="yes"
  let running=if has(m("short_title")){upper(str(m("short_title")))}else{[]}
  set document(title:m("title"),author:names)
  set text(font:family,size:sz,lang:"en",region:"AU",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:25mm,numbering:none,header:align(left,text(size:10pt,running)))
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:12.7mm)
  let fresh()=pagebreak(weak:true)
  align(center,{
    set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
    v(1fr)
    if has(m("title")){block(width:100%,text(font:arial,size:14pt,weight:"bold",m("title")))}
    v(9pt)
    if names.len()>0{
      [Submitted by]
      parbreak()
      names.join(", ")
      if has(m("qualifications")){parbreak();m("qualifications")}
    }
    v(8pt)
    [In fulfilment of the requirements for the degree of]
    parbreak()
    degree
    parbreak()
    if has(m("school")){m("school");parbreak()}
    [James Cook University]
    v(12pt)
    if has(m("submission_date")){m("submission_date")}
    v(2fr)
    if has(s("cover-logo")){
      show image:set image(alt:"James Cook University logo supplied by candidate")
      show figure.where(kind:image):set figure(numbering:none,outlined:false)
      show figure.where(kind:image):it=>it.body
      s("cover-logo")
    }
    v(.2fr)
  })
  fresh()
  counter(figure.where(kind:image)).update(0)
  let footer=context{
    let a=if duplex and calc.even(here().page()){left}else{right}
    align(a,text(size:10pt,counter(page).display()))
  }
  set page(numbering:"i",footer:footer)
  if has(s("body")) or has(s("abstract")) or has(s("bibliography")) or has(s("appendix")){counter(page).update(1)}
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,align(center,text(size:sz,weight:"bold",it.body)))
    heading(x)
  }
  let front(x,body)=if has(body){fresh();front-title(x);body}
  if named{
    if has(s("acknowledgements")) or m("rtp",d:"no")=="yes"{
      fresh()
      front-title([Acknowledgements])
      if has(s("acknowledgements")){s("acknowledgements")}
      if m("rtp",d:"no")=="yes"{parbreak();[This research was supported by an Australian Government Research Training Program (RTP) Scholarship #link("https://doi.org/10.82133/C42F-K220").]}
    }
    front([Statement of the Contribution of Others],s("contributions"))
    if m("ai_use",d:"unspecified")=="none"{front([Statement of the Use of Generative AI],[Generative AI technology was not used in the preparation of any part of this thesis.])}
    else{front([Statement of the Use of Generative AI],s("ai-disclosure"))}
  }
  front([Abstract],s("abstract"))
  context if query(heading.where(outlined:true)).len()>0{
    fresh()
    front-title([Table of Contents],listed:false)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,label) in ((table,[List of Tables]),(image,[List of Figures])){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      fresh()
      front-title(label)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  front([List of Plates],s("plates"))
  fresh()
  set page(numbering:"1")
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
    counter(page).update(1)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{"Chapter "+str(ns.pos().first())}else{numbering("1.1",..ns.pos())})
    show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(sticky:true,above:lead,below:lead)
    show heading.where(level:1):it=>{
      fresh()
      block(width:100%,sticky:true,above:0pt,below:lead,align(center,text(size:sz,weight:"bold",it)))
    }
    show heading.where(level:2):set text(weight:"bold",size:sz)
    show heading.where(level:3):set text(weight:"bold",style:"italic",size:sz)
    show heading.where(level:4):it=>context{
      let n=counter(heading).at(it.location())
      strong[#numbering("1.1",..n) #it.body. ]
    }
    show heading.where(level:5):it=>context{
      let n=counter(heading).at(it.location())
      strong(emph[#numbering("1.1",..n) #it.body. ])
    }
    set figure(gap:6pt)
    show figure:set par(spacing:6pt,first-line-indent:0pt)
    show figure.caption:it=>block(width:100%,align(left,text(size:11pt,it)))
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:top)
    show table.cell:set text(size:11pt)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false,first-line-indent:0pt)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(leading:0pt,spacing:0pt,first-line-indent:0pt)
    if has(s("body")){oni-run-in-headings(s("body"))}
    if has(s("bibliography")){
      heading(numbering:none,[References])
      set par(first-line-indent:0pt)
      render-bib(s("bibliography"),size:sz,leading:lead,entry-spacing:lead,hanging-indent:.5in)
    }
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{"Appendix "+numbering("A",ns.pos().first())}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      show heading.where(level:4):it=>context{strong[#numbering("A.1",..counter(heading).at(it.location())) #it.body. ]}
      show heading.where(level:5):it=>context{strong(emph[#numbering("A.1",..counter(heading).at(it.location())) #it.body. ])}
      oni-run-in-headings(s("appendix"))
    }
  }
}
