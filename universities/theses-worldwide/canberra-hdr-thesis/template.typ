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
  let lineheight=if m("spacing",d:"1.5")=="2"{27.6pt}else{20.7pt}
  let lead=lineheight - 12pt
  let final=m("stage",d:"examination")=="final"
  set document(title:m("title"),author:names)
  set text(font:latin-serif,size:12pt,lang:"en",region:"AU",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:25mm,numbering:"i",number-align:center+bottom)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  let newmajor()=if final{pagebreak(to:"odd",weak:true)}else{fresh()}
  align(center,{
    set par(leading:5pt,spacing:5pt)
    if m("logo",d:"yes")=="yes" and has(s("cover-logo")){
      show image:set image(alt:"University of Canberra logo supplied by candidate")
      show figure.where(kind:image):set figure(numbering:none,outlined:false)
      show figure.where(kind:image):it=>it.body
      s("cover-logo")
    }
    if has(m("school")){parbreak();m("school")}
    v(.9fr)
    if has(m("title")){block(width:100%,text(size:20pt,weight:"bold",m("title")))}
    v(.6fr)
    [A thesis submitted to the University of Canberra in fulfilment of the requirements for the degree of]
    parbreak()
    degree
    if names.len()>0{
      v(1em)
      [by]
      parbreak()
      names.join(", ")
      if has(m("qualifications")){parbreak();m("qualifications")}
    }
    v(1fr)
    if has(m("submission_date")){m("submission_date")}
    v(.2fr)
  })
  counter(figure.where(kind:image)).update(0)
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,text(size:16pt,weight:"bold",it.body))
    heading(x)
  }
  let front(x,body)=if has(body){newmajor();front-title(x);body}
  front([Abstract],s("abstract"))
  if named and names.len()>0 and (has(s("body")) or has(s("abstract"))){
    newmajor()
    front-title([Certificate of Authorship of Thesis])
    set text(size:11pt)
    set par(leading:3pt,spacing:6pt)
    [Except where clearly acknowledged in footnotes, quotations and the bibliography, I certify that I am the sole author of the thesis submitted today entitled:]
    parbreak()
    align(center,strong(m("title")))
    parbreak()
    [I further certify that to the best of my knowledge the thesis contains no material previously published or written by another person except where due reference is made in the text of the thesis.]
    parbreak()
    [The material in the thesis has not been the basis of an award of any other degree or diploma except where due reference is made in the text of the thesis.]
    parbreak()
    [The thesis complies with University requirements for a thesis as set out in the Higher Degree by Research (HDR) Procedure.]
    parbreak()
    strong([Candidate Acknowledgment of Generative AI (GenAI) Use])
    parbreak()
    [I confirm that any use of Generative AI (GenAI) tools in the preparation of my thesis has been conducted in full compliance with the policies and procedures at the University of Canberra, and in alignment with the principles of research integrity, research ethics and responsible conduct of research. I understand that the use of GenAI must not compromise the originality, confidentiality or integrity of my work. I accept that I remain fully accountable for the content, synthesis of ideas and overall quality of my thesis.]
    if has(s("ai-disclosure")){parbreak();s("ai-disclosure")}
    let signature(key,alt)=if has(s(key)){
      show image:set image(alt:alt)
      show figure.where(kind:image):set figure(numbering:none,outlined:false)
      show figure.where(kind:image):it=>it.body
      s(key)
    }else{line(length:60mm,stroke:.5pt)}
    let date(key)=if has(m(key)){m(key)}else{line(length:35mm,stroke:.5pt)}
    v(10pt)
    grid(columns:(1fr,1fr),column-gutter:8mm,row-gutter:2pt,align:left+top,
      signature("candidate-signature","Candidate signature supplied by author"),date("candidate_date"),
      [Candidate’s Signature],[Date],
      signature("supervisor-signature","Primary Supervisor signature supplied with consent"),date("supervisor_date"),
      [Primary Supervisor’s Signature],[Date])
  }
  counter(figure.where(kind:image)).update(0)
  if named{front([Acknowledgements],s("acknowledgements"));front([Declaration of Co-Authored Publications],s("coauthor-declarations"))}
  context if query(heading.where(outlined:true)).len()>0{
    newmajor()
    front-title([Table of Contents],listed:false)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,label) in ((table,[List of Tables]),(image,[List of Figures])){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      newmajor()
      front-title(label)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  front([List of Abbreviations],s("abbreviations"))
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
    newmajor()
    set page(numbering:"1")
    counter(page).update(1)
    counter(heading).update(0)
    set par(spacing: lead + 12pt*0.5)
    set heading(numbering:"1.1")
    show heading:set block(sticky:true,above:lead + 12pt,below:lead)
    show heading.where(level:1):it=>{
      newmajor()
      block(width:100%,sticky:true,above:0pt,below:lead,text(size:16pt,weight:"bold",it))
    }
    show heading.where(level:2):set text(size:14pt,weight:"bold")
    show heading.where(level:2):set block(above:calc.max(0pt,lineheight - 14pt) + 12pt)
    show heading.where(level:3):set text(size:12pt,weight:"bold")
    set figure(gap:6pt)
    show figure:set par(spacing:6pt)
    show figure.caption:set text(size:11pt)
    show figure.caption:set par(leading:3pt,justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set text(size:11pt)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set text(size:9pt)
    show footnote.entry:set par(leading:0pt,spacing:0pt)
    show quote.where(block:true):set par(leading:0pt,spacing:0pt)
    if has(s("body")){s("body")}
    if has(s("bibliography")){
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:12pt,leading:0pt,entry-spacing:0pt,hanging-indent:.5in)
    }
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{"Appendix "+numbering("A",ns.pos().first())}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      s("appendix")
    }
  }
}
