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
  let degree=if m("degree",d:"Doctor of Philosophy")=="Other research degree" and has(m("degree_title")){m("degree_title")}else{m("degree",d:"Doctor of Philosophy")}
  let sz=int(m("body_size",d:"12"))*1pt
  let lineheight=if m("spacing",d:"1.5")=="2"{sz*2}else{sz*1.5}
  let lead=lineheight - sz
  let bodyfont=if m("font_family",d:"sans")=="serif"{latin-serif}else{latin-sans}
  let publication=m("thesis_kind",d:"traditional")=="publication"
  set document(title:m("title"),author:names)
  set text(font:bodyfont,size:sz,lang:"en",region:"AU",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(left:30mm,right:25mm,top:25mm,bottom:25mm),numbering:none)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  align(center,{
    set text(font:latin-sans,size:12pt)
    set par(leading:5pt,spacing:5pt)
    v(.7fr)
    if has(m("title")){block(width:100%,text(size:20pt,weight:"bold",m("title")))}
    v(.6fr)
    if names.len()>0{names.join(", ")}
    v(.5fr)
    [Submitted in fulfilment of the requirements for the degree of]
    parbreak()
    degree
    v(.4fr)
    if has(m("submission_date")){str(m("submission_date"))}
    v(.7fr)
    if has(m("school")){m("school");parbreak()}
    [Swinburne University of Technology]
    if named and has(m("supervisors")){v(.3fr);[Supervised by #m("supervisors")]}
    v(.2fr)
  })
  fresh()
  set page(numbering:"i",number-align:center+bottom)
  if has(s("body")) or has(s("abstract")) or has(s("bibliography")) or has(s("appendix")){counter(page).update(1)}
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,text(size:16pt,weight:"bold",it.body))
    heading(x)
  }
  let front(x,body)=if has(body){fresh();front-title(x);body}
  front([Abstract],s("abstract"))
  if named{
    if has(s("acknowledgements")) or m("rtp",d:"no")=="yes"{
      fresh()
      front-title([Acknowledgements])
      if has(s("acknowledgements")){s("acknowledgements")}
      if m("rtp",d:"no")=="yes"{parbreak();[This research was supported by an Australian Government Research Training Program Scholarship.]}
    }
    if names.len()>0 and (has(s("body")) or has(s("abstract"))){
      fresh()
      front-title([Candidate Declaration])
      [I, #names.join(", "), declare that this thesis is my own original work and does not contain material that has been accepted for the award of any other degree or diploma.]
      parbreak()
      [To the best of my knowledge this thesis contains no material previously published or written by another person except where due reference is made in the text.]
      if has(s("authorship-contributions")){parbreak();[Where the work is based on joint research or publications, I have disclosed the relative contributions of the respective creators or authors using the Authorship Declaration Form.]}
      if has(s("declaration-addendum")){parbreak();s("declaration-addendum")}
      v(1em)
      if has(s("declaration-signature")){
        show image:set image(alt:"Author supplied electronic signature")
        show figure.where(kind:image):set figure(numbering:none,outlined:false)
        show figure.where(kind:image):it=>it.body
        s("declaration-signature")
      }else{[Signed: #line(length:65mm,stroke:.5pt)]}
      parbreak()
      names.join(", ")
      if has(m("signature_date")){parbreak();[Date: #m("signature_date")]}
    }
    front([Authorship Declarations],s("authorship-contributions"))
  }
  counter(figure.where(kind:image)).update(0)
  context if query(heading.where(outlined:true)).len()>0{
    fresh()
    front-title([Table of Contents],listed:false)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,label) in ((image,[List of Figures and Illustrations]),(table,[List of Tables])){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      fresh()
      front-title(label)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  front([List of Abbreviations],s("abbreviations"))
  if named and publication{front([List of Papers Included in the Thesis],s("publications"))}
  fresh()
  set page(numbering:"1")
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
    counter(page).update(1)
    counter(heading).update(0)
    set par(spacing:lead + sz*0.5)
    set heading(numbering:"1.1")
    show heading:set block(sticky:true,above:lead + sz,below:lead)
    show heading.where(level:1):it=>{
      fresh()
      block(width:100%,sticky:true,above:0pt,below:lead,text(size:16pt,weight:"bold",it))
    }
    show heading.where(level:2):set text(size:14pt,weight:"bold")
    show heading.where(level:2):set block(above:calc.max(0pt,lineheight - 14pt) + sz)
    show heading.where(level:3):set text(size:sz,weight:"bold")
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
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:sz,leading:lead,entry-spacing:lead,hanging-indent:.5in)
    }
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{"Appendix "+numbering("A",ns.pos().first())}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      s("appendix")
    }
    if named and not publication and has(s("publications")){heading(numbering:none,[List of Publications]);s("publications")}
  }
}
