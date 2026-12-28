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
  let sans=("Arial",)+latin-sans
  let family=if m("font_family",d:"sans")=="serif"{latin-serif}else{sans}
  set document(title:m("title"),author:names)
  set text(font:family,size:sz,lang:"en",region:"AU",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:20mm,numbering:none)
  set par(leading:lead,spacing:12pt,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  align(center,{
    set text(font:sans,size:16pt)
    set par(leading:4pt,spacing:3pt)
    if m("logo",d:"yes")=="yes" and has(s("cover-logo")){
      show image:set image(alt:"Flinders University logo supplied by candidate")
      show figure.where(kind:image):set figure(numbering:none,outlined:false)
      show figure.where(kind:image):it=>it.body
      s("cover-logo")
    }
    v(5pt)
    line(length:100%,stroke:(paint:rgb("#DFC72D"),thickness:.6pt))
    v(.7fr)
    if has(m("title")){block(width:100%,text(size:36pt,weight:"bold",m("title")))}
    v(.35fr)
    if names.len()>0{
      [By]
      v(9pt)
      text(size:20pt,weight:"bold",names.join(", "))
      if has(m("qualifications")){parbreak();m("qualifications")}
    }
    v(.85fr)
    emph([Thesis])
    parbreak()
    emph([Submitted to Flinders University])
    parbreak()
    emph([for the degree of])
    v(.8fr)
    text(size:20pt,weight:"bold",degree)
    if has(m("school")){parbreak();m("school")}
    if has(m("submission_date")){parbreak();str(m("submission_date"))}
    v(.7fr)
    line(length:100%,stroke:(paint:rgb("#DFC72D"),thickness:.6pt))
  })
  fresh()
  counter(figure.where(kind:image)).update(0)
  set page(numbering:"i",number-align:center+bottom)
  if has(s("body")) or has(s("abstract")) or has(s("bibliography")) or has(s("appendix")){counter(page).update(1)}
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:12pt,align(center,text(font:sans,size:16pt,weight:"bold",upper(it.body))))
    heading(x)
  }
  let front(x,body)=if has(body){fresh();front-title(x);body}
  context if query(heading.where(outlined:true)).len()>0{
    fresh()
    front-title([Table of Contents],listed:false)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  front([Impact Statement],s("impact"))
  front([Reflection (Industry)],s("industry-reflection"))
  front([Abstract],s("abstract"))
  if named and names.len()>0 and (has(s("body")) or has(s("abstract"))){
    fresh()
    front-title([Declaration])
    [I certify that:]
    parbreak()
    [1. This thesis does not incorporate material which has been accepted for the award of any other degree or diploma.]
    parbreak()
    [2. The research within this thesis will not be submitted for any other future degree or diploma without the permission of Flinders University.]
    parbreak()
    [3. To the best of my knowledge and belief, this thesis does not contain any material previously published or written by another person except where due reference is made in the body of the thesis.]
    if m("ai_use",d:"unspecified")=="none"{parbreak();[4. This thesis has been completed without the use of generative artificial intelligence tools.]}
    if m("ai_use",d:"unspecified")=="used"{parbreak();[4. If generative artificial intelligence has been used in my thesis it has been duly acknowledged with details to identify the extent to which generative artificial intelligence formed the final thesis.]}
    if has(s("ai-disclosure")){parbreak();s("ai-disclosure")}
    v(9pt)
    if has(s("declaration-signature")){
      show image:set image(alt:"Candidate supplied signature")
      show figure.where(kind:image):set figure(numbering:none,outlined:false)
      show figure.where(kind:image):it=>it.body
      s("declaration-signature")
    }else if m("confirm_signature",d:"no")=="yes"{[Signed: #names.join(", ")]}else{[Signed: #line(length:65mm,stroke:.5pt)]}
    parbreak()
    [Date: #if has(m("signature_date")){m("signature_date")}else{line(length:55mm,stroke:.5pt)}]
  }
  counter(figure.where(kind:image)).update(0)
  if named and (has(s("acknowledgements")) or m("rtp",d:"no")=="yes"){
    fresh()
    front-title([Acknowledgements])
    if has(s("acknowledgements")){s("acknowledgements")}
    if m("rtp",d:"no")=="yes"{parbreak();[This research was supported by the Commonwealth through an Australian Government Research Training Program Scholarship (DOI: #link("https://doi.org/10.82133/C42F-K220")).]}
  }
  if named{front([Publications],s("publications"))}
  context{
    let kinds=((image,[List of Figures]),(table,[List of Tables]))
    let listed=kinds.filter(k=>query(figure.where(kind:k.first(),outlined:true)).any(f=>f.caption!=none))
    if listed.len()>0{
      fresh()
      for (kind,label) in listed{
        front-title(label)
        outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
        v(1em)
      }
    }
  }
  fresh()
  set page(numbering:"1")
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
    counter(page).update(1)
    counter(heading).update(0)
    set heading(numbering:"1.1")
    show heading:set block(sticky:true,above:lead,below:lead)
    show heading.where(level:1):it=>{
      fresh()
      block(width:100%,sticky:true,above:0pt,below:24pt,align(center,text(font:sans,size:16pt,weight:"bold",upper(it))))
    }
    show heading.where(level:2):set text(font:sans,size:14pt,weight:"bold")
    show heading.where(level:2):set block(above:15pt)
    show heading.where(level:3):set text(font:sans,size:12pt,weight:"bold")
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
      heading(numbering:none,[Bibliography])
      render-bib(s("bibliography"),size:sz,leading:lead,entry-spacing:lead,hanging-indent:.5in)
    }
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{"Appendix "+numbering("A",ns.pos().first())}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      s("appendix")
    }
  }
}
