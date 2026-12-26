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
  let names=if named{m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)}else{()}
  let choose=m("degree",d:"phd")
  let award=if choose=="phd"{"Doctor of Philosophy"}else if has(m("degree_title")){m("degree_title")}else if choose=="masters"{"Master by Research"}else if choose=="professional"{"Professional Doctorate"}else{""}
  let roman=m("numbering",d:"roman")=="roman"
  let fam=if m("font_family",d:"serif")=="sans"{latin-sans}else{latin-serif}
  show:oni-academic-defaults.with(continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:4pt),align(left,[Table #counter(figure.where(kind:table)).display() (continued)]))
  })
  show:oni-figures
  set text(font:fam,size:12pt,lang:"en",region:"AU",fill:black,top-edge:1em,bottom-edge:0pt)
  set document(title:m("title"),author:names)
  set page(paper:"a4",margin:if m("binding")=="double"{(inside:4cm,outside:2cm,top:2cm,bottom:2cm)}else{(left:4cm,right:2cm,top:2cm,bottom:2cm)},numbering:none)
  set par(leading:6pt,spacing:6pt,justify:true,first-line-indent:0pt)
  let next()=pagebreak(weak:true)
  let front(t,x,listed:true)={
    next()
    set heading(numbering:none,outlined:listed,bookmarked:true)
    show heading:it=>block(width:100%,above:0pt,below:6pt,sticky:true,align(center,text(size:16pt,weight:"bold",it.body)))
    heading(t)
    set par(first-line-indent:36pt)
    x
  }
  align(center,{
    v(60pt)
    text(size:18pt,weight:"bold",[Charles Sturt University])
    v(40pt)
    if has(m("title")){text(size:16pt,weight:"bold",m("title"))}
    if has(m("subtitle")){parbreak();text(size:16pt,weight:"bold",m("subtitle"))}
    v(50pt)
    if names.len()>0{text(size:14pt,weight:"bold",names.join(", "))}
    if named and has(m("qualifications")){parbreak();m("qualifications")}
    v(36pt)
    [A thesis submitted to Charles Sturt University in fulfilment of the requirements for the degree of]
    parbreak()
    award
    if named and has(m("school")){v(18pt);m("school")}
    if named and has(m("faculty")){parbreak();m("faculty")}
    if has(m("submission_date")){v(30pt);m("submission_date")}
    if has(s("confidential")){
      v(18pt)
      context {
        let hits=query(<csu-confidential>)
        if hits.len()>0{
          [This thesis contains confidential material as described on page #numbering(if roman {"i"} else {"1"}, counter(page).at(hits.first().location()).first()). This thesis must not be shared with anyone who is not directly involved in examining it.]
        }
      }
    }
  })
  next()
  set page(numbering:if roman{"i"}else{"1"},number-align:center+bottom,footer-descent:18pt)
  context if query(heading.where(outlined:true)).len()>0{
    front([Table of Contents],{
      set par(leading:3pt,spacing:3pt,justify:false,first-line-indent:0pt)
      outline(title:none,target:heading.where(outlined:true),indent:1.5em)
    },listed:false)
  }
  if named and has(s("declaration")){
    front([Certificate of Authorship],{
      s("declaration")
      if has(s("signature")){
        parbreak()
        [Signature: ]
        show image:set image(alt:"Candidate-provided signature")
        show figure.where(kind:image):set figure(numbering:none,outlined:false)
        show figure.where(kind:image):it=>it.body
        s("signature")
      }
      if has(m("declaration_date")){parbreak();[Date: #m("declaration_date")]}
    })
  }
  if named and has(s("acknowledgements")){front([Acknowledgement of assistance],s("acknowledgements"))}
  if named and has(s("editorial-assistance")){front([Professional editorial assistance],s("editorial-assistance"))}
  if named and has(s("intellectual-property")){front([Intellectual property rights],s("intellectual-property"))}
  if named and has(s("ethics")){front([Ethics approval],s("ethics"))}
  if named and has(s("ai-disclosure")){front([Artificial intelligence assistance acknowledgement],s("ai-disclosure"))}
  if has(s("confidential")){front([Confidential material],{[#metadata(none)<csu-confidential>];s("confidential")})}
  if named and (has(s("publications")) or has(s("authorship"))){front([Publications resulting from the research],{s("publications");if has(s("authorship")){parbreak();s("authorship")}})}
  if has(s("abstract")){front([Abstract],s("abstract"))}
  if has(s("abbreviations")){front([List of Abbreviations],s("abbreviations"))}
  if has(s("preface")){front([Preface],s("preface"))}
  next()
  counter(figure.where(kind:image)).update(0)
  context for (kind,label) in ((image,"List of Figures"),(table,"List of Tables")){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      front(label,{
        set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
        outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
      })
    }
  }
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
    next()
    if roman{counter(page).update(1)}
    set page(numbering:"1",number-align:center+bottom,footer-descent:18pt)
    counter(heading).update(0)
    set par(first-line-indent:36pt,spacing:6pt)
    set heading(numbering:"1.1")
    show heading:set par(first-line-indent:0pt,justify:false)
    show heading:set block(above:18pt,below:6pt,sticky:true)
    show heading.where(level:1):set text(size:16pt,weight:"bold")
    show heading.where(level:1):it=>{
      next()
      block(width:100%,above:0pt,below:6pt,sticky:true,it)
    }
    show heading.where(level:2):set text(size:14pt,weight:"bold")
    show heading.where(level:3):set text(size:12pt,weight:"bold")
    show heading.where(level:4):set text(size:12pt,weight:"bold",style:"italic")
    set figure(gap:6pt)
    show figure.caption:set text(size:12pt)
    show figure.caption:set par(leading:0pt,spacing:0pt,first-line-indent:0pt,justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set par(leading:0pt,spacing:0pt,first-line-indent:0pt,justify:false)
    show footnote.entry:set text(size:12pt)
    show footnote.entry:set par(leading:0pt,spacing:0pt,first-line-indent:0pt)
    show quote.where(block:true):set par(leading:0pt,spacing:0pt,first-line-indent:0pt)
    if has(s("body")){s("body")}
    if has(s("bibliography")){
      next()
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:12pt,leading:0pt,entry-spacing:0pt,hanging-indent:.5in)
    }
    if has(s("appendix")){
      next()
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())})
      s("appendix")
    }
  }
}
